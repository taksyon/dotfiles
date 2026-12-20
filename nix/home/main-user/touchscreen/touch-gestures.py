# nix/home/main-user/touchscreen/touch-gestures.py
"""Touchscreen gestures, and the on-screen keyboard's cue, for Hyprland.

Hyprland has gestures for touchpads only (hl.gesture), so this watches the
touchscreen itself: several fingers swiping or pinching, and one finger
swiping in from an edge. What each one does is in Hyprland's config
(conf/gestures.lua, the touch table): a recognised gesture is passed on as

    hyprctl eval 'touch_gesture("swipe", 3, "up")'

Directions are as seen on screen: the output's transform is read when a
gesture fires, so they hold with the screen rotated. Nothing is sent while
the session is locked. The touches still reach the window under the
fingers (only the compositor could withhold them).

The on-screen keyboard (criticality-shell's) opens by itself for a focused
text field when the touchscreen was the last thing used. That is written to
a file the shell watches: "touch" with a tap on the screen (or the pen
touching it), "keys" with a key on a hardware keyboard. So it opens for a
touched field and stays away while typing. The keyboards are only opened,
and read, while the last thing used was the screen.

    TOUCH_OUTPUT    output the touchscreen is on (default: the first one)
    TOUCH_SWIPE_MM  how far the fingers travel for a swipe (default 15)
    TOUCH_EDGE_MM   how close to the edge an edge swipe starts (default 5)
    TOUCH_OSK       0 to leave the keyboard's cue alone
    TOUCH_INPUT_FILE  where the cue goes (default:
                    $XDG_RUNTIME_DIR/criticality-input, the shell's osk.inputFile)
    TOUCH_DRY_RUN   set to log what would be done instead of doing it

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
EDGE_MM = float(os.environ.get("TOUCH_EDGE_MM", "5"))
OSK = os.environ.get("TOUCH_OSK", "1") != "0"
DRY_RUN = bool(os.environ.get("TOUCH_DRY_RUN"))

INPUT_FILE = os.environ.get("TOUCH_INPUT_FILE") or os.path.join(
    os.environ.get("XDG_RUNTIME_DIR") or "/tmp", "criticality-input"
)

# linux/input-event-codes.h
EV_SYN, EV_KEY, EV_ABS = 0x00, 0x01, 0x03
SYN_REPORT, SYN_DROPPED = 0, 3
ABS_MT_SLOT, ABS_MT_POSITION_X, ABS_MT_POSITION_Y, ABS_MT_TRACKING_ID = 0x2F, 0x35, 0x36, 0x39
BTN_TOOL_PEN, BTN_TOUCH = 0x140, 0x14A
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
        ("edge", 1, "left" | "right" | "top" | "bottom")       the edge it came from
        ("tap", 1, "")

    One gesture at most per touch: from the first finger down to the last
    one up. Swipes, pinches and edge swipes fire as soon as they are clear;
    a finger lifting first settles it on where the fingers had got to.
    """

    def __init__(self, width, height, swipe=15.0, edge=5.0):
        self.width, self.height = width, height
        self.swipe = swipe  # mm the fingers' centre travels
        self.edge = edge  # mm from an edge an edge swipe starts within
        self.edge_travel = 18.0  # mm inwards
        self.edge_time = 0.8  # s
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
            result = self.edge_swipe(points[next(iter(points))], now)
        elif n >= 3 and now - self.since >= self.settle:
            result = self.classify(self.origin, points)
        if result:
            self.done = True
        return result

    def edge_swipe(self, p, now):
        x0, y0 = self.start
        dx, dy = p[0] - x0, p[1] - y0
        self.travel = max(self.travel, math.hypot(dx, dy))
        if now - self.began > self.edge_time:
            return None
        far, straight = self.edge_travel, 1.5
        if x0 <= self.edge and dx >= far and dx >= straight * abs(dy):
            return ("edge", 1, "left")
        if x0 >= self.width - self.edge and -dx >= far and -dx >= straight * abs(dy):
            return ("edge", 1, "right")
        if y0 <= self.edge and dy >= far and dy >= straight * abs(dx):
            return ("edge", 1, "top")
        if y0 >= self.height - self.edge and -dy >= far and -dy >= straight * abs(dx):
            return ("edge", 1, "bottom")
        return None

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
EDGES = {"top": "up", "bottom": "down", "left": "left", "right": "right"}


def on_screen(gesture, transform):
    """The gesture with its direction as seen on a screen with this transform."""
    kind, fingers, where = gesture
    name = EDGES[where] if kind == "edge" else where
    if name not in VECTORS:
        return gesture
    a, b, c, d = ROTATIONS[transform if 0 <= transform < len(ROTATIONS) else 0]
    x, y = VECTORS[name]
    turned = (a * x + b * y, c * x + d * y)
    name = next(k for k, v in VECTORS.items() if v == turned)
    if kind == "edge":
        name = next(k for k, v in EDGES.items() if v == name)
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


class Device:
    """An open /dev/input/event* node. kind: "touch", "pen", "keyboard" or None."""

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
        elif all(has_bit(keys, k) for k in (KEY_Q, KEY_P, KEY_SPACE)):
            self.kind = "keyboard"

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

    def points(self):
        return {
            s: ((p[0] - self.x0) / self.xres, (p[1] - self.y0) / self.yres)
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


def send(gesture):
    kind, fingers, where = on_screen(gesture, transform())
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
    """Whether the on-screen keyboard may open: yes after a touch, no after a hardware key."""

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
        for dev in scan({"keyboard"}, {d.path for d in self.devices.values()}):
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
        if self.armed or not OSK:
            return
        self.armed = True
        self.rescan()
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
        elif any(t == EV_KEY and v == 1 and c in TYPING_KEYS for t, c, v in events):
            self.disarm()


def handle_touch(dev, recogniser, keyboard, events):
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
            gesture = recogniser.frame(dev.points(), time.monotonic())
            if not gesture:
                continue
            if gesture[0] == "tap":
                keyboard.arm()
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
    for dev in scan({"touch", "pen", "keyboard"}):
        line = f"{dev.kind:8} {dev.path:22} {dev.name}"
        if dev.kind == "touch":
            line += f"  {dev.width:.0f}x{dev.height:.0f} mm, {dev.slots} slots"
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

    def rescan():
        for dev in scan({"touch", "pen"}, {d.path for d in pointing.values()}):
            pointing[dev.fd] = dev
            poller.register(dev.fd, select.EPOLLIN)
            if dev.kind == "touch":
                recognisers[dev.fd] = Recogniser(dev.width, dev.height, SWIPE_MM, EDGE_MM)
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
                    elif dev.kind == "touch":
                        handle_touch(dev, recognisers[fd], keyboard, events)
                    elif any(t == EV_KEY and c == BTN_TOUCH and v == 1 for t, c, v in events):
                        keyboard.arm()
            if rescan_at is not None and time.monotonic() >= rescan_at:
                rescan_at = None
                rescan()
    finally:
        keyboard.disarm()


if __name__ == "__main__":
    main()
