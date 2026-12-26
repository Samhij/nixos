#!/usr/bin/env python3
"""Read Corsair Slipstream mouse/keyboard batteries and show them in Waybar."""

from __future__ import annotations

import fcntl
import json
import os
import select
import signal
import subprocess
import sys
import time
from pathlib import Path

VENDOR_ID = 0x1B1C
REPORT_LEN = 64
TARGET_DEVICE = 0x09
CMD_GET = 0x02
CMD_HEARTBEAT = 0x12
PROP_LEVEL = 0x0F
PROP_CHARGE = 0x10
PROP_PRODUCT = 0x12
READ_TIMEOUT_S = 0.45
LOCK_WAIT_S = 2.0
# Corsair Slipstream command interfaces stall if they are polled too often.
# Waybar and the popup share this cache so the receivers are queried rarely.
CACHE_TTL_S = 90

MOUSE_RECEIVER = 0x1BDC
KEYBOARD_RECEIVER = 0x2B07

MOUSE_ICON = "󰍽"
KEYBOARD_ICON = "󰌌"
CHARGE_ICON = "󰂄"

MOUSE_NAMES = {
    0x1B7E: "Dark Core RGB Pro SE",
    0x1B80: "Dark Core RGB Pro",
    0x1B4C: "Ironclaw RGB Wireless",
    0x2B32: "Ironclaw Wireless SE",
    0x1B5E: "Harpoon RGB Wireless",
    0x2B2E: "Harpoon V2 Wireless",
    0x1B98: "Sabre RGB Pro Wireless",
    0x1BB5: "M65 RGB Ultra Wireless",
    0x1BD6: "M65 RGB Ultra Wireless",
    0x1BF1: "M75 Wireless",
    0x2B08: "M75 Wireless",
    0x1BF2: "M75 Air Wireless",
    0x1BDB: "Scimitar RGB Elite Wireless",
    0x2B22: "Scimitar Elite Wireless SE",
    0x1BB8: "Nightsabre Wireless",
    0x1BB2: "Darkstar Wireless",
}

KEYBOARD_NAMES = {
    0x2B10: "K65 PLUS Wireless",
    0x2B11: "K65 PLUS Wireless",
    0x2B23: "K65 PLUS Wireless",
    0x2B62: "K65 PLUS Wireless",
    0x1BAB: "K100 Air Wireless",
    0x1BB6: "K70 Pro Mini Wireless",
    0x1BD3: "K70 Pro Mini Wireless",
    0x2B02: "K70 Core TKL Wireless",
}

CHARGE_LABELS = {
    1: "Charging",
    2: "On battery",
    3: "Charged",
}


def runtime_dir() -> Path:
    base = os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}"
    path = Path(base) / "peripheral-battery"
    path.mkdir(parents=True, exist_ok=True)
    return path


def cache_path() -> Path:
    return runtime_dir() / "status.json"


def lock_path() -> Path:
    return runtime_dir() / "hid.lock"


def popup_pid_path() -> Path:
    return runtime_dir() / "popup.pid"


class HidLock:
    def __init__(self) -> None:
        self._fd: int | None = None

    def __enter__(self) -> "HidLock":
        fd = os.open(lock_path(), os.O_CREAT | os.O_RDWR, 0o600)
        deadline = time.time() + LOCK_WAIT_S
        while True:
            try:
                fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
                self._fd = fd
                return self
            except BlockingIOError:
                if time.time() >= deadline:
                    os.close(fd)
                    raise TimeoutError("timed out waiting for HID lock")
                time.sleep(0.05)

    def __exit__(self, *exc: object) -> None:
        if self._fd is not None:
            fcntl.flock(self._fd, fcntl.LOCK_UN)
            os.close(self._fd)
            self._fd = None


def usb_receiver_connection(product_id: int) -> str | None:
    usb_root = Path("/sys/bus/usb/devices")
    if not usb_root.exists():
        return None
    want_product = f"{product_id:04x}"
    for entry in usb_root.iterdir():
        try:
            vendor = (entry / "idVendor").read_text().strip().lower()
            product = (entry / "idProduct").read_text().strip().lower()
            devnum = (entry / "devnum").read_text().strip()
        except OSError:
            continue
        if vendor == f"{VENDOR_ID:04x}" and product == want_product:
            return f"{entry.name}:{devnum}"
    return None


def find_command_hidraw(product_id: int) -> str | None:
    hidraw_root = Path("/sys/class/hidraw")
    if not hidraw_root.exists():
        return None

    for entry in sorted(hidraw_root.iterdir()):
        device = entry / "device"
        try:
            uevent = (device / "uevent").read_text()
            descriptor = (device / "report_descriptor").read_bytes()
        except OSError:
            continue
        if f"HID_ID=0003:{VENDOR_ID:08X}:{product_id:08X}" not in uevent:
            continue
        # Vendor command collection FF42:0001, 64-byte input and output reports.
        if descriptor.startswith(bytes.fromhex("0642ff0901")):
            return f"/dev/{entry.name}"
    return None


def drain(fd: int) -> None:
    while True:
        ready, _, _ = select.select([fd], [], [], 0)
        if not ready:
            return
        try:
            os.read(fd, 128)
        except BlockingIOError:
            return


def transfer(fd: int, payload: bytes, timeout: float = READ_TIMEOUT_S) -> bytes | None:
    # These receivers expect a 64-byte report with no report-ID prefix.
    # A 65-byte write stalls the K65 PLUS command interface until USB reset.
    if len(payload) > REPORT_LEN:
        raise ValueError("HID payload longer than 64 bytes")
    drain(fd)
    os.write(fd, payload + bytes(REPORT_LEN - len(payload)))
    deadline = time.time() + timeout
    while time.time() < deadline:
        ready, _, _ = select.select([fd], [], [], 0.05)
        if not ready:
            continue
        try:
            data = os.read(fd, 128)
        except BlockingIOError:
            continue
        if data:
            return data
    return None


def parse_get_reply(reply: bytes | None, target: int) -> int | None:
    if reply is None or len(reply) < 7:
        return None
    slot = reply[0]
    if reply[1] != CMD_GET:
        return None
    if slot not in (target, target & 0x07):
        return None
    if reply[2] != 0:
        return None
    return int.from_bytes(reply[3:7], "little")


def read_property(fd: int, prop: int) -> int | None:
    reply = transfer(fd, bytes([TARGET_DEVICE, CMD_GET, prop]))
    return parse_get_reply(reply, TARGET_DEVICE)


def read_level(fd: int) -> int | None:
    tenths = read_property(fd, PROP_LEVEL)
    if tenths is None or not (1 <= tenths <= 1000):
        return None
    return max(1, tenths // 10)


def read_receiver(product_id: int, kind: str) -> dict:
    icon = MOUSE_ICON if kind == "mouse" else KEYBOARD_ICON
    fallback_name = "Mouse" if kind == "mouse" else "Keyboard"
    result = {
        "kind": kind,
        "icon": icon,
        "name": fallback_name,
        "receiver": f"{product_id:04x}",
        "present": False,
        "percent": None,
        "charge": None,
        "charge_label": "Unavailable",
        "product_id": None,
        "error": None,
    }

    path = find_command_hidraw(product_id)
    if path is None:
        result["error"] = "Receiver not connected"
        result["charge_label"] = "Disconnected"
        return result

    try:
        fd = os.open(path, os.O_RDWR | os.O_NONBLOCK)
    except PermissionError:
        result["error"] = "No permission to read the receiver"
        return result
    except OSError as exc:
        result["error"] = str(exc)
        return result

    try:
        product = read_property(fd, PROP_PRODUCT)
        percent = read_level(fd)
        charge = read_property(fd, PROP_CHARGE)
    except OSError as exc:
        result["error"] = str(exc)
        return result
    finally:
        os.close(fd)

    names = MOUSE_NAMES if kind == "mouse" else KEYBOARD_NAMES
    if product is not None:
        result["product_id"] = f"{product:04x}"
        result["name"] = names.get(product, fallback_name)
    elif kind == "keyboard":
        result["name"] = "K65 PLUS Wireless"

    if percent is None:
        result["error"] = "Device asleep or not responding"
        result["charge_label"] = "Unavailable"
        return result

    result["present"] = True
    result["percent"] = percent
    if charge in CHARGE_LABELS:
        result["charge"] = charge
        result["charge_label"] = CHARGE_LABELS[charge]
    else:
        result["charge_label"] = "On battery"
    return result


def keyboard_unavailable(error: str, charge_label: str) -> dict:
    return {
        "kind": "keyboard",
        "icon": KEYBOARD_ICON,
        "name": "K65 PLUS Wireless",
        "receiver": f"{KEYBOARD_RECEIVER:04x}",
        "present": False,
        "percent": None,
        "charge": None,
        "charge_label": charge_label,
        "product_id": None,
        "error": error,
    }


def cached_keyboard_for_connection(cached: dict | None, connection_id: str | None) -> dict | None:
    # The K65 PLUS command interface can stall after repeated HID queries.
    # Reuse the battery read from this USB connection instead of polling again.
    if not cached or not connection_id:
        return None
    previous = cached.get("keyboard") or {}
    if previous.get("connection_id") != connection_id or previous.get("percent") is None:
        return None
    reused = dict(previous)
    reused["present"] = True
    reused["error"] = None
    reused["stale"] = False
    reused["name"] = previous.get("name") or "K65 PLUS Wireless"
    return reused


def load_cache() -> dict | None:
    try:
        return json.loads(cache_path().read_text())
    except (OSError, json.JSONDecodeError):
        return None


def cache_is_fresh(cached: dict | None) -> bool:
    if not cached:
        return False
    try:
        updated = int(cached.get("updated") or 0)
    except (TypeError, ValueError):
        return False
    return updated > 0 and (time.time() - updated) < CACHE_TTL_S


def save_cache(status: dict) -> None:
    tmp = cache_path().with_suffix(".tmp")
    tmp.write_text(json.dumps(status))
    tmp.replace(cache_path())


def merge_cached(device: dict, cached: dict | None) -> dict:
    if device.get("present") or not cached:
        return device
    previous = cached.get(device["kind"])
    if not previous or previous.get("percent") is None:
        return device
    merged = dict(previous)
    merged["stale"] = True
    merged["error"] = device.get("error")
    return merged


def read_status(use_cache_on_failure: bool = True) -> dict:
    cached = load_cache() if use_cache_on_failure else None
    keyboard_connection = usb_receiver_connection(KEYBOARD_RECEIVER)
    keyboard_cached = cached_keyboard_for_connection(cached, keyboard_connection)
    if use_cache_on_failure and cache_is_fresh(cached) and (
        keyboard_cached is not None or keyboard_connection is None
    ):
        status = dict(cached)
        if keyboard_cached is not None:
            status["keyboard"] = keyboard_cached
        elif keyboard_connection is None:
            status["keyboard"] = merge_cached(
                keyboard_unavailable("Receiver not connected", "Disconnected"),
                cached,
            )
        return status
    try:
        with HidLock():
            mouse = read_receiver(MOUSE_RECEIVER, "mouse")
            if keyboard_cached is not None:
                keyboard = keyboard_cached
            elif keyboard_connection is None:
                keyboard = keyboard_unavailable("Receiver not connected", "Disconnected")
            else:
                keyboard = read_receiver(KEYBOARD_RECEIVER, "keyboard")
                if keyboard.get("present") and keyboard.get("percent") is not None:
                    keyboard["connection_id"] = keyboard_connection
    except TimeoutError:
        if cached:
            cached["stale"] = True
            return cached
        mouse = {
            "kind": "mouse",
            "icon": MOUSE_ICON,
            "name": "Mouse",
            "present": False,
            "percent": None,
            "charge_label": "Busy",
            "error": "Busy",
        }
        keyboard = keyboard_unavailable("Busy", "Busy")

    mouse = merge_cached(mouse, cached)
    keyboard = merge_cached(keyboard, cached)
    status = {
        "updated": int(time.time()),
        "mouse": mouse,
        "keyboard": keyboard,
    }
    if mouse.get("present") or keyboard.get("present"):
        save_cache(status)
    return status


def device_text(device: dict) -> str:
    icon = device.get("icon") or ""
    percent = device.get("percent")
    if percent is None:
        return f"{icon} --"
    suffix = CHARGE_ICON if device.get("charge") == 1 else ""
    return f"{icon} {percent}%{suffix}"


def status_class(status: dict) -> str:
    percents = [
        device["percent"]
        for device in (status["mouse"], status["keyboard"])
        if device.get("percent") is not None
    ]
    if not percents:
        return "unavailable"
    lowest = min(percents)
    if lowest <= 15:
        return "critical"
    if lowest <= 30:
        return "warning"
    return "ok"


def tooltip_for(status: dict) -> str:
    lines = []
    for device in (status["mouse"], status["keyboard"]):
        name = device.get("name") or device["kind"].title()
        percent = device.get("percent")
        label = device.get("charge_label") or "Unavailable"
        if percent is None:
            lines.append(f"{name}: {label}")
        else:
            stale = " (last known)" if device.get("stale") else ""
            lines.append(f"{name}: {percent}% · {label}{stale}")
    lines.append("Click for details")
    lines.append("Right-click to reset keyboard")
    return "\n".join(lines)


def waybar_payload(status: dict) -> dict:
    text = f"{device_text(status['mouse'])}   {device_text(status['keyboard'])}"
    klass = status_class(status)
    return {
        "text": text,
        "tooltip": tooltip_for(status),
        "class": klass,
        "alt": klass,
        "percentage": min(
            (
                device["percent"]
                for device in (status["mouse"], status["keyboard"])
                if device.get("percent") is not None
            ),
            default=0,
        ),
    }


def popup_running() -> int | None:
    try:
        pid = int(popup_pid_path().read_text().strip())
    except (OSError, ValueError):
        return None
    try:
        os.kill(pid, 0)
    except OSError:
        popup_pid_path().unlink(missing_ok=True)
        return None
    return pid


def toggle_popup() -> None:
    pid = popup_running()
    if pid is not None:
        os.kill(pid, signal.SIGTERM)
        return
    subprocess.Popen(
        [sys.executable, str(Path(__file__).resolve()), "popup"],
        start_new_session=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def run_popup() -> None:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from popup import open_popup

    popup_pid_path().write_text(str(os.getpid()))
    try:
        open_popup(read_status)
    finally:
        popup_pid_path().unlink(missing_ok=True)


def main(argv: list[str]) -> int:
    command = argv[1] if len(argv) > 1 else "waybar"
    if command == "waybar":
        json.dump(waybar_payload(read_status()), sys.stdout)
        sys.stdout.write("\n")
        return 0
    if command == "status":
        json.dump(read_status(), sys.stdout, indent=2)
        sys.stdout.write("\n")
        return 0
    if command == "toggle":
        toggle_popup()
        return 0
    if command == "popup":
        run_popup()
        return 0
    print(f"usage: {argv[0]} [waybar|status|toggle|popup]", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
