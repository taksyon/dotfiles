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

Left as they are: the panels' own pairs (make-panels.py places them), the
rods (they don't travel), the tape keys (short already), and sounds that go
with no motion (toasts, alarms, the lock's keys).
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


if __name__ == "__main__":
    import sys
    for name in sys.argv[1:] or CUTS:
        trim(name, *CUTS[name])
