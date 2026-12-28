"""The Deep Lantern: sailors follow it down because it looks like a window with someone home. There is someone home."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 1.9, 0)); bell = B.joint('head', root, (0, 1.9, 0)); jaw = B.joint('jaw', bell, (0, 1.72, .30)); R = np.random.default_rng(9)
# the bell: a skull grown into glass
B.bone = bell; B.ell((0, 2.28, -.02), (.92, .72, .90), k=.08, mat=SKIN, tex=1); B.ell((0, 1.60, .0), (.74, .42, .74), k=.05, op=1, mat=FLESH, tex=1)
for i in range(16): a = i / 16 * 2 * math.pi; s, c = math.sin(a), math.cos(a); B.curve([(s * .12, 3.02, c * .12), (s * .62, 2.80, c * .60), (s * .95, 2.30, c * .93), (s * .90, 1.86, c * .88)], lambda u: .040 + .030 * u, 16, k=.03, mat=C1 if i % 2 else SKIN, tex=5); B.curve([(s * .90, 1.92, c * .88), (s * 1.02, 1.80, c * 1.0), (s * 1.02, 1.62 + .10 * (c > .6), c * 1.0)], horn(.060, .7), 8, mat=C1, tex=5)
for i in range(9): a = (i - 4) / 4 * 1.5; spike(B, (math.sin(a) * .62, 2.45 + math.cos(a) * .52, -.12), (math.sin(a), math.cos(a) * 1.1, -.35), .62 + .2 * (i % 2), .075)
for e in (-1, 1):
    B.ell((e * .36, 2.18, .72), (.235, .155, .24), (0, e * .35, e * .38), op=1, k=.04, mat=TAR, tex=0); B.ell((e * .36, 2.16, .66), (.125, .070, .12), (0, e * .35, e * .38), mat=EYE, tex=0, k=.004); B.ell((e * .72, 2.36, .46), (.10, .065, .11), (0, e * .9, e * .4), op=1, k=.03, mat=TAR, tex=0); B.ell((e * .71, 2.355, .44), (.055, .032, .06), (0, e * .9, e * .4), mat=EYE, tex=0, k=.004)
    B.curve([(e * .05, 2.16, .94), (e * .34, 2.38, .92), (e * .78, 2.56, .60)], lambda u: .055 - .02 * u, 10, k=.05, mat=C1, tex=1); [spike(B, lerp(V(e * .08, 2.20, .94), V(e * .74, 2.56, .62), z / 5), (e * .35, 1, .35), .20 + .05 * (z % 2), .042, mat=BONE, tex=2) for z in range(6)]; B.ell((e * .075, 1.98, .92), (.042, .075, .06), (0, 0, e * .3), op=1, k=.015, mat=TAR, tex=0)
    B.curve([(e * .66, 2.66, .20), (e * 1.12, 2.92, .0), (e * 1.40, 2.80, .32), (e * 1.34, 2.62, .78)], horn(.15, .85), 20, mat=HORN, tex=2, k=.03)
B.curve([(-.78, 1.88, .42), (-.44, 1.80, .80), (0, 1.78, .92), (.44, 1.80, .80), (.78, 1.88, .42)], lambda u: .075, 20, k=.06, mat=C1, tex=1)
for i in range(15): x = (i - 7) / 7; l = .46 * (1.15 - .55 * abs(x)) * (1.2 if i % 2 else .75); p = V(.72 * x, 1.80 + .06 * x * x, .92 - .46 * x * x); B.curve([p, p + V(0, -l * .55, .05), p + V(-.03 * x, -l, -.02)], horn(.044, .6), 7, mat=TOOTH, tex=7)
# the lantern in its throat: an iron cage, a cold light, and the last crew
B.ell((0, 1.42, .05), (.235, .27, .235), mat=GLOW, tex=0, k=.004)
for i in range(10): a = i / 10 * 2 * math.pi; s, c = math.sin(a), math.cos(a); B.curve([(s * .20, 1.80, .05 + c * .20), (s * .38, 1.50, .05 + c * .38), (s * .34, 1.12, .05 + c * .34), (s * .10, .90, .05 + c * .10)], lambda u: .026, 12, mat=IRON, tex=4, k=.006)
for y, r in ((1.74, .30), (1.40, .39), (1.10, .33)): B.tor((0, y, .05), r, .028, (0, 1, 0), 1.3)
for i in range(4): a = .5 + i * 1.5; p = V(math.sin(a) * .30, 1.22 + .10 * (i % 2), .05 + math.cos(a) * .30); q = .10; B.ell(p, (q, q * 1.15, q), mat=BONE, tex=3); n = U(V(math.sin(a), 0, math.cos(a))); X, Y, Z = basis(n); [B.ell(p + X * z * q * .4 + Z * q * .85, (q * .28,) * 3, op=1, k=.008, mat=TAR, tex=0) for z in (-1, 1)]
spike(B, (0, .96, .05), (0, -1, 0), .34, .07, mat=IRON, tex=4)
# arms: ropes of muscle hung with hooks, and hands at the end of the longest
TJ = []
for i in range(14):
    a = .62 + i / 13 * (2 * math.pi - 1.24); s, c = math.sin(a), math.cos(a); l = 1.55 - .25 * (i % 3); r = .72; j = B.joint(f't{i}', bell, (s * r, 1.75, c * r)); j2 = B.joint(f'u{i}', j, (s * r * 1.25, 1.75 - l * .5, c * r * 1.25)); q = .12 * math.sin(i * 2.3)
    P = B.curve([(s * r, 1.85, c * r), (s * (r + .28), 1.75 - l * .28, c * (r + .28)), (s * (r + .10) + q, 1.75 - l * .60, c * (r + .10)), (s * (r + .34) + q, 1.75 - l * .88, c * (r + .34)), (s * (r + .52) + q, 1.75 - l * 1.0 + .12, c * (r + .52))], lambda u: .085 * (1 - u) ** .6 + .018, 24, bones=lambda u: j if u < .45 else j2, mat=SKIN if i % 2 else C1, tex=5)
    for k in range(3, 24, 3): spike(B, P[k], V(s, -.3, c) * (1 if k % 2 else -1), .13, .026, mat=HORN, tex=0, bone=j if k < 11 else j2, seg=5)
    if i % 3 == 0: hand(B, P[24] - V(0, .02, 0), V(s, -.2, c), 1, .62, j2, [j2] * 5, curl=.7)
for i in range(9): a = i * .7; rag(B, (math.sin(a) * .40, 1.80, math.cos(a) * .40), (math.sin(a) * .52, .45 + .3 * R.random(), math.cos(a) * .52), .20, 3, (math.cos(a), 0, -math.sin(a)), LEAF, .012, bone=root, seed=i, flare=.8, wave=.12)
if __name__ == '__main__': make(B, 'deeplantern', {SKIN: ('#101c2e', '#03060c', '#4c6c90', .85, None, 0), C1: ('#1c3050', '#060c18', '#6484a8', .85, None, 0), LEAF: ('#3c3c5c', '#0e0e1c', '#8c8cb4', .4, None, 0)}, (0, 1.5, .2), 1.6, {SKIN: (5, .045, 1), C1: (5, .045, 1)}, sway=lambda v, m: np.where(m == LEAF, 1.2, 0))
