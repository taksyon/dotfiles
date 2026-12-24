#!/usr/bin/env python3
# assets/sounds/trim-motion.py
"""The recorded sounds that go with a motion of criticality-shell's, cut so
that what they hit lands where the motion does, from the full takes in
recorded/ into criticality/:

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 trim-motion.py

(with names after it, `trim-motion.py panel-out panel-in`, only those.)

The takes run about a second, most of it quiet lead-in and tail, with the
hit late (a drawer's stop half a second in, say) while the motion it goes
with is over in 150 to 650 ms. Each cut is placed as make-panels.py places
its own: the hit is found in the take near `hit` seconds (its loudest
instant within 60 ms), `land` seconds of what leads up to it are kept (with
quiet put before it when the take has less), and `after` seconds of what
follows, the last `fall` of them faded out. The loudness stays the take's.

A take that ends on its hit (a generated one, cut off as its stop is still
rising) has nothing to follow it: what is missing of `after` is then what
led up to the hit, turned round, so the stop dies away as it came and does
not end in a click.

Where each motion lands (the shell's Tokens.qml and the modules named):
  drawer-in   a bar popout or a frame drawer pulled back in: retract, 210 ms,
              gathering speed into the end (Popouts, Drive)
  panel-in    a frame panel back in: retract, 210 ms, gathering speed to
              the end (Drive). Generated takes, a second of servo run that
              ends on the latch. (Both are quiet, about as loud as the
              panels' own pairs from make-panels.py, a third of the takes
              they replaced)
  panel-out   a frame panel out: slide, 280 ms, but slowing all the way: 98%
              there at 162 ms and 99% at 183, so the stop lands at 175
              (Drive). A generated take that ends on its stop
  tray-out    a tray out (alarms, the dashboard's, the screenshot preview's,
  tray-in     the editor bench's): servo, 260 ms, there at 160 (Anim)
  glitch      a bar popout out: popout, 300 ms, then its lock-on (Popouts)
  flap        the empty special workspace's sign: 260 ms, OutCubic, all but
              there by 160 (SpecialSign)
  lift        the SCRAM guard hinging up: OutBack over 420 ms, up at 191
              (Scram); the dashboard lifted away, 320 (Dashboard)
  drop        the guard falling shut (closed at 191) and the dashboard
              dropped onto its stop (340): between the two
  door-close  the lock's doors: actuator, 630 ms, a detent at 258 to 347
  door-open   and the stop at 630 (Lock, Session)
  door-slam   the doors slammed: InQuad, meeting at 150 (Lock)
  lever-on    a lever or key switch thrown: over at 86 to 110 (LeverSwitch,
  lever-off   KeySwitch, SetSwitch)
  shutter     the screenshot's blades: shut at 70 (Shutter)
  bay-out     the service bay's rail of keys, out and back: servo, 140 ms,
  bay-in      there at 86 (ServiceBay). Made from the gauges' own pair
              (osd-out, osd-in, make-panels.py: a small drawer's run and
              stop), the takes whose shape fits a stroke that short best:
              a sharp catch, under 90 ms of lead, a short tail, quiet

A take that is one long run with no hit in it (a generated hiss that holds
its level for most of a second) is fitted to the stroke's curve instead
(RUNS): `land` seconds of the run, as loud at each moment as the panel is
fast then (and never under `floor` of that), and after it what the take
does as it stops.
  calculator-out  the calculator out: slide, 280 ms, fastest as it sets off
                  and all but there at 175. The take's run falls away from
                  500 ms: that is its stop, and what follows it is kept
  calculator-in   and back in: retract, 210 ms, gathering speed to the end.
                  The take has its click first and then 630 ms of run: the
                  run is kept rising into the click, which lands at 210
  launcher-out    the launcher out on its rail (Tokens.qml `rail`, 320 ms):
                  up to speed by 45 ms, one speed to 140, braked by 180, a
                  beat, the last step home at 225 to 240, locked at 235.
                  The take is a steady run with no hit that falls away
                  from 610 ms: the run follows the rail (quiet through the
                  beat, a breath for the last step), and its own falling
                  away starts at the lock
  launcher-in     and back in (`railIn`, 210 ms): a beat as the motor
                  takes hold, up to speed by 52 ms, one speed to 165,
                  braked into the frame at 210. The same kind of take: the
                  run follows the rail and dies away once it is in
(These two strokes are not one bezier but several end to end, written as
Tokens.qml has them, six numbers a piece. Their loudness follows the
square root of the speed, `shape` 0.5: the last step home is a tenth as
fast as the run and would not be heard at all otherwise.)

Left as they are: the other panels' own pairs (make-panels.py places
them), the rods (they don't travel), the tape keys (short already), and
sounds that go with no motion (toasts, alarms, the lock's keys).
"""
import os
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
TAKES = os.path.join(HERE, "recorded")
OUT = os.path.join(HERE, "criticality")

# name: (hit, land, after, fall), in seconds; or with a fifth, the sound
# in criticality/ it is cut from (made there by another script) in place
# of its own take in recorded/
CUTS = {
    "drawer-in": (0.455, 0.210, 0.26, 0.16),
    "panel-in": (1.078, 0.210, 0.10, 0.10),
    "panel-out": (1.076, 0.175, 0.09, 0.09),
    "tray-out": (0.195, 0.160, 0.13, 0.08),
    "tray-in": (0.600, 0.160, 0.24, 0.14),
    "glitch": (0.495, 0.300, 0.10, 0.06),
    "flap": (0.245, 0.160, 0.40, 0.22),
    "lift": (0.200, 0.190, 0.09, 0.05),
    "drop": (0.305, 0.300, 0.46, 0.25),
    "door-close": (0.945, 0.620, 0.60, 0.40),
    "door-open": (2.040, 0.680, 0.50, 0.35),
    "door-slam": (0.120, 0.150, 0.60, 0.40),
    "lever-on": (0.015, 0.090, 0.19, 0.08),
    "lever-off": (0.055, 0.090, 0.35, 0.20),
    "shutter": (0.035, 0.070, 0.40, 0.20),
    "bay-out": (0.120, 0.086, 0.15, 0.10, "osd-out"),
    "bay-in": (0.190, 0.086, 0.12, 0.08, "osd-in"),
}

# the launcher's rail out and back, as Tokens.qml has them (`rail`,
# `railIn`): beziers end to end, two handles and an end point each
RAIL = (0.04667, 0, 0.09333, 0.05372, 0.14, 0.16116, 0.24, 0.39139, 0.34, 0.62162, 0.44, 0.85185,
        0.48, 0.94395, 0.52, 0.99, 0.56, 0.99, 0.60667, 0.99, 0.65333, 0.99, 0.7, 0.99,
        0.72, 0.99, 0.735, 1, 0.76, 1, 0.84, 1, 0.92, 1, 1, 1)
RAIL_IN = (0.03333, 0, 0.06667, 0, 0.1, 0, 0.15, 0, 0.2, 0.03448, 0.25, 0.10345,
           0.43333, 0.35632, 0.61667, 0.6092, 0.8, 0.86207, 0.86667, 0.95402, 0.93333, 1, 1, 1)

# name: the stroke's curve (a bezier's two handles, as Tokens.qml has it,
# or several beziers end to end, six numbers each) and length; where it
# lands; then, in the take, where the run that is kept ends, where its
# stop begins, the stop's own instant and where it is cut off; the least
# of the run's loudness; the fade at the end; and, if not 1, `shape`: the
# loudness follows the speed to that power
RUNS = {
    "calculator-out": ((0.22, 1, 0.36, 1), 0.280, 0.175, 0.501, 0.501, 0.501, 0.676, 0.5, 0.12),
    "calculator-in": ((0.45, 0, 0.85, 0.45), 0.210, 0.210, 0.630, 0.000, 0.003, 0.090, 0.35, 0.07),
    "launcher-out": (RAIL, 0.320, 0.235, 0.610, 0.610, 0.610, 0.760, 0.25, 0.10, 0.5),
    "launcher-in": (RAIL_IN, 0.210, 0.210, 0.590, 0.590, 0.590, 0.680, 0.25, 0.07, 0.5),
}


def hit_near(x, sr, t, within=0.06):
    """the loudest instant (3 ms smoothed) within `within` s of t"""
    mono = np.abs(x).mean(axis=1)
    a, b = max(0, int((t - within) * sr)), min(len(x), int((t + within) * sr))
    k = max(1, int(0.003 * sr))
    env = np.convolve(mono[a:b], np.ones(k) / k, "same")
    return a + int(np.argmax(env))


def trim(name, hit, land, after, fall, source=None):
    take = os.path.join(OUT, source + ".wav") if source else os.path.join(TAKES, name + ".wav")
    x, sr = sf.read(take, always_2d=True)
    info = sf.info(take)
    h = hit_near(x, sr, hit)
    lead = int(round(land * sr))
    a = h - lead
    pad = max(0, -a)
    end = h + int(round(after * sr))
    y = x[max(0, a):min(len(x), end)].copy()
    # the take ends before `after` is up: the lead-up to its end, turned round
    short = min(end - len(x), len(x) - 1)
    if short > 0:
        y = np.concatenate([y, x[len(x) - 1 - short:len(x) - 1][::-1]])
    # a cut that starts in the middle of the take eases in, so it doesn't click
    rise = min(len(y) // 2, int((0.002 if pad or a == 0 else 0.006) * sr))
    y[:rise] *= np.linspace(0, 1, rise)[:, None]
    r = min(len(y) // 2, int(fall * sr))
    if r:
        y[-r:] *= (np.linspace(1, 0, r) ** 1.5)[:, None]
    if pad:
        y = np.concatenate([np.zeros((pad, x.shape[1])), y])
    sf.write(os.path.join(OUT, name + ".wav"), y, sr, subtype=info.subtype)
    at = (h - max(0, a) + pad) / sr
    print(f"{name:11s} {len(x) / sr:5.2f} s -> {len(y) / sr:4.2f} s, the hit at {at * 1000:4.0f} ms, peak {np.abs(y).max():.3f}")


def speed(curve, length, n, sr):
    """how fast a stroke on that curve is at each of n samples, 0 to 1 of
    its fastest (it has stopped after `length` seconds)"""
    if len(curve) == 4:
        x1, y1, x2, y2 = curve
        s = np.linspace(0, 1, 4096)
        bx = 3 * (1 - s) ** 2 * s * x1 + 3 * (1 - s) * s ** 2 * x2 + s ** 3
        by = 3 * (1 - s) ** 2 * s * y1 + 3 * (1 - s) * s ** 2 * y2 + s ** 3
        at = np.interp(np.minimum(1, np.arange(n + 1) / sr / length), bx, by)
        v = np.diff(at)
        return v / v.max()
    # several beziers end to end, each from where the last one ended
    s = np.linspace(0, 1, 2048)
    bx, by, px, py = [], [], 0.0, 0.0
    for i in range(0, len(curve), 6):
        x1, y1, x2, y2, x3, y3 = curve[i:i + 6]
        bx.append((1 - s) ** 3 * px + 3 * (1 - s) ** 2 * s * x1 + 3 * (1 - s) * s ** 2 * x2 + s ** 3 * x3)
        by.append((1 - s) ** 3 * py + 3 * (1 - s) ** 2 * s * y1 + 3 * (1 - s) * s ** 2 * y2 + s ** 3 * y3)
        px, py = x3, y3
    at = np.interp(np.minimum(1, np.arange(n + 1) / sr / length), np.concatenate(bx), np.concatenate(by))
    v = np.maximum(0, np.diff(at))
    # (the pieces meet at corners: 2 ms of smoothing, so the loudness
    # does not turn on one)
    k = max(1, int(0.002 * sr))
    v = np.convolve(np.pad(v, k, mode="edge"), np.ones(k) / k, "same")[k:-k]
    return v / v.max()


def fit(name, curve, length, land, run_end, stop, hit, end, floor, fall, shape=1):
    take = os.path.join(TAKES, name + ".wav")
    x, sr = sf.read(take, always_2d=True)
    info = sf.info(take)
    a = int(round(stop * sr))
    # the stop's own instant, by the take's biggest sample near it (a
    # click is too short for hit_near's 3 ms)
    near = slice(max(0, int((hit - 0.01) * sr)), int((hit + 0.01) * sr))
    h = near.start + int(np.argmax(np.abs(x[near]).mean(axis=1)))
    lead = h - a
    n = int(round(land * sr)) - lead
    r = int(round(run_end * sr))
    run = x[r - n:r].copy()
    rise = int(0.004 * sr)
    run[:rise] *= np.linspace(0, 1, rise)[:, None]
    tail = x[a:int(round(end * sr))].copy()
    if r != a:
        # the run and the stop are from two places in the take: joined
        # over 2 ms, which is over before the click
        k = min(int(0.002 * sr), lead)
        if k:
            run[-k:] *= np.linspace(1, 0, k)[:, None]
            tail[:k] *= np.linspace(0, 1, k)[:, None]
            run[-k:] += tail[:k]
            tail = tail[k:]
    y = np.concatenate([run, tail])
    g = floor + (1 - floor) * speed(curve, length, len(y), sr) ** shape
    # (from where it lands on, as loud as it was there)
    g[int(round(land * sr)):] = g[int(round(land * sr)) - 1]
    y *= g[:, None]
    f = min(len(y) // 2, int(fall * sr))
    y[-f:] *= (np.linspace(1, 0, f) ** 1.5)[:, None]
    sf.write(os.path.join(OUT, name + ".wav"), y, sr, subtype=info.subtype)
    print(f"{name:14s} {len(x) / sr:5.2f} s -> {len(y) / sr:4.2f} s, its stop at {(n + lead) / sr * 1000:4.0f} ms, peak {np.abs(y).max():.3f}")


if __name__ == "__main__":
    import sys
    for name in sys.argv[1:] or [*CUTS, *RUNS]:
        if name in RUNS:
            fit(name, *RUNS[name])
        else:
            trim(name, *CUTS[name])
