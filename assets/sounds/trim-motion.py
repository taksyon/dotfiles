#!/usr/bin/env python3
# assets/sounds/trim-motion.py
"""The recorded sounds that go with a motion of criticality-shell's, cut so
that what they hit lands where the motion does, from the full takes in
recorded/ into criticality/:

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 trim-motion.py

(with names after it, `trim-motion.py panel-out panel-in`, only those.
It writes over a sound it did not make only with `--force`: see keep.)

The takes run about a second, most of it quiet lead-in and tail, with the
hit late (a drawer's stop half a second in, say) while the motion it goes
with is over in 150 to 650 ms. So each cut is placed by its hit: the hit is
found in the take near `hit` seconds (its loudest instant within 60 ms),
`land` seconds of what leads up to it are kept (with quiet put before it
when the take has less), and `after` seconds of what follows, the last
`fall` of them faded out. The loudness stays the take's.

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
              other panels' own pairs, a third of the takes they
              replaced)
  panel-out   a frame panel out: slide, 280 ms, but slowing all the way: 98%
              there at 162 ms and 99% at 183, so the stop lands at 175
              (Drive). A generated take that ends on its stop
  tray-out    a tray out (alarms, the dashboard's, the screenshot preview's,
  tray-in     the editor bench's): servo, 260 ms, there at 160 (Anim)
  glitch      a bar popout out: popout, 300 ms, then its lock-on (Popouts)
  flap        the empty special workspace's sign: 260 ms, OutCubic, all but
              there by 160 (SpecialSign)
  door-close  the lock's doors: actuator, 630 ms, a detent at 258 to 347
  door-open   and the stop at 630 (Lock, Session)
  door-slam   the doors slammed: InQuad, meeting at 150 (Lock)
  lever-on    a lever or key switch thrown: over at 86 to 110 (LeverSwitch,
  lever-off   KeySwitch, SetSwitch)
  shutter     the screenshot's blades: shut at 70 (Shutter)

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

A take that is a start (the motor taking hold), a long steady run, a click
and what dies away after it, and that runs three to five times as long as
its stroke, is spliced as tape is (SPLICES). The start and the click are
the take's own and stay as they are, sample for sample; what goes is the
middle of the run, in one piece:
  the start   from PRE before the take's first sound (so the sound sets
              off with the stroke) to where its start is over
  one join    FADE long, into the run as far on in the take as puts the
              click on its instant. From there on the take is whole: what
              is left of the run is the stretch that leads into the click,
              so the click's side has no join at all
  the click   from where its own lead-in begins to where the tail has
              died away, its biggest sample on `land`
Then the run alone is made as loud at each moment as the plate is fast
then, FLOOR + (1 - FLOOR) * speed ** SHAPE, eased to exactly 1 where it
meets the start and the click, so that neither is scaled.
  drop  the dashboard down on its rail (Tokens.qml `rail`, 400 ms): up to
        speed by 56 ms (under the take's thud), one speed to 176, braked
        by 224, a beat 1% short of its stop, the last step home at 280 to
        304, locked at 296 (RailLock flashes). The hum comes in over the
        join and runs to the brake, falls away through it (and stops
        there of itself, as it does in the take 81 ms before the click),
        is at the floor through the beat, and comes back up for the last
        step, which is the take's own: 18 ms of bare run, then the click,
        its biggest sample at 296. (One cut cannot keep the hum's
        spin-up, 94 Hz gliding to 111 over 160 ms of the take: the hum
        comes in at the pitch it runs at)
  lift  and back up (`railIn`, 320 ms): a beat as the motor takes hold and
        the speed-up, to 80 ms, both under the take's two start clicks
        and their settling; one speed to 256; braked into the frame at
        320, within a pixel of home at 312, where the click's biggest
        sample lands. The buzz runs to the brake and falls away with it
        until the click's own lead-in takes over, at 299
(The rail is not one bezier but several end to end, written as Tokens.qml
has them, six numbers each. The shell plays the same two files for the
SCRAM guard lifting and falling shut (Scram) and for a thing picked up or
let go, a file, a monitor tile or a window on the mimic panel: those take
the dashboard's timing.)

Left as they are: the other panels' own pairs (cut to their strokes when
they were made, and not in recorded/), the rods (they don't travel), the
tape keys (short already), and sounds that go with no motion (toasts,
alarms, the lock's keys). The bay and launcher sounds are made by hand now.
"""
import fcntl
import hashlib
import json
import os
import signal
import sys
import tempfile
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
TAKES = os.path.join(HERE, "recorded")
OUT = os.path.join(HERE, "criticality")
# what this script has written into criticality/: for each sound, the
# sha256 of its file as written. A later run knows its own work by it
# (see keep)
RECORD = os.path.join(HERE, "trimmed.json")

# name: (hit, land, after, fall), in seconds
CUTS = {
    "drawer-in": (0.455, 0.210, 0.26, 0.16),
    "panel-in": (1.078, 0.210, 0.10, 0.10),
    "panel-out": (1.076, 0.175, 0.09, 0.09),
    "tray-out": (0.195, 0.160, 0.13, 0.08),
    "tray-in": (0.600, 0.160, 0.24, 0.14),
    "glitch": (0.495, 0.300, 0.10, 0.06),
    "flap": (0.245, 0.160, 0.40, 0.22),
    "door-close": (0.945, 0.620, 0.60, 0.40),
    "door-open": (2.040, 0.680, 0.50, 0.35),
    "door-slam": (0.120, 0.150, 0.60, 0.40),
    "lever-on": (0.015, 0.090, 0.19, 0.08),
    "lever-off": (0.055, 0.090, 0.35, 0.20),
    "shutter": (0.035, 0.070, 0.40, 0.20),
}

# the dashboard's rail down and back up, as Tokens.qml has them (`rail`,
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
# of the run's loudness; and the fade at the end
RUNS = {
    "calculator-out": ((0.22, 1, 0.36, 1), 0.280, 0.175, 0.501, 0.501, 0.501, 0.676, 0.5, 0.12),
    "calculator-in": ((0.45, 0, 0.85, 0.45), 0.210, 0.210, 0.630, 0.000, 0.003, 0.090, 0.35, 0.07),
}

# What a splice goes by, the same for every row of SPLICES.
#
# How much of the take's quiet lead-in is kept ahead of its first sound.
# The takes have 33 and 40 ms of it, and the shell starts the sound with
# the stroke, so all of it would put everything that far behind the
# plate. 5 ms is the swell the first sound comes out of (about -50 dBFS)
PRE = 0.005
# a splice's first 2 ms rise from nothing, as a cut's do that starts where
# its take does: they are that swell, and end 3 ms short of the first sound
RISE = 0.002
# the crossfade of the one join: equal power, since the two sides are
# unlike (drop: bare noise into the hum) or barely alike (lift: its buzz
# repeats only weakly), and 15 ms long. The drop's hum takes 15 to 20 ms
# to come on in the take, and comes on as fast here; longer, and the
# take's own hum, which comes on 19.6 ms past the kept start at its first
# pitch, would be let in under it. Nor does longer help the lift: what is
# taken out is set by the click to the sample, so the far side cannot be
# slid into step, and its buzz does not keep step for long (the two
# sides are alike by 0.45 over 15 ms, 0.35 over 20, 0.02 over 40)
FADE = 0.015
# sides of a join that cancel are made up for (see join), but two more
# opposed than this are taken to be no more than this: the making up is
# then never over 3 dB, and never a division by next to nothing
OPPOSED = -0.5
# the least of the run's loudness: the drop waits a beat at rest, and at a
# quarter (-12 dB) the motor is still there through it without filling it
FLOOR = 0.25
# the loudness follows the speed to this power. Over a floor of a
# quarter, the square is what keeps the run as loud as the plate is fast:
# 0.25 + 0.75 v^2 is within a twelfth of v from full speed down to a
# third of it, and below that settles onto the floor, as a motor let go
# dies away. (At 1 the floor lifts the whole curve, half speed is still
# 0.62, and the lift's buzz, whose click takes over with the plate still
# at 32% of its speed, would be 4.2 dB down at its least, little more
# than its own flutter; at 2 it is 7.4. A power under 1 is for a last
# step that has to be heard in the run itself, a tenth as fast as the
# run: here that step is the take's own click)
SHAPE = 2
# the run's loudness comes away from the start's, and up to the click's,
# over 10 ms, on half a cosine: as long as the rail's last step takes to
# get up to its speed (280 to 290.6 ms), so the drop's run comes back as
# a breath and not an edge, and short enough to leave the drop's beat
# (56 ms) and what there is of the lift's brake (43 ms) their length
EASE = 0.010
# what is left after the tail has died away (65 and 94 ms at -73 dBFS,
# rumble under 100 Hz) is cut; the first 10 ms of it are kept, fading
# out as a cut's end does, so the cut is not made into the tail itself
FALL = 0.010
# the click is looked for this far either side of where the table has it
# (as a run's stop is): the table's mark is good to a ms
NEAR = 0.010

# name: the stroke's curve and length, and where its click lands (drop:
# the lock, reveal past 0.998 at 296.2 ms; lift: within 0.2% of home at
# 312.3). Then, in the take, in seconds from its start, as measured in
# it: its first sound; where its start is over and is kept as it is to
# (drop: the thud and the lull after it; lift: both clicks and the buzz
# settling to the run's level); where the join has to be over by (drop:
# its hum comes on, at 94 Hz to the run's 111; lift: a period of its
# buzz, 20 ms, of places for the join to be put); where the click's own
# lead-in begins and is kept as it is from (drop: 2 ms before its low
# band starts to rise; lift: 3 ms before the cluster); the click (its
# biggest sample within NEAR is found); and where the tail has died away
SPLICES = {
    "drop": (RAIL, 0.400, 0.296, 0.03292, 0.10000, 0.11960, 0.83229, 0.855, 1.29446),
    "lift": (RAIL_IN, 0.320, 0.312, 0.04004, 0.16100, 0.19600, 1.51400, 1.527, 1.66554),
}


def hit_near(x, sr, t, within=0.06):
    """the loudest instant (3 ms smoothed) within `within` s of t"""
    mono = np.abs(x).mean(axis=1)
    a, b = max(0, int((t - within) * sr)), min(len(x), int((t + within) * sr))
    k = max(1, int(0.003 * sr))
    env = np.convolve(mono[a:b], np.ones(k) / k, "same")
    return a + int(np.argmax(env))


def trim(name, to, hit, land, after, fall):
    take = os.path.join(TAKES, name + ".wav")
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
    sf.write(to, y, sr, subtype=info.subtype)
    at = (h - max(0, a) + pad) / sr
    return f"{name:11s} {len(x) / sr:5.2f} s -> {len(y) / sr:4.2f} s, the hit at {at * 1000:4.0f} ms, peak {np.abs(y).max():.3f}"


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


def fit(name, to, curve, length, land, run_end, stop, hit, end, floor, fall):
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
    g = floor + (1 - floor) * speed(curve, length, len(y), sr)
    # (from where it lands on, as loud as it was there)
    g[int(round(land * sr)):] = g[int(round(land * sr)) - 1]
    y *= g[:, None]
    f = min(len(y) // 2, int(fall * sr))
    y[-f:] *= (np.linspace(1, 0, f) ** 1.5)[:, None]
    sf.write(to, y, sr, subtype=info.subtype)
    return f"{name:14s} {len(x) / sr:5.2f} s -> {len(y) / sr:4.2f} s, its stop at {(n + lead) / sr * 1000:4.0f} ms, peak {np.abs(y).max():.3f}"


def join(x, a, b, r, k):
    """the join that takes r samples out of the take: k samples in which
    what leads up to it goes out as what is r samples further on comes
    in. It starts between a and b, where the two sides differ least
    under the fade (their difference squared, weighted by how much of both
    is heard at once): that is where they are most alike and both quiet,
    and where a join shows least. Returns where it starts, the k mixed
    samples, and how alike the two sides were there"""
    u = (np.arange(k) + 0.5) / k
    out, into = np.cos(np.pi * u / 2), np.sin(np.pi * u / 2)
    both = out * into
    apart = ((x[a:b + k] - x[a + r:b + r + k]) ** 2).sum(axis=1)
    j = a + int(np.argmin(np.correlate(apart, both, "valid")))
    A, B, w = x[j:j + k], x[j + r:j + r + k], both[:, None]
    rho = (w * A * B).sum() / np.sqrt((w * A * A).sum() * (w * B * B).sum())
    # sine and cosine hold the level of two unlike sides; sides that are
    # alike add up to more in the middle (2 dB at the lift's 0.45) and
    # sides that cancel to less, so the pair is scaled by what it adds
    # up to
    mix = (A * out[:, None] + B * into[:, None]) / np.sqrt(1 + 2 * max(rho, OPPOSED) * w)
    return j, mix, rho


def splice(name, to, curve, length, land, onset, start, by, stop, hit, end):
    take = os.path.join(TAKES, name + ".wav")
    x, sr = sf.read(take, always_2d=True)
    info = sf.info(take)
    # the click's own instant, by the take's biggest sample near it
    near = slice(int((hit - NEAR) * sr), int((hit + NEAR) * sr))
    h = near.start + int(np.argmax(np.abs(x[near]).max(axis=1)))
    # the splice starts PRE before the first sound; what is taken out of
    # the run is then whatever puts the click on `land`
    first = int(round((onset - PRE) * sr))
    r = h - first - int(round(land * sr))
    k = int(FADE * sr)
    a = int(round(start * sr))
    a, mix, rho = join(x, a, max(a, int(round(by * sr)) - k), r, k)
    c, f = int(round(stop * sr)), int(FALL * sr)
    y = np.concatenate([x[first:a], mix, x[a + r + k:int(round(end * sr)) + f]])
    g = FLOOR + (1 - FLOOR) * speed(curve, length, len(y), sr) ** SHAPE
    # the start (to the join's end, j) and the click (from c on) are as
    # loud as the take has them: the run comes away from the one and up
    # to the other over EASE
    j, c, e = a - first + k, c - r - first, int(EASE * sr)
    ramp = (1 - np.cos(np.pi * (np.arange(e) + 0.5) / e)) / 2
    own = np.ones(len(y))
    own[j:c] = 0
    own[j:j + e] = ramp[::-1]
    own[c - e:c] = ramp
    y *= (own + (1 - own) * g)[:, None]
    rise = int(RISE * sr)
    y[:rise] *= np.linspace(0, 1, rise)[:, None]
    y[-f:] *= (np.linspace(1, 0, f) ** 1.5)[:, None]
    peak = np.abs(y).max()
    # soundfile does not round a float to its 16 bits, it takes the step
    # below: every sample scaled here would sit up to a step under where
    # it belongs, and what is kept as it is (whole steps already) would
    # not. So they are rounded here
    if info.subtype == "PCM_16":
        y = np.clip(np.round(y * 32768), -32768, 32767).astype(np.int16)
    sf.write(to, y, sr, subtype=info.subtype)
    return f"{name:14s} {len(x) / sr:5.2f} s -> {len(y) / sr:4.2f} s, its click at {(h - r - first) / sr * 1000:6.2f} ms, peak {peak:.3f}; joined at {(a - first) / sr * 1000:6.2f} ms (sides alike by {rho:+.2f})"


def put(path, data):
    """`path` gets `data` whole or not at all. The data is written out in
    full, and synced to the disk, as `path` with `.new` on the end, which
    is then moved over `path` in one step to the kernel: whoever reads the
    path (the shell too) finds the old file or the new one, never half of
    one. A write that fails or is stopped takes its `.new` file away
    again; only kill -9, the power going or a second Ctrl-C at that very
    moment can leave one behind, which the shell never plays: delete it"""
    new = path + ".new"
    # one there already is a dead run's, or a link someone put there: it
    # goes, and the new file is made afresh, never written through a link
    if os.path.islink(new) or os.path.isfile(new):
        os.remove(new)
    f = open(new, "xb")
    try:
        with f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.replace(new, path)
    except BaseException:
        if os.path.lexists(new):
            os.remove(new)
        raise


def keep(name, made, said, record, force):
    """The seatbelt: this script never destroys a sound it did not make.
    Sounds are put into criticality/ by hand, also over ones this script
    made, and a later run must not undo that. So a cut is written to
    `made`, a file outside this folder, and is put in place here, or not:

      no such sound in criticality/     written, and recorded
      the file there is byte for byte   nothing is written (the file keeps
      what was cut                      its time); recorded if it was not
      the file there is the one the     written, and recorded
      record has for the sound
      anything else: a file with no     left alone, and said so.
      record, or not the one recorded   `trim-motion.py --force NAME`
                                        writes over it, and records it

    The record is trimmed.json, beside this script: for each sound it has
    written, the sha256 of the file as written. It is committed with the
    sounds, so that a later run, on any machine, knows this script's work
    from a sound made by hand. The sound goes in first and its line in the
    record after it: a run stopped between the two has left a sound that
    the next run finds byte for byte its own, and records. False if the
    sound or its line could not be put in place"""
    path = os.path.join(OUT, name + ".wav")
    with open(made, "rb") as f:
        new = f.read()
    mine, there, odd = hashlib.sha256(new).hexdigest(), None, None
    if os.path.islink(path):
        # a link is someone's choice, not a file this script wrote
        there, odd = "", "is a link"
    elif os.path.exists(path):
        try:
            with open(path, "rb") as f:
                there = hashlib.sha256(f.read()).hexdigest()
        except OSError as e:
            there, odd = "", f"cannot be read ({e.strerror})"
    if there == mine:
        did = "as it was"
    elif there is None or there == record.get(name):
        did = "written"
    elif force:
        did = "written over a file that was not this script's (--force)"
    else:
        why = odd or ("has changed since this script wrote it" if name in record else "is not this script's (trimmed.json has no record of it)")
        # (with the name: --force alone writes over every such sound)
        print(f"{name}: left alone. criticality/{name}.wav {why}; trim-motion.py --force {name} writes over it")
        return True
    if there != mine:
        try:
            put(path, new)
        except OSError as e:
            print(f"{name}: not written: {e.strerror} ({e.filename or path})", file=sys.stderr)
            return False
    if record.get(name) != mine:
        record[name] = mine
        try:
            # sorted, a sound a line: a change to it reads well in a diff
            put(RECORD, (json.dumps(record, indent=4, sort_keys=True) + "\n").encode())
        except OSError as e:
            print(f"{said}: {did}, but not recorded: {e.strerror} ({e.filename or RECORD}); the next run records it", file=sys.stderr)
            return False
        if there == mine:
            did += ", now recorded"
    print(f"{said}: {did}")
    return True


if __name__ == "__main__":
    # --force is not a name: alone it means every name, as no names do
    every = [*CUTS, *RUNS, *SPLICES]
    force = "--force" in sys.argv[1:]
    names = [arg for arg in sys.argv[1:] if arg != "--force"] or every
    unknown = [name for name in names if name not in every]
    if unknown:
        raise SystemExit(f"trim-motion.py has no row for {', '.join(unknown)}: nothing was written. The names it has: {', '.join(every)}")
    # a kill or the terminal closing stops the run as Ctrl-C does, so that
    # the file it was writing and the folder of cuts are taken away again
    # (but not one that is ignored, as nohup ignores the terminal closing)
    for sig in signal.SIGTERM, signal.SIGHUP:
        if signal.getsignal(sig) != signal.SIG_IGN:
            signal.signal(sig, signal.default_int_handler)
    # one run at a time (a second one waits here): two at once would each
    # write the record from what it had read, the later without the
    # earlier one's lines
    fcntl.flock(os.open(HERE, os.O_RDONLY), fcntl.LOCK_EX)
    record = {}
    if os.path.exists(RECORD):
        try:
            with open(RECORD) as f:
                record = json.load(f)
        except ValueError:
            record = None
        # the record is {name: sha256} and nothing else: what is not is
        # refused, not carried along. (A name whose row has gone keeps its
        # line: it says what this script once wrote)
        if not (isinstance(record, dict) and all(isinstance(v, str) and len(v) == 64 and set(v) <= set("0123456789abcdef") for v in record.values())):
            raise SystemExit("trimmed.json is not the record this script keeps (a sound's name and its file's sha256, a line each): mend it, or take it from git. Nothing was written")
    # each cut is made outside this folder first, so that nothing in
    # criticality/ is touched until keep has looked at what is there
    failed = []
    with tempfile.TemporaryDirectory() as elsewhere:
        for name in names:
            made = os.path.join(elsewhere, name + ".wav")
            if name in SPLICES:
                said = splice(name, made, *SPLICES[name])
            elif name in RUNS:
                said = fit(name, made, *RUNS[name])
            else:
                said = trim(name, made, *CUTS[name])
            if not keep(name, made, said, record, force):
                failed.append(name)
    if failed:
        raise SystemExit(f"not finished: {', '.join(failed)}")
