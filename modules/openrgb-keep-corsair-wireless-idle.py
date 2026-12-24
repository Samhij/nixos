#!/usr/bin/env python3
"""Keep OpenRGB from opening Corsair 2.4 GHz receiver HID interfaces.

OpenRGB's M75 / Slipstream detectors send capability requests to the same
command interface the receivers use for the wireless link. A failed probe
can stall the dongle until it is unplugged.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

DISABLED_DETECTORS = (
    "Corsair M75 Wireless",
    "Corsair Slipstream Wireless Receiver HW",
    "Corsair Slipstream Wireless Receiver SW",
)


def patch(path: Path) -> None:
    data: dict = {}
    if path.exists():
        try:
            data = json.loads(path.read_text())
        except (OSError, json.JSONDecodeError):
            data = {}

    detectors = data.setdefault("Detectors", {})
    entries = detectors.setdefault("detectors", {})
    for name in DISABLED_DETECTORS:
        entries[name] = False
    detectors["hid_safe_mode"] = True

    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, indent=4) + "\n")
    tmp.replace(path)


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(f"usage: {argv[0]} OPENRGB.json", file=sys.stderr)
        return 2
    patch(Path(argv[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
