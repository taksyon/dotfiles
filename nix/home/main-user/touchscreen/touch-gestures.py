# nix/home/main-user/touchscreen/touch-gestures.py
"""Touchscreen gestures, and the on-screen keyboard's cue, for Hyprland.

Hyprland has gestures for touchpads only (hl.gesture), so this watches the
touchscreen itself: several fingers swiping or pinching. (One finger is
left alone: the apps have it, and the shell's own frame takes taps and
strokes at its edges.) What each one does is in Hyprland's config
(conf/gestures.lua, the touch table): a recognised gesture is passed on as

    hyprctl eval 'touch_gesture("swipe", 3, "up")'

Directions are as seen on screen: the output's transform is read when a
gesture fires, so they hold with the screen rotated. Nothing is sent while
the session is locked. The touches still reach the window under the
fingers (only the compositor could withhold them).

A hand resting on the screen is left out of the finger counts (palm
rejection, criticality-shell's `touch` settings, read from its shell.json
and re-read when it changes):

- no gestures while the screen's own pen is in range, or for penGrace ms
  after it goes (the pen node of the same device: libinput's device group,
  else the same vendor and product), with touch.penGuard;
- a contact near the screen's edge that rests still for holdTime ms is a
  grip (a thumb holding the tablet, a hand on the lid) for the rest of its
  life;
- two contacts landing under clusterDistance mm apart within clusterTime
  ms of each other are a palm, both, until they spread apart: fingertips
  bunched for a pinch out can land that close, but a palm's parts move
  together or not at all;
- past five contacts at once the touch is a hand, and makes no gesture.

A contact found to be the hand after the recogniser counted it ends that
touch's gesture. Typing on a hardware keyboard pauses nothing: the hands
are on the keys then, not on the screen, and a reach up to swipe straight
after typing is a gesture meant. (The compositor side, holding a resting
hand's touches back from the apps, is the shell's Hyprland plugin.)

The on-screen keyboard (criticality-shell's) opens by itself for a focused
text field when the touchscreen was the last thing used. That is written to
a file the shell watches: "touch" with a tap on the screen (or the pen
touching it), "keys" with a key on a hardware keyboard, a finger on the
touchpad, or a mouse moving or clicking. So it opens for a touched field
and stays away while typing or pointing. The keyboards, touchpads and mice
are only opened, and read, while the last thing used was the screen.

    TOUCH_OUTPUT    output the touchscreen is on (default: the first one)
    TOUCH_SWIPE_MM  how far the fingers travel for a swipe (default 15)
    TOUCH_OSK       0 to leave the keyboard's cue alone
    TOUCH_INPUT_FILE  where the cue goes (default:
                    $XDG_RUNTIME_DIR/criticality-input, the shell's osk.inputFile)
    TOUCH_DRY_RUN   set to log what would be done instead of doing it
    TOUCH_SHELL_CONFIG  the shell's settings (default: $CRITICALITY_CONFIG,
                    else $XDG_CONFIG_HOME/criticality/shell.json)

    --probe         list the devices it would use and exit
"""

import ctypes
import errno
import fcntl
import glob
import json
import math
import os
import select
import signal
import struct
import subprocess
import sys
import time

OUTPUT = os.environ.get("TOUCH_OUTPUT", "")
SWIPE_MM = float(os.environ.get("TOUCH_SWIPE_MM", "15"))
OSK = os.environ.get("TOUCH_OSK", "1") != "0"
DRY_RUN = bool(os.environ.get("TOUCH_DRY_RUN"))

INPUT_FILE = os.environ.get("TOUCH_INPUT_FILE") or os.path.join(
    os.environ.get("XDG_RUNTIME_DIR") or "/tmp", "criticality-input"
)
# each gesture, for the shell's touch test page (its touch.gestureFile)
GESTURE_FILE = os.environ.get("TOUCH_GESTURE_FILE") or os.path.join(
    os.environ.get("XDG_RUNTIME_DIR") or "/tmp", "criticality-gestures"
)
GESTURES = 0
SHELL_CONFIG = (
    os.environ.get("TOUCH_SHELL_CONFIG")
    or os.environ.get("CRITICALITY_CONFIG")
    or os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"), "criticality", "shell.json")
)

# linux/input-event-codes.h
EV_SYN, EV_KEY, EV_REL, EV_ABS = 0x00, 0x01, 0x02, 0x03
SYN_REPORT, SYN_DROPPED = 0, 3
ABS_MT_SLOT, ABS_MT_POSITION_X, ABS_MT_POSITION_Y, ABS_MT_TRACKING_ID = 0x2F, 0x35, 0x36, 0x39
BTN_TOOL_PEN, BTN_TOUCH = 0x140, 0x14A
# a pen's ends and kinds in range: pen, rubber, brush, pencil, airbrush
PEN_TOOLS = range(0x140, 0x145)
# a mouse's (or a touchpad's) buttons: left, right, middle, side, extra,
# forward, back, task
POINTER_BUTTONS = range(0x110, 0x118)
INPUT_PROP_DIRECT = 1
# a keyboard has these; a power button or a lid switch doesn't
KEY_Q, KEY_P, KEY_SPACE = 16, 25, 57
# Esc to Delete: the typing keys, not the volume or brightness ones
TYPING_KEYS = range(1, 112)

EVENT = struct.Struct("llHHi")  # struct input_event: timeval, type, code, value
ABSINFO = struct.Struct("iiiiii")  # value, minimum, maximum, fuzz, flat, resolution

IN_ATTRIB, IN_CREATE = 0x004, 0x100


def ioc_read(nr, size):
    # _IOC(_IOC_READ, 'E', nr, size)
    return (2 << 30) | (size << 16) | (ord("E") << 8) | nr


def log(msg):
    print(msg, flush=True)


# ---------------------------------------------------------------------------
# Recognising gestures
# ---------------------------------------------------------------------------


class Recogniser:
    """Turns frames of touch points into gestures.

    frame() takes the fingers now down, {slot: (x, y)} in millimetres from
    the panel's top left, and returns a gesture or None:

        ("swipe", fingers, "left" | "right" | "up" | "down")   3+ fingers
        ("pinch", fingers, "in" | "out")                       3+ fingers
        ("tap", 1, "")

    One gesture at most per touch: from the first finger down to the last
    one up. Swipes and pinches fire as soon as they are clear;
    a finger lifting first settles it on where the fingers had got to.
    """

    def __init__(self, width, height, swipe=15.0):
        self.width, self.height = width, height
        self.swipe = swipe  # mm the fingers' centre travels
        self.tap = 5.0  # mm a tap may wander
        self.tap_time = 0.6  # s
        # Fingers land a few ms apart: wait this long after the last one
        # before reading a swipe, so four fingers aren't taken for three.
        self.settle = 0.08
        self.reset()

    def reset(self):
        self.peak = 0  # most fingers down at once in this touch
        self.origin = {}  # where they were when that many were first down
        self.since = 0.0
        self.last = {}  # the latest frame with all of them down
        self.done = False  # fired, or can't be a gesture any more
        self.began = 0.0
        self.start = None  # the first finger's first point
        self.travel = 0.0  # the furthest it got from there

    def frame(self, points, now):
        n = len(points)
        if n == 0:
            result = None
            if self.peak == 1 and not self.done:
                if self.travel <= self.tap and now - self.began <= self.tap_time:
                    result = ("tap", 1, "")
            elif self.peak >= 3 and not self.done:
                result = self.classify(self.origin, self.last)
            self.reset()
            return result
        if self.peak == 0:
            self.began = now
        if n > self.peak:
            self.peak = n
            self.origin = dict(points)
            self.last = dict(points)
            self.since = now
            if n == 1:
                self.start = next(iter(points.values()))
            return None
        if self.done:
            return None
        if n < self.peak:
            # the first finger to lift ends it
            self.done = True
            return self.classify(self.origin, self.last) if self.peak >= 3 else None
        if set(points) != set(self.origin):
            self.done = True
            return None
        self.last = dict(points)
        result = None
        if n == 1:
            self.wander(points[next(iter(points))])
        elif n >= 3 and now - self.since >= self.settle:
            result = self.classify(self.origin, points)
        if result:
            self.done = True
        return result

    def wander(self, p):
        """How far one finger has got from where it landed (a tap stays put)."""
        x0, y0 = self.start
        self.travel = max(self.travel, math.hypot(p[0] - x0, p[1] - y0))

    @staticmethod
    def spread(points):
        """Mean distance of the fingers from their centre."""
        n = len(points)
        cx = sum(p[0] for p in points.values()) / n
        cy = sum(p[1] for p in points.values()) / n
        return sum(math.hypot(p[0] - cx, p[1] - cy) for p in points.values()) / n

    def classify(self, a, b):
        n = len(a)
        moves = [(b[i][0] - a[i][0], b[i][1] - a[i][1]) for i in a]
        mx = sum(m[0] for m in moves) / n
        my = sum(m[1] for m in moves) / n
        dist = math.hypot(mx, my)
        # A swipe: every finger going the way the centre goes. (In a pinch
        # they go against each other, however far the centre drifts.)
        if dist >= self.swipe and all(m[0] * mx + m[1] * my >= 0.3 * dist * dist for m in moves):
            if abs(mx) >= 1.7 * abs(my):
                return ("swipe", n, "right" if mx > 0 else "left")
            if abs(my) >= 1.7 * abs(mx):
                return ("swipe", n, "down" if my > 0 else "up")
            return None  # diagonal: not yet either
        s0, s1 = self.spread(a), self.spread(b)
        if s0 >= 10 and s1 <= 0.6 * s0:
            return ("pinch", n, "in")
        if s1 >= 1.6 * s0 and s1 - s0 >= 12:
            return ("pinch", n, "out")
        return None


class Settings:
    """criticality-shell's `touch` settings, from its shell.json: the same
    numbers its edge zones and its Hyprland plugin use. Re-read when the
    file changes (looked at no more than once a second); a missing file or
    key keeps the shell's default."""

    DEFAULTS = {
        "palmRejection": True,
        "penGuard": True,
        "penGrace": 500,
        "holdTime": 500,
        "clusterDistance": 10,
        "clusterTime": 150,
    }

    def __init__(self, path):
        self.path = path
        self.values = dict(self.DEFAULTS)
        self.stamp = ()
        self.checked = -1e9
        self.logged = False

    def __getitem__(self, key):
        return self.values[key]

    def refresh(self, now):
        if now - self.checked < 1.0:
            return
        self.checked = now
        try:
            st = os.stat(self.path)
            stamp = (st.st_ino, st.st_mtime_ns, st.st_size)
        except OSError:
            stamp = None
        if stamp == self.stamp:
            return
        self.stamp = stamp
        values = dict(self.DEFAULTS)
        if stamp is not None:
            try:
                with open(self.path) as f:
                    touch = json.load(f).get("touch")
            except (OSError, ValueError, AttributeError) as e:
                log(f"can't read {self.path}: {e}")
                touch = None
            for key, default in self.DEFAULTS.items():
                v = touch.get(key) if isinstance(touch, dict) else None
                if isinstance(default, bool) and isinstance(v, bool):
                    values[key] = v
                elif not isinstance(default, bool) and isinstance(v, (int, float)) and not isinstance(v, bool):
                    values[key] = max(0, v)
        if values != self.values or not self.logged:
            self.logged = True
            log("palm rejection: " + ", ".join(f"{k} {v}" for k, v in values.items()))
        self.values = values


class Contact:
    def __init__(self, tid, at, pos):
        self.tid = tid
        self.at = at  # when it landed
        self.origin = pos  # where, mm
        self.pos = pos
        self.moved = False  # has left SLOP of where it landed
        self.palm = False  # the hand: never one of the fingers
        self.counted = False  # the recogniser has had it as a finger
        # contacts it landed too close to (clusterDistance), with the
        # distance then: it is held out until it has spread from them all
        self.close = {}


class PalmFilter:
    """Leaves a hand resting on the screen out of the fingers the
    Recogniser counts.

    frame() takes every contact down, {slot: (tracking id, (x, y))} in mm
    from the panel's top left, the time, and whether the screen's pen is
    near (in range, or gone under penGrace ago). It returns the fingers,
    {slot: (x, y)}, and whether to give up the touch's gesture: a contact
    the recogniser already counted turned out to be the hand, or there are
    more contacts than a hand has fingers.
    """

    MAX_FINGERS = 5
    EDGE = 20.0  # mm from the panel's edge a grip lands within
    SLOP = 4.0  # mm a resting finger may wander and still be still

    def __init__(self, width, height, settings):
        self.width, self.height = width, height
        self.settings = settings
        self.contacts = {}  # slot: Contact

    def near_edge(self, p):
        e = self.EDGE
        return p[0] < e or p[1] < e or p[0] > self.width - e or p[1] > self.height - e

    def frame(self, contacts, now, pen=False):
        for slot in [s for s, c in self.contacts.items() if contacts.get(s, (None,))[0] != c.tid]:
            del self.contacts[slot]
        new = []
        for slot, (tid, p) in contacts.items():
            c = self.contacts.get(slot)
            if c is None:
                c = self.contacts[slot] = Contact(tid, now, p)
                new.append(c)
            c.pos = p
            if not c.moved and math.dist(p, c.origin) > self.SLOP:
                c.moved = True

        st = self.settings
        abort = False
        if st["palmRejection"]:
            hand = set()
            if pen and st["penGuard"]:
                hand.update(self.contacts.values())
            reach, within = st["clusterDistance"], st["clusterTime"] / 1000.0
            if reach > 0:
                for c in new:
                    for o in self.contacts.values():
                        if o is not c and now - o.at <= within and math.dist(c.origin, o.pos) < reach:
                            # Both held out, but only for now: a pair that
                            # spreads apart was fingertips bunched for a
                            # pinch out. One already counted stays counted
                            # (taking it back would end the gesture).
                            c.close[o] = math.dist(c.origin, o.pos)
                            if not o.counted:
                                o.close[c] = c.close[o]
            hold = st["holdTime"] / 1000.0
            for c in self.contacts.values():
                if not c.moved and now - c.at >= hold and self.near_edge(c.origin):
                    hand.add(c)
            for c in hand:
                if not c.palm:
                    c.palm = True
                    abort = abort or c.counted
            if len(self.contacts) > self.MAX_FINGERS:
                abort = True

        # a close pair spreading SLOP further apart than it landed is let go
        # (a partner that lifted keeps the other held out)
        live = set(self.contacts.values())
        for c in live:
            for o, d in list(c.close.items()):
                if o in live and math.dist(c.pos, o.pos) - d > self.SLOP:
                    del c.close[o]

        fingers = {}
        for slot, c in self.contacts.items():
            if not c.palm and not (c.close and st["palmRejection"]):
                c.counted = True
                fingers[slot] = c.pos
        return fingers, abort


# How a direction on the panel reads on screen for each output transform:
# the linear part of the matrices Hyprland gives libinput for
# input:touchdevice:transform, (x', y') = (a x + b y, c x + d y).
ROTATIONS = [
    (1, 0, 0, 1),  # normal
    (0, -1, 1, 0),  # 90°
    (-1, 0, 0, -1),  # 180°
    (0, 1, -1, 0),  # 270°
    (-1, 0, 0, 1),  # flipped
    (0, 1, 1, 0),  # flipped 90°
    (1, 0, 0, -1),  # flipped 180°
    (0, -1, -1, 0),  # flipped 270°
]
VECTORS = {"left": (-1, 0), "right": (1, 0), "up": (0, -1), "down": (0, 1)}


def on_screen(gesture, transform):
    """The gesture with its direction as seen on a screen with this transform."""
    kind, fingers, where = gesture
    name = where
    if name not in VECTORS:
        return gesture
    a, b, c, d = ROTATIONS[transform if 0 <= transform < len(ROTATIONS) else 0]
    x, y = VECTORS[name]
    turned = (a * x + b * y, c * x + d * y)
    name = next(k for k, v in VECTORS.items() if v == turned)
    return (kind, fingers, name)


# ---------------------------------------------------------------------------
# Devices
# ---------------------------------------------------------------------------


def has_bit(bits, n):
    return n // 8 < len(bits) and bool(bits[n // 8] & (1 << (n % 8)))


def read_bits(fd, nr, length):
    buf = bytearray(length)
    try:
        fcntl.ioctl(fd, ioc_read(nr, length), buf)
    except OSError:
        return bytearray(length)
    return buf


def absinfo(fd, code):
    buf = bytearray(ABSINFO.size)
    fcntl.ioctl(fd, ioc_read(0x40 + code, ABSINFO.size), buf)
    return ABSINFO.unpack(buf)


def device_group(path, fd):
    """Which physical device a node belongs to: (libinput's device group,
    vendor:product). udev's LIBINPUT_DEVICE_GROUP puts a screen's pen and
    touch nodes together; either part is None where it can't be read."""
    group = None
    try:
        rdev = os.stat(path).st_rdev
        with open(f"/run/udev/data/c{os.major(rdev)}:{os.minor(rdev)}") as f:
            for line in f:
                if line.startswith("E:LIBINPUT_DEVICE_GROUP="):
                    group = line.split("=", 1)[1].strip() or None
    except OSError:
        pass
    _, vendor, product, _ = struct.unpack("4H", bytes(read_bits(fd, 0x02, 8)))  # EVIOCGID
    return group, (f"{vendor:04x}:{product:04x}" if vendor else None)


def same_device(a, b):
    """Whether two nodes' device_group()s are one device (unknown counts as yes)."""
    if a[0] and b[0]:
        return a[0] == b[0]
    if a[1] and b[1]:
        return a[1] == b[1]
    return True


class Device:
    """An open /dev/input/event* node. kind: "touch", "pen", "keyboard", "pointer" or None."""

    def __init__(self, path):
        self.path = path
        self.fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK | os.O_CLOEXEC)
        name = read_bits(self.fd, 0x06, 256)  # EVIOCGNAME
        self.name = bytes(name).split(b"\0", 1)[0].decode(errors="replace")
        props = read_bits(self.fd, 0x09, 8)  # EVIOCGPROP
        keys = read_bits(self.fd, 0x20 + EV_KEY, 96)  # EVIOCGBIT
        absbits = read_bits(self.fd, 0x20 + EV_ABS, 8)
        direct = has_bit(props, INPUT_PROP_DIRECT)
        self.kind = None
        if direct and has_bit(absbits, ABS_MT_POSITION_X) and has_bit(absbits, ABS_MT_SLOT):
            self.kind = "touch"
            self.setup_touch()
        elif direct and has_bit(keys, BTN_TOOL_PEN):
            self.kind = "pen"
            self.setup_pen()
        elif all(has_bit(keys, k) for k in (KEY_Q, KEY_P, KEY_SPACE)):
            self.kind = "keyboard"
        elif not direct and (has_bit(keys, BTN_TOUCH) or any(has_bit(keys, b) for b in POINTER_BUTTONS)):
            # a touchpad, a mouse, a trackpoint
            self.kind = "pointer"

    def setup_pen(self):
        self.group = device_group(self.path, self.fd)
        self.tools = set()  # its ends in range now (BTN_TOOL_*)
        self.last = time.monotonic()  # its last event
        self.left = -1e9  # when it last went out of range
        self.resync_pen()

    def resync_pen(self):
        keys = read_bits(self.fd, 0x18, 96)  # EVIOCGKEY: the keys down now
        self.tools = {c for c in PEN_TOOLS if has_bit(keys, c)}

    def pen_events(self, events, now):
        """Note a pen's comings and goings."""
        self.last = now
        for kind, code, value in events:
            if kind == EV_KEY and code in PEN_TOOLS:
                if value:
                    self.tools.add(code)
                elif code in self.tools:
                    self.tools.discard(code)
                    if not self.tools:
                        self.left = now
            elif kind == EV_SYN and code == SYN_DROPPED:
                had = bool(self.tools)
                self.resync_pen()
                if had and not self.tools:
                    self.left = now

    # a pen said to be in range that has sent nothing for this long is
    # taken as gone (a still pen in the hand still jitters)
    PEN_STALE = 10.0

    def pen_near(self, now, grace):
        """In range, or gone under `grace` seconds ago."""
        if self.tools and now - self.last < self.PEN_STALE:
            return True
        return now - self.left < grace

    def setup_touch(self):
        _, x0, x1, _, _, xres = absinfo(self.fd, ABS_MT_POSITION_X)
        _, y0, y1, _, _, yres = absinfo(self.fd, ABS_MT_POSITION_Y)
        self.slot, _, last_slot, _, _, _ = absinfo(self.fd, ABS_MT_SLOT)
        self.slots = last_slot + 1
        if xres <= 0 or yres <= 0:
            # no size reported: take a 14" panel's width, square units
            xres = yres = max(1, x1 - x0) / 300.0
        self.x0, self.y0, self.xres, self.yres = x0, y0, xres, yres
        self.width, self.height = (x1 - x0) / xres, (y1 - y0) / yres
        self.down = {}  # slot: tracking id
        self.pos = {}  # slot: [x, y] in device units
        self.group = device_group(self.path, self.fd)
        self.resync()

    def slot_values(self, code):
        # EVIOCGMTSLOTS: { __u32 code; __s32 values[slots]; }
        buf = bytearray(struct.pack("I", code) + bytes(4 * self.slots))
        fcntl.ioctl(self.fd, ioc_read(0x0A, len(buf)), buf)
        return struct.unpack_from(f"{self.slots}i", buf, 4)

    def resync(self):
        """Read the fingers down from the kernel (at start, and after a dropped event)."""
        try:
            ids = self.slot_values(ABS_MT_TRACKING_ID)
            xs = self.slot_values(ABS_MT_POSITION_X)
            ys = self.slot_values(ABS_MT_POSITION_Y)
        except OSError:
            self.down, self.pos = {}, {}
            return
        self.down = {s: i for s, i in enumerate(ids) if i >= 0}
        self.pos = {s: [xs[s], ys[s]] for s in self.down}

    def contacts(self):
        """Every contact down: {slot: (tracking id, (x, y) mm)}."""
        return {
            s: (self.down[s], ((p[0] - self.x0) / self.xres, (p[1] - self.y0) / self.yres))
            for s, p in self.pos.items()
            if s in self.down
        }

    def read(self):
        """The events waiting, as (type, code, value); None once the device is gone."""
        try:
            data = os.read(self.fd, EVENT.size * 256)
        except BlockingIOError:
            return []
        except OSError:
            return None
        if not data:
            return None
        return [e[2:] for e in EVENT.iter_unpack(data[: len(data) - len(data) % EVENT.size])]

    def drain(self):
        while self.read():
            pass

    def close(self):
        try:
            os.close(self.fd)
        except OSError:
            pass


def scan(kinds, known=()):
    """Open the event nodes of these kinds that aren't open yet."""
    found = []
    for path in sorted(glob.glob("/dev/input/event*")):
        if path in known:
            continue
        try:
            dev = Device(path)
        except OSError as e:
            if e.errno == errno.EACCES:
                log(f"no access to {path} (is the user in the input group?)")
            continue
        if dev.kind in kinds:
            found.append(dev)
        else:
            dev.close()
    return found


# ---------------------------------------------------------------------------
# Acting
# ---------------------------------------------------------------------------


def run(cmd, timeout=3):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as e:
        log(f"{cmd[0]}: {e}")
        return None


def transform():
    out = run(["hyprctl", "-j", "monitors"])
    try:
        monitors = json.loads(out.stdout)
    except (AttributeError, ValueError):
        return 0
    for m in monitors:
        if not OUTPUT or m.get("name") == OUTPUT:
            return int(m.get("transform", 0))
    return 0


def locked():
    out = run(["hyprctl", "locked"])
    return out is not None and out.stdout.strip() == "true"


def note(gesture):
    """Says each gesture to the shell's touch test page, which reads the file
    only while it is open: a count, so that the same gesture twice is two."""
    global GESTURES
    GESTURES += 1
    kind, fingers, where = gesture
    if DRY_RUN:
        return
    try:
        # in place, not renamed over: the shell watches this file
        with open(GESTURE_FILE, "w") as f:
            f.write(f"{GESTURES} {kind} {fingers} {where or '-'}\n")
    except OSError as e:
        log(f"can't write {GESTURE_FILE}: {e}")


def send(gesture):
    kind, fingers, where = on_screen(gesture, transform())
    note((kind, fingers, where))
    lua = f'touch_gesture("{kind}", {fingers}, "{where}")'
    if DRY_RUN:
        log(f"would run: {lua}")
        return
    if locked():
        return
    out = run(["hyprctl", "eval", lua])
    if out is not None and out.stdout.strip() != "ok":
        log(f"{lua}: {(out.stdout + out.stderr).strip()}")


class Keyboard:
    """Whether the on-screen keyboard may open: yes after a touch, no after a
    hardware key, a finger on the touchpad or a mouse button."""

    def __init__(self, poller):
        self.poller = poller
        self.armed = False
        self.devices = {}  # fd: Device, open only while armed
        self.write(False)

    def write(self, on):
        word = "touch" if on else "keys"
        if DRY_RUN:
            log(f"would write {word} to {INPUT_FILE}")
        elif OSK:
            # in place, not renamed over: the shell watches this file
            try:
                with open(INPUT_FILE, "w") as f:
                    f.write(word + "\n")
            except OSError as e:
                log(f"can't write {INPUT_FILE}: {e}")

    def rescan(self):
        if not self.armed:
            return
        for dev in scan({"keyboard", "pointer"}, {d.path for d in self.devices.values()}):
            dev.drain()
            self.devices[dev.fd] = dev
            self.poller.register(dev.fd, select.EPOLLIN)

    def drop(self, dev):
        self.devices.pop(dev.fd, None)
        try:
            self.poller.unregister(dev.fd)
        except (OSError, ValueError):
            pass
        dev.close()

    def arm(self):
        if not OSK:
            return
        if not self.armed:
            self.armed = True
            self.rescan()
        # at every tap, not only the first after a key: the shell brings the
        # keyboard up when a tap and a text field's word come together
        self.write(True)

    def disarm(self):
        if not self.armed:
            return
        self.armed = False
        for dev in list(self.devices.values()):
            self.drop(dev)
        self.write(False)

    def handle(self, dev):
        events = dev.read()
        if events is None:
            self.drop(dev)
        elif any(
            t == EV_KEY and v == 1 and (c in TYPING_KEYS or c in POINTER_BUTTONS or c == BTN_TOUCH)
            # a mouse moving: a touchpad says BTN_TOUCH first
            or t == EV_REL and dev.kind == "pointer"
            for t, c, v in events
        ):
            self.disarm()


def handle_touch(dev, recogniser, palm, pen_near, keyboard, events):
    for kind, code, value in events:
        if kind == EV_ABS:
            if code == ABS_MT_SLOT:
                dev.slot = value
            elif code == ABS_MT_TRACKING_ID:
                if value < 0:
                    dev.down.pop(dev.slot, None)
                    dev.pos.pop(dev.slot, None)
                else:
                    dev.down[dev.slot] = value
                    dev.pos.setdefault(dev.slot, [0, 0])
            elif code == ABS_MT_POSITION_X:
                dev.pos.setdefault(dev.slot, [0, 0])[0] = value
            elif code == ABS_MT_POSITION_Y:
                dev.pos.setdefault(dev.slot, [0, 0])[1] = value
        elif kind == EV_SYN and code == SYN_DROPPED:
            dev.resync()
            recogniser.reset()
            recogniser.done = True  # until every finger is up
        elif kind == EV_SYN and code == SYN_REPORT:
            now = time.monotonic()
            palm.settings.refresh(now)
            fingers, abort = palm.frame(dev.contacts(), now, pen_near(now))
            if abort:
                recogniser.done = True  # until every finger is up
            gesture = recogniser.frame(fingers, now)
            if not gesture:
                continue
            if gesture[0] == "tap":
                keyboard.arm()
                note(gesture)
            else:
                send(gesture)


def watch_dev_input():
    """An inotify fd that wakes when an input device appears, or None."""
    try:
        libc = ctypes.CDLL(None, use_errno=True)
        fd = libc.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
        if fd < 0 or libc.inotify_add_watch(fd, b"/dev/input", IN_CREATE | IN_ATTRIB) < 0:
            return None
        return fd
    except (OSError, AttributeError):
        return None


def probe():
    for dev in scan({"touch", "pen", "keyboard", "pointer"}):
        line = f"{dev.kind:8} {dev.path:22} {dev.name}"
        if dev.kind == "touch":
            line += f"  {dev.width:.0f}x{dev.height:.0f} mm, {dev.slots} slots"
        if dev.kind in ("touch", "pen"):
            line += f"  group {dev.group[0] or dev.group[1] or '?'}"
        log(line)
        dev.close()
    log(f"output {OUTPUT or '(first)'}: transform {transform()}, locked {locked()}")


def main():
    if "--probe" in sys.argv[1:]:
        return probe()

    poller = select.epoll()
    keyboard = Keyboard(poller)
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))

    pointing = {}  # fd: Device (touchscreens and pens)
    recognisers = {}  # fd: Recogniser
    palms = {}  # fd: PalmFilter
    settings = Settings(SHELL_CONFIG)
    settings.refresh(time.monotonic())

    def pen_near(touch):
        """Whether the touchscreen's own pen is near (in range, or just gone)."""

        def near(now):
            grace = settings["penGrace"] / 1000.0
            return any(
                d.kind == "pen" and same_device(d.group, touch.group) and d.pen_near(now, grace)
                for d in pointing.values()
            )

        return near

    def rescan():
        for dev in scan({"touch", "pen"}, {d.path for d in pointing.values()}):
            pointing[dev.fd] = dev
            poller.register(dev.fd, select.EPOLLIN)
            if dev.kind == "touch":
                recognisers[dev.fd] = Recogniser(dev.width, dev.height, SWIPE_MM)
                palms[dev.fd] = PalmFilter(dev.width, dev.height, settings)
                log(f"touchscreen: {dev.name} ({dev.path}), {dev.width:.0f}x{dev.height:.0f} mm")
            else:
                log(f"pen: {dev.name} ({dev.path})")
        keyboard.rescan()

    rescan()
    if not pointing:
        log("no touchscreen yet: waiting for one")
    inotify = watch_dev_input()
    if inotify is not None:
        poller.register(inotify, select.EPOLLIN)
    rescan_at = None

    try:
        while True:
            timeout = -1 if rescan_at is None else max(0, rescan_at - time.monotonic())
            for fd, _ in poller.poll(timeout):
                if fd == inotify:
                    try:
                        os.read(fd, 4096)
                    except OSError:
                        pass
                    # udev sets the node's group a moment after it appears
                    rescan_at = time.monotonic() + 1.0
                elif fd in keyboard.devices:
                    keyboard.handle(keyboard.devices[fd])
                elif fd in pointing:
                    dev = pointing[fd]
                    events = dev.read()
                    if events is None:
                        poller.unregister(fd)
                        dev.close()
                        del pointing[fd]
                        recognisers.pop(fd, None)
                        palms.pop(fd, None)
                    elif dev.kind == "touch":
                        handle_touch(dev, recognisers[fd], palms[fd], pen_near(dev), keyboard, events)
                    else:
                        dev.pen_events(events, time.monotonic())
                        if any(t == EV_KEY and c == BTN_TOUCH and v == 1 for t, c, v in events):
                            keyboard.arm()
            if rescan_at is not None and time.monotonic() >= rescan_at:
                rescan_at = None
                rescan()
    finally:
        keyboard.disarm()


if __name__ == "__main__":
    main()
