"""The Root Gate: a gate that grew. It lets nothing out, and it remembers everyone who asked."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.6, -.2)); chest = B.joint('chest', waist, (0, 2.1, -.2)); head = B.joint('head', chest, (0, 2.65, .15)); jaw = B.joint('jaw', head, (0, 2.35, .20)); crown = B.joint('neck', chest, (0, 3.1, -.2)); R = np.random.default_rng(21); K = dict(mat=WOOD, tex=10)
# two trunks for legs, an arch between them, and a green door of light nobody comes out of
for e in (-1, 1):
    B.fib((e * .72, .25, -.05), (e * .52, 1.75, -.20), .33, .40, .02, k=.12, bone=root, **K)
    for i in range(9): a = i / 9 * 2 * math.pi + .3 * e; c = V(e * .72, 0, -.05); d = V(math.sin(a), 0, math.cos(a)); l = .55 + .40 * R.random(); B.curve([c + d * .16 + V(0, .85, 0), c + d * .34 + V(0, .32, 0), c + d * (.34 + l * .5) + V(0, .09, 0), c + d * (.34 + l) + V(.1 * math.sin(i), .02, .1)], lambda u: .13 * (1 - u) ** .7 + .012, 14, k=.05, bone=root, **K)
    for i in range(5): B.curve([(e * (.95 - .1 * i), .2, .18 - .1 * i), (e * (.98 - .14 * i), .9, .20), (e * (.70 - .10 * i), 1.75, .24 - .06 * i)], lambda u: .07, 12, k=.03, bone=root, **K)
B.quad((-.40, .02, -.22), (.40, .02, -.22), (.32, 1.55, -.22), (-.32, 1.55, -.22), th=.03, mat=GLOW, tex=0, bone=root)
for i in range(7): x = -.33 + .11 * i; B.curve([(x, .02, .02), (x + .05 * math.sin(i * 2), .8, .04), (x * .9, 1.6, .02)], lambda u: .026, 9, bone=root, mat=IRON if i % 2 else WOOD, tex=10); 
for i in range(4): # hands through the bars
    x = -.26 + .17 * i; w = V(x, .75 + .28 * (i % 2), .26); B.fib((x * .8, w[1] - .1, -.2), w, .035, .028, mat=PALE, tex=1, bone=root)
    for j in range(4): q = (j - 1.5) * .3; B.curve([w, w + V(q * .13, .03, .09), w + V(q * .20, -.05, .16)], horn(.018, .5), 5, mat=PALE, tex=0, bone=root, k=.01)
# the body: a knot of roots round a mouth
B.bone = chest; B.ell((0, 2.25, -.25), (.86, .78, .58), k=.12, **K); B.bone = waist; B.fib((-.5, 1.70, -.2), (.5, 1.70, -.2), .34, .34, .02, k=.12, **K)
for i in range(18): a = i / 18 * 2 * math.pi; s, c = math.sin(a), math.cos(a); B.curve([(s * .55, 1.45, -.2 + c * .40), (s * .90 + .1 * c, 2.05, -.25 + c * .60), (s * .74, 2.75, -.25 + c * .50), (s * .40, 3.25, -.25 + c * .25)], lambda u: .11 - .04 * u, 16, k=.04, bone=chest, **K)
# the face: brows of bark, a maw as wide as the trunk
B.bone = head; B.ell((0, 2.72, .28), (.56, .34, .26), k=.10, **K); B.ell((0, 2.30, .42), (.50, .26, .34), k=.04, op=1, mat=TAR, tex=0); B.ell((0, 2.30, .16), (.34, .16, .10), mat=GLOW, tex=0)
for e in (-1, 1):
    B.curve([(e * .03, 2.70, .62), (e * .25, 2.86, .60), (e * .62, 3.10, .36)], lambda u: .095 - .02 * u, 10, k=.03, **K); B.ell((e * .25, 2.71, .54), (.14, .070, .12), (0, e * .3, e * .35), op=1, k=.02, mat=TAR, tex=0); B.ell((e * .25, 2.70, .50), (.085, .036, .07), (0, e * .3, e * .35), mat=EYE, tex=0, k=.004)
    B.ell((e * .47, 2.83, .42), (.07, .040, .07), (0, e * .6, e * .5), op=1, k=.02, mat=TAR, tex=0); B.ell((e * .47, 2.825, .40), (.04, .020, .04), (0, e * .6, e * .5), mat=EYE, tex=0, k=.004)
    for i in range(7): x = .05 + .075 * i; l = (.24, .15, .30, .16, .22, .14, .12)[i]; B.curve([(e * x, 2.56 - .04 * i * .3, .66 - .04 * i), (e * x * 1.02, 2.56 - l * .6, .70 - .04 * i), (e * x, 2.52 - l, .66 - .04 * i)], horn(.036, .65), 6, mat=BONE, tex=2)
B.curve([(0, 2.72, .60), (.02, 2.62, .74), (0, 2.55, .70)], lambda u: .06, 6, k=.04, **K)
B.bone = jaw; B.curve([(-.55, 2.30, .15), (-.46, 1.98, .55), (0, 1.86, .74), (.46, 1.98, .55), (.55, 2.30, .15)], lambda u: .12, 18, k=.05, **K); B.ell((0, 1.90, .42), (.42, .12, .28), k=.05, **K)
for e in (-1, 1):
    for i in range(6): x = .06 + .085 * i; l = (.20, .13, .26, .14, .18, .12)[i]; B.curve([(e * x, 1.98 + .02 * i, .74 - .05 * i), (e * x, 1.98 + l * .6 + .02 * i, .77 - .05 * i), (e * x, 1.98 + l + .02 * i, .73 - .05 * i)], horn(.036, .65), 6, mat=BONE, tex=2)
for i in range(15): x = -.48 + i * .068; p = V(x, 1.86 + .25 * abs(x), .72 - .5 * abs(x)); rag(B, p, p + V(.03 * math.sin(i), -.45 - .45 * R.random(), .02), .10, 2, (1, 0, 0), LEAF, .012, seed=i, flare=.5, tear=.8)
# those who asked: faces in the bark
for x, y, z, q, b in ((.66, 2.20, .22, .17, chest), (-.70, 2.05, .18, .16, chest), (.70, 1.02, .24, .18, root), (-.74, 1.25, .22, .16, root), (.80, 2.70, .02, .13, chest), (-.62, .70, .30, .13, root), (.52, 1.62, .22, .13, waist)):
    n = U(V(x * .6, .05, 1)); X, Y, Z = basis(n); c = V(x, y, z); B.ell(c, (q * .78, q * 1.1, q * .55), k=.07, bone=b, mat=PALE, tex=10); B.p[-1][22:31] = np.array([X, Y, Z]).ravel()
    for s in (-1, 1): B.ell(c + X * s * q * .33 + Y * q * .22 + Z * q * .46, (q * .20, q * .15, q * .3), op=1, k=.02, mat=TAR, tex=0, bone=b); B.fib(c + X * s * q * .10 + Y * q * .48 + Z * q * .5, c + X * s * q * .6 + Y * q * .36 + Z * q * .36, q * .10, q * .08, k=.03, mat=PALE, tex=0, bone=b)
    B.fib(c + Y * q * .3 + Z * q * .5, c - Y * q * .12 + Z * q * .62, q * .07, q * .11, k=.03, mat=PALE, tex=0, bone=b); B.ell(c - Y * q * .52 + Z * q * .42, (q * .24, q * .40, q * .3), op=1, k=.02, mat=TAR, tex=0, bone=b)
# branches: a crown of antlers with a gallows' worth of cages
B.bone = crown
for i in range(9):
    a = (i - 4) / 4 * 1.35; s = math.sin(a); l = 1.55 + .3 * math.cos(a * 2) + .2 * R.random(); d = U(V(s * 1.1, 1.1 * math.cos(a) + .25, .25 * math.sin(i * 2.3) - .12)); p = V(s * .55, 2.95 + .22 * math.cos(a), -.25); A = B.curve([p, p + d * l * .4 + V(0, .10, 0), p + d * l * .75 + V(.12 * math.sin(i * 3), .05, .08), p + d * l + V(s * .1, .22, 0)], lambda u: .13 * (1 - u) ** .8 + .010, 16, k=.05, **K)
    for j in (4, 6, 8, 10, 12, 14):
        q = U(d + V(*R.normal(0, .55, 3))); m = .60 - .028 * j; C = B.curve([A[j], A[j] + q * m * .5, A[j] + q * m + V(0, .13, 0)], horn(.048 - .002 * j, .7, .007), 7, k=.02, **K)
        for z in range(2 if j % 4 else 1): w = C[4 + z * 2]; rag(B, w, w + V(.10 * R.normal(), -.26 - .22 * R.random(), .06 * R.normal()), .15, 2, (R.normal(), .1, R.normal()), LEAF, .012, seed=i * 9 + j, flare=.6, tear=.8, seg=3)
    if i in (0, 2, 6, 8):
        c = A[11]; L = .30 + .12 * (i % 4); B.fib(c, c - V(0, L, 0), .014, .014, mat=IRON, tex=0, k=.004); c = c - V(0, L + .20, 0); B.tor(c + V(0, .17, 0), .085, .016, (0, 1, 0)); B.tor(c - V(0, .17, 0), .12, .018, (0, 1, 0)); B.ell(c - V(0, .06, 0), (.07, .085, .075), mat=BONE, tex=3); [B.ell(c + V(q * .028, -.05, .06), (.018, .02, .03), op=1, k=.005, mat=TAR, tex=0) for q in (-1, 1)]
        for j in range(8): g = j / 8 * 2 * math.pi; B.curve([c + V(math.cos(g) * .085, .17, math.sin(g) * .085), c + V(math.cos(g) * .14, 0, math.sin(g) * .14), c + V(math.cos(g) * .12, -.17, math.sin(g) * .12)], lambda u: .011, 5, mat=IRON, tex=0, k=.004)
for e, s in ((-1, 'r'), (1, 'l')):
    z0 = .1 if e < 0 else -.05; u, f, h = arm(B, s, chest, (e * .92, 2.62, -.10), (e * 1.62, 1.95, -.05 + z0), (e * 1.50, .95, .55 + z0), (e * .04, -.45, 1), e, (.30, .21, .15), 1.75, thorns=3, curl=.8, spread=.36, mat=WOOD, tex=10, knob=WOOD, nails=HORN)
    for i in range(5): spike(B, (e * (.80 + .13 * i), 2.95 - .07 * i, -.15), (e * .5, 1, -.2), .55 - .07 * i, .085, (.1, .1, 0), bone=u, **K)
    for i in range(6): p = V(e * (1.0 + .11 * i), 2.45 - .10 * i, .05); rag(B, p, p + V(0, -.55 - .15 * (i % 3), .05), .17, 2, (1, 0, .3), LEAF, .012, bone=u, seed=i + 70, flare=.6, tear=.8)
if __name__ == '__main__': make(B, 'rootgate', {WOOD: ('#33261e', '#0a0706', '#7c6450', .3, '#1e2c18', .7), PALE: ('#4c3c30', '#0c0806', '#a08c74', .3, None, 0), BONE: ('#a09478', '#3c2c20', '#e4dcc0', .35, None, 0), LEAF: ('#28381e', '#080e06', '#64803c', .2, '#4c3016', .8)}, (0, 1.9, .2), 1.5, {WOOD: (3.6, .035, 1)}, sway=lambda v, m: np.where(m == LEAF, .3, 0))
