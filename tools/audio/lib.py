"""Recorded instruments, rooms and mixing for make_audio.py. Recordings: Versilian VCSL and VSCO 2 CE, both CC0 (public domain)."""
import numpy as np, subprocess, os, re, glob, zlib, pickle
from scipy.signal import fftconvolve, butter, sosfilt, sosfiltfilt
SR = 44100
SMP = os.environ.get('SAMPLES', os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../build/samples'))
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/audio')
PC = {'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'A#': 10, 'B': 11}
_raw = {}
def rng(name): return np.random.default_rng(zlib.crc32(str(name).encode()))
def raw(path, sec=14.0):
    """A recording as stereo float at 44.1 kHz, silence before the sound cut away."""
    if path not in _raw:
        b = subprocess.run(['ffmpeg', '-v', 'error', '-t', str(sec), '-i', path, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True, check=True).stdout
        x = np.frombuffer(b, '<f4').reshape(-1, 2).astype(np.float64); a = np.abs(x).max(1); p = a.max() or 1
        x = x[max(0, int(np.argmax(a > p * .02)) - 90):]; _raw[path] = x / p
    return _raw[path]
def find(pat, root='*'):
    """Recordings whose path holds every word of pat (words starting with ! must not appear)."""
    global _all
    try: _all
    except NameError: _all = sorted(glob.glob(SMP + '/*/**/*.wav', recursive=True))
    w = pat.split(); r = [p for p in _all if all((x[1:] not in p) if x[0] == '!' else x in p for x in w)]
    assert r, 'no recording: ' + pat
    return r
def pitch(x, near):
    """Where the recording really sounds, in midi, within an octave or two of near (same note name)."""
    m = x.mean(1); s = m[int(.12 * SR):int(.12 * SR) + 32768]
    if len(s) < 16384: s = m[:32768]
    s = s * np.hanning(len(s)); F = np.abs(np.fft.rfft(s, 1 << 18)); fr = SR / (1 << 18); best = (-1, near)
    for o in (-24, -12, 0, 12, 24):
        for c in np.arange(-.6, .61, .05):
            f = 440 * 2 ** ((near + o + c - 69) / 12); e = 0
            if f < 24 or f > 5000: continue
            for k in range(1, 9): i = int(f * k / fr); e += F[i - 2:i + 3].max() / k ** .35 if i + 3 < len(F) else 0
            odd = sum(F[int(f * k / fr) - 2:int(f * k / fr) + 3].max() for k in (1, 3, 5) if f * k / fr + 3 < len(F))
            v = e * .4 + odd
            if v > best[0]: best = (v, near + o + c)
    return best[1]
class Inst:
    """A playable instrument made of recordings: Inst('Dan Tranh/Normal _ff_')"""
    def __init__(s, pat, octave=None):
        s.z = {}; s.n = 0; s.key = pat
        for p in find(pat):
            g = re.search(r'(?:^|_)([A-G]#?)(-?\d)(?:_|$)', os.path.basename(p)[:-4])
            if g: s.z.setdefault(PC[g[1]] + 12 * int(g[2]) + 12, []).append(p)
        cache = os.path.join(SMP, 'tune.%08x.pkl' % zlib.crc32(pat.encode()))
        try: s.tune = pickle.load(open(cache, 'rb'))
        except Exception:
            t = {k: pitch(raw(v[0]), k) for k, v in s.z.items()}; off = [round((t[k] - k) / 12) * 12 for k in t]; o = max(set(off), key=off.count)
            s.tune = {}
            for k in t:
                d = t[k] - k - round((t[k] - k) / 12) * 12; s.tune[k] = k + o + (d if abs(d) < .5 else 0)
            s.off = o; pickle.dump(s.tune, open(cache, 'wb'))
    def note(s, m, dur=None, v=1.0, rel=.25, att=0.0):
        k = min(s.tune, key=lambda q: abs(s.tune[q] - m)); L = s.z[k]; s.n += 1; x = raw(L[s.n % len(L)]); r = 2 ** ((m - s.tune[k]) / 12)
        n = int(len(x) / r); need = int((dur + rel) * SR) if dur else n
        if need > n and len(x) > 2.5 * SR: # long notes: the body of the recording is joined to itself
            a, b, f = int(len(x) * .3), int(len(x) * .8), int(.35 * SR); w = np.linspace(0, 1, f)[:, None]; y = x[:b]
            while len(y) / r < need: y = np.concatenate([y[:-f], y[-f:] * np.cos(w * np.pi / 2) + x[a:a + f] * np.sin(w * np.pi / 2), x[a + f:b]])
            x = y; n = int(len(x) / r)
        y = play(x, r, min(n, need)); 
        if dur: q = min(int(rel * SR), len(y)); y[-q:] *= np.linspace(1, 0, q)[:, None] ** 1.5
        if att: q = min(int(att * SR), len(y)); y[:q] *= (np.sin(np.linspace(0, np.pi / 2, q)) ** 2)[:, None]
        return y * v
def play(x, rate, n=None):
    n = n or int(len(x) / rate); t = np.arange(n) * rate; t = t[t < len(x) - 1]
    return np.stack([np.interp(t, np.arange(len(x)), x[:, c]) for c in (0, 1)], 1)
def filt(x, lo=None, hi=None, order=2):
    if lo: x = sosfilt(butter(order, lo, 'high', fs=SR, output='sos'), x, axis=0)
    if hi: x = sosfilt(butter(order, min(hi, SR * .45), 'low', fs=SR, output='sos'), x, axis=0)
    return x
def fade(x, a=0.0, b=.05):
    x = x.copy(); n = min(int(a * SR), len(x)); m = min(int(b * SR), len(x))
    if n: x[:n] *= np.linspace(0, 1, n)[:, None] ** 1.5
    if m: x[-m:] *= np.linspace(1, 0, m)[:, None] ** 1.5
    return x
def room(name, sec=2.6, bright=5200, dark=1500, pre=.018):
    """A wooden hall: a few early echoes, then a tail that gets duller as it dies."""
    r = rng('room' + name); n = int(sec * SR); t = np.arange(n) / SR; k = 6.9 / sec; o = np.zeros((n, 2))
    a = filt(r.standard_normal((n, 2)), 180, bright); b = filt(r.standard_normal((n, 2)), 120, dark)
    o += a * np.exp(-t * k * 1.9)[:, None] * .55 + b * np.exp(-t * k)[:, None]; o *= np.minimum(1, t / .03)[:, None]
    for i in range(9): j = int((.009 + .008 * i + r.uniform(0, .006)) * SR); o[j, i % 2] += (9 - i) * .9 * r.choice([-1, 1])
    o = np.concatenate([np.zeros((int(pre * SR), 2)), o]); return o / np.sqrt((o ** 2).sum(0))
class Mix:
    def __init__(s, sec, loop=False): s.len = int(sec * SR); s.loop = loop; s.b = np.zeros((s.len, 2)); s.w = np.zeros((s.len, 2))
    def add(s, x, at=0.0, g=1.0, pan=0.0, wet=.25):
        if x.ndim == 1: x = np.stack([x, x], 1)
        x = x * g * np.array([min(1, 1 - pan), min(1, 1 + pan)]); i = int(round(at * SR))
        if s.loop:
            i %= s.len
            while len(x):
                m = min(len(x), s.len - i); s.b[i:i + m] += x[:m]; s.w[i:i + m] += x[:m] * wet; x = x[m:]; i = 0
        elif i < s.len:
            i = max(i, 0); m = min(len(x), s.len - i); s.b[i:i + m] += x[:m]; s.w[i:i + m] += x[:m] * wet
    def render(s, ir):
        if s.loop: y = np.fft.irfft(np.fft.rfft(s.w, axis=0) * np.fft.rfft(np.concatenate([ir, np.zeros((max(0, s.len - len(ir)), 2))])[:s.len], axis=0), s.len, axis=0)
        else: y = np.stack([fftconvolve(s.w[:, c], ir[:, c])[:s.len] for c in (0, 1)], 1)
        return s.b + y
def loud(x):
    """Loudness as an ear hears it (short windows, bass counted less)."""
    y = filt(x, 90); w = int(.4 * SR)
    if len(y) < w: y = np.concatenate([y, np.zeros((w - len(y), 2))])
    c = np.cumsum(np.concatenate([[0], (y ** 2).sum(1)])); e = (c[w:] - c[:-w])[::w // 4] / w + 1e-12; return 10 * np.log10(np.sort(e)[-max(1, len(e) // 3):].mean()) - .7
def write(name, x, db, peak=.89, q=5):
    x = x * 10 ** ((db - loud(x)) / 20); a = np.abs(x); k = .7 * peak
    x = np.where(a > k, np.sign(x) * (k + (peak - k) * np.tanh((a - k) / (peak - k))), x) # only the tallest peaks are rounded
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', str(q), f'{OUT}/{name}.ogg'], input=x.astype('<f4').tobytes(), check=True)
