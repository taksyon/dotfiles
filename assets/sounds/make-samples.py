#!/usr/bin/env python3
# assets/sounds/make-samples.py
"""Make sample UI sounds to choose from: ten each of drawers, gears and
locks under industrial/, ten digital ones in cyber/. All synthesised here (noise,
damped partials, tones), nothing cut from a file: 48 kHz mono 16-bit WAV,
which is what criticality-shell reads.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy])' -c python3 make-samples.py

To use one, copy it into criticality/ under the name of the shell sound it
should stand in for (drawer-in, panel-out, toast-info, ...).
"""
import os
import wave
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SR = 48000
rng = np.random.default_rng(7)


def t(seconds):
    return np.arange(int(SR * seconds)) / SR


def silence(seconds):
    return np.zeros(int(SR * seconds))


def lowpass(x, hz):
    a = np.exp(-2 * np.pi * hz / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = a * acc + (1 - a) * v
        y[i] = acc
    return y


def highpass(x, hz):
    return x - lowpass(x, hz)


def band(x, lo, hi):
    return highpass(lowpass(x, hi), lo)


def noise(seconds):
    return rng.uniform(-1, 1, int(SR * seconds))


def env(n, attack, release):
    """rise over `attack` s, fall over `release` s at the end"""
    e = np.ones(n)
    a, r = min(int(SR * attack), n), min(int(SR * release), n)
    if a:
        e[:a] = np.linspace(0, 1, a)
    if r:
        e[-r:] *= np.linspace(1, 0, r)
    return e


def mix(*parts):
    """each part is (start seconds, samples)"""
    n = max(int(SR * at) + len(x) for at, x in parts)
    out = np.zeros(n)
    for at, x in parts:
        i = int(SR * at)
        out[i:i + len(x)] += x
    return out


# --- industrial -----------------------------------------------------------

def clunk(freqs, seconds=0.25, decay=18, gain=1.0):
    """struck metal: partials that don't line up, each dying at its own rate"""
    x = t(seconds)
    y = sum(np.sin(2 * np.pi * f * x + rng.uniform(0, 6)) * np.exp(-x * decay * (1 + i * 0.6)) / (1 + i * 0.5)
            for i, f in enumerate(freqs))
    click = band(noise(0.012), 800, 7000) * np.linspace(1, 0, int(SR * 0.012))
    y[:len(click)] += click * 1.5
    return y * gain


def thud(hz=70, seconds=0.2, gain=1.0):
    x = t(seconds)
    return np.sin(2 * np.pi * hz * x * (1 + 0.6 * np.exp(-x * 40))) * np.exp(-x * 22) * gain


def roll(seconds, lo=120, hi=900, bumps=28, rising=True, gain=1.0):
    """a drawer on its runners: rumble, with the bearings ticking by"""
    n = int(SR * seconds)
    x = band(noise(seconds), lo, hi) * 3
    speed = np.linspace(0.35, 1, n) if rising else np.linspace(1, 0.3, n)
    phase = np.cumsum(speed) / SR * bumps / seconds
    ticks = (np.sin(2 * np.pi * phase) > 0.93).astype(float)
    x = x * (0.55 + 0.45 * speed) + band(ticks * noise(seconds), 1500, 6000) * 0.8
    return x * env(n, 0.03, 0.04) * gain


def rattle(seconds, rate=38, gain=1.0):
    n = int(SR * seconds)
    x = t(seconds)
    gate = (np.sin(2 * np.pi * rate * x) > 0.6).astype(float)
    return band(noise(seconds), 1800, 8000) * gate * np.linspace(1, 0, n) ** 2 * gain


STEEL = [310, 742, 1187, 1903, 2650]
TIN = [520, 1240, 2110, 3370, 4800]
HEAVY = [140, 333, 512, 870, 1310]
LATCH = [1900, 3100, 4700]

INDUSTRIAL = {
    # out: runs to its stop
    "01-drawer-out-steel": lambda: mix((0, roll(0.26, gain=0.5)), (0.25, clunk(STEEL)), (0.25, thud(80, gain=0.7))),
    "02-drawer-in-steel": lambda: mix((0, roll(0.22, rising=False, gain=0.5)), (0.21, clunk(HEAVY, decay=24)), (0.21, thud(60, gain=0.9))),
    "03-drawer-out-light": lambda: mix((0, roll(0.18, lo=300, hi=2200, bumps=34, gain=0.4)), (0.17, clunk(TIN, 0.18, 26, 0.8))),
    "04-drawer-in-light": lambda: mix((0, roll(0.15, lo=300, hi=2200, bumps=30, rising=False, gain=0.4)), (0.14, clunk(TIN, 0.14, 34, 0.7)), (0.15, rattle(0.12, gain=0.25))),
    "05-filing-cabinet-out": lambda: mix((0, clunk(LATCH, 0.06, 60, 0.5)), (0.04, roll(0.36, lo=90, hi=700, bumps=40, gain=0.6)), (0.39, clunk(HEAVY, 0.3, 14)), (0.39, thud(55)), (0.42, rattle(0.2, 30, 0.3))),
    "06-filing-cabinet-in": lambda: mix((0, roll(0.3, lo=90, hi=700, bumps=36, rising=False, gain=0.6)), (0.29, thud(50, 0.25, 1.1)), (0.29, clunk(HEAVY, 0.25, 20, 0.9)), (0.36, clunk(LATCH, 0.07, 55, 0.5))),
    "07-tray-slide-latch": lambda: mix((0, roll(0.14, lo=400, hi=3000, bumps=22, gain=0.35)), (0.14, clunk(LATCH, 0.08, 50, 0.7)), (0.19, clunk([2400, 3900], 0.05, 70, 0.4))),
    "08-rack-rail-ratchet": lambda: mix(*[(i * 0.045 * (1 - i * 0.03), clunk([1500 + i * 60, 2900, 4300], 0.04, 80, 0.35 + i * 0.04)) for i in range(7)], (0.3, clunk(STEEL, 0.22, 20)), (0.3, thud(75, gain=0.6))),
    "09-heavy-drawer-slam": lambda: mix((0, roll(0.12, lo=80, hi=500, bumps=10, gain=0.6)), (0.11, thud(45, 0.35, 1.3)), (0.11, clunk(HEAVY, 0.4, 10, 1.1)), (0.14, rattle(0.3, 26, 0.35))),
    "10-soft-close": lambda: mix((0, roll(0.3, lo=150, hi=1100, bumps=30, rising=False, gain=0.4)), (0.26, lowpass(noise(0.22), 500) * env(int(SR * 0.22), 0.02, 0.18) * 1.5), (0.44, thud(65, 0.12, 0.5)), (0.44, clunk(STEEL, 0.1, 45, 0.3))),
}


def tooth(hz=2200, gain=1.0, seconds=0.03):
    """one gear tooth or pawl: a short bright tick with a little ring"""
    return clunk([hz, hz * 1.62, hz * 2.71], seconds, 110, gain)


def gear(seconds, rate0, rate1, hz=2200, gain=0.5, jitter=0.08, body=0.15):
    """teeth going by at rate0..rate1 a second, over a whirr of the train"""
    parts, at, n = [], 0.0, 0
    while at < seconds:
        k = at / seconds
        parts.append((at, tooth(hz * (1 + rng.uniform(-0.04, 0.04)), gain * (0.8 + 0.2 * rng.uniform()))))
        at += 1 / (rate0 + (rate1 - rate0) * k) * (1 + rng.uniform(-jitter, jitter))
        n += 1
    whirr = band(noise(seconds), 500, 3000) * env(int(SR * seconds), 0.03, 0.05) * body
    return mix((0, whirr), *parts)


def motor(seconds, f0, f1, gain=0.4):
    """a small motor: a buzzing tone that runs up or down"""
    n = int(SR * seconds)
    ph = 2 * np.pi * np.cumsum(np.geomspace(f0, f1, n)) / SR
    y = np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.35 * np.sin(3 * ph + 1) + 0.2 * np.sign(np.sin(5 * ph))
    return lowpass(y, 2500) * (1 + 0.15 * np.sin(2 * np.pi * 31 * np.arange(n) / SR)) * env(n, 0.03, 0.06) * gain


def bolt(hz=95, gain=1.0):
    """a bolt thrown home: a hard knock on a heavy body"""
    return mix((0, thud(hz, 0.22, gain)), (0, clunk(HEAVY, 0.28, 16, gain * 0.9)), (0, clunk(LATCH, 0.04, 90, gain * 0.5)))


def scrape(seconds, lo=900, hi=5000, gain=0.4):
    n = int(SR * seconds)
    return band(noise(seconds), lo, hi) * (0.6 + 0.4 * np.sin(2 * np.pi * 55 * np.arange(n) / SR)) * env(n, 0.01, 0.03) * gain


GEARS = {
    "01-ratchet-wind": lambda: gear(0.42, 16, 34, 2400, 0.5),
    "02-ratchet-release": lambda: mix((0, gear(0.3, 60, 22, 2000, 0.45, body=0.25)), (0.3, clunk(STEEL, 0.2, 22, 0.8))),
    "03-clockwork-ticks": lambda: mix(*[(i * 0.085, tooth(3100 if i % 2 else 2500, 0.6, 0.04)) for i in range(6)]),
    "04-gear-train-spin-up": lambda: mix((0, motor(0.45, 70, 260, 0.35)), (0, gear(0.45, 14, 70, 1800, 0.35, body=0.3))),
    "05-gear-train-spin-down": lambda: mix((0, motor(0.5, 260, 55, 0.35)), (0, gear(0.5, 70, 9, 1800, 0.35, body=0.3)), (0.5, clunk(HEAVY, 0.2, 24, 0.6))),
    "06-servo-short": lambda: mix((0, motor(0.2, 240, 420, 0.5)), (0, gear(0.2, 90, 120, 3200, 0.15, body=0.2)), (0.2, tooth(1700, 0.7, 0.05))),
    "07-worm-drive": lambda: mix((0, motor(0.5, 150, 165, 0.4)), (0, gear(0.5, 44, 46, 2700, 0.3, jitter=0.02))),
    "08-heavy-cog-engage": lambda: mix((0, gear(0.22, 9, 14, 900, 0.7, body=0.3)), (0.24, bolt(70, 1.0)), (0.3, rattle(0.2, 24, 0.3))),
    "09-pawl-three-clicks": lambda: mix((0, tooth(2000, 0.7, 0.05)), (0.09, tooth(2200, 0.8, 0.05)), (0.18, tooth(2400, 0.9, 0.05)), (0.19, clunk(TIN, 0.12, 40, 0.5))),
    "10-crank-and-catch": lambda: mix((0, gear(0.16, 22, 26, 1500, 0.5)), (0.2, gear(0.16, 22, 26, 1600, 0.5)), (0.4, gear(0.12, 26, 30, 1700, 0.5)), (0.54, clunk(STEEL, 0.25, 18, 0.9)), (0.54, thud(85, gain=0.6))),
}

LOCKS = {
    "01-deadbolt-throw": lambda: mix((0, scrape(0.07, gain=0.3)), (0.07, bolt(95, 1.0))),
    "02-deadbolt-retract": lambda: mix((0, clunk(LATCH, 0.05, 80, 0.5)), (0.04, scrape(0.09, gain=0.35)), (0.13, clunk(HEAVY, 0.2, 26, 0.8)), (0.13, thud(110, 0.12, 0.6))),
    "03-key-turn": lambda: mix((0, scrape(0.1, 2000, 8000, 0.2)), (0.1, tooth(2600, 0.5, 0.04)), (0.16, tooth(2300, 0.6, 0.04)), (0.24, bolt(120, 0.7))),
    "04-padlock-snap": lambda: mix((0, clunk([1250, 2890, 4410, 6100], 0.12, 45, 1.0)), (0.035, clunk([1700, 3300], 0.06, 70, 0.5))),
    "05-latch-click": lambda: mix((0, tooth(2800, 0.8, 0.05)), (0.03, clunk(TIN, 0.09, 55, 0.6))),
    "06-solenoid-lock": lambda: mix((0, motor(0.05, 110, 110, 0.5)), (0.03, bolt(130, 0.9)), (0.09, rattle(0.08, 60, 0.2))),
    "07-solenoid-unlock": lambda: mix((0, clunk(HEAVY, 0.1, 40, 0.8)), (0, thud(140, 0.08, 0.6)), (0.07, motor(0.12, 100, 100, 0.25)), (0.19, tooth(1900, 0.5, 0.05))),
    "08-vault-bolts": lambda: mix((0, motor(0.3, 60, 120, 0.3)), (0.28, bolt(60, 1.0)), (0.36, bolt(66, 0.9)), (0.44, bolt(56, 1.0)), (0.5, rattle(0.25, 22, 0.25))),
    "09-combination-dial": lambda: mix(*[(i * 0.05, tooth(3400, 0.35, 0.025)) for i in range(7)], (0.38, tooth(2100, 0.8, 0.06)), (0.46, bolt(100, 0.8))),
    "10-cabinet-lock-rattle": lambda: mix((0, scrape(0.06, 1500, 7000, 0.25)), (0.06, clunk(TIN, 0.1, 40, 0.8)), (0.1, rattle(0.16, 44, 0.4)), (0.24, clunk(LATCH, 0.06, 60, 0.5))),
}


# --- cyber ------------------------------------------------------------------

def tone(f0, f1, seconds, shape="sine", attack=0.004, release=0.03):
    n = int(SR * seconds)
    f = np.geomspace(f0, f1, n)
    ph = 2 * np.pi * np.cumsum(f) / SR
    y = {"sine": np.sin(ph), "square": np.sign(np.sin(ph)) * 0.6, "saw": (ph / np.pi % 2 - 1) * 0.7,
         "tri": 2 / np.pi * np.arcsin(np.sin(ph))}[shape]
    return y * env(n, attack, min(release, seconds * 0.6))


def fm(carrier, ratio, index, seconds, decay=14):
    x = t(seconds)
    e = np.exp(-x * decay)
    return np.sin(2 * np.pi * carrier * x + index * e * np.sin(2 * np.pi * carrier * ratio * x)) * e * env(len(x), 0.003, 0.02)


def crush(x, bits=5, hold=4):
    q = 2 ** (bits - 1)
    y = np.round(x * q) / q
    return np.repeat(y[::hold], hold)[:len(x)]


def echo(x, delay=0.07, fade=0.4, times=3):
    return mix(*[(i * delay, x * fade ** i) for i in range(times + 1)])


def arp(notes, each, shape="square", bits=None):
    y = np.concatenate([tone(f, f, each, shape, 0.002, each * 0.5) for f in notes])
    return crush(y, bits) if bits else y


CYBER = {
    "01-open-sweep-up": lambda: mix((0, tone(320, 1900, 0.2, "sine")), (0, tone(640, 3800, 0.2, "tri") * 0.3), (0.19, fm(1900, 2, 2, 0.14, 22) * 0.6)),
    "02-close-sweep-down": lambda: mix((0, tone(1900, 300, 0.2, "sine")), (0, tone(3800, 600, 0.2, "tri") * 0.3), (0.19, tone(150, 90, 0.1, "sine") * 0.8)),
    "03-data-chirp": lambda: crush(np.concatenate([tone(f, f * 1.4, 0.028, "square", 0.001, 0.008) for f in (900, 1400, 1100, 2100, 1700, 2600)]), 4, 3),
    "04-confirm-two-note": lambda: mix((0, fm(880, 2, 3, 0.16)), (0.1, fm(1320, 2, 3, 0.3, 9))),
    "05-deny-buzz": lambda: mix((0, crush(tone(180, 170, 0.11, "saw"), 4, 6)), (0.15, crush(tone(150, 135, 0.16, "saw"), 4, 6))),
    "06-arp-up": lambda: arp([523, 659, 784, 1047, 1319], 0.042, "square", 5),
    "07-arp-down": lambda: arp([1319, 1047, 784, 659, 523], 0.042, "square", 5),
    "08-glass-ping": lambda: echo(fm(2093, 3.5, 1.5, 0.3, 16), 0.085, 0.35, 3),
    "09-panel-whoosh-lock": lambda: mix((0, band(noise(0.24), 600, 6000) * np.linspace(0, 1, int(SR * 0.24)) ** 2 * 0.7), (0, tone(200, 1400, 0.24, "sine") * 0.4), (0.24, fm(1400, 1.5, 4, 0.12, 30)), (0.3, tone(2800, 2800, 0.05, "sine") * 0.4)),
    "10-glitch-scan": lambda: crush(np.concatenate([tone(f, f, d, s, 0.001, 0.004) for f, d, s in
                                                    ((2400, 0.02, "square"), (300, 0.015, "saw"), (3100, 0.025, "square"), (1200, 0.02, "tri"),
                                                     (4200, 0.012, "square"), (600, 0.03, "saw"), (1800, 0.05, "sine"))]), 4, 5),
}


def write(folder, name, x, peak=0.45):
    x = np.concatenate([x * env(len(x), 0, 0.01), silence(0.02)])
    x = x / max(np.max(np.abs(x)), 1e-9) * peak
    os.makedirs(os.path.join(HERE, folder), exist_ok=True)
    with wave.open(os.path.join(HERE, folder, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(f"{folder}/{name}.wav  {len(x) / SR:.2f} s")


for name, make in INDUSTRIAL.items():
    write("industrial/drawers", name, make())
for name, make in GEARS.items():
    write("industrial/gears", name, make())
for name, make in LOCKS.items():
    write("industrial/locks", name, make())
for name, make in CYBER.items():
    write("cyber", name, make(), 0.35)
