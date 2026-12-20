#!/usr/bin/env python3
# assets/sounds/make-panel-out.py
"""One sound, made as well as code can make it: a steel panel sliding out
on its runners and meeting its stop. Written to
industrial/drawers/panel-slide-out.wav (48 kHz mono 16-bit, what
criticality-shell reads).

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy])' -c python3 make-panel-out.py

How it is built, in the order you hear it:

  release   the catch letting go: a few high, quickly damped partials
  slide     the panel moves with a speed curve (a quick start, easing off
            to the stop). Three things follow that curve:
              friction  noise rung through the panel's own resonances,
                        brighter the faster it moves
              bearings  the runner's balls ticking by, spaced by distance
                        travelled, so they bunch up when it is fast
              rumble    the cabinet's low body
  stop      the panel hits its stop: a contact burst rings a set of
            partials placed the way a steel plate's are (not harmonic),
            the high ones dying first, over a low thump
  bounce    it comes off the stop and settles: two smaller hits
  cabinet   a few short reflections, so it sits in a box and not in air

Everything that is random comes from SEED: change it for another take of
the same panel. The numbers under "the panel" are the ones worth turning.
"""
import os
import wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "industrial", "drawers", "panel-slide-out.wav")
SR = 48000
SEED = 11
rng = np.random.default_rng(SEED)

# --- the panel -------------------------------------------------------------
SLIDE = 0.30        # seconds from release to the stop
LEAD = 0.012        # the catch lets go this long before it moves
TRAVEL_TICKS = 26   # bearing ticks over the whole travel
PLATE = 228.0       # Hz: the plate's lowest partial; lower is a bigger panel
RING = 0.28         # seconds the stop's ring takes to fall by 60 dB at PLATE
THUMP = 68.0        # Hz: the cabinet's thump at the stop
PEAK = 0.45         # the bundled sounds sit between 0.2 (a key) and 0.6


def n_of(seconds):
    return int(round(SR * seconds))


def shape(x, gain):
    """filter by a curve: gain(freqs in Hz) -> multiplier"""
    spec = np.fft.rfft(x)
    return np.fft.irfft(spec * gain(np.fft.rfftfreq(len(x), 1 / SR)), len(x))


def bandpass(lo, hi, order=4):
    return lambda f: 1 / np.sqrt((1 + (lo / np.maximum(f, 1e-6)) ** (2 * order)) * (1 + (f / hi) ** (2 * order)))


def noise(n, tilt=0.0):
    """white (tilt 0) to pink (tilt 1) to red (tilt 2)"""
    x = rng.standard_normal(n)
    if tilt:
        x = shape(x, lambda f: np.maximum(f, 20.0) ** (-tilt / 2))
    return x / np.max(np.abs(x))


def place(total, *parts):
    out = np.zeros(total)
    for at, x in parts:
        i = n_of(at)
        j = min(total, i + len(x))
        if i < total:
            out[i:j] += x[:j - i]
    return out


# A free steel plate rings at partials that don't line up. These ratios are
# a rectangular plate's lower modes, nudged apart so no two beat slowly.
RATIOS = np.array([1.00, 1.47, 2.09, 2.56, 3.14, 3.89, 4.31, 5.02, 5.83, 6.71, 7.48, 8.62, 9.77, 11.2, 12.9, 14.6, 16.8, 19.3])


def strike(seconds, hardness=1.0, gain=1.0, base=PLATE, ring=RING):
    """the plate struck: a contact burst, and the partials it sets ringing"""
    n = n_of(seconds)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for k, r in enumerate(RATIOS):
        f = base * r * (1 + rng.uniform(-0.006, 0.006))
        if f > SR * 0.42:
            break
        # high partials die sooner (steel's own damping, and the mounting's)
        t60 = ring / (r ** 0.85)
        # a harder hit puts more into the high partials
        level = r ** (-1.15 + 0.55 * hardness) * rng.uniform(0.6, 1.0)
        # each partial is really two a hair apart: that is the shimmer
        for detune, share in ((1.0, 0.7), (1 + rng.uniform(0.002, 0.006), 0.3)):
            out += level * share * np.sin(2 * np.pi * f * detune * t + rng.uniform(0, 2 * np.pi)) * np.exp(-6.91 * t / t60)
    out /= np.max(np.abs(out))
    # the contact itself: a few ms of noise, duller for a softer hit
    c = n_of(0.006)
    contact = shape(noise(c), bandpass(500, 3500 + 5500 * hardness, 2)) * np.hanning(2 * c)[c:] ** 2
    out[:c] += contact / np.max(np.abs(contact)) * (0.5 + 0.4 * hardness)
    # no click at the very start
    out[:24] *= np.linspace(0, 1, 24)
    return out * gain


def thump(hz=THUMP, seconds=0.22, gain=1.0):
    t = np.arange(n_of(seconds)) / SR
    # the pitch drops a little as it lets go, as a struck box's does
    ph = 2 * np.pi * hz * (t + 0.35 * (1 - np.exp(-t * 55)) / 55)
    return np.sin(ph) * np.exp(-t * 24) * np.minimum(1, t * 900) * gain


# --- the motion -------------------------------------------------------------
n_slide = n_of(SLIDE)
u = np.arange(n_slide) / n_slide
# speed: up to full in the first 12%, then easing to 45% at the stop
speed = np.minimum(1, u / 0.12) ** 0.7 * (1 - 0.55 * u ** 1.6)
speed /= speed.max()
travelled = np.cumsum(speed)
travelled /= travelled[-1]

# friction: noise rung through the plate, faster is louder and brighter
dull = shape(noise(n_slide, 1.0), bandpass(140, 1400, 2))
bright = shape(noise(n_slide, 0.3), bandpass(1400, 7500, 2))
friction = dull / np.max(np.abs(dull)) * speed * 0.9 + bright / np.max(np.abs(bright)) * speed ** 2.2 * 0.55
# the plate sings a little under the rubbing: narrow bands at its partials
sing = np.zeros(n_slide)
for r in RATIOS[1:8]:
    f = PLATE * r
    band = shape(noise(n_slide), lambda q, f=f: np.exp(-0.5 * ((q - f) / (f * 0.018)) ** 2))
    sing += band / np.max(np.abs(band)) / r ** 0.6
friction += sing / np.max(np.abs(sing)) * speed ** 1.5 * 0.35
# rubbing is never even: slow random swell, and a faint stick-slip flutter
swell = np.interp(np.arange(n_slide), np.linspace(0, n_slide, 9), rng.uniform(0.7, 1.0, 9))
flutter = 1 + 0.12 * np.sin(2 * np.pi * np.cumsum(70 + 60 * speed) / SR)
friction *= swell * flutter

# bearings: a tick each time the runner has gone one ball's worth further
ticks = np.zeros(n_slide + n_of(0.02))
marks = (np.arange(TRAVEL_TICKS) + rng.uniform(-0.18, 0.18, TRAVEL_TICKS) + 0.5) / TRAVEL_TICKS
for m in marks:
    i = int(np.searchsorted(travelled, m))
    if i >= n_slide:
        continue
    d = n_of(rng.uniform(0.0025, 0.0045))
    f = rng.uniform(2600, 4400)
    t = np.arange(d) / SR
    tick = (np.sin(2 * np.pi * f * t) + 0.6 * np.sin(2 * np.pi * f * 1.71 * t)) * np.exp(-t * 1400)
    tick += rng.standard_normal(d) * np.exp(-t * 2200) * 0.5
    ticks[i:i + d] += tick * (0.35 + 0.65 * speed[i]) * rng.uniform(0.6, 1.0)

# the cabinet's body, shaken by the rolling
rumble = shape(noise(n_slide, 2.0), bandpass(45, 190, 3))
rumble = rumble / np.max(np.abs(rumble)) * speed ** 0.8

edge = np.minimum(1, np.arange(n_slide) / n_of(0.006)) * np.minimum(1, (n_slide - np.arange(n_slide)) / n_of(0.004))
slide = friction * edge * 0.20 + rumble * edge * 0.20

# --- put together -------------------------------------------------------------
total = n_of(LEAD + SLIDE + 0.55)
stop = LEAD + SLIDE
dry = place(
    total,
    # the catch
    (0.0, strike(0.05, 0.9, 0.22, base=1750, ring=0.035)),
    (0.004, thump(150, 0.05, 0.10)),
    # the travel
    (LEAD, slide),
    (LEAD, ticks * 0.13),
    # the stop
    (stop, strike(0.5, 0.75, 0.80)),
    (stop, thump(gain=0.75)),
    (stop + 0.001, strike(0.06, 1.0, 0.18, base=2300, ring=0.03)),
    # off the stop and back, twice, each softer and duller
    (stop + 0.058, strike(0.3, 0.45, 0.20)),
    (stop + 0.058, thump(gain=0.16, seconds=0.12)),
    (stop + 0.094, strike(0.2, 0.3, 0.07)),
    # the runner's loose parts settling after the hit
    (stop + 0.012, shape(noise(n_of(0.09)), bandpass(2200, 9000, 2)) * np.exp(-np.arange(n_of(0.09)) / SR * 45)
     * (np.sin(2 * np.pi * 47 * np.arange(n_of(0.09)) / SR) > 0.2) * 0.05),
)

# the cabinet: short reflections, each duller, none long enough to be a room
wet = np.zeros(total)
for delay, level, top in ((0.0041, 0.30, 5200), (0.0073, 0.22, 3800), (0.0127, 0.16, 2600), (0.0198, 0.10, 1800), (0.0311, 0.06, 1200)):
    d = n_of(delay)
    wet[d:] += shape(dry, bandpass(90, top, 1))[:total - d] * level
out = dry + wet

# level, a gentle fold of the peaks, and clean ends
out = shape(out, bandpass(38, 15000, 2))
out /= np.max(np.abs(out))
out = np.tanh(out * 1.35) / np.tanh(1.35)
# cut where it has died away (48 dB down), then fade the last 30 ms
loud = np.nonzero(np.abs(out) > 4e-3)[0]
out = out[:min(total, loud[-1] + n_of(0.03))]
fade = n_of(0.03)
out[-fade:] *= np.linspace(1, 0, fade) ** 2
out[:8] *= np.linspace(0, 1, 8)
out = out / np.max(np.abs(out)) * PEAK

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with wave.open(OUT, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(np.round(out * 32767).astype("<i2").tobytes())
print(f"{os.path.relpath(OUT, HERE)}  {len(out) / SR:.2f} s, the stop at {stop:.3f} s")

if os.environ.get("PANEL_LEVELS"):
    step = n_of(0.02)
    for i in range(0, len(out), step):
        rms = np.sqrt(np.mean(out[i:i + step] ** 2))
        print(f"{i / SR:5.2f} {'#' * int(rms * 160)}")
