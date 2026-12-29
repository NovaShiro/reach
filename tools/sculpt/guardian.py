"""The Guardian: the great stag of the wood, dead for years and still walking its path. Something that glows has moved into its ribs."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 2.0, -1.1)); chest = B.joint('chest', waist, (0, 2.1, -.2)); neck = B.joint('neck', chest, (0, 2.35, .45)); head = B.joint('head', neck, (0, 3.15, 1.0)); jaw = B.joint('jaw', head, (0, 3.05, 1.05)); TA = [B.joint('ta0', waist, (0, 2.1, -1.45))]; TA.append(B.joint('ta1', TA[0], (0, 1.9, -1.9)))
R = np.random.default_rng(3)
def cap(p, n, r, bone=None): # a fungus, lit from under its hood
    p, n = V(*p), U(n); x, y, z = basis(n); B.fib(p - n * r * .5, p + n * r * 1.1, r * .22, r * .16, k=.02, mat=PALE, tex=0, bone=bone); B.ell(p + n * r * 1.2, (r, r, r * .62), k=.01, mat=PALE, tex=0, bone=bone); B.p[-1][22:31] = np.array([x, y, z]).ravel(); B.ell(p + n * r * .72, (r * 1.02, r * 1.02, r * .50), k=.008, op=1, mat=GLOW, tex=0, bone=bone); B.p[-1][22:31] = np.array([x, y, z]).ravel()
    B.fib(p + n * r * .3, p + n * r * 1.35, r * .2, r * .2, k=.01, mat=PALE, tex=0, bone=bone)
B.bone = waist; B.ell((0, 2.02, -1.10), (.42, .48, .52), k=.08); B.fib((0, 2.36, -1.1), (0, 2.42, .1), .17, .20, k=.10); B.bone = chest; B.ell((0, 2.16, .22), (.46, .58, .46), k=.08)
for i in range(12): z = -1.25 + i * .135; B.ell((0, 2.56 + .02 * math.sin(i), z), (.055, .085, .055), k=.03, mat=BONE, tex=3, bone=waist if i < 6 else chest); spike(B, (0, 2.62, z), (0, 1, -.35), .16 + .14 * math.sin(i / 11 * math.pi), .035, mat=BONE, tex=3, bone=waist if i < 6 else chest)
for e in (-1, 1):
    for i in range(8):
        z = .25 - i * .15; b = chest if i < 4 else waist; q = .46 - .015 * i; B.curve([(e * .06, 2.48, z), (e * q, 2.34, z - .02), (e * (q + .05), 1.95, z - .05), (e * q * .75, 1.60 + .02 * i, z - .02 + .03 * math.sin(i * 2)), (e * .08, 1.52 + .02 * i, z + .03)], lambda u: .050 - .026 * u, 14, k=.02, mat=BONE, tex=3, bone=b)
    for i in range(4): B.fib((e * .30, 2.42, -1.0 + .3 * i), (e * .48, 1.86, -.95 + .24 * i), .06, .035, .03, k=.03, mat=LEAF, tex=10, bone=waist if i < 2 else chest)
B.bone = chest; B.ell((0, 1.98, -.32), (.26, .28, .42), k=.03, mat=GLOW, tex=0)
for i in range(10): a = i * .63; B.curve([(math.sin(a) * .44, 2.0 + math.cos(a) * .40, -.75 + .10 * i), (math.sin(a + .5) * .30, 2.0 + math.cos(a + .5) * .30, -.62 + .09 * i), (math.sin(a + 1.6) * .28, 2.0 + math.cos(a + 1.5) * .28, -.40 + .06 * i)], lambda u: .030 - .012 * u, 9, mat=WOOD, tex=10)
for i in range(26): a = R.uniform(-1.2, 1.2); z = R.uniform(-1.2, .3); cap((math.sin(a) * .46, 2.15 + math.cos(a) * .44, z), (math.sin(a), math.cos(a) + .3, 0), R.uniform(.05, .13), waist if z < -.4 else chest)
# neck, flayed on one side, with a mane of rot and vines
NP = [(0, 2.25, .25), (0, 2.62, .62), (0, 2.98, .88), (0, 3.18, 1.02)]; B.curve(NP, lambda u: .34 - .16 * u, 12, bone=neck, k=.08)
for e in (-1, 1):
    for i in range(4): B.fib((e * (.30 - .07 * i), 2.22 - .05 * i, .35), (e * (.16 - .035 * i), 3.10 - .05 * i, 1.0), .08, .05, .03, k=.02, bone=neck)
P = spline(NP, 12)
for i in range(34): p = P[i * 12 // 34]; e = -1 if i % 2 else 1; B.bone = neck; rag(B, p + V(e * .12, .14, -.05), p + V(e * (.40 + .16 * R.random()), -.62 - .45 * R.random(), -.16 + .2 * R.random()), .24, 3, (.35, 0, 1), LEAF, .012, seed=i, tear=.8, flare=.7, wave=.07)
for i in range(7): p = P[i * 12 // 7]; spike(B, p + V(0, .18, -.12), (0, .8, -.8), .34, .045, (0, .3, 0), mat=WOOD, tex=10, bone=neck)
skull(B, (0, 3.24, 1.14), (0, -.38, 1), 1.55, head, jaw, snout=.66, w=.80, eyes=((.135, .045, .16, 1.15), (.170, .09, .02, .6)), fang=1.0, gape=.35, brow=.9, teeth=10, crown=False)
B.bone = head
for e in (-1, 1): # antlers like a dead tree, hung with what they caught
    A = B.curve([(e * .16, 3.52, 1.00), (e * .46, 3.95, .72), (e * .92, 4.30, .74), (e * 1.02, 4.85, .98), (e * .82, 5.30, 1.12)], horn(.105, .6, .012), 26, k=.03, mat=WOOD, tex=10)
    for i, (j, d, l) in enumerate(((3, (e * .2, .7, 1), .62), (7, (e * -.2, 1, .3), .72), (11, (e * .9, .35, .5), .80), (15, (e * 1, .5, -.2), .66), (19, (e * -.6, .7, .3), .52), (22, (e * .8, .6, .2), .40))):
        d = U(d); Q = B.curve([A[j], A[j] + d * l * .5 + V(0, .03, 0), A[j] + d * l + V(0, .16, 0)], horn(.062 - .005 * i, .65, .008), 10, k=.025, mat=WOOD, tex=10); q = V(*Q[5]); spike(B, q, d + V(0, .9, .3), l * .4, .026, mat=WOOD, tex=10, seg=5)
        if i % 2 == 0: r = V(0, -.34 - .1 * i / 4, 0); B.fib(Q[8], Q[8] + r, .013, .013, k=.004, mat=LEAF, tex=0); B.ell(Q[8] + r - V(0, .05, 0), (.075, .09, .085), k=.01, mat=BONE, tex=3); [B.ell(Q[8] + r + V(s * .030, -.045, .072), (.020, .024, .03), op=1, k=.004, mat=TAR, tex=0) for s in (-1, 1)]
        if i in (1, 3, 4): cap(Q[6], (0, 1, .3), .055)
    spike(B, (e * .28, 3.30, 1.02), (e, .1, -.5), .34, .06, (0, .25, 0), mat=LEAF, tex=10)
def leg(e, z, front):
    b = chest if front else root; s = 'r' if e < 0 else 'l'
    pts = [(e * .40, 2.05, z), (e * .50, 1.32, z + (-.16 if front else .30)), (e * .46, .62, z + (.06 if front else -.26)), (e * .46, .16, z + .02)]
    if front: u = B.joint('up_' + s, b, pts[0]); f = B.joint('fo_' + s, u, pts[1]); h = B.joint('ha_' + s, f, pts[2]); bs = [u, f, h]
    else: u = B.joint('th_' + s, waist, pts[0]); f = B.joint('sh_' + s, u, pts[1]); h = B.joint('ft_' + s, f, pts[2]); bs = [u, f, h]
    B.ell(pts[0], (.20, .40, .30), k=.08, bone=bs[0]); limb(B, pts, (.23, .125, .085, .075), bs, thorns=1, knob=BONE)
    for q in (-1, 1): B.curve([V(*pts[3]) + V(q * .035, .06, -.02), V(*pts[3]) + V(q * .075, -.06, .10), V(*pts[3]) + V(q * .06, -.14, .30)], lambda u: .078 * (1 - u) ** .4 + .008, 8, k=.01, mat=HORN, tex=2, bone=bs[-1])
    for i in range(3): rag(B, V(*pts[1]) + V(e * .10, .20 - .22 * i, 0), V(*pts[1]) + V(e * .16, -.20 - .22 * i, -.12), .16, 2, (.3, 0, 1), LEAF, .011, bone=bs[min(1, i)], seed=i + 20, flare=.6)
for e in (-1, 1): leg(e, .42 + (.14 if e < 0 else -.10), True); leg(e, -1.12 + (.12 if e > 0 else -.12), False)
tail(B, [(0, 2.25, -1.45), (0, 2.12, -1.80), (.05, 1.70, -2.05), (.1, 1.2, -2.1)], lambda u: .14 * (1 - u) + .02, TA, WOOD, 10, 16)
for i in range(8): p = V(0, 2.2 - .12 * i, -1.65 - .05 * i); rag(B, p, p + V(.14 * (-1) ** i, -.55, -.12), .16, 2, (.6, 0, 1), LEAF, .011, bone=TA[1], seed=i + 40, flare=.6)
if __name__ == '__main__': make(B, 'guardian', {SKIN: ('#2c2a24', '#0a0a08', '#746c58', .4, '#28381e', .7), LEAF: ('#22301c', '#070c06', '#566c3c', .2, '#3c2c18', .7), PALE: ('#7c6c84', '#2c2038', '#d8c8e0', .5, None, 0), WOOD: ('#4a3c30', '#140e0a', '#a08c70', .2, '#2c3a20', .5)}, (0, 2.0, -.2), 1.7, {SKIN: (5, .055, 1)})
