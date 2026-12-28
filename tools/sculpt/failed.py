"""The Failed: they tried to raise him to heaven and stopped halfway. Half of him went. The other half noticed."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.12, -.10)); chest = B.joint('chest', waist, (0, 1.42, -.10)); neck = B.joint('neck', chest, (0, 1.98, .10)); head = B.joint('head', neck, (0, 2.10, .24)); jaw = B.joint('jaw', head, (0, 2.03, .28)); hal = B.joint('halo', chest, (0, 1.9, -.35)); R = np.random.default_rng(2)
B.bone = waist; B.ell((0, 1.10, -.10), (.22, .17, .17), k=.05); B.fib((0, 1.12, -.10), (0, 1.40, -.10), .15, .19, k=.06); B.bone = chest; B.ell((0, 1.66, -.06), (.32, .34, .24), (-.25, 0, 0), k=.06); B.ell((-.16, 1.84, -.10), (.26, .20, .22), k=.06)
for e in (-1, 1):
    for i in range(4): B.fib((e * .06, 1.72 + .05 * i, .16 - .02 * i), (e * .36, 1.80 + .05 * i, .0), .045, .06, .02, k=.014)
    for i in range(4): B.ell((e * .055, 1.14 + .085 * i, .05), (.055, .045, .045), k=.012, bone=waist)
    for i in range(3): B.fib((e * (.14 + .03 * i), 1.15, -.12), (e * (.32 - .01 * i), 1.62, -.12 - .05 * i), .04, .07, .03, k=.014)
# the seam: heaven on one side, meat on the other, sewn with gold
S1 = [(.02, 2.0, .16), (.10, 1.80, .20), (-.02, 1.58, .22), (.08, 1.36, .12), (.0, 1.14, .08)]; P = B.curve(S1, lambda u: .035, 22, op=1, k=.014, mat=FLESH, tex=1); B.curve([V(*p) - V(0, 0, .035) for p in S1], lambda u: .026, 22, k=.01, mat=GLOW, tex=0)
for i in range(1, 22, 2): p = P[i]; B.curve([p + V(-.055, .012, .0), p + V(0, 0, .035), p + V(.055, -.012, .0)], lambda u: .0085, 5, mat=GOLD, tex=0, k=.004)
for i in range(7): B.curve([(.24, 1.80 - .07 * i, .10), (.20, 1.79 - .07 * i, .19), (.10, 1.76 - .07 * i, .23)], horn(.020, .5), 7, mat=BONE, tex=3, k=.01)
# a second one growing out of his side, still calling
c = V(.30, 1.36, .10); B.fib((.12, 1.30, .0), c, .10, .085, k=.04, bone=waist); B.ell(c + V(.05, .03, .04), (.095, .12, .10), (0, .6, -.3), k=.03, bone=waist); n = U((.6, .1, .8)); X, Y, Z = basis(n); f = c + V(.05, .03, .04) + n * .085
for s in (-1, 1): B.ell(f + X * s * .036 + Y * .025, (.020, .015, .03), op=1, k=.008, mat=TAR, tex=0, bone=waist)
B.ell(f - Y * .045, (.026, .038, .04), op=1, k=.01, mat=TAR, tex=0, bone=waist); w = c + V(.24, .12, .20); B.fib(c + V(.04, -.06, 0), w, .035, .024, bone=waist, k=.02); [B.curve([w, w + V(.02 * (j - 1.5), .06, .05), w + V(.05 * (j - 1.5), .06, .11)], horn(.013, .5), 5, bone=waist, k=.008) for j in range(4)]
# the head: a porcelain saint cracked away from what screams beneath it
B.bone = neck; B.fib((0, 1.92, .04), (0, 2.10, .20), .095, .08, k=.04)
for i in range(4): B.fib((-.10 + .065 * i, 1.94, .10), (-.05 + .035 * i, 2.08, .22), .022, .018, k=.01)
skull(B, (0, 2.18, .26), (0, -.12, 1), .74, head, jaw, snout=.26, w=1.0, eyes=((.112, .035, .20, 1.25),), fang=.85, gape=.55, brow=1.0, mat=FLESH, tex=1, teeth=7, crown=False)
B.bone = head; M = V(-.01, 2.19, .28); hole = lambda u, v, x, y, a, b: ((u - x) / a) ** 2 + ((v - y) / b) ** 2 < 1
shell(B, M, (.165, .235, .235), lambda u, v: u < .16 + .12 * math.sin(v * 9) + .06 * math.sin(v * 23) and not hole(u, v, -.30, .14, .20, .07) and not hole(u, v, -.16, -.42, .22, .045) and not hole(u, v, -.55, .55, .10, .05), th=.011, bone=head)
B.curve([(-.045, 2.225, .515), (-.045, 2.17, .54), (-.045, 2.135, .52)], lambda u: .014, 5, mat=PALE, tex=0, k=.02); B.curve([(-.09, 2.21, .505), (-.095, 2.14, .50), (-.09, 2.06, .47)], lambda u: .009, 6, mat=FLESH, tex=0, k=.002)
for i in range(18): a = (i - 9) / 9 * 1.5; p = V(.12 * math.sin(a), 2.30, .20 + .08 * math.cos(a * 2)); B.curve([p, p + V(.10 * math.sin(a), .04, -.14), p + V(.16 * math.sin(a), -.28, -.26), p + V(.22 * math.sin(a) + .02 * math.sin(i * 3), -.62 - .16 * R.random(), -.24)], lambda u: .024 * (1 - u) + .005, 12, k=.01, mat=C1, tex=1)
for a, l in ((-.5, .30), (-.15, .40), (.45, .17)): spike(B, (.10 * a, 2.33, .24), (a, 1, -.2), l, .036, mat=GOLD, tex=0)
# the halo, driven through his back and broken
B.bone = hal; H = V(-.02, 2.02, -.32)
for i in range(30):
    a, b = [q / 30 * 2 * math.pi for q in (i, i + 1)]
    if 6 <= i <= 9 or i == 22: continue
    p, q = [H + V(math.sin(z) * .54, math.cos(z) * .54, 0) for z in (a, b)]; B.fib(p, q, .030, .030, mat=GOLD, tex=4, k=.006)
    if i % 2 == 0: d = V(math.sin(a), math.cos(a), 0); spike(B, p, d, .15 + .12 * (i % 4 == 0), .026, mat=GOLD, tex=0, seg=5)
    if i % 6 == 3: B.fib(p, H + V(0, -.15, .15), .010, .010, mat=GOLD, tex=0, k=.004)
# one wing came. It is all quill and very little feather
wb = B.joint('wi_l', chest, (.18, 1.80, -.22)); B.bone = wb; A = B.curve([(.18, 1.80, -.22), (.52, 2.30, -.42), (.96, 2.48, -.52), (1.28, 2.20, -.55)], lambda u: .055 - .03 * u, 20, mat=BONE, tex=3)
for i in range(15):
    u = .18 + .82 * i / 14; p = A[int(u * 20)]; d = U(V(.35 + .5 * u, -1, -.12)); l = .85 * (1 - .35 * u) * (.6 + .5 * R.random()); Q = B.curve([p, p + d * l * .5, p + d * l], horn(.014, .5), 8, mat=BONE, tex=0, k=.006); s = U(np.cross(d, (0, 0, 1)))
    if i % 4 != 1: [B.quad(Q[k], Q[k + 1], Q[k + 1] + s * z * .050, Q[k] + s * z * .055 - d * .03, th=.007, k=.004, mat=PALE, tex=6) for k in range(2, 7) for z in (-1, 1) if R.random() > .3]
u, f, h = arm(B, 'l', chest, (.38, 1.84, -.04), (.62, 1.36, -.12), (.58, 1.02, .28), (0, -.45, 1), 1, (.105, .075, .05), .72, thorns=1)
# the arm that rose: crystal, far too long, still growing
u, f, h = arm(B, 'r', chest, (-.42, 1.90, .0), (-.74, 1.42, .08), (-.72, .86, .58), (0, -.5, 1), -1, (.15, .13, .12), n=0, thorns=0)
for a, b, r, bn in (((-.42, 1.94, 0), (-.74, 1.42, .08), .15, u), ((-.74, 1.42, .08), (-.72, .86, .58), .16, f)):
    x, y, d = basis(V(*b) - V(*a))
    for i in range(30): q = i * 2.4; o = x * math.cos(q) + y * math.sin(q); p = lerp(V(*a), V(*b), (i + .5) / 30) + o * r * .45; z = U(o * .8 + d); X, Y, Z = basis(z); l = .10 + .09 * R.random(); spike(B, p, z, l * 2.4, .046, mat=PALE if i % 3 else C2, tex=0, bone=bn, seg=2, e=1.0, k=.006)
for i in range(5):
    q = (i - 2) * .26; d = U((q, -.62, 1)); p = V(-.72 + q * .22, .84, .60); X, Y, Z = basis(d); l = (.30, .40, .44, .36, .26)[i]
    B.fib(p, p + d * l, .050, .040, mat=C2, tex=0, bone=h, k=.006); B.fib(p + d * l * .9, p + d * l * 1.8 + V(0, -.05, 0), .052, .022, mat=PALE, tex=0, bone=h, k=.006); [spike(B, p + d * l * (.3 + .4 * j) + Y * .03, Y + d, .13, .026, mat=PALE, tex=0, bone=h, seg=2, e=1.0, k=.004) for j in range(4)]
    B.curve([p + d * l * 1.75 + V(0, -.05, 0), p + d * l * 2.05 + V(0, -.12, 0), p + d * l * 2.2 + V(0, -.22, 0)], horn(.030, .6), 6, mat=GLOW, tex=0, bone=h, k=.004)
for e in (-1, 1):
    z = .14 if e < 0 else -.16; limb(B, [(e * .14, 1.06, -.10), (e * .24, .62, .08 + z), (e * .22, .16, -.12 + z)], (.125, .080, .055), [root] * 2, n=5); hand(B, (e * .22, .12, -.10 + z), (e * .1, -.1, 1), e, .68, root, [root] * 4, curl=.55)
for i in range(9): a = (i - 4) / 4 * 2.6; s, c = math.sin(a), math.cos(a); rag(B, (s * .21, 1.14, -.10 - c * .17), (s * .34, .30 + .18 * R.random(), -.16 - c * .36), .20, 3, (c, 0, s), CLOTH, .010, bone=waist, seed=i, flare=1.5)
B.tor((0, 1.13, -.10), .215, .022, (0, 1, 0), mat=IRON, bone=waist)
if __name__ == '__main__': make(B, 'failed', {SKIN: ('#4a3a40', '#140a0e', '#a08890', .5, '#4c1820', .5), PALE: ('#7c7480', '#2c2434', '#dcd4e0', .9, None, 0), C1: ('#1c1418', '#060406', '#6c5458', .4, None, 0), C2: ('#7c6430', '#2c1c0c', '#dcc48c', .95, None, 0), CLOTH: ('#4c4240', '#120c0e', '#94847c', .05, '#4c1418', .7), GOLD: ('#7c5c2c', '#241408', '#ecd090', .95, None, 0)}, (.02, 1.6, .2), .85, {SKIN: (8.5, .06, 1)}, h=.0075)
