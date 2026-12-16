#!/usr/bin/env python3
"""The dashboard coming down (criticality/drop.wav): a big steel console
let go from its overhead cubby, falling on its runners and caught by the
lock. Mixed from the recordings and samples kept here, in layers.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 make-drop.py

Run it after cut-machine.py (which no longer makes this one).

In the order you hear it, with the dashboard's own stroke (340 ms):

  release   the latch letting go: the start of the tray-slide sample
  fall      the runners (panel-slide-out's slide) and a big tray's motor
            and travel under them, both louder the further it has fallen:
            it gathers speed all the way, like the panel on screen
  catch     at 340 ms, as the panel arrives: the big tray seating, played
            slower so it is a heavier thing, and the steel plate's ring
  lock      a breaker's snap just after: the lock going home

The numbers under "the mix" are the ones worth turning.
"""
import os
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "criticality", "drop.wav")
SR = 48000

SLIDE = "industrial/drawers/panel-slide-out.wav"          # runners, then a plate's ring at its stop
LATCH = "industrial/drawers/07-tray-slide-latch_save.wav"
TRAY_OPEN = "industrial/machine/disc_drive_open_1.wav"    # the deepest drive: motor and travel
TRAY_CLOSE = "industrial/machine/disc_drive_close_1.wav"  # its tray seating: a clunk
SNAP = "nuclear-power-plant/778443__blondpanda__electric_switch_hit_04.wav"

# --- the mix ---------------------------------------------------------------
STROKE = 0.34       # seconds the dashboard takes to come down
RELEASE = 0.50      # level of the latch letting go
RUNNERS = 0.90      # level of the runners at the end of the fall
MOTOR = 1.00        # level of the travel under them at the end of the fall
CLUNK = 1.00        # level of the catch
HEAVY = 0.72        # the catch's speed: under 1 is slower, lower, heavier
RING = 0.55         # level of the plate's ring
LOCK = 0.80         # level of the lock's snap
LOCK_AFTER = 0.035  # seconds from the catch to the snap
TAIL = 0.45         # seconds kept after the catch
PEAK = 0.50         # the bundled sounds sit between 0.2 (a key) and 0.6


def n_of(seconds):
    return int(round(SR * seconds))


def load(name, start=0.0, length=None):
    x, sr = sf.read(os.path.join(HERE, name), always_2d=True)
    x = x.mean(axis=1)[int(start * sr):int((start + length) * sr) if length else None]
    if sr != SR:
        m = int(round(len(x) * SR / sr))
        spec = np.fft.rfft(x)
        out = np.zeros(m // 2 + 1, dtype=complex)
        k = min(len(spec), len(out))
        out[:k] = spec[:k]
        x = np.fft.irfft(out, m) * m / len(x)
    return x / np.max(np.abs(x))


def onset(x, share=0.25):
    """the sample a hit begins at: the first to reach that share of the peak"""
    return int(np.nonzero(np.abs(x) >= np.max(np.abs(x)) * share)[0][0])


def slower(x, speed):
    """played at another speed (and so another pitch)"""
    at = np.arange(0, len(x) - 1, speed)
    return np.interp(at, np.arange(len(x)), x)


def fade(x, rise=0.002, fall=0.03):
    x = x.copy()
    a, r = min(n_of(rise), len(x) // 2), min(n_of(fall), len(x) // 2)
    x[:a] *= np.linspace(0, 1, a)
    x[-r:] *= np.linspace(1, 0, r)
    return x


total = n_of(STROKE + TAIL)
out = np.zeros(total)
catch = n_of(STROKE)


def lay(x, at, level):
    """x into the mix with its first sample at `at` (samples)"""
    if at < 0:
        x, at = x[-at:], 0
    x = x[:max(0, total - at)]
    out[at:at + len(x)] += x * level


# release: the latch, a few hundredths of a second of it
lay(fade(load(LATCH, 0, 0.05), fall=0.02), 0, RELEASE)

# fall: the runners, up to their stop, and the tray's travel; both rise as
# the square of the time fallen (the speed of a thing dropped, squared is
# the noise it makes), ending as the catch begins
slide = load(SLIDE)
stop_at = onset(slide, 0.6)                     # where the plate is struck
runners = slide[max(0, stop_at - catch):stop_at]
travel = load(TRAY_OPEN, 0.34, STROKE)
for x, level in ((runners, RUNNERS), (travel, MOTOR)):
    x = x / np.max(np.abs(x))
    gain = np.linspace(0.3, 1, len(x)) ** 2
    lay(fade(x * gain, rise=0.01, fall=0.012), catch - len(x), level)

# catch: the tray seating, slowed, struck exactly at the end of the stroke
clunk = load(TRAY_CLOSE, 1.30, 0.60)
clunk = slower(clunk[max(0, onset(clunk) - 24):], HEAVY)
lay(fade(clunk, rise=0.0005, fall=0.12), catch, CLUNK)
# and the plate ringing from it
ring = slide[stop_at - 24:]
lay(fade(ring / np.max(np.abs(ring)), rise=0.0005, fall=0.10), catch, RING)

# lock: the snap
snap = load(SNAP)
lay(fade(snap[max(0, onset(snap) - 24):], rise=0.0005, fall=0.05), catch + n_of(LOCK_AFTER), LOCK)

out = fade(out, rise=0.001, fall=0.08)
out = out / np.max(np.abs(out)) * PEAK
with wave.open(OUT, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(np.round(out * 32767).astype("<i2").tobytes())
print(f"drop  {len(out) / SR:.2f} s, the catch at {catch / SR:.2f} s, the lock at {catch / SR + LOCK_AFTER:.3f} s")
