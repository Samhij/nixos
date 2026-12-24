"""Tokyo Night popup with mouse and keyboard battery details."""

from __future__ import annotations

import time
from collections.abc import Callable

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, GLib, Gtk

CSS = b"""
window.peripheral-battery {
  background: transparent;
}

.panel {
  background: rgba(26, 27, 38, 0.96);
  color: #c0caf5;
  border: 1px solid #7aa2f7;
  border-radius: 12px;
  padding: 14px 16px 12px 16px;
}

.title {
  color: #7aa2f7;
  font-family: "JetBrainsMono Nerd Font";
  font-size: 13px;
  font-weight: 700;
  margin-bottom: 10px;
}

.device {
  background: #16161e;
  border-radius: 10px;
  padding: 10px 12px;
  margin-bottom: 8px;
}

.device-icon {
  font-family: "JetBrainsMono Nerd Font";
  font-size: 22px;
  min-width: 28px;
}

.device-name {
  color: #c0caf5;
  font-family: "JetBrainsMono Nerd Font";
  font-size: 13px;
}

.device-meta {
  color: #a9b1d6;
  font-family: "JetBrainsMono Nerd Font";
  font-size: 11px;
}

.percent {
  font-family: "JetBrainsMono Nerd Font";
  font-size: 16px;
  font-weight: 700;
}

.percent.ok { color: #9ece6a; }
.percent.warning { color: #e0af68; }
.percent.critical { color: #f7768e; }
.percent.unavailable { color: #565f89; }

.mouse .device-icon { color: #7dcfff; }
.keyboard .device-icon { color: #bb9af7; }

progressbar trough {
  min-height: 8px;
  background: #1a1b26;
  border-radius: 8px;
}

progressbar progress {
  min-height: 8px;
  border-radius: 8px;
}

progressbar.ok progress { background: #9ece6a; }
progressbar.warning progress { background: #e0af68; }
progressbar.critical progress { background: #f7768e; }
progressbar.unavailable progress { background: #414868; }

.footer {
  color: #565f89;
  font-family: "JetBrainsMono Nerd Font";
  font-size: 11px;
  margin-top: 2px;
}
"""


def level_class(percent: int | None) -> str:
    if percent is None:
        return "unavailable"
    if percent <= 15:
        return "critical"
    if percent <= 30:
        return "warning"
    return "ok"


class DeviceRow(Gtk.Box):
    def __init__(self, kind: str) -> None:
        super().__init__(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        self.add_css_class("device")
        self.add_css_class(kind)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        self.icon = Gtk.Label(xalign=0)
        self.icon.add_css_class("device-icon")
        names = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1)
        self.name = Gtk.Label(xalign=0)
        self.name.add_css_class("device-name")
        self.meta = Gtk.Label(xalign=0)
        self.meta.add_css_class("device-meta")
        names.append(self.name)
        names.append(self.meta)
        self.percent = Gtk.Label(xalign=1)
        self.percent.add_css_class("percent")
        self.percent.set_hexpand(True)
        header.append(self.icon)
        header.append(names)
        header.append(self.percent)

        self.bar = Gtk.ProgressBar()
        self.append(header)
        self.append(self.bar)

    def update(self, device: dict) -> None:
        percent = device.get("percent")
        klass = level_class(percent)
        self.icon.set_text(device.get("icon") or "")
        self.name.set_text(device.get("name") or device.get("kind", "").title())
        meta = device.get("charge_label") or "Unavailable"
        if device.get("stale"):
            meta = f"{meta} · last known"
        elif device.get("error") and percent is None:
            meta = device["error"]
        self.meta.set_text(meta)
        self.percent.set_text("--" if percent is None else f"{percent}%")
        for css in ("ok", "warning", "critical", "unavailable"):
            self.percent.remove_css_class(css)
            self.bar.remove_css_class(css)
        self.percent.add_css_class(klass)
        self.bar.add_css_class(klass)
        self.bar.set_fraction(0 if percent is None else percent / 100)


class BatteryWindow(Gtk.ApplicationWindow):
    def __init__(self, app: Gtk.Application, reader: Callable[[], dict]) -> None:
        super().__init__(application=app, title="Wireless devices")
        self.reader = reader
        self.add_css_class("peripheral-battery")
        self.set_decorated(False)
        self.set_resizable(False)
        self.set_default_size(320, 250)

        panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        panel.add_css_class("panel")
        title = Gtk.Label(label="Wireless devices", xalign=0)
        title.add_css_class("title")
        self.mouse = DeviceRow("mouse")
        self.keyboard = DeviceRow("keyboard")
        self.footer = Gtk.Label(xalign=0)
        self.footer.add_css_class("footer")
        panel.append(title)
        panel.append(self.mouse)
        panel.append(self.keyboard)
        panel.append(self.footer)
        self.set_child(panel)

        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", self._on_key)
        self.add_controller(keys)
        self.connect("notify::is-active", self._on_active)

        self.refresh()
        GLib.timeout_add_seconds(15, self.refresh)

    def _on_key(self, _controller, keyval, _keycode, _state) -> bool:
        if keyval == Gdk.KEY_Escape:
            self.close()
            return True
        return False

    def _on_active(self, window: Gtk.Window, _pspec) -> None:
        if not window.is_active():
            window.close()

    def refresh(self) -> bool:
        status = self.reader()
        self.mouse.update(status["mouse"])
        self.keyboard.update(status["keyboard"])
        updated = status.get("updated")
        if updated:
            age = max(0, int(time.time()) - int(updated))
            self.footer.set_text("Updated just now" if age < 2 else f"Updated {age}s ago")
        else:
            self.footer.set_text("Waiting for devices")
        return True


def open_popup(reader: Callable[[], dict]) -> None:
    app = Gtk.Application(application_id="io.sam.PeripheralBattery")

    def on_activate(application: Gtk.Application) -> None:
        display = Gdk.Display.get_default()
        if display is not None:
            provider = Gtk.CssProvider()
            provider.load_from_data(CSS)
            Gtk.StyleContext.add_provider_for_display(
                display,
                provider,
                Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION,
            )
        window = BatteryWindow(application, reader)
        window.present()

    app.connect("activate", on_activate)
    app.run(None)
