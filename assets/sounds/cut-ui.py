#!/usr/bin/env python3
"""Cut the recordings in UI/ into the shell's announcement sounds in
criticality/: toasts, notifications, the annunciator's pings and horn, and
the battery's.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 cut-ui.py

A cut is  name: (file, from, length, peak)  and, optionally, a dict:
    repeat  (times, every): the cut that many times, `every` seconds apart
    pad     seconds to pad it out to with silence (a loop's length)
`length` None keeps it to the end. Each is trimmed of silence at its ends.

To go back to the sounds these replace:  git checkout -- criticality/
"""
import os
import wave
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "UI")
OUT = os.path.join(HERE, "criticality")
SR = 48000

INSPECT_A = "657945__lilmati__scifi-inspect-sound-ui-or-in-game-notification-01.wav"   # one steady tone, 1.2 kHz
INSPECT_B = "702805__lilmati__futuristic-inspect-sound-ui-or-in-game-notification.wav"  # two light tones
SELECT = "784485__quienley__select-sound-user-interface.wav"                            # bright, rising
CANCEL = "784484__quienley__cancelation-sound-user-interface.wav"                       # harsh, falling
HT_CANCEL = "419494__plasterbrain__high-tech-ui-cancel.flac"                            # mid, up and back down
UNDO = "843083__hotpin7__ui-undo-sound-effect.wav"                                      # short, falling
BEEP_UP = "388046__paep3nguin__beep_up.wav"                                             # two rising notes
UPGRADE = "729216__techspiredminds__upgradeselect-ui.wav"                               # a firm 525 Hz beep
MAXMIN = "211991__qubodup__max-min-gui.flac"                                            # a swell, then its reverse
BUZZ = "UI_2.wav"                                                                       # a low half-second buzz
R1 = "UI_1_credit-Rescopic-Sound.mp3"
R2 = "UI_2-credit-Rescopic-Sound.mp3"                                                   # three quick pulses
R4 = "UI_4-credit-Rescopic-Sound.mp3"

CUTS = {
    # toasts: lightest for information, harshest for an error
    "toast-info": (INSPECT_B, 0, 0.32, 0.22),
    "toast-ok": (SELECT, 0, 0.36, 0.24),
    "toast-warn": (HT_CANCEL, 0, 0.46, 0.30),
    "toast-error": (CANCEL, 0, 0.30, 0.30),
    # notifications: a clear single tone in, a small fall out
    "notify": (INSPECT_A, 0, 0.45, 0.28),
    "dismiss": (UNDO, 0, None, 0.18),
    # the annunciator's pings: a warning, acknowledge, reset
    "advisory": (BEEP_UP, 0, None, 0.34),
    "ack": (R1, 0, 0.22, 0.30),
    "reset": (R4, 0, 0.26, 0.30),
    # its horn: two firm beeps on each flash of the lamps (1.04 s a cycle)
    "alarm": (UPGRADE, 0, 0.2, 0.42, {"repeat": (2, 0.26), "pad": 1.04}),
    # the battery
    "charger-in": (MAXMIN, 0.62, 0.68, 0.24),
    "charger-out": (MAXMIN, 2.22, 0.62, 0.24),
    "battery-low": (R2, 0, None, 0.30),
    "battery-critical": (BUZZ, 0, None, 0.42, {"repeat": (2, 0.6)}),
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


for name, (file, start, length, peak, *more) in CUTS.items():
    edits = more[0] if more else {}
    x, sr = sf.read(os.path.join(SRC, file), always_2d=True)
    x = x.mean(axis=1)[int(start * sr):int((start + length) * sr) if length else None]
    x = resample(x, sr)
    loud = np.nonzero(np.abs(x) > np.max(np.abs(x)) * 0.01)[0]
    x = x[max(0, loud[0] - 48):loud[-1] + 1]
    a, r = min(96, len(x) // 4), min(int(SR * 0.04), len(x) // 3)
    x[:a] *= np.linspace(0, 1, a)
    x[-r:] *= np.linspace(1, 0, r)
    if "repeat" in edits:
        times, every = edits["repeat"]
        y = np.zeros(int(SR * every) * (times - 1) + len(x))
        for i in range(times):
            y[int(SR * every) * i:int(SR * every) * i + len(x)] += x
        x = y
    if "pad" in edits and len(x) < SR * edits["pad"]:
        x = np.concatenate([x, np.zeros(int(SR * edits["pad"]) - len(x))])
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(np.round(x * 32767).astype("<i2").tobytes())
    print(f"{name:17s} {len(x) / SR:.2f} s  <- {file}")
