# nix/nixos/roles/lid-debounce.py
"""Suspend when the lid closes, but only if it stays closed.

logind acts on the first "lid closed" event. On legion7a the lid sensor
blips closed for 90-220 ms when the laptop is nudged with the charger in,
and each blip suspended it. logind has no debounce, so it is told to
ignore the lid (laptop.nix) and this watches the switch instead: the lid
must read closed for LID_DEBOUNCE seconds before the machine sleeps.

A longer false close gets past that: yoga9i, open and bumped on
2026-12-23, read closed for some seconds and slept. It has a sensor for the
angle of its hinge, so where there is one it is asked too: with the hinge
plainly open the switch is not believed, and both are read again every
second until one gives way. For LID_DOUBT seconds at most: then the
machine sleeps all the same, so that a hinge sensor that is the one in the
wrong can't keep a shut laptop awake in a bag. The angle is logged with
each close and open.

Like logind, it does nothing while docked (an external display or dock)
or while a program holds a handle-lid-switch block inhibitor, and if the
machine wakes with the lid still closed it sleeps again after
LID_HOLDOFF seconds. What woke it is logged (the kernel's wakeup IRQ).

    LID_ACTION    systemctl verb (default suspend-then-hibernate)
    LID_DEBOUNCE  seconds the lid must stay closed (default 1.5)
    LID_HOLDOFF   seconds after waking before sleeping again (default 10)
    LID_DOUBT     seconds an open hinge can put sleep off (default 30)
    LID_DRY_RUN   set to log instead of sleeping
"""

import fcntl
import glob
import json
import os
import select
import struct
import subprocess
import sys
import time

ACTION = os.environ.get("LID_ACTION", "suspend-then-hibernate")
DEBOUNCE = float(os.environ.get("LID_DEBOUNCE", "1.5"))
HOLDOFF = float(os.environ.get("LID_HOLDOFF", "10"))
DOUBT = float(os.environ.get("LID_DOUBT", "30"))
DRY_RUN = bool(os.environ.get("LID_DRY_RUN"))

# The hinge angles, degrees, at which the lid can't be shut: 0 is shut, 360
# folded right back. (Not to the very end: a shut one may read as 359.)
OPEN_FROM, OPEN_TO = 30, 330
RECHECK = 1.0

EV_SW, SW_LID = 0x05, 0x00
EVENT = struct.Struct("llHHi")  # struct input_event: timeval, type, code, value
SW_BYTES = 8


def eviocgsw(length):
    # _IOC(_IOC_READ, 'E', 0x1b, length)
    return (2 << 30) | (length << 16) | (ord("E") << 8) | 0x1B


def log(msg):
    print(msg, flush=True)


def find_lid():
    for d in sorted(glob.glob("/sys/class/input/event*")):
        try:
            with open(d + "/device/name") as f:
                name = f.read().strip()
        except OSError:
            continue
        if name == "Lid Switch":
            return "/dev/input/" + os.path.basename(d)
    sys.exit("lid-debounce: no 'Lid Switch' input device")


def lid_closed(fd):
    buf = bytearray(SW_BYTES)
    fcntl.ioctl(fd, eviocgsw(SW_BYTES), buf)
    return bool(buf[0] & (1 << SW_LID))


def hinge_angle():
    """The angle of the hinge in degrees, None without a sensor that says.
    Looked for each time: the sensors come up after this does, and their
    numbers change."""
    for d in glob.glob("/sys/bus/iio/devices/iio:device*"):
        try:
            with open(d + "/name") as f:
                if f.read().strip() != "hinge":
                    continue
            # (the screen's and the keyboard's own angles are there too)
            raw = d + "/in_angl0_raw"
            for label in glob.glob(d + "/in_angl*_label"):
                with open(label) as f:
                    if f.read().strip() == "hinge":
                        raw = label.removesuffix("_label") + "_raw"
            with open(raw) as f:
                return int(f.read())
        except (OSError, ValueError):
            continue
    return None


def at_angle(angle):
    return "" if angle is None else f" (hinge at {angle}°)"


def read(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return ""


def now_asleep_too():
    """Seconds, those asleep counted: how long the lid was shut."""
    return time.clock_gettime(time.CLOCK_BOOTTIME)


def sleeps():
    """How many times the machine has slept since it started."""
    return read("/sys/power/suspend_stats/success")


def woken_by():
    """What ended the last sleep: the IRQ and the device it is for."""
    irq = read("/sys/power/pm_wakeup_irq")
    if not irq:
        return "nothing the kernel names"
    names = read(f"/sys/kernel/irq/{irq}/actions")
    return f"IRQ {irq}" + (f" ({names})" if names else "")


def login1(*args):
    cmd = ["busctl", "--json=short", *args[:1], "org.freedesktop.login1",
           "/org/freedesktop/login1", "org.freedesktop.login1.Manager", *args[1:]]
    out = subprocess.run(cmd, capture_output=True, text=True)
    return json.loads(out.stdout) if out.returncode == 0 and out.stdout else None


def docked():
    reply = login1("get-property", "Docked")
    return bool(reply and reply.get("data"))


def inhibited():
    reply = login1("call", "ListInhibitors")
    for what, who, why, mode, _uid, _pid in (reply or {}).get("data", [[]])[0]:
        if mode == "block" and "handle-lid-switch" in what.split(":"):
            log(f"lid closed, but {who} blocks it ({why})")
            return True
    return False


def main():
    path = find_lid()
    fd = os.open(path, os.O_RDONLY)
    log(f"watching {path}: {ACTION} after {DEBOUNCE}s closed"
        + (" (dry run)" if DRY_RUN else ""))

    # when to act, on the monotonic clock (which stops while asleep, so a
    # holdoff counts awake time only); None while the lid is open
    deadline = time.monotonic() + HOLDOFF if lid_closed(fd) else None
    # when the lid last read closed, so a blip leaves its length in the
    # journal (a sensor or a firmware fault, not a hand, is a short one)
    closed_at = None
    # when an open hinge first put this sleep off
    doubted_at = None
    # the sleeps counted before this last asked for one; None: none to tell of
    slept = None
    while True:
        timeout = None if deadline is None else max(0.0, deadline - time.monotonic())
        ready, _, _ = select.select([fd], [], [], timeout)
        # (systemctl returns before the machine sleeps: seen here, after. A
        # lid that wakes it by opening is here before the kernel has counted
        # the sleep: a moment for that)
        if slept is not None and ready and sleeps() == slept:
            time.sleep(0.5)
        if slept is not None and sleeps() != slept:
            log(f"woken by {woken_by()}")
            slept = None
        if ready:
            data = os.read(fd, EVENT.size * 64)
            for i in range(0, len(data) - EVENT.size + 1, EVENT.size):
                _s, _us, etype, code, value = EVENT.unpack_from(data, i)
                if etype == EV_SW and code == SW_LID:
                    if value:
                        closed_at = now_asleep_too()
                        deadline = time.monotonic() + DEBOUNCE
                        doubted_at = None
                        log("lid closed" + at_angle(hinge_angle()))
                    else:
                        if closed_at is not None:
                            held = now_asleep_too() - closed_at
                            log(f"lid opened after {held:.2f}s" + (": ignored" if held < DEBOUNCE or doubted_at is not None else "")
                                + at_angle(hinge_angle()))
                        elif deadline is not None:
                            log("lid opened" + at_angle(hinge_angle()))
                        closed_at = doubted_at = None
                        deadline = None
            continue

        # the lid has read closed for the whole debounce (or holdoff)
        deadline = None
        if not lid_closed(fd) or docked() or inhibited():
            continue
        angle = hinge_angle()
        now = time.monotonic()
        if angle is not None and OPEN_FROM <= angle <= OPEN_TO:
            if doubted_at is None:
                doubted_at = now
                log(f"lid reads closed, but the hinge is at {angle}°: not sleeping")
            if now - doubted_at < DOUBT:
                deadline = now + RECHECK
                continue
            log(f"lid still reads closed after {DOUBT:.0f}s, hinge or not")
        if DRY_RUN:
            log(f"lid stayed closed: would run systemctl {ACTION}" + at_angle(angle))
        else:
            log(f"lid stayed closed: systemctl {ACTION}" + at_angle(angle))
            slept = sleeps()
            subprocess.run(["systemctl", ACTION])
        doubted_at = None
        # still closed once awake again (woken by a key, a timer...): again
        deadline = time.monotonic() + HOLDOFF


if __name__ == "__main__":
    main()
