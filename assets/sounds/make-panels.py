#!/usr/bin/env python3
# assets/sounds/make-panels.py
"""Each panel's own opening and closing sound, cut and mixed from the
recordings in industrial/ into criticality/:

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 make-panels.py

The shell plays `<panel>-out` and `<panel>-in` when it finds them here, and
the shared panel or drawer sounds when it doesn't (criticality-shell's
Drive.qml, `sound:`). Each panel is a different piece of hardware:

  launcher    driven up from the bottom frame on a servo (320 ms out):
              a gear train running it up and a light catch as it settles;
              in, the train runs back faster and the catch lets go
  controls    the control panel: a light drawer on rollers (280 ms out).
              One pull of a desk drawer, its run and the stop it meets;
              in, another push, ending in the softer close
  calculator  a cash drawer, rolled out and back (280 ms out). The till's
              own runners and the knock at the end of them
  chrono      the timer and stopwatch: wound like a clockwork timer. A
              crank's ratchet as it comes out and a lever thrown at the
              end; in, the lever knocked back off
  osd         the volume and brightness gauges, out many times a day: the
              smallest and quietest. A small drawer's run out and the stop;
              in, its close

Every sound is placed so that what it hits lands where the panel does:
the stroke's shape is in Tokens.qml (slide, 280 ms, all but done by 60%;
servo, 320 ms; the way back, 210 ms, gathering speed to the end).

A cut is (file, hit, before, after): the hit is found in the recording
near `hit` seconds (its loudest instant within 60 ms), and `before` seconds
of what leads up to it and `after` of what follows are kept.
"""
import os
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "criticality")
SR = 48000

DESK = "industrial/drawers/787711__realsquink__drawer-a_VERYGOODDRAWERSOUNDS.wav"
SMALL = "industrial/drawers/467194__thunderquads__drawer-open-close.wav"
TILL = "industrial/drawers/metal_cash_register_drawer_inAndOut.wav"
LEVERS = "industrial/locks/843093__soundsofthemachine__steel-levers-and-cranks-steampunkdieselpunk.wav"
GRIND = "industrial/gears/880981__mihacappy__trans_grind5.wav"
CLOCK = "industrial/gears/315753__vurca__astronomical_clock_running-gear.flac"

_cache = {}


def read(name):
    if name not in _cache:
        x, sr = sf.read(os.path.join(HERE, name), always_2d=True)
        x = x.mean(axis=1)
        if sr != SR:
            m = int(round(len(x) * SR / sr))
            spec = np.fft.rfft(x)
            out = np.zeros(m // 2 + 1, dtype=complex)
            k = min(len(spec), len(out))
            out[:k] = spec[:k]
            x = np.fft.irfft(out, m) * m / len(x)
        _cache[name] = x / np.max(np.abs(x))
    return _cache[name]


def n_of(seconds):
    return int(round(SR * seconds))


def hit_near(x, t, within=0.06):
    """the loudest instant (3 ms smoothed) within `within` s of t"""
    a, b = max(0, n_of(t - within)), min(len(x), n_of(t + within))
    env = np.convolve(np.abs(x[a:b]), np.ones(n_of(0.003)) / n_of(0.003), "same")
    return a + int(np.argmax(env))


def cut(name, hit, before, after):
    """(sound, where the hit is in it)"""
    x = read(name)
    h = hit_near(x, hit)
    a = max(0, h - n_of(before))
    return x[a:h + n_of(after)].copy(), h - a


def span(name, start, length):
    x = read(name)
    return x[n_of(start):n_of(start + length)].copy()


def filt(x, lo=None, hi=None, order=3):
    spec = np.fft.rfft(x)
    f = np.maximum(np.fft.rfftfreq(len(x), 1 / SR), 1e-6)
    g = np.ones_like(f)
    if lo:
        g /= np.sqrt(1 + (lo / f) ** (2 * order))
    if hi:
        g /= np.sqrt(1 + (f / hi) ** (2 * order))
    return np.fft.irfft(spec * g, len(x))


def speed(x, s):
    """played s times as fast (and so higher)"""
    at = np.arange(0, len(x) - 1, s)
    return np.interp(at, np.arange(len(x)), x)


def fade(x, rise=0.004, fall=0.05, power=1.5):
    x = x.copy()
    a, r = min(n_of(rise), len(x) // 2), min(n_of(fall), len(x) // 2)
    x[:a] *= np.linspace(0, 1, a)
    if r:
        x[-r:] *= np.linspace(1, 0, r) ** power
    return x


def swell(x, until, start=0.2, power=1.0):
    """louder towards sample `until` (from `start` of full), full after"""
    g = np.ones(len(x))
    u = max(1, min(until, len(x)))
    g[:u] = start + (1 - start) * np.linspace(0, 1, u) ** power
    return x * g


def ebb(x, start=1.0, end=0.15):
    """quieter as it goes: a run that eases to rest"""
    return x * np.linspace(start, end, len(x))


class Mix:
    def __init__(self, length):
        self.x = np.zeros(n_of(length))

    def lay(self, s, at, level=1.0):
        """s into the mix with its first sample at `at` seconds"""
        a = n_of(at)
        if a < 0:
            s, a = s[-a:], 0
        s = s[:max(0, len(self.x) - a)]
        self.x[a:a + len(s)] += s * level

    def hit(self, piece, land, level=1.0):
        """a cut placed so its hit lands at `land` seconds"""
        s, h = piece
        self.lay(s, land - h / SR, level)

    def write(self, name, peak):
        x = filt(self.x, lo=60)
        x = fade(x, rise=0.002, fall=0.06)
        x = x / np.max(np.abs(x)) * peak
        with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(np.round(x * 32767).astype("<i2").tobytes())
        at = np.argmax(np.abs(x)) / SR
        print(f"{name:15s} {len(x) / SR:.2f} s, loudest at {at:.3f} s")


def ramp_cut(piece, rise=0.6, start=0.15):
    """a cut whose lead-in swells up to its hit (a run gathering speed)"""
    s, h = piece
    return swell(s, h, start), h


# --- launcher: a servo's gear train, and its catch -------------------------
m = Mix(0.48)
train = filt(span(GRIND, 0.28, 0.30), lo=250, hi=7000)
# the motor winds up and eases off as the servo reaches its place
env = np.minimum(1, np.linspace(0, 1, len(train)) * 5) * np.linspace(1, 0.35, len(train))
m.lay(fade(train * env, rise=0.01, fall=0.08), 0.0, 0.25)
m.hit((fade(filt(cut(LEVERS, 2.24, 0.004, 0.12)[0], lo=400), 0.001, 0.08), n_of(0.004)), 0.235, 0.8)
m.write("launcher-out", 0.22)

m = Mix(0.36)
train = filt(speed(span(GRIND, 0.62, 0.34), 1.35), lo=300, hi=8000)
m.lay(fade(swell(train, len(train), 0.3), rise=0.01, fall=0.03), 0.0, 0.25)
m.hit((fade(filt(cut(LEVERS, 3.48, 0.004, 0.10)[0], lo=500), 0.001, 0.07), n_of(0.004)), 0.205, 0.8)
m.write("launcher-in", 0.22)

# --- controls: a desk drawer --------------------------------------------
m = Mix(0.50)
s, h = cut(DESK, 4.69, 0.20, 0.26)
m.hit((fade(swell(s, h, 0.25), 0.01, 0.12), h), 0.17)
m.write("controls-out", 0.24)

m = Mix(0.44)
s, h = cut(DESK, 8.74, 0.20, 0.22)
m.hit((fade(swell(s, h, 0.2, 1.6), 0.01, 0.12), h), 0.205)
m.write("controls-in", 0.26)

# --- calculator: the till's drawer --------------------------------------
m = Mix(0.50)
s, h = cut(TILL, 0.98, 0.20, 0.28)
m.hit((fade(swell(s, h, 0.3), 0.01, 0.14), h), 0.17)
m.write("calculator-out", 0.24)

m = Mix(0.46)
s, h = cut(TILL, 4.66, 0.20, 0.24)
m.hit((fade(swell(s, h, 0.25, 1.6), 0.01, 0.12), h), 0.205)
m.write("calculator-in", 0.26)

# --- chrono: wound out on a ratchet, a lever at the end --------------------
m = Mix(0.46)
ratchet = filt(span(LEVERS, 6.92, 0.26), lo=300)
m.lay(fade(ebb(ratchet, 1.0, 0.5), 0.005, 0.05), 0.0, 0.7)
m.hit((fade(filt(cut(LEVERS, 3.48, 0.004, 0.16)[0], lo=200), 0.001, 0.1), n_of(0.004)), 0.18)
m.write("chrono-out", 0.24)

m = Mix(0.36)
tick = filt(span(CLOCK, 0.82, 0.16), lo=400)
m.lay(fade(swell(tick, len(tick), 0.3), 0.01, 0.03), 0.04, 0.5)
m.hit((fade(filt(cut(LEVERS, 2.24, 0.004, 0.14)[0], lo=200), 0.001, 0.09), n_of(0.004)), 0.205)
m.write("chrono-in", 0.26)

# --- osd: a small drawer, quietly ------------------------------------------
m = Mix(0.42)
s, h = cut(SMALL, 2.40, 0.17, 0.20)
m.hit((fade(swell(s, h, 0.3), 0.01, 0.1), h), 0.16)
m.write("osd-out", 0.17)

m = Mix(0.40)
s, h = cut(SMALL, 5.02, 0.19, 0.18)
m.hit((fade(swell(s, h, 0.2, 1.6), 0.01, 0.1), h), 0.205)
m.write("osd-in", 0.19)
