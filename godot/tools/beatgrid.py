# Beat grid for each pack song: BPM and the time of the first downbeat (seconds).
# Usage: python3 -I beatgrid.py <dir>   -> prints JSON {filename: {"bpm": x, "t0": s, "len": s}}
import sys, os, re, json, subprocess
import numpy as np
SR = 11025; HOP = 128; FPS = SR / HOP
def load(p):
    raw = subprocess.run(["ffmpeg", "-v", "quiet", "-i", p, "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768.0
def onset(x, lo):
    k = int(SR / 150)
    low = np.convolve(x, np.ones(k) / k, mode="same")
    sig = low if lo else x - low
    n = len(sig) // HOP
    e = np.sqrt((sig[:n * HOP].reshape(n, HOP) ** 2).mean(1))
    o = np.maximum(0, np.diff(np.log1p(e * 200), prepend=0))
    return o - o.mean()
def coherence(o, bpm):
    per = FPS * 60.0 / bpm
    ph = (np.arange(len(o)) % per) / per * 2 * np.pi
    z = (o * np.exp(1j * ph)).sum()
    return abs(z), (np.angle(z) % (2 * np.pi)) / (2 * np.pi) * per / FPS
def main():
    out = {}
    d = sys.argv[1]
    for f in sorted(os.listdir(d)):
        if not f.lower().endswith(".ogg"): continue
        x = load(os.path.join(d, f))
        m = re.search(r"(\d{2,3})\s*BPM", f, re.I); nb = float(m.group(1)) if m else 100.0
        ol = onset(x, True); oa = ol + 0.5 * onset(x, False)
        # trust the label unless the beat is strong and clearly says otherwise (within 0.3 BPM)
        cand = max(np.arange(nb - 0.3, nb + 0.31, 0.05), key=lambda b: coherence(oa, b)[0])
        best = float(cand) if coherence(oa, cand)[0] > 150 else nb
        head = int(60 * FPS)  # the first minute: the part a DJ set plays
        _, beat_t = coherence(oa[:head], best)
        beat = 60.0 / best; bar = 4 * beat
        scores = []
        for k in range(4):
            fr = (np.arange(beat_t + k * beat, 60.0, bar) * FPS).astype(int)
            scores.append(float(ol[fr[fr < len(ol)]].sum()))
        t0 = (beat_t + int(np.argmax(scores)) * beat) % bar
        out[f] = {"bpm": round(best, 2), "t0": round(float(t0), 3), "len": round(len(x) / SR, 1)}
        print(f, out[f], file=sys.stderr)
    print(json.dumps(out, indent=1, ensure_ascii=False))
if __name__ == "__main__":
    main()
