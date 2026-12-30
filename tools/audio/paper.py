"""The sounds of the Page Eater's page, made from nothing but noise: sfx_paper (it stretches and creaks), sfx_rip (it is torn out), sfx_chew (it is eaten)."""
import sys, numpy as np
from lib import *
SR = 44100
def crackle(n, r, dens, lo, hi, sharp=.0009): # a thousand small fibres giving way. dens(u): how many a second
    x = np.zeros(int(n * SR)); t = 0.0
    while True:
        t += r.exponential(1 / max(5, dens(t / n)))
        if t >= n - .02: break
        k = int(sharp * SR * r.uniform(.5, 5)); g = r.normal(size=k) * np.exp(-np.linspace(0, 5, k)); x[int(t * SR):int(t * SR) + k] += g * r.uniform(.15, 1) ** 2
    return filt(x, lo, hi)
def hiss(n, r, env, lo, hi):
    u = np.linspace(0, 1, int(n * SR)); w = filt(r.normal(size=len(u)), lo, hi); m = filt(np.abs(r.normal(size=len(u))), None, 42); return w * env(u) * (.35 + .65 * m / m.max())
def norm(x): return x / (np.abs(x).max() + 1e-9)
def out(name, x, db): write(name, np.stack([x, np.roll(x, 190)], 1) if x.ndim == 1 else x, db)
for i in range(1, 3):
    r = rng('paper%d' % i); n = .85
    out('sfx_paper_%d' % i, norm(crackle(n, r, lambda u: 60 + 900 * np.sin(np.pi * min(1, u)) ** 2, 700, 7000)) * .8 + norm(hiss(n, r, lambda u: np.sin(np.pi * u) ** 2, 900, 5200)) * .35, -24)
r = rng('rip'); n = 1.05; e = lambda u: np.clip(u / .04, 0, 1) * np.where(u < .62, .55 + .75 * u, np.clip((1 - u) / .38, 0, 1) ** 1.6)
x = norm(crackle(n, r, lambda u: 500 + 5200 * u if u < .62 else 260, 1100, 11000)) * .8 + norm(hiss(n, r, e, 1300, 9500)) * .75 + norm(hiss(n, r, e, 180, 900)) * .55
out('sfx_rip', x, -17)
r = rng('chew'); n = .42; e = lambda u: np.exp(-u * 7) * np.clip(u / .02, 0, 1)
out('sfx_chew', norm(crackle(n, r, lambda u: 2400 * np.exp(-u * 5) + 20, 500, 5200, .0016)) * .8 + norm(hiss(n, r, e, 90, 420)) * .8, -19)
