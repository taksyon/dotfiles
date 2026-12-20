#!/usr/bin/env python3
# assets/sounds/make-drop.py
"""The dashboard coming down (criticality/drop.wav): a heavy steel console
let go from its overhead cubby, running out on its tracks and stopped at
its catch. Mixed from the recordings kept here, in layers.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 make-drop.py

In the order you hear it, with the dashboard's own stroke (340 ms):

  release   a steel lever thrown: the latch letting go
  fall      a large drawer running on its metal tracks, the stretch of the
            recording that ends at its stop, louder the further it has
            fallen: it gathers speed all the way, like the panel on screen
  catch     at 340 ms, as the panel arrives: the same drawer meeting the
            end of its tracks and coming off it once (the recording runs
            straight through, so the fall and the stop are one take), over
            a wooden drawer's slam played slower, which is the weight

The numbers under "the mix" are the ones worth turning.
"""
import os
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "criticality", "drop.wav")
SR = 48000

TRACKS = "industrial/drawers/165110__echocinematics__large-drawer_metal-tracks.wav"
SLAM = "industrial/drawers/467194__thunderquads__drawer-open-close.wav"
LEVER = "industrial/locks/843093__soundsofthemachine__steel-levers-and-cranks-steampunkdieselpunk.wav"

# --- the mix ---------------------------------------------------------------
STROKE = 0.34       # seconds the dashboard takes to come down
RELEASE = 0.22      # level of the latch letting go
RUN = 0.70          # level of the tracks at the end of the fall (the stop is 1)
STOP = 1.00         # level of the stop and the bounce off it
WEIGHT = 0.90       # level of the slam under it
HEAVY = 0.70        # the slam's speed: under 1 is slower, lower, heavier
DEEP = 900.0        # Hz: the slam is kept below this, so it is only the weight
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


# release: the lever
lay(fade(load(LEVER, 2.215, 0.10), fall=0.04), 0, RELEASE)

# the drawer's run into its stop, one stretch of the recording
take = load(TRACKS, 3.70, 0.50 + TAIL)
hit = onset(take, 0.5)
# fall: the tracks, rising as the square of the time fallen (the speed of a
# thing dropped, squared is the noise it makes), ending as the catch begins
run = take[max(0, hit - catch):hit - 48]
run = run / np.max(np.abs(run)) * np.linspace(0.25, 1, len(run)) ** 2
lay(fade(run, rise=0.02, fall=0.004), catch - 48 - len(run), RUN)
# catch: the stop, struck exactly at the end of the stroke
lay(fade(take[hit - 48:], rise=0.001, fall=0.15), catch - 48, STOP)

# and the weight under it: the slam, its low end only, slowed
slam = load(SLAM, 4.95, 0.40)
spec = np.fft.rfft(slam)
spec *= 1 / np.sqrt(1 + (np.fft.rfftfreq(len(slam), 1 / SR) / DEEP) ** 8)
slam = np.fft.irfft(spec, len(slam))
slam = slower(slam[max(0, onset(slam) - 24):], HEAVY)
lay(fade(slam / np.max(np.abs(slam)), rise=0.0005, fall=0.15), catch - 24, WEIGHT)

out = fade(out, rise=0.001, fall=0.08)
out = out / np.max(np.abs(out)) * PEAK
with wave.open(OUT, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(np.round(out * 32767).astype("<i2").tobytes())
print(f"drop  {len(out) / SR:.2f} s, the catch at {catch / SR:.2f} s")
