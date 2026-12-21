#!/usr/bin/env python3
# assets/sounds/cut-nuclear.py
"""Cut the recordings in nuclear-power-plant/ into shell sounds in
criticality/: the horn, the radiation alert, the hold buttons, power-on,
the charger, USB, a refused password and the lamp test.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 cut-nuclear.py

Run it after cut-ui.py: it takes over the horn and the charger's two from
that one. (The panels', trays' and dashboard's sounds are cut-machine.py's
and the older picks, and are left alone.)

A cut is  name: (file, from, length, peak)  and, optionally, a dict:
    fade     seconds of fade-out at the end (default 0.04)
    reverse  played backwards
    repeat   (times, every): the cut that many times, `every` seconds apart
    hum      seconds: a steady hum is repeated, whole cycles at a time, to
             that length
    swell    "up" or "down": the hum comes up from nothing, or starts full
             and dies away
    bus      (seconds, level): the mains hum comes up under the cut and
             dies away over that long, at that level against the cut's peak
`length` None keeps it to the end.

Name cuts after the script to make only those (cut-nuclear.py charger-in
charger-out): some of the recordings above are no longer kept here, so a
full run wants them put back first (git log -- nuclear-power-plant).

To go back to the sounds these replace:  git checkout -- criticality/
"""
import os
import sys
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "nuclear-power-plant")
OUT = os.path.join(HERE, "criticality")
SR = 48000

HORN = "654509__krokulator__alarm2.wav"                  # three 440 Hz beeps, one every 0.4377 s
WARBLE = "56778__rene__nuclear-alarm.wav"                # a 2.5 kHz two-tone warble
ARC = "881280__qvantor__jacobs-ladder-climbing-arc.wav"  # an arc climbing for a second, then breaking
SWITCH = "778443__blondpanda__electric_switch_hit_04.wav"
STUN = "265247__anthonychan0__civilian-stun-gun-12-second-zap.wav"
SPARK = "341666__jeremysykes__electricity00.wav"
CRACKLE = "582631__ironcross32__long-crackle-04.wav"
GROUND = "156351__dayvonjersen_groundloop.wav"           # mains hum, 43 Hz and its harmonics

CUTS = {
    # the annunciator's horn: one beep and the gap after it, looped. The
    # shell flashes the lamps to the loop: once round it is a flash, lit
    # while the beep sounds (SoundBoard.firstSound)
    "alarm": (HORN, 0.0, 0.4377, 0.28, {"fade": 0.01}),
    # the radiation monitor going up a level
    "rad-alert": (WARBLE, 0.0, 0.8, 0.30, {"fade": 0.12}),
    # LAMP TEST: every lamp on, and the hum of it
    "lamp-test": (GROUND, 0, None, 0.30, {"hum": 2.6, "fade": 0.25}),
    # hold buttons: an arc climbing for the second the hold takes, and the
    # breaker going over as it fires
    "hold-charge": (ARC, 0.0, 1.06, 0.30, {"fade": 0.03}),
    "hold-fire": (SWITCH, 0, None, 0.45),
    # the shell coming up: the breaker thrown, and the bus humming as it
    # takes the load
    "power-on": (SWITCH, 0, None, 0.36, {"bus": (0.8, 0.45)}),
    # the charger: the mains hum coming up on the bus, and dying away off
    # it (PowerMode plays the same when the power mode follows the charger)
    "charger-in": (GROUND, 0, None, 0.26, {"hum": 0.7, "swell": "up", "fade": 0.05}),
    "charger-out": (GROUND, 0, None, 0.26, {"hum": 0.7, "swell": "down", "fade": 0.1}),
    # USB: a spark going in, a crackle coming out
    "usb-in": (SPARK, 0.0, 0.30, 0.26, {"fade": 0.12}),
    "usb-out": (CRACKLE, 0.16, 0.30, 0.24, {"fade": 0.12}),
    # a refused password: a zap; three for the lockout
    "auth-fail": (STUN, 0.27, 0.24, 0.24, {"fade": 0.03}),
    "lockout": (STUN, 0.27, 0.20, 0.24, {"fade": 0.03, "repeat": (3, 0.26)}),
}


def resample(x, sr):
    if sr == SR:
        return x
    m = int(round(len(x) * SR / sr))
    spec = np.fft.rfft(x)
    out = np.zeros(m // 2 + 1, dtype=complex)
    k = min(len(spec), len(out))
    out[:k] = spec[:k]
    return np.fft.irfft(out, m) * m / len(x)


def hum(x, seconds):
    """whole cycles of a steady hum, end to end, with no seam"""
    lo, hi = SR // 70, SR // 35
    best = max(range(lo, hi), key=lambda lag: np.dot(x[:-lag], x[lag:]) / (len(x) - lag))
    cycles = len(x) // best - 1
    start = best // 2
    # begin and end on the same upward zero crossing
    while not (x[start] <= 0 < x[start + 1]):
        start += 1
    piece = x[start:start + cycles * best]
    return np.tile(piece, int(SR * seconds) // len(piece) + 1)[:int(SR * seconds)]


for name, (file, start, length, peak, *more) in CUTS.items():
    if sys.argv[1:] and name not in sys.argv[1:]:
        continue
    edits = more[0] if more else {}
    x, sr = sf.read(os.path.join(SRC, file), always_2d=True)
    x = x.mean(axis=1)[int(start * sr):int((start + length) * sr) if length else None]
    x = resample(x, sr)
    if "hum" in edits:
        x = hum(x, edits["hum"])
    elif length is None:
        loud = np.nonzero(np.abs(x) > np.max(np.abs(x)) * 0.01)[0]
        x = x[max(0, loud[0] - 48):loud[-1] + 1]
    if "swell" in edits:
        t = np.arange(len(x)) / len(x)
        x = x * (t ** 2 if edits["swell"] == "up" else np.exp(-t * 4))
    if edits.get("reverse"):
        x = x[::-1].copy()
    a, r = min(96, len(x) // 4), min(int(SR * edits.get("fade", 0.04)), len(x) // 2)
    x[:a] *= np.linspace(0, 1, a)
    x[-r:] *= np.linspace(1, 0, r)
    if "bus" in edits:
        seconds, level = edits["bus"]
        g, gsr = sf.read(os.path.join(SRC, GROUND), always_2d=True)
        h = hum(resample(g.mean(axis=1), gsr), seconds)
        t = np.arange(len(h)) / SR
        # up in a twentieth of a second, then falling away to nothing
        h *= np.minimum(t / 0.05, 1) * np.exp(-t / (seconds / 4)) * np.linspace(1, 0, len(h))
        y = np.zeros(max(len(x), len(h)))
        y[:len(x)] = x / np.max(np.abs(x))
        y[:len(h)] += h / np.max(np.abs(h)) * level
        x = y
    if "repeat" in edits:
        times, every = edits["repeat"]
        y = np.zeros(int(SR * every) * (times - 1) + len(x))
        for i in range(times):
            y[int(SR * every) * i:int(SR * every) * i + len(x)] += x
        x = y
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(np.round(x * 32767).astype("<i2").tobytes())
    print(f"{name:12s} {len(x) / SR:.2f} s  <- {file}")
