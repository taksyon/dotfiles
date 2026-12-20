#!/usr/bin/env python3
# assets/sounds/pick-criticality.py
"""Cut the sounds picked from wav_industrial/ into criticality/, named for
the criticality-shell sounds they stand in for (sounds.directory in
shell.json points there; a file of the same name replaces a bundled sound).

Each pick is trimmed to where its sound starts, moved so its main hit lands
where the shell's animation ends, cut to length, and levelled: 48 kHz mono
16-bit WAV, which is what the shell reads.

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile])' -c python3 pick-criticality.py

A pick is  name: (file, shift, length, peak)
    shift   seconds: positive leaves that much silence before the sound,
            negative cuts that much off its start
    length  seconds kept (None: all of it), faded out at the end
    peak    0..1; the bundled sounds sit between 0.2 (a key) and 0.6 (a slam)
and, optionally, edits:
    pad       seconds to pad it out to with silence (a loop's length)
    highpass  Hz: what's below is taken out
    decay     seconds: it dies away at that rate from its start
    front     (from, length) in seconds: that piece of the same file first,
              run into the rest
"""
import os
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "wav_industrial")
OUT = os.path.join(HERE, "criticality")
SR = 48000
P = "mechanical_pack_vol_1/Singles/Single_Mechanical Pack Vol 1_"
Q = "mechanical_pack_vol_1/Seq/Sequence_Mechanical Pack Vol 1_"
C = "100-CC0-wood-metal-SFX/"
M = "mechanical/"
# the cyber packs, beside wav_industrial
K = "../wav_cyber/packsmithy-sfx-sampler/packsmithy-sfx-sampler/"
U = "../wav_cyber/UI_button_sfx_stereo/UI_button"
G = "../wav_cyber/ui_sci-fi_sfxs_confirm_pack_vol_1/UI Sci-Fi SFXs Confirm Pack Vol 1/PM_SD_UI_MAGIC_CONFIRM_"

if not os.path.isdir(SRC) or not os.path.isdir(os.path.join(HERE, "wav_cyber")):
    raise SystemExit("the source packs (wav_industrial/, wav_cyber/) aren't here: see README.md for how to put them back")

PICKS = {
    # keys and detents
    "key-down": ("typewriter.wav", 0, None, 0.22),
    "key-up": (P + "Clockwork Gear_Small_03.wav", 0, None, 0.10),
    "passkey": ("typewriter.wav", 0, None, 0.16),
    "tick": (K + "mobile-app-ui-keyboard.wav", 0, None, 0.14),
    "tab": (U + "14.wav", 0, None, 0.2),
    # toggles: one hit on metal, kept quiet
    "lever-on": (C + "metal_hit_01.ogg", 0, None, 0.26),
    "lever-off": (C + "metal_hit_01.ogg", 0, None, 0.26),
    # hold buttons: a mechanism winding for the second the hold takes
    "hold-charge": (Q + "Steampunk Mechanism Sequence_Start.wav", 0, 1.05, 0.3),
    "hold-fire": (C + "metal_close_01.ogg", 0, None, 0.45),
    "scram": (P + "Large Mechanical Press Hit and Pressure Release_01.wav", -0.2, 1.7, 0.55),
    # motion. The launcher (320 ms): a ratchet that arrives at 0.30 s
    "servo": (P + "Clockwork Wind Up_Engage_04.wav", 0, None, 0.3),
    # the dashboard dropping (340 ms): a ratchet letting go, held back so
    # its last and loudest catch lands at 0.34 s, as the plate does
    "drop": (P + "Misc Mechanical Device Lock_Open_02.wav", 0.10, None, 0.45),
    # the control panel and the level gauges: a lock's mechanism, opening
    # and locking. (The bar's popouts keep the shell's own crackle, and the
    # notification log, tool rack and on-screen keyboard open with it too.)
    "panel-out": (P + "Lock Mechanism_Open_01.wav", 0, None, 0.32),
    "panel-in": (P + "Lock Mechanism_Lock_02.wav", 0, None, 0.32),
    # anything drawn back in (210 ms): its second hit, the latch, at 0.21 s
    "drawer-in": ("lightclunk1.wav", 0, None, 0.34),
    # the dashboard going back up (320 ms): ratchets up, latches at 0.32 s
    "lift": (P + "Misc Mechanical Device Lock_Close_01.wav", -0.02, None, 0.36),
    "tray-out": (P + "Misc Mechanical Device Lock_Open_01.wav", 0, None, 0.3),
    "tray-in": (P + "Lock Mechanism_Lock_01.wav", 0, None, 0.26),
    # the lock's doors (630 ms): the slam, 0.59 s in, moved to 0.63 s
    "door-close": (P + "Heavy Wooden Door on Rails_Close_Short.wav", 0.04, None, 0.6),
    "door-open": (P + "Heavy Wooden Door on Rails_Open_Short.wav", 0, 1.1, 0.5),
    "auth-ok": (G + "1.wav", 0, None, 0.4),
    "auth-fail": (M + "buzzerr-01.flac", 0, None, 0.3),
    # the information layer, from the cyber packs: toasts, notifications,
    # the annunciator's sounders
    "toast-info": (U + "08.wav", 0, None, 0.24),
    "toast-ok": (K + "scifi-ui-confirm.wav", 0, 0.4, 0.26),
    "toast-warn": (K + "glitch-transitions-data-scramble.wav", 0, None, 0.3),
    "toast-error": (K + "mobile-app-ui-error.wav", 0, None, 0.36),
    "notify": (U + "05.wav", 0, None, 0.28),
    "dismiss": (U + "07.wav", 0, None, 0.2),
    "copy": (U + "12.wav", 0, None, 0.2),
    "tape-seek": (K + "glitch-transitions-digital-tear.wav", 0, 0.3, 0.26),
    "advisory": (K + "scifi-ui-beep.wav", 0, None, 0.34),
    # the horn loops on the lamps' flash (1.04 s a cycle): padded out to it
    "alarm": (K + "scifi-ui-alarm.wav", 0, None, 0.42, {"pad": 1.04}),
    # unlock, acknowledge and reset: the confirm pack
    "ack": (G + "2.wav", 0, None, 0.4),
    "reset": (G + "8.wav", 0, None, 0.38),
    # power
    "power-on": (Q + "Steampunk Mechanism Sequence_Finish .wav", 0, None, 0.36),
    # (the charger's two are made below: SYNTH)
    # tools
    "shutter": (M + "mechanical_clicks-04.flac", 0, 0.3, 0.42),
    "freeze": (P + "Clockwork Gear_Small_02.wav", 0, None, 0.22),
    "rod-in": (P + "Large Mechanical Press Hit_02.wav", -0.2, 0.9, 0.5),
    "rod-scram": (C + "metal_slam_01.ogg", 0, None, 0.58),
    "tape-play": (M + "mechanical_clicks-02.flac", 0, 0.45, 0.38),
    "tape-stop": ("squeakyclick1.wav", 0, None, 0.34),
}
# the buzzer three times
REPEATS = {"lockout": ("auth-fail", 3, 0.25)}


def load(path):
    x, sr = sf.read(os.path.join(SRC, path), always_2d=True)
    x = x.mean(axis=1)
    if sr != SR:
        # band-limited: through the spectrum, so 96 kHz comes down clean
        n = int(round(len(x) * SR / sr))
        spec = np.fft.rfft(x)
        out = np.zeros(n // 2 + 1, dtype=complex)
        k = min(len(spec), len(out))
        out[:k] = spec[:k]
        x = np.fft.irfft(out, n) * n / len(x)
    # from where it starts (3% of its loudest, over 5 ms) to where it ends
    win = int(SR * 0.005)
    env = np.sqrt(np.convolve(x**2, np.ones(win) / win, "same"))
    live = np.where(env > 0.03 * env.max())[0]
    a = max(0, live[0] - int(SR * 0.003))
    tail = np.where(env > 0.004 * env.max())[0][-1]
    return x[a : tail + 1]


def cut(x, shift, length, peak):
    if shift < 0:
        x = x[int(-shift * SR) :]
    elif shift > 0:
        x = np.concatenate([np.zeros(int(shift * SR)), x])
    if length:
        x = x[: int(length * SR)]
    x = x - x.mean()
    fin, fout = int(SR * (0.012 if shift < 0 else 0.002)), min(len(x) // 3, int(SR * (0.12 if length else 0.02)))
    lead = int(max(shift, 0) * SR)
    x[lead : lead + fin] *= np.linspace(0, 1, fin)
    x[-fout:] *= np.linspace(1, 0, fout)
    return x / np.abs(x).max() * peak


def write(name, x):
    sf.write(os.path.join(OUT, name + ".wav"), x, SR, subtype="PCM_16")
    print(f"{name:12} {len(x) / SR:5.2f} s")


# Sounds made here, not cut from a file: the charger going in and coming
# out, as a digital pair to go with the toasts. A tone swept up (in) or
# down (out) through steps like a counter's, a little crushed, and a short
# confirming note after it (in) or before it (out).
def _tone(freqs, seconds, bits=5, hold=6):
    n = int(seconds * SR)
    f = np.interp(np.arange(n), np.linspace(0, n - 1, len(freqs)), freqs)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR)
    x = 0.7 * x + 0.3 * np.sign(x)
    # crushed: held for a few samples at a time, on a few levels
    x = np.repeat(x[::hold], hold)[:n]
    x = np.round(x * 2**bits) / 2**bits
    edge = int(SR * 0.006)
    x[:edge] *= np.linspace(0, 1, edge)
    x[-edge:] *= np.linspace(1, 0, edge)
    return x


def _steps(notes, each):
    return np.concatenate([_tone([f, f], each) for f in notes])


def _join(*parts):
    return np.concatenate(parts)


def _gap(seconds):
    return np.zeros(int(seconds * SR))


def charger_in():
    x = _join(_steps([392, 494, 587, 784], 0.045), _gap(0.03), _tone([1175, 1175], 0.11))
    x[-int(SR * 0.08):] *= np.linspace(1, 0, int(SR * 0.08)) ** 2
    return x


def charger_out():
    x = _join(_tone([1175, 1175], 0.06), _gap(0.03), _steps([784, 587, 494, 392], 0.045), _tone([392, 196], 0.09))
    x[-int(SR * 0.07):] *= np.linspace(1, 0, int(SR * 0.07)) ** 2
    return x


#        name: (maker, peak)
SYNTH = {
    "charger-in": (charger_in, 0.3),
    "charger-out": (charger_out, 0.28),
}

os.makedirs(OUT, exist_ok=True)
# a pick taken out of the table goes from the directory too
for old in os.listdir(OUT):
    if old.endswith(".wav") and old[:-4] not in PICKS and old[:-4] not in REPEATS and old[:-4] not in SYNTH:
        os.remove(os.path.join(OUT, old))
made = {}
def render(pick):
    path, shift, length, peak, *more = pick
    edits = more[0] if more else {}
    x = load(path)
    if "highpass" in edits:
        spec = np.fft.rfft(x)
        f = np.maximum(np.fft.rfftfreq(len(x), 1 / SR), 1.0)
        x = np.fft.irfft(spec / (1 + (edits["highpass"] / f) ** 6), len(x))
    if "decay" in edits:
        start = int(max(-shift, 0) * SR)
        x[start:] *= np.exp(-np.arange(len(x) - start) / SR / edits["decay"])
    front = None
    if "front" in edits:
        a, n = int(edits["front"][0] * SR), int(edits["front"][1] * SR)
        front = x[a : a + n].copy()
    x = cut(x, shift, length, peak)
    if front is not None:
        # joined over 15 ms
        j = int(SR * 0.015)
        front[: int(SR * 0.002)] *= np.linspace(0, 1, int(SR * 0.002))
        front[-j:] *= np.linspace(1, 0, j)
        front = front / np.abs(front).max() * peak
        out = np.zeros(len(front) - j + len(x))
        out[: len(front)] += front
        # the click leads: what follows is under it
        out[len(front) - j :] += 0.55 * x
        x = out / np.abs(out).max() * peak
    if "pad" in edits:
        n = int(edits["pad"] * SR)
        x = np.concatenate([x, np.zeros(max(0, n - len(x)))])[:n]
    return x


for name, pick in PICKS.items():
    made[name] = render(pick)
    write(name, made[name])
for name, (maker, peak) in SYNTH.items():
    x = maker()
    write(name, x / np.abs(x).max() * peak)
for name, (of, times, every) in REPEATS.items():
    one = made[of]
    x = np.zeros(int((times - 1) * every * SR) + len(one))
    for i in range(times):
        at = int(i * every * SR)
        x[at : at + len(one)] += one
    write(name, x)
