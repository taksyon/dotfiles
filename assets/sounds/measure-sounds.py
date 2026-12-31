#!/usr/bin/env python3
# assets/sounds/measure-sounds.py
"""What each sound in a folder measures as, for SOUNDS.md beside this file:

    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.numpy p.soundfile p.scipy])' -c python3 measure-sounds.py criticality /tmp/sounds.json

It prints a line a sound and writes the same as JSON. Per sound: how long
it sounds (over -40 dB of its peak), the loudest 300 ms in dBFS, how long
it takes to reach its peak and where in the sound that is, the share of it
within 20 dB of the peak (a held sound is near 1, a click with a tail near
0.2), separate hits, the centre of its spectrum over all and in its first
and last third (a sweep up or down), how like noise it is (flatness), the
shares under 200 Hz and over 4 kHz, the share of frames with one clear
pitch and the steady pitches in order (a melody), and how much its level
flutters between 8 and 80 Hz (a motor, a ratchet, a buzz).
"""
import sys, json, os, numpy as np, soundfile as sf
from scipy import signal

def feats(path):
    x, sr = sf.read(path, always_2d=True)
    stereo = x.shape[1] > 1
    width = 0.0
    if stereo:
        m, s = x.mean(1), (x[:, 0] - x[:, 1]) / 2
        width = float(np.sqrt((s**2).mean()) / (np.sqrt((m**2).mean()) + 1e-12))
    x = x.mean(1)
    n = len(x); dur = n / sr
    peak = float(np.abs(x).max()) + 1e-12
    rms = float(np.sqrt((x**2).mean())) + 1e-12
    # envelope, 5 ms hops
    hop = int(sr * 0.005); win = int(sr * 0.010)
    env = np.array([np.sqrt((x[i:i+win]**2).mean()) for i in range(0, max(1, n - win), hop)]) + 1e-9
    envdb = 20 * np.log10(env / env.max())
    live = np.where(envdb > -40)[0]
    start, end = (live[0], live[-1]) if len(live) else (0, len(env) - 1)
    span = max(1, end - start)
    pk = int(env.argmax())
    attack = (pk - start) * 0.005
    peak_at = (pk - start) / span
    above20 = float((envdb[start:end+1] > -20).mean())
    above10 = float((envdb[start:end+1] > -10).mean())
    # loudest 300 ms
    w = int(sr * 0.3)
    if n > w:
        c = np.cumsum(np.insert(x**2, 0, 0)); loud = float(np.sqrt(((c[w:] - c[:-w]) / w).max()))
    else:
        loud = rms
    # onsets: rises of the envelope
    sm = signal.medfilt(envdb, 5)
    peaks, _ = signal.find_peaks(sm, prominence=9, distance=8, height=-26)
    # spectrum
    f, t, Z = signal.stft(x, sr, nperseg=2048, noverlap=1536)
    P = np.abs(Z)**2
    tot = P.sum(0) + 1e-12
    keep = tot > tot.max() * 1e-3
    cent_t = (f[:, None] * P).sum(0) / tot
    Pm = P[:, keep].mean(1) if keep.any() else P.mean(1)
    cent = float((f * Pm).sum() / Pm.sum())
    k = np.where(keep)[0]
    third = max(1, len(k) // 3)
    c0 = float(np.average(cent_t[k[:third]], weights=tot[k[:third]])) if len(k) else cent
    c1 = float(np.average(cent_t[k[-third:]], weights=tot[k[-third:]])) if len(k) else cent
    flat = float(np.exp(np.log(Pm[1:] + 1e-18).mean()) / (Pm[1:].mean() + 1e-18))
    low = float(Pm[f < 200].sum() / Pm.sum()); mid = float(Pm[(f >= 200) & (f < 2000)].sum() / Pm.sum()); high = float(Pm[f >= 4000].sum() / Pm.sum())
    # pitch per frame: the strongest bin, where it stands clear of the rest
    notes = []
    for j in k:
        col = P[:, j]; b = int(col[2:].argmax()) + 2
        share = col[max(0, b-2):b+3].sum() / col.sum()
        if share > 0.35 and f[b] > 60:
            notes.append(float(f[b]))
        else:
            notes.append(0.0)
    tonal = float(np.mean([1 if v else 0 for v in notes])) if notes else 0.0
    # distinct steady pitches (runs of 3+ frames within a semitone)
    runs, cur, cnt = [], 0.0, 0
    for v in notes + [0.0]:
        if v and cur and abs(np.log2(v / cur)) < 1/12:
            cnt += 1
        else:
            if cur and cnt >= 3: runs.append(cur)
            cur, cnt = v, 1 if v else 0
    pitches = []
    for r in runs:
        if not pitches or abs(np.log2(r / pitches[-1])) >= 1/12: pitches.append(round(r))
    dom = float(f[int(Pm[2:].argmax()) + 2])
    # tremor: how much the envelope flutters at 8..80 Hz (a motor, a buzz)
    seg = env[start:end+1]
    trem, trem_hz = 0.0, 0.0
    if len(seg) > 40:
        d = seg / (signal.medfilt(seg, 21) + 1e-9) - 1
        F = np.abs(np.fft.rfft(d * np.hanning(len(d)))); fr = np.fft.rfftfreq(len(d), 0.005)
        band = (fr >= 8) & (fr <= 80)
        if band.any():
            i = int(F[band].argmax()); trem_hz = float(fr[band][i]); trem = float(F[band][i] / (len(d) / 4))
    return dict(dur=round(dur, 3), sounding=round(span * 0.005, 3), peak_db=round(20*np.log10(peak), 1), rms_db=round(20*np.log10(rms), 1),
                loud_db=round(20*np.log10(loud + 1e-12), 1), attack_ms=round(attack * 1000), peak_at=round(float(peak_at), 2),
                above20=round(above20, 2), above10=round(above10, 2), onsets=int(len(peaks)), centroid=round(cent), c_start=round(c0), c_end=round(c1),
                flat=round(flat, 3), low=round(low, 2), mid=round(mid, 2), high=round(high, 2), tonal=round(tonal, 2), pitches=pitches[:12], dom=round(dom),
                trem=round(trem, 2), trem_hz=round(trem_hz), width=round(width, 2), sr=sr)

d = sys.argv[1]
out = {}
for n in sorted(os.listdir(d)):
    if n.endswith(".wav"):
        out[n[:-4]] = feats(os.path.join(d, n))
json.dump(out, open(sys.argv[2], "w"), indent=1)
for k, v in out.items():
    print("%-20s %5.2fs loud%6.1f att%4d pk@%.2f a20 %.2f on%2d cen%5d %5d>%5d flat%.3f lo%.2f hi%.2f ton%.2f trem%.2f@%2d p%s" % (
        k, v["sounding"], v["loud_db"], v["attack_ms"], v["peak_at"], v["above20"], v["onsets"], v["centroid"], v["c_start"], v["c_end"], v["flat"], v["low"], v["high"], v["tonal"], v["trem"], v["trem_hz"], v["pitches"][:6]))
