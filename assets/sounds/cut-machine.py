#!/usr/bin/env python3
"""Cut the disc-tray recordings in industrial/machine/ into the shell's
panel sounds in criticality/, by the size of the panel.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 cut-machine.py

A tray takes over a second to run out; a panel takes a third of one. So an
opening sound is the start of a tray's run (the motor's kick and the first
of the travel, faded away), and a closing sound is the end of one (the last
of the travel and the tray seating), placed so the clunk lands as the panel
arrives.

A cut is  name: (file, from, length, fade, peak)
    from    seconds into the recording
    length  seconds kept
    fade    seconds of fade-out at the end
    peak    0..1. A motor's hum is far louder to the ear than a click of
            the same peak, so these sit under the clicks they replace.

To go back to the sounds these replace:  git checkout -- criticality/
"""
import os
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "industrial", "machine")
OUT = os.path.join(HERE, "criticality")
SR = 48000

O1 = "disc_drive_open_1.wav"                # the deepest of them: a big tray
C1 = "disc_drive_close_1.wav"               # its close: the clunk at 1.39 s
OC2 = "disc_drive_open_and_close_2.wav"     # a lighter, brighter drive
OC1 = "open_and_close_1.wav"                # the smallest: a short eject and a click

CUTS = {
    # the dashboard, the largest (drops in 340 ms, lifts in 320 ms)
    "drop": (O1, 0.17, 0.52, 0.20, 0.30),
    "lift": (C1, 1.07, 0.62, 0.22, 0.34),       # seats at 0.32 s
    # the control panel, the level gauges, the calculator: middling
    "panel-out": (OC2, 2.53, 0.42, 0.18, 0.24),
    "panel-in": (OC2, 8.24, 0.42, 0.14, 0.28),  # seats at 0.23 s
    # trays out of a panel's side (the terminal, the lamp report): small
    "tray-out": (OC2, 4.94, 0.32, 0.12, 0.22),
    "tray-in": (OC1, 4.07, 0.22, 0.08, 0.24),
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


for name, (file, start, length, fade, peak) in CUTS.items():
    x, sr = sf.read(os.path.join(SRC, file), always_2d=True)
    x = x.mean(axis=1)[int(start * sr):int((start + length) * sr)]
    x = resample(x, sr)
    # nothing useful under 70 Hz in a drive, only the desk it stood on
    spec = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    x = np.fft.irfft(spec / np.sqrt(1 + (70 / np.maximum(f, 1e-6)) ** 6), len(x))
    a, r = int(SR * 0.004), int(SR * fade)
    x[:a] *= np.linspace(0, 1, a)
    x[-r:] *= np.linspace(1, 0, r) ** 1.5
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(np.round(x * 32767).astype("<i2").tobytes())
    at = np.argmax(np.abs(x)) / SR
    print(f"{name:10s} {len(x) / SR:.2f} s, loudest at {at:.2f} s  <- {file} @ {start}")
