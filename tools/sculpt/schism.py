"""The Schism: the seven at war, remembered by the world as one thing. It has seven heads and cannot agree on a single one."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.0, -.3)); chest = B.joint('chest', waist, (0, 1.7, -.3)); R = np.random.default_rng(17)
CL = (C1, C2, C3, C4, C5, C6, C7)
B.bone = root
for i in range(20): a = i / 20 * 2 * math.pi + .1 * math.sin(i * 4); c, s = math.sin(a), math.cos(a) * .75; r = 1.05 + .55 * R.random(); B.curve([(c * .30, 1.35, -.3 + s * .28), (c * .44, .70, -.28 + s * .42), (c * .68, .16, -.24 + s * .66), (c * r, .05, -.2 + s * r), (c * (r + .3) + .15 * math.sin(i * 3), .14 + .16 * (i % 3), -.2 + s * (r + .3))], lambda u: .13 * (1 - u) ** .8 + .014, 18, k=.035, mat=SKIN, tex=5)
B.fib((0, .4, -.28), (0, 1.4, -.3), .52, .42, k=.12); B.bone = waist; B.fib((0, 1.2, -.3), (0, 1.9, -.28), .42, .52, .02, k=.12); B.bone = chest; B.ell((0, 2.15, -.28), (.84, .56, .48), k=.12)
for e in (-1, 1):
    for i in range(6): B.fib((e * (.12 + .04 * i), 1.25, .05 - .07 * i), (e * (.36 + .10 * i), 2.2, .10 - .08 * i), .06, .10, .05, k=.025)
# the wound they share
B.ell((0, 1.92, .12), (.34, .54, .34), k=.04, op=1, mat=FLESH, tex=1); B.ell((0, 1.92, -.06), (.24, .40, .16), mat=GLOW, tex=0)
for e in (-1, 1):
    for i in range(8): u = i / 7; y = 2.36 - .88 * u; q = .34 * math.sin(math.pi * (u * .8 + .1)) ** .6; B.curve([(e * (q + .10), y + .05, .12), (e * (q + .02), y + .02, .28), (e * q * .45, y - .03, .36), (e * -.02, y - .10, .33)], horn(.040, .55), 8, mat=BONE, tex=3)
back_spines(B, [(0, 2.6, -.55), (0, 2.0, -.78), (0, 1.2, -.75)], 7, .6, .08, bone=chest, lean=(0, .5, -1), twin=True)
# seven necks, seven skulls, each with the horns of its own kingdom
SP = [((0, 3.72, .42), 1.05, 0), ((-.78, 3.42, .58), .92, 1), ((.80, 3.46, .34), .92, 2), ((-1.32, 2.72, .72), .84, 3), ((1.36, 2.80, .48), .84, 4), ((-.52, 2.82, .98), .80, 5), ((.56, 2.86, .86), .80, 6)]
for k, (p, z, i) in enumerate(SP):
    p = V(*p); a = B.joint(f'n{i}', chest, (p[0] * .45, 2.35, -.12)); h = B.joint(f'h{i}', a, p - V(0, .10, .12)); j = B.joint(f'j{i}', h, p - V(0, .15 * z, .05)); d = U(V(p[0] * .30, -.16, 1)); X, Y, Z = basis(d); col = CL[i]
    N = [(p[0] * .30, 2.15, -.20), (p[0] * .72, lerp(2.35, p[1], .55) + .10, -.15), p - V(0, .06, .26) + V(0, .02, 0), p - d * .10]; Q = B.curve(N, lambda u: .19 * z - .07 * u, 18, k=.05, bones=lambda u: a, mat=SKIN)
    for q in range(3, 18, 3): t = U(Q[q + 1] - Q[q - 1] if q < 17 else Q[q] - Q[q - 1]); o = U(V(0, .6, -1) - t * (V(0, .6, -1) @ t)); spike(B, Q[q] + o * .10, o, .24, .036, bone=a, mat=col, tex=2, seg=6)
    kw = [dict(snout=.44, eyes=((.118, .035, .2, 1.0), (.17, .08, .04, .6))), dict(snout=.56, w=.85, eyes=((.115, .035, .22, .9),)), dict(snout=.36, w=1.1, eyes=((.115, .04, .19, 1.1), (.16, .10, .10, .5))), dict(snout=.30, w=1.05, eyes=((.10, .05, .20, 1.3),)), dict(snout=.50, w=1.0, eyes=((.118, .035, .2, .9), (.16, .08, .08, .7), (.19, .11, -.02, .5))), dict(snout=.40, w=.9, beak=.30, eyes=((.115, .04, .18, 1.1),)), dict(snout=.46, w=1.08, eyes=((.118, .03, .2, 1.0),))][i]
    skull(B, p, d, z * 1.05, h, j, gape=.22 + .06 * (i * 3 % 4), fang=1.0, crown=i in (0, 2, 4), tongue=i in (0, 3, 6), teeth=7, **kw); B.bone = h; T = lambda x, y, zz: p + (X * x + Y * y + Z * zz) * z * 1.05; H = dict(mat=col, tex=2)
    for e in (-1, 1):
        if i == 0: B.curve([T(e * .13, .16, 0), T(e * .30, .46, -.18), T(e * .24, .80, -.12), T(e * .06, .98, .08)], horn(.085, .8), 16, **H); B.curve([T(e * .20, .05, 0), T(e * .46, .20, -.14), T(e * .52, .48, -.08)], horn(.06, .8), 10, **H)
        elif i == 1: [spike(B, T(e * (.06 + .05 * q), .18 - .02 * q, .05 - .06 * q), X * e * (.2 + .25 * q) + Y, .52 - .08 * q, .034, mat=col, tex=2) for q in range(4)]
        elif i == 2:
            A = B.curve([T(e * .14, .16, 0), T(e * .34, .42, -.10), T(e * .40, .76, .02)], horn(.05, .6), 10, **H); [spike(B, A[q], X * e * .8 + Y * .6 + Z * .5, .22, .024, mat=col, tex=2, seg=5) for q in (3, 5, 7)]
        elif i == 3: B.curve([T(e * .16, .12, .02), T(e * .42, .22, -.12), T(e * .52, .02, -.02), T(e * .40, -.12, .18), T(e * .30, .0, .26)], horn(.088, .8), 18, **H)
        elif i == 4: [spike(B, T(e * (.10 + .045 * q), .16 - .05 * q, .02 - .05 * q), X * e * (.5 + .4 * q) + Y * (1 - .3 * q) - Z * .4, .40, .045, mat=col, tex=2) for q in range(4)]
        elif i == 5: [B.quad(T(e * .14, .10 - .05 * q, -.02), T(e * (.42 + .04 * q), .42 - .22 * q, -.18), T(e * (.46 + .04 * q), .26 - .22 * q, -.22), T(e * .16, .02 - .05 * q, -.05), th=.014, mat=col, tex=6) for q in range(3)]
        else: B.curve([T(e * .12, .18, 0), T(e * .22, .50, .02), T(e * .16, .78, .22)], horn(.075, .8), 14, **H); spike(B, T(e * .2, .02, -.05), X * e - Z * .5, .34, .05, mat=col, tex=2)
    if i in (1, 4): [spike(B, T(0, .20, .10 - .07 * q), Y - Z * .3, .46 - .06 * q, .032, mat=col, tex=2, seg=6) for q in range(4)]
# and arms, each stealing the sword of the one beside it
for n, (e, s, y, z, l, i) in enumerate(((-1, 'r', 2.28, .0, 1.0, 1), (1, 'l', 2.28, -.05, 1.0, 2), (-1, 'rb', 1.95, .05, .85, 3), (1, 'lb', 1.95, .02, .85, 4), (-1, 'rc', 2.50, -.30, 1.05, 5), (1, 'lc', 2.50, -.32, 1.05, 6))):
    sh = V(e * .74, y, z); el = sh + V(e * .52 * l, -.42 * l if n < 4 else .05, .05); wr = el + V(-e * .10, -.12 if n < 4 else .55, .62 if n < 4 else .28); u, f, h = arm(B, s, chest, sh, el, wr, (0, .1, 1), e, (.135, .095, .065), .95, thorns=1, curl=1.5, spread=.12, nl=.35)
    d = U((-e * .10 + .04 * n, (.55, .30, -.12, -.2, 1.2, 1.1)[n], 1)); x = U(np.cross(d, (0, 1, .2))); o = wr + d * .02 + V(0, -.05, .10); w = np.cross(d, x); B.fib(o - d * .22, o + d * .16, .030, .030, mat=IRON, tex=4, bone=h); B.curve([o + d * .16 - w * .20 + d * .10, o + d * .15, o + d * .16 + w * .20 + d * .10], lambda q: .034, 6, mat=CL[i], tex=4, bone=h); L = 1.15 * l
    for g in range(9):
        a, b = g / 9, (g + 1) / 9; W = lambda q: .075 * (1 - q) ** .5 * (1 + .30 * math.sin(q * 26 + n)) + .004; ba = lambda q: o + d * (.16 + L * q) + w * .10 * math.sin(q * 3) * (.5 if n % 2 else -.5)
        for q in (-1, 1): B.quad(ba(a), ba(b), ba(b) + w * q * W(b), ba(a) + w * q * W(a), th=.012, k=.006, mat=PLATE, tex=4, bone=h)
        B.fib(ba(a), ba(b), .021, .017, mat=GLOW if g < 6 else PLATE, tex=0, bone=h, k=.004)
if __name__ == '__main__': make(B, 'schism', {SKIN: ('#1c1826', '#050409', '#6c6488', .6, None, 0), PLATE: ('#5c5864', '#16141c', '#d8d0dc', .9, '#3c1c1c', .5), C1: ('#6c5c30', '#1c160a', '#b0a070', .5, None, 0), C2: ('#3c2858', '#120a1e', '#7c64a0', .5, None, 0), C3: ('#2c4430', '#08120c', '#648068', .5, None, 0), C4: ('#5c5c6c', '#181820', '#acacbc', .5, None, 0), C5: ('#643420', '#1c0a04', '#ac7050', .5, None, 0), C6: ('#24424c', '#061014', '#60889c', .5, None, 0), C7: ('#541c24', '#180406', '#9c5058', .5, None, 0)}, (0, 1.95, .1), 1.7, {SKIN: (4.8, .05, 1)})
