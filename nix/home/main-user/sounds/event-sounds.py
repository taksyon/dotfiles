# nix/home/main-user/sounds/event-sounds.py
"""Play sound-theme events for things nothing else on Hyprland/Caelestia
makes a sound for: charger plugged/unplugged, battery low/critical, and USB
devices connected/disconnected.

Watches UPower and logind on the system bus and udev, all in one GLib loop,
and plays each event with `event-sound <id>` (argv[1] is its path).
"""

import sys
import time

import gi

gi.require_version("GUdev", "1.0")
from gi.repository import Gio, GLib, GUdev  # noqa: E402

PLAY = sys.argv[1]

UPOWER = "org.freedesktop.UPower"
DISPLAY_DEVICE = "/org/freedesktop/UPower/devices/DisplayDevice"

# UPower WarningLevel values
LOW, CRITICAL = 3, 4

# Plugging in a USB-C charger or a hub fires several events at once, and the
# AC state can flap: one sound per event this often at most.
MIN_GAP = 1.5
# USB devices re-enumerate and the AC state is re-read on resume; stay quiet
# for this long after waking up.
RESUME_QUIET = 6.0

last_played = {}
quiet_until = 0.0


def play(event_id):
    now = time.monotonic()
    if now < quiet_until or now - last_played.get(event_id, 0) < MIN_GAP:
        return
    last_played[event_id] = now
    # Gio.Subprocess reaps the child itself
    Gio.Subprocess.new([PLAY, event_id], Gio.SubprocessFlags.NONE)


def get_prop(bus, path, iface, name):
    try:
        reply = bus.call_sync(
            UPOWER, path, "org.freedesktop.DBus.Properties", "Get",
            GLib.Variant("(ss)", (iface, name)), GLib.VariantType("(v)"),
            Gio.DBusCallFlags.NONE, -1, None,
        )
        return reply.unpack()[0]
    except GLib.Error:
        return None


def main():
    bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)

    # Charger and battery, from UPower. OnBattery is a single flag for the
    # whole machine (a desktop with no battery never changes it), so a
    # second charging port doesn't double the sound.
    state = {
        "on_battery": get_prop(bus, "/org/freedesktop/UPower", UPOWER, "OnBattery"),
        "warning": get_prop(bus, DISPLAY_DEVICE, UPOWER + ".Device", "WarningLevel") or 0,
    }

    def on_upower(_conn, _sender, path, _iface, _signal, params):
        iface, changed, _invalidated = params.unpack()
        if iface == UPOWER and "OnBattery" in changed:
            on_battery = changed["OnBattery"]
            if state["on_battery"] is not None and on_battery != state["on_battery"]:
                play("power-unplug" if on_battery else "power-plug")
            state["on_battery"] = on_battery
        elif path == DISPLAY_DEVICE and "WarningLevel" in changed:
            level = changed["WarningLevel"]
            # only when it gets worse, not when charging clears it
            if level > state["warning"]:
                if level >= CRITICAL:
                    play("battery-caution")
                elif level == LOW:
                    play("battery-low")
            state["warning"] = level

    bus.signal_subscribe(
        UPOWER, "org.freedesktop.DBus.Properties", "PropertiesChanged",
        None, None, Gio.DBusSignalFlags.NONE, on_upower,
    )

    # Suspend/resume, from logind
    def on_sleep(_conn, _sender, _path, _iface, _signal, params):
        global quiet_until
        going_to_sleep = params.unpack()[0]
        quiet_until = float("inf") if going_to_sleep else time.monotonic() + RESUME_QUIET

    bus.signal_subscribe(
        "org.freedesktop.login1", "org.freedesktop.login1.Manager", "PrepareForSleep",
        "/org/freedesktop/login1", None, Gio.DBusSignalFlags.NONE, on_sleep,
    )

    # USB devices, from udev. Skip root hubs (usb1, usb2...: the controllers
    # themselves) and devices on ports the firmware marks as built in
    # (removable=fixed: webcam, fingerprint reader, Bluetooth...). A removed
    # device has no attributes left, so remember which ones are external.
    udev = GUdev.Client.new(["usb/usb_device"])
    external = set()

    def is_external(dev):
        return not dev.get_name().startswith("usb") and dev.get_sysfs_attr("removable") != "fixed"

    for dev in udev.query_by_subsystem("usb"):
        if dev.get_devtype() == "usb_device" and is_external(dev):
            external.add(dev.get_sysfs_path())

    def on_uevent(_client, action, dev):
        path = dev.get_sysfs_path()
        if action == "add" and is_external(dev):
            external.add(path)
            play("device-added")
        elif action == "remove" and path in external:
            external.discard(path)
            play("device-removed")

    udev.connect("uevent", on_uevent)

    GLib.MainLoop().run()


if __name__ == "__main__":
    main()
