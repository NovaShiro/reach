"""Steel meeting steel, for blows on a guard: python3 tools/audio/clang.py. Modelled (the ringing partials of a struck bar) over the body of the game's own hits."""
import os, subprocess, numpy as np
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/../..')
SR = 44100
def take(p):
    return np.frombuffer(subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', p, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2)
for n in range(1, 5):
    r = np.random.default_rng(40 + n); L = int(SR * .85); t = np.arange(L) / SR; o = np.zeros((L, 2))
    for off, g in ((0, 1.0), (.021 + .01 * r.random(), .5)): # it strikes, and slips a hair further along the edge
        base = r.uniform(620, 860) * (1 if off == 0 else 1.19); i = int(off * SR)
        for k, q in enumerate((1, 1.51, 2.32, 2.97, 3.87, 5.13, 6.79, 8.4)):
            f = base * q * r.uniform(.985, 1.015); a = g * (.55, .5, 1, .7, .8, .5, .34, .2)[k]; d = .20 / (1 + k * .32) * r.uniform(.8, 1.3)
            for c in (0, 1): o[i:, c] += a * np.exp(-t[:L - i] / d) * np.sin(2 * np.pi * f * (1 + c * .0016) * t[:L - i] + r.uniform(0, 6.28))
        z = np.diff(r.normal(0, 1, L - i + 1)); o[i:] += (g * 1.5 * z * np.exp(-t[:L - i] / .006))[:, None] # the bite
    o /= abs(o).max(); b = take(f'assets/audio/sfx_hit_{n}.ogg')[:L]; o *= .5; o[:len(b)] += b * .75
    o *= np.minimum(1, (t[-1] - t) / .12)[:, None]; o = np.tanh(o * 1.25); o *= .84 / abs(o).max()
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', f'assets/audio/sfx_block_{n}.ogg'], input=o.astype(np.float32).tobytes(), check=True)
