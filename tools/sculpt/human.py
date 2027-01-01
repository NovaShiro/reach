"""What the power did to the people who took it. Pieces carved to grow out of a person: python3 human.py NAME [h]
They are carved in a T-pose at 2.6 times life size, and worn by the figure in char2.js (graft in sculpted.js)."""
import sys
from kit import *
NAME = sys.argv[1]; sys.argv = sys.argv[:1] + sys.argv[2:]
B = Body(); root = B.joint('root', -1, (0, 0, 0)); hips = B.joint('hips', root, (0, 2.62, 0)); chest = B.joint('chest', hips, (0, 3.39, 0)); neck = B.joint('neck', chest, (0, 3.79, 0)); head = B.joint('head', neck, (0, 4.02, 0)); jaw = B.joint('jaw', head, (0, 4.12, .05)); A = {}
for e, s in ((-1, 'r'), (1, 'l')): A['up' + s] = B.joint('up_' + s, chest, (e * .38, 3.65, 0)); A['fo' + s] = B.joint('fo_' + s, A['up' + s], (e * .95, 3.62, 0)); A['ha' + s] = B.joint('ha_' + s, A['fo' + s], (e * 1.60, 3.62, .05))
R = np.random.default_rng(len(NAME) * 7 + ord(NAME[0])); HC = V(0, 4.22, .06); PM = (-1, 1)
def horn_(pts, r, bone=None, mat=HORN, n=18, f=1.0): return B.curve(pts, horn(r, .85), n, mat=mat, tex=2, bone=bone, f=f, n=(0, 1, .2), k=.02) if f != 1 else B.curve(pts, horn(r, .85), n, mat=mat, tex=2, bone=bone, k=.02)
def small(c, n, q, bone, mat=BONE, up=(0, 1, 0), teeth=True): # a face that did not get away
    n = U(n); X, Y, Z = basis(n, tuple(np.cross(V(*up), n))); c = V(*c); B.ell(c, (q * .8, q * 1.1, q * .75), k=.025, mat=mat, tex=3, bone=bone); B.p[-1][22:31] = np.array([X, Y, Z]).ravel()
    B.ell(c - Y * q * .7 + Z * q * .2, (q * .55, q * .5, q * .55), k=.03, mat=mat, tex=3, bone=bone)
    for s in PM: B.ell(c + X * s * q * .36 + Y * q * .1 + Z * q * .62, (q * .22, q * .18, q * .34), op=1, k=.01, mat=TAR, tex=0, bone=bone)
    B.ell(c - Y * q * .62 + Z * q * .72, (q * .26, q * .36, q * .3), op=1, k=.01, mat=TAR, tex=0, bone=bone)
    if teeth: [B.box(c + X * q * .14 * (i - 1.5) - Y * q * .34 + Z * q * .72, (q * .05, q * .12, q * .05), axes=[X, Y, Z], rnd=.004, mat=TOOTH, tex=0, bone=bone, k=.004) for i in range(4)]
def wound(y0, y1, w, z=.40, mat=BONE, n=6, glow=GLOW): # the breast, open, with what lives there now
    B.bone = chest; c = V(0, (y0 + y1) / 2, z); hh = (y1 - y0) / 2; B.ell(c - V(0, 0, .06), (w * 1.25, hh * 1.2, .15), k=.04, mat=FLESH, tex=1); B.ell(c + V(0, 0, .10), (w * .80, hh * .9, .13), k=.03, op=1, mat=FLESH, tex=1); B.ell(c - V(0, 0, .02), (w * .52, hh * .66, .06), mat=glow, tex=0, k=.004)
    for e in PM:
        for i in range(n): u = i / (n - 1); y = lerp(y1, y0, u); q = w * (.35 + .75 * math.sin(math.pi * (u * .8 + .1))); B.curve([c * V(0, 0, 1) + V(e * (q + .10), y + .05, -.05), c * V(0, 0, 1) + V(e * q, y + .02, .09), c * V(0, 0, 1) + V(e * q * .55, y - .03, .17), c * V(0, 0, 1) + V(e * .02, y - .08, .15)], horn(.036, .5), 9, mat=mat, tex=3, k=.012)
def shoulders(mat, tex, spikes=4, r=.24, l=.42, sm=HORN, es=PM):
    for e in es:
        B.ell((e * .54, 3.74, -.02), (r * 1.15, r * .85, r * 1.1), (0, 0, -e * .3), k=.03, mat=mat, tex=tex, bone=chest); [B.tor((e * (.54 + .03 * i), 3.70 - .02 * i, -.02), r * (1.08 - .02 * i), .026, U((e * .55, 1, 0)), mat=mat, tex=tex, bone=chest) for i in range(2)]
        for i in range(spikes): a = (i + .5) / spikes; spike(B, (e * (.40 + .36 * a), 3.92 - .16 * a * a, -.04 - .06 * (i % 2)), (e * (.15 + a), 1.1 - .6 * a, -.25), l * (1.1 - .5 * abs(a - .45)), .062, (e * .1, .15, 0), mat=sm, bone=chest)
def bracers(mat, tex=4, n=4, l=.28, sm=HORN, es=PM):
    for e in es:
        f = A['fo' + ('r' if e < 0 else 'l')]
        for i in range(n): x = 1.02 + .13 * i; spike(B, (e * x, 3.74 - .01 * i, -.02), (-e * .55, 1, -.3), l * (1 - .10 * i), .044, mat=sm, bone=f)
        B.fib((e * 1.0, 3.70, -.01), (e * 1.50, 3.68, .02), .085, .060, mat=mat, tex=tex, bone=f, k=.03)
def extra(tag, e, sh, el, wr, reach, size=.62, r=(.075, .055, .040), **k): return arm(B, tag, chest, sh, el, wr, reach, e, r, size, **k)
def Sk(size=1.22, p=(0, 0, 0), fwd=(0, -.10, 1), **k): return skull(B, HC + V(*p), fwd, size, head, jaw, **k)
GREEN, GREEN2, SHADE, HAIRG = 41, 42, 43, 44
PEARL, PEARL2, GILT, SEA, FOAM, DULL = 45, 46, 47, 48, 49, 50
PORC, PAPER, INK, WAX, HOOD, BLOOD = 51, 52, 53, 54, 55, 56
INKGLASS, AGED, GREY, VELLUM, SEPIA, WAXR = 57, 58, 59, 60, 61, 62
PAL = {}; HEART = (0, 3.35, .45); REACH = .8; VEINS = {FLESH: (6, .05, 1)}
def warden():
    """Someone has to hold the lantern. No one said for how long."""
    Sk(1.12, (0, -.02, .02), snout=.30, w=.95, fang=.95, gape=.34, crown=False, eyes=((.115, .035, .20, 1.35),), teeth=8, brow=.7); B.bone = head
    for i in range(9): # candles, grown into the hood
        a = (i - 4) / 4 * 1.35; s, c = math.sin(a), math.cos(a); p = HC + V(s * .36, .18 + c * .32, -.06); l = (.20, .34, .26, .42, .50, .36, .44, .22, .30)[i]; q = p + V(s * .06, l, -.02); B.fib(p - V(0, .06, 0), q, .055, .046, mat=PAPER, tex=0, k=.02); B.tor(p, .068, .018, (0, 1, 0), mat=IRON); [B.curve([q + V(math.sin(j * 2) * .044, .0, math.cos(j * 2) * .044), q + V(math.sin(j * 2) * .055, -l * (.35 + .1 * j), math.cos(j * 2) * .055)], lambda u: .016, 4, mat=PAPER, tex=0, k=.012) for j in range(4)]; B.curve([q, q + V(.012, .07, 0), q + V(-.006, .15, 0)], horn(.034, .6, .003), 6, mat=GLOW, tex=0, k=.004)
    wound(3.02, 3.58, .20, .38)
    for e in PM: # the hands that hold him to his post
        for y, w in ((3.86, .92), (3.42, .78)): p = V(e * .30, y, .32); P = [(e * .30, y - .30, -.20), (e * .47, y - .10, -.02), (e * .50, y + .06, .16), (e * .42, y + .06, .30), p]; B.curve(P, lambda u: .068 - .026 * u + .012 * math.sin(u * 9), 16, mat=PALE, tex=1, bone=chest); hand(B, p, (-e * .75, -.35, .5), -e, w * .62, chest, [chest] * 5, nail=HORN, mat=PALE, curl=.9, spread=.22)
    small((0, 2.75, .40), (0, 0, 1), .13, hips); [small((e * .26, 2.66, .36), (e * .5, 0, 1), .10, hips) for e in PM]
    bracers(PALE, 1, 4, .22)
    return {PAPER: ('#8c7c5c', '#382818', '#e4d4a8', .4, None, 0)}
def judge():
    """He weighed so many hearts that his own was called as evidence."""
    Sk(1.30, (0, -.04, .02), snout=.52, w=.95, fang=.7, gape=.24, eyes=((.118, .035, .20, 1.1), (.172, .075, .04, .55)), teeth=8, nose=True); B.bone = head
    for e in PM: horn_([HC + V(e * .20, .16, -.06), HC + V(e * .56, .34, -.22), HC + V(e * .82, .10, -.14), HC + V(e * .72, -.24, .10), HC + V(e * .46, -.20, .30), HC + V(e * .44, .0, .40)], .150, head, n=30); horn_([HC + V(e * .14, .22, .06), HC + V(e * .26, .56, -.02), HC + V(e * .22, .86, .10)], .070, head)
    eye(B, HC + V(0, .16, .30), (0, .25, 1), .072, lid=BONE, bone=head)
    for i in range(12): x = (i - 5.5) * .045; B.curve([HC + V(x, -.44, .36 - abs(x) * .5), HC + V(x * 1.3, -.72 - .1 * (i % 3), .42), HC + V(x * 1.1, -1.02 - .14 * ((i * 5) % 3), .36)], lambda u: .030 * (1 - u) + .006, 9, mat=C1, tex=5, bone=jaw)
    wound(2.98, 3.50, .24, .42); shoulders(BONE, 3, 0, .20)
    for e in PM: small((e * .60, 3.80, .16), (e * .55, .1, 1), .22, chest); [horn_([(e * (.60 + q * .14), 3.94, .12), (e * (.60 + q * .30), 4.14, .02), (e * (.60 + q * .26), 4.34, .10)], .052, chest, n=10) for q in PM]
    bracers(BONE, 3, 5, .30); return {C1: ('#54504c', '#14100f', '#a8a094', .2, None, 0)}
def failed():
    """Number forty-one. They poured heaven into one side of him; it is still growing. The other side is a man, and he is holding on."""
    G_, G2 = C1, C2; f_ = A['for'] ; O = lambda **k: {**dict(k=.03, mat=SKIN, tex=0), **k}
    tip = lambda r, k=.75: (lambda u: r * max(0, 1 - u) ** k + .004)
    spur = lambda pts, r, bone, mat=G_, n=22: B.curve(pts, tip(r), n, mat=mat, tex=0, bone=bone, k=.006)
    line = lambda pts, r=.013, bone=None, n=12, mat=GLOW: B.curve(pts, lambda u: r * (1 - .5 * u), n, mat=mat, tex=0, bone=bone, k=.003)
    def plate(c, n, up, w, h, th, bone, mat=G_, tip=.35): # a shard of black glass lying on him like a scale, its point away from up
        c, n = V(*c), U(n); up = U(V(*up) - n * float(np.dot(V(*up), n))); x = np.cross(up, n)
        a, b, m, q = c - up * h * .5, c + up * h * .62, c + n * th, n * th * .2
        for e in PM: B.quad(a - x * e * w * .30, m - up * h * .15, b + n * th * tip, c + x * -e * w * .55, th=.020, mat=mat, tex=0, bone=bone, k=.004)
    # irons that did not hold: a collar, a cuff, and what is left of the chains
    B.bone = chest; f = A['fol']; B.tor((0, 3.90, -.01), .200, .034, (0, 1, .10), 1.7, mat=IRON, tex=0, k=.006); [B.ell((.215 * math.sin(a), 3.90 - .02 * math.cos(a), -.01 + .222 * math.cos(a)), (.020,) * 3, k=.003, mat=GOLD, tex=0) for a in np.linspace(-1.5, 1.5, 7)]
    B.tor((1.50, 3.62, .035), .125, .034, (1, 0, .1), 1.9, mat=IRON, tex=0, bone=f, k=.006)
    def chain(p, d, n, bone, r=.040):
        for i in range(n): B.tor(V(*p) + V(.012 * math.sin(i * 1.7), 0, .010 * math.cos(i * 2.3)) + V(*d) * i * r * 1.75, r, .0125, (1, 0, .3) if i % 2 else (.3, 0, 1), mat=IRON, tex=0, bone=bone, k=.002)
    c = B.joint('x_d', f, (1.50, 3.49, .04)); chain((1.50, 3.45, .04), (0, -1, 0), 9, c)
    # the number they gave him, on a plate, on a chain
    c = B.joint('x_c', chest, (.02, 3.84, .22)); chain((.02, 3.79, .275), (0, -1, .32), 3, c, .034); T_ = V(.03, 3.40, .420); B.box(T_, (.155, .175, .014), (-.08, 0, 0), rnd=.02, mat=IRON, tex=0, bone=c, k=.004)
    for q in ([(-.040, .110), (-.105, -.025), (-.012, -.025)], [(-.034, .030), (-.034, -.110)], [(.045, .070), (.085, .110), (.085, -.110)]): B.curve([T_ + V(x, y, .016 + y * .08) for x, y in q], lambda u: .0125, 10, mat=GLOW, tex=0, bone=c, k=.002)
    # and the other one. Black glass, from the collarbone down, with the light they put in it showing through the cracks
    u, f, h = A['upr'], A['for'], A['har']
    for i in range(9): # it climbs onto his collarbone
        a = (i % 3) / 2; q = i // 3; x = -.46 + .15 * q; plate((x, 3.86 - .19 * a - .05 * q, (.20, .31, .36)[q] - .10 * (1 - a)), (x * .5, .35 * (1 - a), 1), (-1, .35, 0), .17, .24, .055, chest, G_ if i % 2 else G2)
    B.ell((-.60, 3.76, -.02), (.29, .27, .29), k=.04, mat=G_, tex=0, bone=chest)
    for j in range(3): # the shoulder, three layers of it, like broken wings laid over one another
        for i in range(7): a = lerp(-1.6, 1.6, i / 6) + .12 * j; d = V(-.52 - .25 * j, .95 - .42 * j, 0) + V(0, 0, 1) * math.sin(a) * 1.1; d = U(d); plate(V(-.60 - .06 * j, 3.74 - .07 * j, -.02) + d * (.31 + .02 * j), d, (.75, .7, 0), .40, .62, .080, chest, G_ if (i + j) % 3 else G2, .9)
    for p, l, r in (((-.52, 4.00, -.02), .82, .105), ((-.76, 3.96, .10), .58, .085), ((-.74, 3.94, -.18), .66, .085)): p = V(*p); spur([p, p + V(-.16, l * .45, -.10), p + V(-.12, l * .85, -.06), p + V(.10, l * 1.10, .06)], r, chest)
    B.fib((-.52, 3.66, 0), (-.98, 3.62, 0), .185, .165, mat=G_, tex=0, bone=u, k=.03); B.ell((-.98, 3.62, .0), (.19, .19, .19), mat=G2, tex=0, bone=f, k=.02); B.fib((-1.0, 3.62, 0), (-1.30, 3.62, .02), .185, .250, mat=G_, tex=0, bone=f, k=.04); B.fib((-1.30, 3.62, .02), (-1.66, 3.62, .05), .245, .175, mat=G_, tex=0, bone=f, k=.04)
    for j in range(4):
        for i in range(7): a = i / 7 * 2 * math.pi + j * .45; d = V(-.30, math.cos(a), math.sin(a)); x = -1.06 - .16 * j; plate(V(x, 3.62, .02) + V(0, math.cos(a), math.sin(a)) * (.215 + .03 * math.sin(j * 1.1 + .4)), d, (1, 0, 0), .20, .30, .070, f, G_ if (i + j) % 3 else G2, 1.0)
    for i in range(3): plate((-.66 - .13 * i, 3.80, .05), (0, 1, .3), (1, 0, 0), .20, .24, .06, u); plate((-.66 - .13 * i, 3.62, .19), (0, .1, 1), (1, 0, 0), .20, .24, .05, u, G2 if i == 1 else G_)
    for i in range(4): p = V(-1.02 - .15 * i, 3.80 + .03 * math.sin(i), -.04); spur([p, p + V(.10, .22 - .02 * i, -.05), p + V(.30, .42 - .05 * i, -.04)], .062, f)
    for a0 in (.5, 1.9, 3.4, 5.0): line([V(-.70 - .16 * k, 3.62 + math.cos(a0 + .35 * math.sin(k * 2)) * (.185, .175, .20, .245, .262, .235, .19)[k], .015 + math.sin(a0 + .35 * math.sin(k * 2)) * (.185, .175, .20, .245, .262, .235, .19)[k]) for k in range(2, 7)], .034, f, 18)
    for a0 in (-.9, .1, 1.0): line([V(-.60, 3.74, 0) + U(V(-.35 - .2 * k, .9 - .38 * k, math.sin(a0) * 1.1)) * (.36 + .012 * k) for k in range(5)], .026, chest, 14)
    # the hand
    W = V(-1.72, 3.60, .06); B.ell(W + V(-.14, 0, 0), (.27, .125, .235), mat=G_, tex=0, bone=h, k=.03); [plate(W + V(-.10 - .02 * i, .115, (i - 1) * .13), (-.1, 1, 0), (1, 0, 0), .15, .30, .06, h) for i in range(3)]
    for i in range(5):
        th = i == 4; z = (i - 1.5) * .125 if not th else .235; b = W + V(-.32 if not th else -.02, -.01, z); d = U((-1, -.05, (i - 1.5) * .17) if not th else (-.62, -.25, .75)); l = (.30, .35, .34, .28, .27)[i]; j = B.joint(f'f{i}_x', h, b)
        up = V(0, 1, 0); k1 = b + d * l + up * .07; k2 = k1 + d * l * .70 - up * .16; B.fib(b, k1, .062, .050, mat=G_, tex=0, bone=j, k=.02); B.fib(k1, k2, .050, .040, mat=G_, tex=0, bone=j, k=.014)
        for u_, w_ in ((.30, .17), (.80, .15)): plate(lerp(b, k1, u_) + up * .045, up + d * .2, d * -1, w_, .24, .045, j, G2)
        plate(lerp(k1, k2, .45) + up * .035, up + d * .4, k1 - k2, .12, .22, .04, j, G2); spur([k1 + up * .02, k1 + up * .10 - d * .06, k1 + up * .16 - d * .16], .034, j, n=8)
        c0 = [k2 - d * .04 + up * .02, k2 + d * .20 - up * .07, k2 + d * .40 - up * .30, k2 + d * .46 - up * .62, k2 + d * .38 - up * .92]
        if th: c0 = [k2 + (q - k2) * .72 for q in c0]
        P = spline(c0, 22); side = U(np.cross(d, up))
        for q in range(22): # a blade: thin across, deep along its bend, sharp at the end
            w0, w1 = [.060 * (1 - z / 22) ** .8 + .002 for z in (q, q + 1)]; B.fib(P[q], P[q + 1], w0, w1, mat=G2, tex=0, bone=j, k=.006, n=side, f=.62)
        line([P[2] + up * .050 + d * .012, P[7] + up * .036 + d * .036, P[12] + d * .042, P[17] + d * .026], .016, j, 10)
    # it has not reached his face. A horn, out of his hair
    B.bone = head
    spur([HC + V(-.17, .20, .02), HC + V(-.46, .36, .0), HC + V(-.66, .74, .12), HC + V(-.50, 1.14, .38)], .115, head, n=30); spur([HC + V(-.22, .10, -.04), HC + V(-.52, .10, -.16), HC + V(-.68, .32, -.14)], .062, head)
    for i in range(5): p = V(-.12 - .05 * i, 3.72 - .16 * i, -.26); spike(B, p, (-.35, .35, -1), .42 - .05 * i, .060, (0, .3, 0), mat=G_, tex=0, bone=chest)
    # carved apart, so that nothing is torn where one piece bends against the next
    kin = lambda q: q in (A['for'],) or (B.bones[q]['parent'] >= 0 and kin(B.bones[q]['parent']))
    move = [-1.0 if kin(q) else -.85 if q == A['upr'] else 0 for q in range(len(B.bones))]
    for r in B.p:
        m = move[int(r[17])]; r[1] += m
        if r[0] in (0, 3): r[4] += m
        if r[0] == 3: r[22] += m
    for q, m in enumerate(move): B.bones[q]['at'][0] += m
    return {SKIN: ('#c8a294', '#744a54', '#ecd0c4', .10, None, 0), G_: ('#1c1826', '#07060c', '#6c6488', .95, None, 0), G2: ('#3a3450', '#120f1e', '#a49cc4', .98, None, 0), C3: ('#3c2a22', '#120b0a', '#84685a', .3, None, 0), PAPER: ('#948a7c', '#3c342e', '#d8d0c0', .05, None, 0), IRON: ('#3c3a42', '#100e14', '#8c8898', .8, None, 0), GOLD: ('#7c6438', '#281a0c', '#dcbc7c', .95, None, 0)}
def goldcaptain():
    """Nobody gets past him. In the end there was no telling him from the gate."""
    ST_, DK = PLATE, IRON; O = lambda **k: {**dict(k=.008, tex=0), **k}
    rim = lambda pts, r=.020, bone=None, n=14, mat=GOLD: B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.004)
    arc = lambda c, rx, rz, a0, a1, n=9, y=lambda a: 0: [V(*c) + V(math.sin(a) * rx, y(a), math.cos(a) * rz) for a in np.linspace(a0, a1, n)]
    def merlons(c, rx, rz, a0, a1, n, h, w, bone, out=0.0, th=.030, y=lambda a: 0): # battlements, and the wall they stand on
        for a in np.linspace(a0, a1, n):
            q = V(math.sin(a) * rx, 0, math.cos(a) * rz); d = U((math.sin(a), 0, math.cos(a))); p = V(*c) + q + V(0, y(a), 0); up = U(V(0, 1, 0) + d * out); x = U(np.cross(up, d)); z = np.cross(x, up); B.box(p + up * h * .5, (w, h * .62, th), axes=[x, up, z], rnd=.010, k=.006, mat=ST_, tex=0, bone=bone); B.box(p + up * h * 1.10, (w * 1.16, .016, th * 1.4), axes=[x, up, z], rnd=.006, k=.003, mat=GOLD, tex=0, bone=bone)
    for e, q in ((-1, 'r'), (1, 'l')): # the arms are carved further out, so that nothing is lost where the shoulders cover them
        for n, d in (('up', .85), ('fo', 1.0), ('ha', 1.0)): B.bones[A[n + q]]['at'][0] += e * d
    # the helm: a skull of old gold shut up in dark steel
    B.bone = head
    B.ell(HC + V(0, .15, -.09), (.345, .285, .36), **O(mat=ST_, k=.012)); B.box(HC + V(0, -.14, .34), (.215, .30, .22), op=1, k=.02, rnd=.05, mat=ST_, tex=0)
    rim([HC + V(-.34, .06, .04), HC + V(-.27, .20, .21), HC + V(0, .235, .30), HC + V(.27, .20, .21), HC + V(.34, .06, .04)], .030, head); B.box(HC + V(0, .30, .285), (.055, .085, .03), (-.5, 0, math.pi / 4), rnd=.01, k=.004, mat=GOLD, tex=0)
    for e in PM:
        B.box(HC + V(e * .315, -.15, .02), (.030, .24, .13), (0, e * .16, e * -.06), rnd=.018, **O(mat=ST_)); rim([HC + V(e * .345, .05, .10), HC + V(e * .345, -.10, .165), HC + V(e * .325, -.28, .14), HC + V(e * .325, -.40, .03)], .018, head)
        P = horn_([HC + V(e * .27, .16, -.06), HC + V(e * .66, .20, -.12), HC + V(e * .98, .46, .06), HC + V(e * .96, .86, .30), HC + V(e * .80, 1.10, .46)], .150, head, n=26); [B.tor(P[q], (.137, .118, .098)[l], .018, P[q + 1] - P[q - 1], 1.4, mat=GOLD, tex=0, bone=head) for l, q in enumerate((4, 7, 10))]
    Sk(1.36, (0, -.03, .05), snout=.27, w=1.10, fang=.95, gape=.30, brow=2.1, eyes=((.112, .040, .20, 1.08),), teeth=8, mat=GOLD, tex=4, nose=False, crown=False, tongue=False); B.bone = head
    for q in PM:
        for i in range(12): B.curve([HC + V(q * .035, .38 - .024 * i, .20 - .062 * i), HC + V(q * .06, .82 - .050 * i, .10 - .080 * i), HC + V(q * .05 + .03 * (-1) ** i, 1.10 - .085 * i, -.22 - .115 * i)], horn(.062, .6), 10, mat=C1, tex=5, bone=head)
    # the breastplate is a gatehouse: an arch, a grate that is down, and the fire of the hall behind it
    B.bone = chest; B.ell((0, 3.42, .0), (.56, .46, .47), **O(mat=ST_)); B.ell((0, 3.62, .02), (.60, .26, .40), **O(mat=ST_, k=.05))
    B.box((0, 3.32, .44), (.185, .235, .17), op=1, k=.006, rnd=.01, mat=DK, tex=0); B.ell((0, 3.555, .44), (.185, .15, .17), op=1, k=.006, mat=DK, tex=0); B.box((0, 3.36, .275), (.17, .26, .020), rnd=.01, k=.003, mat=GLOW, tex=0)
    F = lambda x, y: V(x, y, .505 - .25 * x * x - .16 * (y - 3.42) ** 2)
    rim([F(-.215, 3.06), F(-.215, 3.30), F(-.215, 3.54), F(-.13, 3.69), F(0, 3.74), F(.13, 3.69), F(.215, 3.54), F(.215, 3.30), F(.215, 3.06)], .036, chest, 26)
    for i in range(5): x = (i - 2) * .080; t = 3.70 - 5 * x * x; B.fib(F(x, t) - V(0, 0, .035), F(x, 3.13) - V(0, 0, .035), .020, .020, k=.003, mat=DK, tex=0); B.curve([F(x, 3.15) - V(0, 0, .035), F(x, 3.02) - V(0, 0, .020)], horn(.034, .8), 4, k=.003, mat=DK, tex=0, bone=chest)
    for y in (3.24, 3.38, 3.52): B.fib(F(-.19, y) - V(0, 0, .020), F(.19, y) - V(0, 0, .020), .016, .016, k=.003, mat=DK, tex=0)
    for e in PM:
        rim([V(e * .27, 3.76, .33), V(e * .42, 3.60, .345), V(e * .44, 3.36, .33), V(e * .30, 3.10, .40)], .018, chest); [B.ell((e * x, y, z), (.028,) * 3, k=.004, mat=GOLD, tex=0) for x, y, z in ((.33, 3.52, .42), (.35, 3.34, .42), (.30, 3.18, .43))]
    B.box((0, 3.80, .425), (.075, .075, .03), (-.25, 0, math.pi / 4), rnd=.01, k=.004, mat=GOLD, tex=0)
    lean = lambda a: -.10 * max(0, math.cos(a)) ** 2; B.tor((0, 3.84, -.02), .30, .055, (0, 1, 0), 1.9, mat=ST_, tex=0); merlons((0, 3.88, -.04), .40, .38, 1.25, 2 * math.pi - 1.25, 8, .21, .072, chest, .42)
    # each shoulder a tower
    for e in PM:
        c = V(e * .74, 3.80, -.01); B.ell(c, (.40, .31, .41), (0, 0, -e * .34), **O(mat=ST_)); n = U((e * .36, 1, 0)); x = U(np.cross((0, 0, 1), n)) # the crown of the tower
        for a in np.linspace(0, 2 * math.pi, 9)[:-1]: d = x * math.sin(a) + V(0, 0, 1) * math.cos(a); t = np.cross(n, d); p = c + n * .235 + d * .235; B.box(p + n * .06, (.066, .105, .034), axes=[t, n, d], rnd=.010, k=.006, mat=ST_, tex=0); B.box(p + n * .172, (.078, .016, .046), axes=[t, n, d], rnd=.006, k=.003, mat=GOLD, tex=0)
        B.tor(c + n * .215, .262, .030, n, mat=GOLD, tex=0); spike(B, c + n * .20, n + V(e * .25, 0, -.12), .62, .105, (-e * .1, .2, 0), mat=HORN)
        for j in range(2): r_ = (.405, .43)[j]; B.tor(c - n * (.03 + .12 * j), r_, .034, n, 1.9, mat=(DK, ST_)[j], tex=0, bone=chest); B.tor(c - n * (.085 + .12 * j), r_ + .024, .016, n, mat=GOLD, tex=0, bone=chest)
        for a in (.0, .62, 1.24, 1.86, 2.48, 3.1): d = x * math.sin(a) + V(0, 0, 1) * math.cos(a); B.ell(c + n * .10 + d * .375, (.030,) * 3, k=.004, mat=GOLD, tex=0, bone=chest)
        f = A['up' + ('r' if e < 0 else 'l')]
        for i in range(3): p = V(e * (1.55 + .125 * i), 3.62, -.01); B.tor(p, .235 - .022 * i, .036, (1, 0, 0), 2.6, mat=(ST_, DK, ST_)[i], tex=0, bone=f); B.tor(p + V(e * .075, 0, 0), .247 - .022 * i, .015, (1, 0, 0), mat=GOLD, tex=0, bone=f)
        # forearms like doors
        f = A['fo' + ('r' if e < 0 else 'l')]; B.ell((e * 1.97, 3.62, -.02), (.155, .165, .165), **O(mat=ST_, bone=f)); spike(B, (e * 1.95, 3.62, -.13), (-e * .3, .1, -1), .24, .060, mat=HORN, bone=f)
        B.fib((e * 2.07, 3.62, .0), (e * 2.50, 3.62, .03), .185, .110, **O(mat=ST_, bone=f)); [B.tor((e * x, 3.62, z), r, .021, (1, 0, .05 * e), mat=GOLD, tex=0, bone=f) for x, r, z in ((2.05, .190, 0), (2.30, .155, .015), (2.50, .118, .03))]
        for i in range(3): y = .09 * (i - 1); B.box((e * 2.26, 3.76 - abs(y) * .45, .0 + y), (.21, .040, .020), (0, 0, -e * .17), rnd=.008, k=.005, mat=DK if i % 2 else ST_, tex=0, bone=f); B.ell((e * 2.40, 3.775 - abs(y) * .4, y), (.022,) * 3, k=.003, mat=GOLD, tex=0, bone=f)
        B.box((e * 2.685, 3.685, .03), (.075, .022, .085), (0, 0, -e * .10), rnd=.015, k=.006, mat=ST_, tex=0, bone=A['ha' + ('r' if e < 0 else 'l')])
    # the waist in hoops, the belt with a face on it, and the keys
    B.bone = hips
    for i in range(3): B.tor((0, 3.02 - .115 * i, .0), .40 - .012 * i, .050, (0, 1, 0), 1.55, mat=(ST_, DK, ST_)[i], tex=0, bone=hips); B.tor((0, 2.955 - .115 * i, .0), .425 - .012 * i, .015, (0, 1, 0), mat=GOLD, tex=0, bone=hips)
    B.tor((0, 2.62, .0), .43, .065, (0, 1, 0), 1.3, mat=DK, tex=0); skull(B, V(0, 2.66, .45), (0, -.30, 1), .52, hips, hips, snout=.22, w=1.15, fang=1.3, gape=.20, brow=1.8, eyes=((.112, .040, .20, 1.3),), teeth=5, mat=GOLD, tex=0, crown=False, tongue=False); B.bone = hips; [horn_([V(q * .10, 2.76, .44), V(q * .27, 2.80, .46), V(q * .32, 2.98, .54)], .052, hips, n=9) for q in PM]
    for i in range(7): # plates over the hips, front left open for the stride
        a = (.62, 1.12, 1.62, math.pi, -1.62, -1.12, -.62)[i]; d = V(math.sin(a), 0, math.cos(a)); t = V(d[2], 0, -d[0])
        for j in range(2 if i in (0, 6) else 3): up = U(V(0, 1, 0) - d * .30); z = np.cross(t, up); p = V(0, 2.50 - .185 * j, 0) + d * (.47 + .055 * j); B.box(p, (.150 + .008 * j, .125, .024), axes=[t, up, z], rnd=.012, k=.006, mat=(ST_, DK, ST_)[j], tex=0, bone=hips); rim([p - t * .155 - up * .118 + d * .015, p - up * .150 + d * .015, p + t * .155 - up * .118 + d * .015], .016, hips, 6)
    r = V(.0, 2.44, .66); B.tor(r, .105, .016, (.35, 0, 1), mat=GOLD, tex=0, bone=hips)
    for i, l in enumerate((.42, .52, .36)): d = U((.16 * (i - 1) + .10, -1, .10)); a = r + V(.05 * (i - 1), -.10, .03 * i); z = a + d * l; B.tor(a - d * .02, .040, .013, (.35, 0, 1), mat=GOLD, tex=0, bone=hips); B.fib(a, z, .017, .017, k=.003, mat=GOLD, tex=0); [B.box(z - d * q + V(.050, 0, 0), (.046, .017, .014), rnd=.004, k=.003, mat=GOLD, tex=0) for q in (.02, .085)]
    # legs he does not mean to move; carved to one side, each hung on its own bone
    for e, s in ((-1, 'r'), (1, 'l')):
        x = e * 1.15; th = B.joint('th_' + s, hips, (x, 2.80, 0)); sh = B.joint('sh_' + s, th, (x, 1.432, 0)); ft = B.joint('ft_' + s, sh, (x, .247, 0))
        B.fib((x, 2.50, 0), (x, 1.68, 0), .285, .235, **O(mat=ST_, bone=th)); [B.tor((x, y, 0), q, .019, (0, 1, 0), mat=GOLD, tex=0, bone=th) for y, q in ((2.18, .272), (1.80, .248))]; B.box((x, 2.10, .235), (.028, .34, .04), rnd=.01, k=.01, mat=ST_, tex=0, bone=th)
        B.ell((x, 1.44, .05), (.235, .205, .235), **O(mat=ST_, bone=sh)); [B.tor((x, 1.44, .05), .205 - .07 * j, .017, (0, .12, 1), mat=GOLD, tex=0, bone=sh) for j in range(0)]; B.box((x, 1.47, .275), (.075, .13, .03), (-.05, 0, 0), rnd=.012, k=.006, mat=GOLD, tex=0, bone=sh); [horn_([V(x, 1.50, .24), V(x, 1.64, .34), V(x, 1.84, .38)], .085, sh, n=9) for q in (0,)]
        B.curve([(x, 1.26, -.02), (x, 1.02, -.045), (x, .66, -.02), (x, .34, .0)], lambda u: .245 + .030 * math.sin(math.pi * min(1, u * 1.6)) - .060 * u, 12, mat=ST_, tex=0, bone=sh, k=.008); B.box((x, .80, .225), (.030, .40, .045), (-.05, 0, 0), rnd=.012, k=.012, mat=ST_, tex=0, bone=sh)
        [B.tor((x, y, z), q, .021, (0, 1, 0), mat=GOLD, tex=0, bone=sh) for y, q, z in ((1.24, .262, -.02), (.80, .255, -.03), (.36, .212, 0))]
        for i in range(4): u = i / 3; B.ell((x, .13 + .08 * (1 - u), .06 + .17 * i), (.185 - .018 * i, .175 - .038 * i, .165), **O(mat=(ST_, DK)[i % 2], bone=ft)); 
        B.ell((x, .13, -.10), (.165, .19, .16), **O(mat=ST_, bone=ft)); B.fib((x, .035, -.10), (x, .03, .48), .150, .120, n=(0, 1, 0), f=.28, k=.012, mat=DK, tex=0, bone=ft); spike(B, (x, .10, .62), (0, .12, 1), .20, .075, mat=GOLD, tex=0, bone=ft); spike(B, (x, .20, -.22), (0, .25, -1), .20, .040, mat=GOLD, tex=0, bone=ft)
    return {C1: ('#6a161a', '#200407', '#c04a42', .3, None, 0), GOLD: ('#7c5a2a', '#241408', '#e4c484', .95, '#3a1c14', .45), PLATE: ('#34303c', '#0b0910', '#8e8698', .92, '#4a2c1c', .28), IRON: ('#1e1b24', '#07060a', '#645c6c', .85, '#3c2014', .3), GLOW: BASE[GLOW], HORN: ('#1f181c', '#070508', '#7a6860', .6, None, 0)}
def orderking():
    """Everything in its place. Everyone in their place. He shows no one a face to argue with."""
    gold = lambda pts, r=.012, bone=chest, n=14, mat=GOLD: B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    arc = lambda c, rx, rz, a0, a1, y=lambda a: 0, n=13: [V(*c) + V(math.sin(a) * rx, y(a), math.cos(a) * rz) for a in np.linspace(a0, a1, n)]
    cut = lambda c, r, rot=(0, 0, 0): B.ell(c, r, rot, op=1, k=.012, mat=IRON, tex=0)
    # a mask of old gold, made as a face is made: brow, cheek, long nose, a mouth that has never smiled
    B.ell(HC + V(0, .03, -.05), (.235, .275, .245), mat=IRON, tex=0, bone=head, k=.02)
    B.ell(HC + V(0, .03, .07), (.176, .215, .170), mat=GOLD, tex=0, bone=head, k=.02)
    B.ell(HC + V(0, -.115, .105), (.105, .120, .125), mat=GOLD, tex=0, bone=head, k=.05)
    for e in PM:
        B.ell(HC + V(e * .095, -.035, .185), (.066, .044, .050), (0, 0, e * .35), mat=GOLD, tex=0, bone=head, k=.028)
        cut(HC + V(e * .078, .040, .258), (.052, .027, .048), (0, 0, e * .16))
        B.ell(HC + V(e * .078, .036, .212), (.030, .010, .012), (0, 0, e * .16), mat=GLOW, tex=0, bone=head, k=.001)
        B.curve([HC + V(e * .016, .070, .254), HC + V(e * .080, .100, .244), HC + V(e * .160, .072, .178)], lambda u: .026 - .014 * u, 10, mat=GOLD, tex=0, bone=head, k=.018)
        gold([HC + V(e * .074, .006, .236), HC + V(e * .090, -.070, .232), HC + V(e * .084, -.150, .200)], .0045, head, mat=IRON)
        gold([HC + V(e * .150, .02, .170), HC + V(e * .118, -.11, .190), HC + V(e * .062, -.20, .196)], .0045, head, mat=IRON)
    B.curve([HC + V(0, .085, .250), HC + V(0, -.005, .268), HC + V(0, -.068, .282)], lambda u: .013 + .013 * u, 9, mat=GOLD, tex=0, bone=head, k=.014)
    B.box(HC + V(0, -.128, .236), (.046, .0055, .034), op=1, k=.004, rnd=.003, mat=IRON, tex=0)
    gold([HC + V(.020, .215, .185), HC + V(.052, .140, .235), HC + V(.034, .095, .250), HC + V(.078, .062, .262)], .0042, head, mat=IRON) # the one thing out of place
    # a beard of long locks, squared off at the foot
    for i in range(7):
        x = (i - 3) * .030; B.curve([HC + V(x * .8, -.180, .185 - abs(x) * .5), HC + V(x, -.30, .205 - abs(x) * .4), HC + V(x * 1.12, -.445, .165 - abs(x) * .3)], lambda u: .020 - .005 * u, 9, mat=IRON if i % 2 else PLATE, tex=0, bone=head, k=.004)
    for y, z in ((-.300, .222), (-.420, .190)): gold(arc(HC + V(0, y, z - .16), .120, .18, -.62, .62), .009, head)
    # the crown: slender points, tallest before and lower toward the back, the same on either hand
    B.tor(HC + V(0, .205, -.03), .228, .030, (0, 1, 0), 2.0, mat=GOLD, tex=0, bone=head); gold(arc(HC + V(0, .248, -.03), .232, .232, 0, 2 * math.pi, n=33), .008, head, 40)
    for i in range(11):
        a = (i - 5) * .54; d = V(math.sin(a), 0, math.cos(a)); o = HC + d * .230 + V(0, .23, -.03); h = .46 - .058 * abs(i - 5) if i % 2 else .20 - .012 * abs(i - 5)
        B.curve([o, o + d * .030 + V(0, h * .55, 0), o + d * .014 + V(0, h, 0)], lambda u: .026 * (1 - u) ** .8 + .003, 9, mat=GOLD, tex=0, bone=head, k=.004)
        if i % 2: B.ell(o + d * .030 + V(0, .004, 0), (.022, .032, .018), mat=C1, tex=0, bone=head, k=.002)
    # a tall collar of steel behind his head, one smooth sweep
    for i in range(13):
        a0 = math.pi - 1.50 + i * .25; a1 = a0 + .25; top = lambda a: 4.52 - .30 * (abs(a - math.pi) / 1.6) ** 2
        lo = lambda a: V(math.sin(a) * .29, 3.80, -.02 + math.cos(a) * .27); hi = lambda a: V(math.sin(a) * .50, top(a), -.04 + math.cos(a) * .44)
        B.quad(lo(a0), lo(a1), hi(a1), hi(a0), th=.016, mat=IRON if i % 2 else PLATE, tex=0, bone=chest, k=.004)
        gold([hi(a0), hi(a1)], .014, n=4); gold([lo(a0) + V(0, .02, -.012), hi(a0) + V(0, -.02, -.02)], .006, n=4)
    # shoulders: three thin curved lames a side, each lapped over the next, edged in gold
    for e in PM:
        f = A['up' + ('r' if e < 0 else 'l')]; t = V(0, 0, 1)
        for j, (x, y, a, r, tilt) in enumerate(((.56, 3.82, .175, .215, .30), (.68, 3.765, .120, .192, .50), (.77, 3.705, .095, .170, .70))):
            c = V(e * x, y, 0); X = V(e * math.cos(tilt), -math.sin(tilt), 0); N = V(e * math.sin(tilt), math.cos(tilt), 0)
            B.ell(c, (a, .056, r), (0, 0, -e * tilt), mat=(PLATE, IRON, PLATE)[j], tex=0, bone=f, k=.003)
            B.ell(c - N * .048, (a * .93, .056, r * .94), (0, 0, -e * tilt), op=1, k=.006, mat=IRON, tex=0, bone=f)
            gold([c + X * a * math.cos(q) - N * .006 + t * r * math.sin(q) for q in np.linspace(-math.pi / 2, math.pi / 2, 17)], .012, f, 24)
            for z in PM: gold([c + X * a * math.cos(q) * .98 + t * z * r * .99 * math.sin(q) * 0 + t * z * r * math.sin(q) for q in np.linspace(0, math.pi / 2, 6)], .006, f, 8)
        c = V(e * .55, 3.895, 0); B.curve([c + V(-e * .10, -.01, 0), c + V(0, .045, 0), c + V(e * .12, -.01, 0)], lambda u: .014, 8, mat=GOLD, tex=0, bone=f, k=.003)
    # the breastplate: dark steel, ridged down the middle, waisted
    B.ell((0, 3.52, .08), (.345, .285, .275), mat=PLATE, tex=0, bone=chest, k=.02); B.ell((0, 3.28, .07), (.255, .210, .225), mat=PLATE, tex=0, bone=chest, k=.08)
    F = lambda x, y, d=0: V(x, y, .08 + .275 * math.sqrt(max(0, 1 - (x / .345) ** 2 - ((y - 3.52) / .285) ** 2)) + d)
    B.curve([(0, 3.76, .25), (0, 3.56, .372), (0, 3.34, .322), (0, 3.14, .27)], lambda u: .016, 12, mat=PLATE, tex=0, bone=chest, k=.03)
    gold([F(x, 3.74 - .20 * (1 - (x / .27) ** 2), .012) for x in np.linspace(-.27, .27, 13)], .012)
    for e in PM: gold([F(e * x, y, .012) for x, y in ((.27, 3.70), (.24, 3.55), (.16, 3.42), (.05, 3.34))], .007)
    B.box(F(0, 3.55, .022), (.048, .048, .016), (0, 0, math.pi / 4), rnd=.008, k=.003, mat=GOLD, tex=0, bone=chest); B.ell(F(0, 3.55, .046), (.026, .030, .016), mat=C1, tex=0, bone=chest, k=.002)
    for i in range(3): y = 3.17 - .085 * i; B.tor((0, y, .03), .245 + .014 * i, .030, (0, 1, 0), 1.6, mat=(PLATE, IRON, PLATE)[i], tex=0, bone=hips); B.tor((0, y - .036, .03), .258 + .014 * i, .008, (0, 1, 0), mat=GOLD, tex=0, bone=hips)
    B.tor((0, 3.80, .0), .205, .042, (0, 1, 0), 1.6, mat=IRON, tex=0, bone=chest); B.tor((0, 3.835, .0), .215, .009, (0, 1, 0), mat=GOLD, tex=0, bone=chest)
    return {PLATE: ('#32303e', '#0a0910', '#948ea6', .95, '#3c2418', .25), IRON: ('#1c1a24', '#06050a', '#625c72', .85, None, 0), GOLD: ('#8c7038', '#241606', '#f0d898', .95, '#4a2810', .35), C1: ('#6a101a', '#1c0206', '#d04858', .7, None, 0)}

def hunter():
    """Four hundred and six on his wall, and one empty nail. He can wait."""
    line = lambda pts, r=.010, bone=chest, n=14, mat=C1: B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    arc = lambda c, rx, rz, a0, a1, y=lambda a: 0, n=13: [V(*c) + V(math.sin(a) * rx, y(a), math.cos(a) * rz) for a in np.linspace(a0, a1, n)]
    def tooth(o, d, l, r, bone, mat=BONE): o, d = V(*o), U(d); B.curve([o, o + d * l * .55 + V(0, 0, .012), o + d * l], lambda u: r * (1 - u) + .0025, 7, mat=mat, tex=0, bone=bone, k=.002)
    # the hat: wide, ragged, pulled low. Its brim tips down in front and to one side
    tilt = lambda a, r: HC + V(math.sin(a) * r, .245 - .040 * math.cos(a) * r / .50 - .030 * math.sin(a) * r / .50, -.03 + math.cos(a) * r * .94)
    N = 30
    for i in range(N):
        a0, a1 = i * 2 * math.pi / N, (i + 1) * 2 * math.pi / N; R0 = .235; R1 = .50 + .045 * math.sin(i * 2.7) - (.085 if i == 9 else 0); R2 = .50 + .045 * math.sin((i + 1) * 2.7) - (.085 if i + 1 == 9 else 0)
        B.quad(tilt(a0, R0), tilt(a1, R0), tilt(a1, R2) - V(0, .030, 0), tilt(a0, R1) - V(0, .030, 0), th=.014, mat=C2, tex=0, bone=head, k=.004)
        line([tilt(a0, R1) - V(0, .028, 0), tilt(a1, R2) - V(0, .028, 0)], .011, head, 4)
    B.ell(HC + V(0, .295, -.04), (.232, .160, .240), mat=C2, tex=0, bone=head, k=.02); B.ell(HC + V(.02, .400, -.08), (.165, .105, .170), mat=C2, tex=0, bone=head, k=.05)
    line(arc(HC + V(0, .265, -.035), .238, .246, 0, 2 * math.pi, n=33), .022, head, 36, C1)
    for i in range(11): a = (i - 5) * .30; tooth(HC + V(math.sin(a) * .250, .272, -.035 + math.cos(a) * .258), (math.sin(a) * .4, 1, math.cos(a) * .4), .085 + .045 * (i % 3 == 0), .020, head)
    B.curve([HC + V(-.22, .22, .02), HC + V(-.34, .42, -.12), HC + V(-.36, .66, -.34)], lambda u: .026 * (1 - u) + .003, 9, mat=C1, tex=0, bone=head, k=.004)
    for i in range(7): u = i / 6; o = HC + V(-.22 - .14 * u ** .6, .24 + .40 * u, .01 - .34 * u ** 1.4); [B.quad(o, o + V(0, .035, -.02), o + V(e * .075 * (1 - u * .6), .025, -.11), o + V(e * .055 * (1 - u * .6), -.015, -.09), th=.006, mat=C1, tex=0, bone=head, k=.002) for e in PM]
    # under the brim, weathered skin in shadow, a hard brow and two eyes that have not blinked in years
    B.ell(HC + V(0, .02, -.02), (.178, .225, .195), mat=SHADE, tex=0, bone=head, k=.02)
    B.curve([HC + V(-.16, .065, .13), HC + V(-.07, .092, .185), HC + V(0, .070, .195), HC + V(.07, .092, .185), HC + V(.16, .065, .13)], lambda u: .024, 16, mat=SHADE, tex=0, bone=head, k=.02)
    B.curve([HC + V(0, .06, .19), HC + V(0, -.03, .225), HC + V(0, -.09, .22)], lambda u: .018 + .012 * u, 7, mat=SHADE, tex=0, bone=head, k=.02)
    for e in PM:
        B.ell(HC + V(e * .070, .030, .190), (.033, .013, .016), (0, 0, e * .18), mat=GLOW, tex=0, bone=head, k=.001)
        for i in range(6): # his hair, gone to iron
            x = .150 + .016 * (i % 3); z = .08 - .052 * i; B.curve([HC + V(e * x, .17, z), HC + V(e * (x + .055), -.06, z - .035), HC + V(e * (x + .045 + .02 * (i % 2)), -.30 - .045 * (i % 3), z - .07)], lambda u: .019 * (1 - u) + .002, 9, mat=HAIRG, tex=0, bone=head, k=.006)
    line([HC + V(.030, .130, .185), HC + V(.075, .050, .208), HC + V(.098, -.01, .196)], .0045, head, 8, BONE)
    # a scarf wound over mouth and nose; only the eyes are left to see
    for i in range(5):
        y = -.085 - .050 * i; rx, rz = .178 + .010 * i, .212 + .006 * i; B.curve(arc(HC + V(0, y, .035), rx, rz, -math.pi, math.pi, lambda a: .022 * math.sin(a * 2 + i), 25), lambda u: .044, 28, mat=GREEN if i % 2 else GREEN2, tex=0, bone=head, k=.022)
    for e, l in ((-1, .62), (-.45, .44)): B.curve([HC + V(e * .13, -.26, .19), HC + V(e * .19, -.44, .27), HC + V(e * .22, -.26 - l, .30)], lambda u: .048 * (1 - u * .5), 10, mat=GREEN2, tex=0, bone=chest, f=.3, n=(0, 0, 1), k=.008)
    # the empty nail
    nail = V(0, 3.40, .39); line([V(-.19, 3.80, .19), V(-.09, 3.62, .34), nail, V(.09, 3.62, .34), V(.19, 3.80, .19)], .008, chest, 22)
    B.ell(nail, (.050, .022, .034), mat=IRON, tex=0, bone=chest, k=.003); B.fib(nail - V(0, .01, 0), nail + V(0, -.19, .015), .024, .016, mat=IRON, tex=0, bone=chest, k=.004); B.curve([nail + V(0, -.19, .015), nail + V(0, -.27, .018)], lambda u: .016 * (1 - u) + .002, 4, mat=IRON, tex=0, bone=chest, k=.002)
    # his tally: cords of teeth across the breast
    for row, (y, dip, n) in enumerate(((3.66, .10, 11), (3.49, .20, 15))):
        P = lambda u: V(-.31 + .62 * u, y - dip * math.sin(math.pi * u) - (.08 if row else 0) * u, .235 + .125 * math.sin(math.pi * u) + .012 * row)
        line([P(u) for u in np.linspace(0, 1, 17)], .0065, chest, 20)
        for k in range(n): u = (k + .5) / n; 0 if row == 0 and abs(u - .5) < .13 else tooth(P(u), ((u - .5) * .5, -1, .12), .070 + .030 * (k % 4 == 1), .017, chest)
    # a mantle of dragon hide over one shoulder, scale on scale
    f = A['upl']
    for row in range(4):
        x = .50 + .125 * row; n = 7 - row // 2; R = .245 - .022 * row
        for k in range(n):
            a = -1.45 + 2.9 * (k + .5 * (row % 2)) / (n - .5); o = V(x - .06, 3.66 + R * math.cos(a) - .02 * row, R * math.sin(a)); d = U((1, -.30 - .12 * row, .10 * math.sin(a))); side = U(np.cross(d, (0, math.cos(a), math.sin(a)))); tip = o + d * .235
            B.quad(o - side * .070, o + side * .070, tip + side * .018, tip - side * .018, th=.020, mat=GREEN if (row + k) % 3 else GREEN2, tex=0, bone=f, k=.004)
            B.curve([o + d * .03 + V(0, .022 * math.cos(a), .022 * math.sin(a)), tip + V(0, .016 * math.cos(a), .016 * math.sin(a))], lambda u: .011 * (1 - u) + .002, 5, mat=BONE, tex=0, bone=f, k=.002)
    skull(B, V(.66, 3.76, .14), (.75, .20, 1), .50, A['upl'], A['upl'], snout=.45, w=.95, fang=1.1, gape=.12, brow=1.5, eyes=((.112, .035, .20, 1.0),), teeth=6, mat=BONE, tex=0, crown=False, tongue=False)
    for e in PM: B.curve([V(.66 + e * .06, 3.85, .10), V(.66 + e * .15, 4.00, -.04), V(.66 + e * .20, 4.02, -.24)], lambda u: .030 * (1 - u) + .003, 9, mat=C2, tex=0, bone=A['upl'], k=.004)
    # the other arm carries his hooks' guard
    f = A['for']
    for k in range(4): x = -1.08 - .12 * k; B.tor((x, 3.62, .01), .100 - .006 * k, .030, (1, 0, 0), 2.2, mat=C1 if k % 2 else C2, tex=0, bone=f); tooth((x, 3.73 - .006 * k, .01), (-.3, 1, 0), .12 - .012 * k, .024, f)
    # the belt, a coil of chain on one hip, a jaw trap on the other
    B.tor((0, 2.92, .02), .285, .046, (0, 1, 0), 1.4, mat=C1, tex=0, bone=hips); B.tor((0, 2.84, .02), .295, .030, (.16, 1, 0), 1.2, mat=C2, tex=0, bone=hips)
    for k in range(3):
        c = V(-.335 - .012 * k, 2.68 - .03 * k, .05 + .02 * k); R = .165 - .012 * k
        for i in range(17): a = i * 2 * math.pi / 17; p = c + V(.20 * R * math.cos(a), R * math.sin(a), R * math.cos(a) * .9); B.tor(p, .030, .009, (1, 0, 0) if i % 2 else (.2, math.cos(a), -math.sin(a)), mat=IRON, tex=0, bone=hips)
    c = V(.30, 2.66, .24)
    for e in PM:
        J_ = [c + V(.175 * math.cos(a), e * .135 * math.sin(a), .02 * math.sin(a)) for a in np.linspace(0, math.pi, 13)]; line(J_, .017, hips, 16, IRON)
        for i in range(1, 8): a = i * math.pi / 8; tooth(c + V(.170 * math.cos(a), e * .128 * math.sin(a), .03), (0, -e, .35), .062, .014, hips, IRON)
    B.ell(c + V(0, 0, .02), (.050, .050, .022), mat=C1, tex=0, bone=hips, k=.003)
    return {C1: ('#5c4030', '#1c100a', '#b08c6c', .35, None, 0), C2: ('#342a24', '#0c0806', '#786454', .25, None, 0), GREEN: ('#2c4a40', '#08140f', '#7ca890', .7, '#1c3428', .25), GREEN2: ('#1c302c', '#050c0a', '#4c7468', .45, None, 0), SHADE: ('#4a3428', '#0e0806', '#8c6650', .15, None, 0), HAIRG: ('#8c857a', '#2c2824', '#d0c8ba', .4, None, 0), BONE: ('#a8987c', '#3c2c1c', '#f0e4c8', .5, None, 0), IRON: ('#3a363a', '#0c0a0c', '#948c90', .8, '#3c2014', .3)}

def ashcommander():
    """A siege commander. He had orders, and he carried them out thoroughly. The fire has not let him take off the armour."""
    line = lambda pts, r=.010, bone=chest, n=14, mat=GOLD: B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    arc = lambda c, rx, rz, a0, a1, y=lambda a: 0, n=13: [V(*c) + V(math.sin(a) * rx, y(a), math.cos(a) * rz) for a in np.linspace(a0, a1, n)]
    def scroll(c, x, y, r, bone, turns=1.6, w=.0055, way=1): # engraved scrollwork
        c, x, y = V(*c), U(x), U(y); line([c + (x * math.cos(way * t) + y * math.sin(way * t)) * r * (1 - .72 * t / (turns * 2 * math.pi)) for t in np.linspace(0, turns * 2 * math.pi, 22)], w, bone, 22)
    # the helm: a closed war helm, drawn down to a point, with one slit that burns
    B.ell(HC + V(0, .075, -.03), (.245, .250, .275), mat=IRON, tex=0, bone=head, k=.02)
    B.ell(HC + V(0, -.075, .065), (.190, .170, .215), mat=PLATE, tex=0, bone=head, k=.02)
    B.curve([HC + V(0, -.10, .235), HC + V(0, -.185, .265), HC + V(0, -.275, .215)], lambda u: .060 * (1 - u) + .006, 8, mat=PLATE, tex=0, bone=head, k=.03)
    B.box(HC + V(0, .032, .28), (.165, .019, .080), op=1, k=.005, rnd=.006, mat=IRON, tex=0); B.box(HC + V(0, -.045, .29), (.013, .075, .055), op=1, k=.005, rnd=.004, mat=IRON, tex=0)
    B.box(HC + V(0, .032, .248), (.135, .016, .016), rnd=.004, k=.001, mat=GLOW, tex=0, bone=head); B.box(HC + V(0, -.040, .252), (.011, .062, .014), rnd=.003, k=.001, mat=GLOW, tex=0, bone=head)
    for e in PM:
        line([HC + V(0, .072, .272), HC + V(e * .085, .082, .262), HC + V(e * .165, .062, .215), HC + V(e * .225, .085, .11)], .016, head)
        line([HC + V(e * .012, -.012, .292), HC + V(e * .095, -.002, .262), HC + V(e * .180, -.008, .175)], .009, head)
        line([HC + V(e * .180, -.04, .170), HC + V(e * .150, -.15, .185), HC + V(e * .030, -.262, .222)], .010, head)
        for k in range(3): line([HC + V(e * (.050 + .030 * k), -.085 - .006 * k, .262 - .022 * k), HC + V(e * (.050 + .030 * k), -.150 + .010 * k, .252 - .030 * k)], .006, head, 6, IRON)
        # swept wings of steel at the temples, three blades each
        for k, (up_, l) in enumerate(((.20, .46), (.10, .38), (.01, .28))):
            o = HC + V(e * .225, .085 - .052 * k, .02); B.curve([o, o + V(e * l * .42, up_ * .45, -l * .40), o + V(e * l * .52, up_ * 1.15, -l * .92)], lambda u: .030 * (1 - u) ** .8 + .002, 10, mat=GOLD if k == 0 else IRON, tex=0, bone=head, k=.004, f=.45, n=(e, 0, .3))
        B.ell(HC + V(e * .230, .040, .04), (.030, .052, .052), mat=GOLD, tex=0, bone=head, k=.003); B.ell(HC + V(e * .258, .040, .04), (.014, .022, .022), mat=C1, tex=0, bone=head, k=.002)
    scroll(HC + V(0, .135, .235), (1, 0, 0), (0, 1, -.35), .048, head, 1.4)
    # the crest: a tall comb of horsehair, rising from a bronze keel and falling down his back
    line([HC + V(0, .17, .235), HC + V(0, .31, .11), HC + V(0, .34, -.05), HC + V(0, .28, -.21)], .024, head, 18)
    for i in range(34):
        u = i / 33; o = HC + V(0, .20 + .15 * math.sin(math.pi * min(1, u * 1.15)), .20 - .42 * u)
        for q, dx in ((0, 0), (1, -.030), (2, .030)):
            h = (.47 - .07 * u) * (1 - .10 * q) + .03 * ((i * 7 + q) % 3); B.curve([o + V(dx * .4, 0, 0), o + V(dx, h * .80, -.07 - .05 * u), o + V(dx * 1.5, h * .62 - .52 * u ** 2, -.26 - .34 * u)], lambda t: .017 * (1 - t) + .003, 10, mat=C1 if (i + q) % 4 else C2, tex=0, bone=head, k=.008)
    for i in range(2, 34, 3):
        u = i / 33; o = HC + V(0, .20 + .15 * math.sin(math.pi * min(1, u * 1.15)), .20 - .42 * u); h = .47 - .07 * u; B.ell(o + V(.012 * (-1) ** i, h * .80, -.07 - .05 * u), (.011, .026, .011), mat=GLOW, tex=0, bone=head, k=.002)
    # the gorget: two high collars of plate
    for y, r, m in ((3.80, .235, IRON), (3.875, .205, PLATE)): B.tor((0, y, .0), r, .036, (0, 1, 0), 1.9, mat=m, tex=0, bone=chest); line(arc((0, y + .034, .0), r + .006, r + .006, 0, 2 * math.pi, n=33), .008, chest, 36)
    # the breastplate: a ridge, a waist, a bronze border, and the fire showing at the seam
    B.ell((0, 3.52, .07), (.360, .300, .280), mat=PLATE, tex=0, bone=chest, k=.02); B.ell((0, 3.27, .06), (.265, .220, .230), mat=PLATE, tex=0, bone=chest, k=.08)
    F = lambda x, y, d=0: V(x, y, .07 + .28 * math.sqrt(max(0, 1 - (x / .36) ** 2 - ((y - 3.52) / .30) ** 2)) + d)
    B.curve([(0, 3.77, .24), (0, 3.57, .368), (0, 3.34, .318), (0, 3.13, .265)], lambda u: .016, 12, mat=PLATE, tex=0, bone=chest, k=.03)
    line([F(x, 3.73 - .14 * (1 - (x / .29) ** 2), .014) for x in np.linspace(-.29, .29, 13)], .013)
    for e in PM:
        line([F(e * x, y, .012) for x, y in ((.29, 3.70), (.27, 3.53), (.19, 3.39), (.04, 3.27))], .011)
        scroll(F(e * .155, 3.56, .010), (e, 0, -.4), (0, 1, 0), .070, chest); scroll(F(e * .105, 3.45, .012), (e, 0, -.3), (0, 1, 0), .038, chest, way=-1)
        line([F(e * x, y, .006) for x, y in ((.020, 3.32), (.085, 3.375), (.070, 3.43), (.140, 3.47))], .0075, chest, 10, GLOW)
    B.ell(F(0, 3.64, .030), (.052, .058, .024), mat=GOLD, tex=0, bone=chest, k=.003); B.ell(F(0, 3.64, .052), (.026, .030, .016), mat=GLOW, tex=0, bone=chest, k=.002)
    for k in range(7): a = k * 2 * math.pi / 7 + .2; B.curve([F(math.sin(a) * .050, 3.64 + math.cos(a) * .055, .022), F(math.sin(a) * .095, 3.64 + math.cos(a) * .100, .014)], lambda u: .013 * (1 - u) + .002, 4, mat=GOLD, tex=0, bone=chest, k=.002)
    # his rank: three tally bars, and a braided cord from the shoulder
    for k in range(3): line([F(-.235, 3.50 - .040 * k, .020), F(-.150, 3.49 - .040 * k, .024)], .010, chest, 5)
    for q, d in ((0, 0), (1, .06)): line([(-.44, 3.74 - d * .3, .24), (-.25, 3.46 - d, .37), (-.06, 3.50 - d * .8, .39), (.02, 3.62, .38)], .011, chest, 22, GOLD if q == 0 else C1)
    # the waist in lapped bands, a broad belt, and plates over the hips
    for i in range(3): y = 3.17 - .082 * i; B.tor((0, y, .03), .250 + .014 * i, .030, (0, 1, 0), 1.6, mat=IRON, tex=0, bone=hips); line(arc((0, y - .036, .03), .262 + .014 * i, .262 + .014 * i, 0, 2 * math.pi, n=33), .0075, hips, 36)
    B.tor((0, 2.895, .02), .305, .050, (0, 1, 0), 1.3, mat=IRON, tex=0, bone=hips); B.ell((0, 2.895, .335), (.078, .078, .030), mat=GOLD, tex=0, bone=hips, k=.004); B.ell((0, 2.895, .362), (.034, .034, .018), mat=GLOW, tex=0, bone=hips, k=.002)
    for e in PM:
        for j in range(3):
            c = V(e * (.315 + .030 * j), 2.80 - .165 * j, .06); t = U((e, 0, .55)); up = V(0, 1, 0); z = np.cross(t, up); B.box(c, (.028, .095, .135 - .010 * j), (0, 0, e * .16), rnd=.02, k=.004, mat=(PLATE, IRON, PLATE)[j], tex=0, bone=hips)
            line([c + V(e * .038, -.088, -.125), c + V(e * .046, -.108, 0), c + V(e * .038, -.088, .125)], .010, hips, 9)
            scroll(c + V(e * .034, 0, 0), (0, 0, 1), (0, 1, 0), .048, hips, 1.3)
    # shoulders: lapped lames. The left one is the greater, and stands like the rim of a siege shield
    for e in PM:
        f = A['up' + ('r' if e < 0 else 'l')]; t = V(0, 0, 1); g = 1.22 if e > 0 else .98
        for j, (x, y, a, r, tilt) in enumerate(((.555, 3.835, .180, .218, .28), (.675, 3.775, .125, .200, .50), (.775, 3.715, .100, .178, .70))):
            a, r = a * g, r * g; c = V(e * x, y + (.02 if e > 0 else 0), 0); X = V(e * math.cos(tilt), -math.sin(tilt), 0); N = V(e * math.sin(tilt), math.cos(tilt), 0)
            B.ell(c, (a, .056, r), (0, 0, -e * tilt), mat=(PLATE, IRON, PLATE)[j], tex=0, bone=f, k=.003)
            B.ell(c - N * .048, (a * .93, .056, r * .94), (0, 0, -e * tilt), op=1, k=.006, mat=IRON, tex=0, bone=f)
            line([c + X * a * math.cos(q) - N * .004 + t * r * math.sin(q) for q in np.linspace(-math.pi / 2, math.pi / 2, 17)], .013, f, 24)
            for q in (-.95, -.32, .32, .95): B.ell(c + X * a * .80 * math.cos(q) + N * .034 + t * r * .80 * math.sin(q), (.016,) * 3, mat=GOLD, tex=0, bone=f, k=.002)
        c = V(e * .545, 3.90, 0); scroll(c + V(e * .02, .002, .10), (e, -.3, 0), (0, .2, 1), .060, f); scroll(c + V(e * .02, .002, -.10), (e, -.3, 0), (0, .2, -1), .060, f)
    def crack(pts, bone, r=.0065): line(pts, r, bone, 16, GLOW)
    f = A['upl']
    for k in range(7):
        q = -1.2 + .4 * k; o = V(.56 + .175 * 1.22 * math.cos(.30) * math.cos(q), 3.855 - .175 * 1.22 * math.sin(.30) * math.cos(q), .218 * 1.22 * math.sin(q))
        B.curve([o, o + V(.055, .035, .015 * math.sin(q)), o + V(.075, .105 + .035 * (k % 3 == 1), .025 * math.sin(q))], lambda u: .030 * (1 - u) + .002, 7, mat=IRON, tex=0, bone=f, k=.012)
    crack([V(.53, 3.90, .17), V(.60, 3.875, .235), V(.585, 3.83, .255), V(.67, 3.795, .262)], f); crack([V(.66, 3.80, .235), V(.72, 3.755, .252), V(.71, 3.72, .262)], f)
    crack([F(-.02, 3.33, .012), F(-.075, 3.27, .016), F(-.055, 3.20, .012), F(-.12, 3.14, .006)], chest); crack([F(.03, 3.45, .014), F(.075, 3.50, .016), F(.14, 3.49, .014)], chest, .005)
    # the war skirt: strips of iron, burnt ragged at the ends
    for i in range(11):
        a = (i - 5) * .36; d = V(math.sin(a), 0, math.cos(a)); side = V(d[2], 0, -d[0]); l = .34 + .07 * ((i * 5) % 3); o = d * .335 + V(0, 2.86, .02); e_ = d * .455 + V(0, 2.86 - l, .02)
        B.quad(o - side * .050, o + side * .050, e_ + side * .058, e_ - side * .058, th=.015, mat=PLATE if i % 2 else IRON, tex=0, bone=hips, k=.004)
        line([o - side * .050 + d * .018, e_ - side * .058 + d * .018, e_ + d * .014 - V(0, .055, 0), e_ + side * .058 + d * .018, o + side * .050 + d * .018], .0075, hips, 16)
        for u in (.28, .62): B.ell(o * (1 - u) + e_ * u + d * .022, (.019,) * 3, mat=GOLD, tex=0, bone=hips, k=.002)
    # one leg is a tower of iron; the other went unarmoured long ago
    x = .95; th = B.joint('th_l', hips, (x, 2.80, 0)); sh = B.joint('sh_l', th, (x, 1.432, 0)); ft = B.joint('ft_l', sh, (x, .247, 0))
    for k in range(3):
        y = 2.30 - .27 * k; B.fib((x, y, .01), (x, y - .25, .01), .235 - .016 * k, .205 - .016 * k, mat=(PLATE, IRON, PLATE)[k], tex=0, bone=th, k=.006); line(arc((x, y - .25, .01), .222 - .016 * k, .222 - .016 * k, -2.0, 2.0, n=21), .016, th, 24)
    B.ell((x, 1.45, .08), (.215, .205, .215), mat=IRON, tex=0, bone=sh, k=.008); B.curve([(x, 1.52, .25), (x, 1.75, .31), (x, 1.98, .26)], lambda u: .070 * (1 - u) + .004, 9, mat=PLATE, tex=0, bone=sh, k=.02)
    B.ell((x, 1.45, .29), (.070, .070, .035), mat=GOLD, tex=0, bone=sh, k=.004); B.ell((x, 1.45, .322), (.032, .032, .018), mat=GLOW, tex=0, bone=sh, k=.002)
    B.curve([(x, 1.30, 0), (x, 1.02, -.02), (x, .66, -.01), (x, .34, 0)], lambda u: .200 + .034 * math.sin(math.pi * min(1, u * 1.5)) - .050 * u, 14, mat=PLATE, tex=0, bone=sh, k=.008)
    B.box((x, .84, .205), (.020, .38, .055), (-.04, 0, 0), rnd=.012, k=.02, mat=PLATE, tex=0, bone=sh)
    for y, r in ((1.22, .225), (.36, .170)): line(arc((x, y, 0), r, r, 0, 2 * math.pi, n=33), .018, sh, 36)
    for e_ in PM: scroll((x + e_ * .105, 1.04, .218), (e_, 0, -.45), (0, 1, 0), .072, sh)
    line([(x - .03, 1.20, .235), (x - .075, 1.02, .245), (x - .035, .93, .258), (x - .095, .76, .235), (x - .06, .62, .228)], .0085, sh, 18, GLOW); line([(x - .075, 1.02, .245), (x - .14, .98, .19)], .0065, sh, 8, GLOW)
    for k in range(4): u = k / 3; B.ell((x, .14 + .07 * (1 - u), .05 + .15 * k), (.180 - .016 * k, .160 - .032 * k, .150), mat=(PLATE, IRON)[k % 2], tex=0, bone=ft, k=.006)
    B.fib((x, .035, -.10), (x, .030, .48), .135, .105, n=(0, 1, 0), f=.28, k=.012, mat=IRON, tex=0, bone=ft)
    return {PLATE: ('#3a363c', '#0c0a0d', '#98909a', .9, '#4a1c10', .35), IRON: ('#201d22', '#070608', '#645c66', .8, '#3c1408', .3), GOLD: ('#8a6236', '#24120a', '#e8bc82', .9, '#40180c', .4), C1: ('#7a1c14', '#24060a', '#d0503c', .3, None, 0), C2: ('#471012', '#140306', '#8c2c28', .25, None, 0), GLOW: BASE[GLOW]}

def dragonfather():
    """The first of his children to be born with teeth was born out of him."""
    Sk(1.36, (0, 0, .02), snout=.56, w=1.0, fang=1.1, gape=.34, brow=1.5, eyes=((.118, .035, .20, 1.1), (.172, .075, .04, .6)), teeth=9, mat=HORN, tex=3); B.bone = head
    for e in PM: horn_([HC + V(e * .18, .18, -.08), HC + V(e * .42, .42, -.34), HC + V(e * .58, .78, -.42), HC + V(e * .46, 1.16, -.20)], .125, head, mat=C1); horn_([HC + V(e * .24, .04, -.10), HC + V(e * .56, .08, -.32), HC + V(e * .74, .36, -.34)], .085, head, mat=C1, n=12); [spike(B, HC + V(e * .24, -.10 - .08 * i, .0), (e * 1, -.1 * i, -.7), .24, .036, mat=C1, tex=2) for i in range(3)]
    back_spines(B, [HC + V(0, .22, .02), HC + V(0, .14, -.26), HC + V(0, -.16, -.34)], 5, .30, .036, bone=head, mat=C1)
    # his child, still attached
    n0 = B.joint('x_n', chest, (.44, 3.70, -.10)); h0 = B.joint('x_h', n0, (.98, 4.30, .22)); j0 = B.joint('jaw_x', h0, (.98, 4.24, .28)); N = B.curve([(.34, 3.50, -.14), (.72, 3.92, -.30), (.98, 4.22, -.12), (1.0, 4.30, .18)], lambda u: .155 - .045 * u, 18, k=.05, bone=n0, mat=SKIN, tex=11)
    for i in range(3, 17, 3): spike(B, N[i] + V(.02, .08, -.06), (.2, .8, -.8), .20, .032, mat=C1, tex=2, bone=n0)
    skull(B, (1.02, 4.34, .30), (.30, -.18, 1), .92, h0, j0, snout=.54, w=.9, gape=.44, fang=1.1, mat=HORN, tex=3); [horn_([V(1.02 + e * .13, 4.48, .22), V(1.02 + e * .26, 4.70, .02), V(1.02 + e * .22, 4.94, .02)], .06, h0, mat=C1, n=10) for e in PM]
    wound(3.0, 3.48, .22, .44); shoulders(SKIN, 11, 4, .24, .46, C1, (-1,)); bracers(SKIN, 11, 5, .32, C1); return {HORN: ('#3c343c', '#100c10', '#9c9098', .55, '#54201a', .6), C1: ('#8c7c64', '#2c1c14', '#dcccac', .4, None, 0), SKIN: ('#3a2e38', '#0c080c', '#94808c', .6, None, 0)}
def champion():
    """Three hundred years at one gate. Six seals lost in an autumn; not the seventh."""
    def line(pts, r=.012, bone=chest, n=14, mat=GILT): B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    def fan(c, out, R, a0, a1, n, bone, z=0.0): # a scallop shell: ribs from one hinge, webbed, scalloped at the lip
        c = V(*c); pt = lambda a, r: c + V(math.sin(a) * r * out, math.cos(a) * r, z + .16 * (r / R) ** 2)
        for i in range(n):
            a, b = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n; m = (a + b) / 2
            B.quad(c, c, pt(b, R), pt(a, R), th=.022, mat=PEARL if i % 2 else PEARL2, tex=0, bone=bone, k=.004)
            line([c, pt(a, R * .55), pt(a, R)], .022, bone, 10, PEARL)
            line([pt(a, R), pt(m, R * 1.09), pt(b, R)], .017, bone, 8)
        line([c, pt(a1, R * .55), pt(a1, R)], .022, bone, 10, PEARL); B.ell(c + V(0, 0, .05), (.085, .085, .060), mat=GILT, tex=0, bone=bone, k=.01); B.ell(c + V(0, 0, .10), (.038, .038, .030), mat=GLOW, tex=0, bone=bone, k=.002)
    # the helm: a closed shell of pearl, a dark slit, two steady lights
    B.ell(HC + V(0, .04, -.02), (.230, .285, .250), mat=PEARL, tex=0, bone=head, k=.02)
    B.box(HC + V(0, .050, .235), (.155, .020, .060), rnd=.010, mat=TAR, tex=0, bone=head, k=.004, op=1)
    B.ell(HC + V(0, .048, .150), (.150, .040, .040), mat=TAR, tex=0, bone=head, k=.002)
    for e in PM:
        B.ell(HC + V(e * .068, .048, .196), (.040, .007, .012), (0, 0, e * .30), mat=GLOW, tex=0, bone=head, k=.001)
        line([HC + V(0, .082, .250), HC + V(e * .085, .092, .240), HC + V(e * .175, .128, .170), HC + V(e * .215, .100, .06)], .024, head, 14, PEARL)
        line([HC + V(e * .175, .000, .185), HC + V(e * .13, -.09, .215), HC + V(e * .05, -.14, .235)], .012, head)
    line([HC + V(0, .31, .13), HC + V(0, .14, .255), HC + V(0, -.02, .262)], .022, head, 12)
    for e in PM:
        fan(HC + V(e * .215, .03, -.05), e, .235, .25, 1.75, 5, head, -.05)
    line([HC + V(0, .11, .24), HC + V(0, .31, .12), HC + V(0, .33, -.10), HC + V(0, .18, -.27)], .030, head, 18)
    for i in range(9): # the crest, a standing frill
        a = -.55 + i * .29; o = HC + V(0, .02 + .28 * math.cos(a), -.02 - .25 * math.sin(a)); d = U(V(0, math.cos(a) + .25, -math.sin(a) - .25)); l = .34 - .022 * abs(i - 3); line([o, o + d * l], .014, head, 6, PEARL)
        if i < 8: a2 = a + .29; o2 = HC + V(0, .02 + .28 * math.cos(a2), -.02 - .25 * math.sin(a2)); d2 = U(V(0, math.cos(a2) + .25, -math.sin(a2) - .25)); B.quad(o, o2, o2 + d2 * (.34 - .022 * abs(i - 2)) * .82, o + d * l * .82, th=.010, mat=SEA, tex=0, bone=head, k=.002)
    # his beard, gone white as foam, over the breastplate
    for i in range(17):
        x = (i - 8) * .019; L = .66 - .032 * abs(i - 8) - .05 * (i % 3 == 0); o = HC + V(x, -.20 + abs(x) * .5, .215 - abs(x) * .35)
        B.curve([o, o + V(x * .5, -L * .35, .14), o + V(x * .7 + .02 * math.sin(i * 1.9), -L * .7, .19), o + V(x * .5, -L, .19)], lambda u: .030 * (1 - u) ** .6 + .003, 12, mat=FOAM, tex=0, bone=chest, k=.010)
    for e in PM: B.curve([HC + V(e * .02, -.14, .25), HC + V(e * .14, -.19, .22), HC + V(e * .21, -.34, .17), HC + V(e * .20, -.52, .16)], lambda u: .032 * (1 - u) + .004, 12, mat=FOAM, tex=0, bone=head, k=.008)
    # the shoulders: the great shell on one, a smaller on the other
    fan((.43, 3.60, .02), 1, .58, -.15, 1.90, 8, chest, -.06); fan((-.43, 3.62, .02), -1, .40, -.05, 1.75, 6, chest, -.06)
    # the last seal, whole and lit, and the six he lost, cracked and dark
    seal = V(0, 3.14, .42); B.ell(seal, (.135, .135, .040), mat=GILT, tex=0, bone=chest, k=.004); B.tor(seal + V(0, 0, .035), .092, .016, (0, 0, 1), 1.0, mat=PEARL, tex=0, bone=chest); B.ell(seal + V(0, 0, .040), (.055, .055, .028), mat=GLOW, tex=0, bone=chest, k=.002)
    for i in range(7): a = i * 2 * math.pi / 7; line([seal + V(math.sin(a) * .075, math.cos(a) * .075, .045), seal + V(math.sin(a) * .175, math.cos(a) * .175, .012)], .013, chest, 4)
    B.tor((0, 2.88, .02), .300, .045, (0, 1, 0), 1.35, mat=GILT, tex=0, bone=hips)
    for i in range(6):
        a = -1.25 + .50 * i; c = V(.36 * math.sin(a), 2.62 - .07 * (i % 2), .30 * math.cos(a) + .09)
        line([V(.30 * math.sin(a), 2.88, .27 * math.cos(a) + .06), c + V(0, .08, 0)], .008, hips, 6); B.ell(c, (.082, .082, .026), (0, a, 0), mat=DULL, tex=0, bone=hips, k=.002)
        B.curve([c + V(-.050, .070, .030), c + V(.012, .012, .034), c + V(-.022, -.012, .034), c + V(.045, -.072, .030)], lambda u: .013, 9, mat=TAR, tex=0, bone=hips, k=.001)
    return {PEARL: ('#a8b8b4', '#2c444c', '#f4fffa', 1.0, '#58a89c', .45), PEARL2: ('#6c8c8c', '#142830', '#c4e4dc', .9, '#386c74', .5), GILT: ('#9c8448', '#2c1c0c', '#f0d890', .8, None, 0), SEA: ('#1c5c64', '#04181c', '#68b4ac', .8, None, 0), FOAM: ('#c8d0cc', '#4c5c64', '#ffffff', .4, None, 0), DULL: ('#4c544c', '#101410', '#8c9488', .4, None, 0), TAR: ('#061014', '#000000', '#102028', .1, None, 0)}

def lastangel():
    """She was told to stay until someone relieved her."""
    B.bone = head; B.ell(HC - V(0, .02, .08), (.22, .32, .22), mat=TAR, tex=0); hole = lambda u, v, x, y, a, b: ((u - x) / a) ** 2 + ((v - y) / b) ** 2 < 1
    shell(B, HC + V(0, -.03, -.02), (.27, .40, .32), lambda u, v: abs(u - .06 * math.sin(v * 5)) > .10 * math.cos(v * 1.5) ** 2 and not (u > .30 and v > .30) and not hole(abs(u), v, .33, .06, .15, .05), th=.018, bone=head, nu=36, nv=40); B.ell(HC + V(0, -.02, .06), (.13, .30, .12), mat=FLESH, tex=1)
    for i in range(5): eye(B, HC + V(.02 * (-1) ** i, .20 - .115 * i, .17), (0, 0, 1), .050 + .012 * (i % 2), lid=FLESH, bone=head)
    eye(B, HC + V(.15, .17, .12), (.6, .3, 1), .085, lid=FLESH, bone=head)
    for i in range(11): a = (i - 5) / 5 * 1.35; s, c = math.sin(a), math.cos(a); spike(B, HC + V(s * .27, .02 + c * .34, -.06), (s, c * 1.2, -.15), .34 + .24 * (i % 2) + .12 * c, .038, mat=GOLD, tex=4)
    w = B.joint('x_w', head, (0, 4.24, -.34)); z = HC + V(0, .02, -.38); B.tor(z, .82, .040, (0, 0, 1), 1.6, mat=GOLD, tex=4, bone=w)
    for i in range(12): a = i / 12 * 2 * math.pi; d = V(math.sin(a), math.cos(a), 0); eye(B, z + d * .82 + V(0, 0, .02), (0, 0, 1), .075, lid=FLESH, bone=w) if i % 2 == 0 else [B.fib(z + d * .84, z + d * 1.14, .036, .030, mat=PLATE, tex=4, bone=w), spike(B, z + d * 1.10, d, .28, .036, mat=PLATE, tex=4, bone=w)]
    wound(3.02, 3.50, .18, .36, GOLD); shoulders(PLATE, 4, 4, .20, .44, GOLD); bracers(PLATE, 4, 4, .24, GOLD)
    for i, (e, y, el, wr) in enumerate(((-1, 3.3, (-.86, 3.10, -.30), (-.62, 2.86, .30)), (1, 3.3, (.86, 3.10, -.30), (.62, 2.86, .30)))): extra(f'x{i}', e, (e * .28, y, -.30), el, wr, U((-e * .3, .3, 1)), .58, mat=PALE, nails=GOLD, thorns=0, curl=.5)
    return {PALE: ('#8c8894', '#2c2838', '#ece8f4', .8, '#54303c', .4), PLATE: ('#64667a', '#1c1c2a', '#d0d4e8', .9, '#4c2020', .4), FLESH: ('#38080e', '#120204', '#90383c', .85, None, 0)}
def second():
    """She said yes to it once, to save someone. It answered in the shape of her own armour: a wing, a crown of horn, a shoulder that will not come off."""
    fin = lambda pts, r, bone, mat=C1, n=24: B.curve(pts, lambda u: r * max(0, 1 - u) ** .75 + .004, n, mat=mat, tex=0, bone=bone, k=.006)
    def blade(p, d, l, w, bone, mat=C1, th=.020, n=6): # a feather of steel with a ridge down it
        d = U(d); s = U(np.cross(d, (0, 0, 1))); z = np.cross(s, d); W = lambda t: w * (.62 + .9 * t) * (1 - t) ** .55 if t < 1 else 0
        for q in PM:
            for k in range(n): a, c = k / n, (k + 1) / n; B.quad(p + d * l * a + s * q * W(a), p + d * l * c + s * q * W(c), p + d * l * c + z * th, p + d * l * a + z * th, th=.010, mat=mat, tex=0, bone=bone, k=.003)
        B.curve([p + z * th * 1.3, p + d * l * .5 + z * th * 1.3, p + d * l * .96 + z * th], lambda u: .011 * (1 - .6 * u), 8, mat=GOLD, tex=0, bone=bone, k=.002)
    for e in PM: # a crown of two swept horns, the left one longer
        k = 1.0 if e > 0 else .78; P = fin([HC + V(e * .235, .16, .02), HC + V(e * (.235 + .20 * k), .26, -.14), HC + V(e * (.235 + .27 * k), .16 + .40 * k, -.26), HC + V(e * (.235 + .16 * k), .16 + .74 * k, -.20)], .066, head); [B.tor(P[q], .066 - .0022 * q, .012, P[q + 1] - P[q - 1], 1.5, mat=GOLD, tex=0, bone=head) for q in (3, 7)]
    w = B.joint('x_w', chest, (.20, 3.62, -.36)); P = fin([(.16, 3.52, -.34), (.62, 4.16, -.62), (1.26, 4.46, -.66), (1.74, 4.14, -.60)], .085, w); Q = [P[int(u * 23)] for u in (.15, .5)]; [B.tor(p, .072 - .026 * i, .016, (1, .8 - .7 * i, 0), 1.4, mat=GOLD, tex=0, bone=w) for i, p in enumerate(Q)]
    for i in range(12): u = .12 + .84 * i / 11; p = P[int(u * 23)]; blade(p, (.18 + .85 * u, -1, -.04), (1.35 - .55 * u) * (1 - .10 * (i % 2)), .105, w, C1 if i % 3 else C2, .012)
    for i in range(6): u = .15 + .7 * i / 5; p = P[int(u * 23)] + V(0, 0, .035); blade(p, (.18 + .85 * u, -1, .02), .46, .10, w, C2 if i % 2 else C1, .012)
    return {C1: ('#787e98', '#2a2e44', '#c0c6dc', .70, None, 0), C2: ('#38446c', '#121830', '#8c9cc8', .60, None, 0), GOLD: ('#a89458', '#3c2c14', '#ecd8a0', .9, None, 0)}
def inquisitor():
    """He wrote the training, sealed the answers, and keeps the book shut."""
    def line(pts, r=.012, bone=chest, n=14, mat=GILT): B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    def seal(o, bone, r=.052): o = V(*o); B.ell(o, (r, r, r * .45), mat=WAX, tex=0, bone=bone, k=.003); B.tor(o + V(0, 0, r * .42), r * .55, r * .12, (0, 0, 1), 1.0, mat=WAX, tex=0, bone=bone)
    def decree(top, l, w, bone, sway=0.0): # a strip of written law under its wax
        top = V(*top); P = lambda u, x: top + V(x * w * (1 + .15 * u) + sway * u * u, -l * u, .045 * math.sin(u * 2.6))
        for k in range(5): a, b = k / 5, (k + 1) / 5; B.quad(P(a, -1), P(a, 1), P(b, 1), P(b, -1), th=.012, mat=PAPER, tex=0, bone=bone, k=.002)
        for r in range(int(l / .060)): # a close hand: broken words, uneven lines
            u = (r + 1.6) * .060 / l; x = -.68
            for k in range(3):
                n = .22 + .11 * ((r * 5 + k * 3) % 4); x1 = min(x + n, .66)
                u < .94 and x1 - x > .12 and (r % 7 != 6) and line([P(u, x) + V(0, 0, .011), P(u + .012 * ((k + r) % 2), (x + x1) / 2) + V(0, 0, .011), P(u, x1) + V(0, 0, .011)], .0038, bone, 5, INK)
                x = x1 + .14
        seal(top + V(0, -.02, .025), bone)
    # the face he wears: porcelain, calm, with one crack
    B.ell(HC + V(0, .02, -.03), (.205, .275, .215), mat=HOOD, tex=0, bone=head, k=.02)
    B.ell(HC + V(0, -.015, .085), (.160, .255, .140), mat=PORC, tex=0, bone=head, k=.008)
    for e in PM:
        B.ell(HC + V(e * .068, .045, .222), (.047, .015, .020), (0, 0, e * .16), op=1, mat=HOOD, tex=0, bone=head, k=.004); B.ell(HC + V(e * .068, .045, .200), (.036, .008, .012), (0, 0, e * .16), mat=GLOW, tex=0, bone=head, k=.001)
        line([HC + V(e * .012, .092, .226), HC + V(e * .075, .112, .214), HC + V(e * .145, .092, .160)], .010, head, 10, PORC)
    line([HC + V(0, .07, .228), HC + V(0, -.02, .246), HC + V(0, -.055, .240)], .013, head, 8, PORC)
    line([HC + V(-.050, -.118, .205), HC + V(0, -.112, .222), HC + V(.050, -.118, .205)], .006, head, 8, INK)
    line([HC + V(.060, .215, .160), HC + V(.082, .13, .208), HC + V(.052, .09, .222)], .0050, head, 6, GLOW); line([HC + V(.076, .010, .214), HC + V(.104, -.07, .186), HC + V(.070, -.13, .178), HC + V(.082, -.21, .130)], .0050, head, 9, GLOW)
    # the tall square cap of his office
    B.curve([HC + V(0, .19, -.03), HC + V(0, .40, -.05), HC + V(0, .60, -.08)], lambda u: .185 - .055 * u, 12, mat=HOOD, tex=0, bone=head, k=.02)
    B.box(HC + V(0, .625, -.085), (.155, .040, .150), rnd=.022, mat=HOOD, tex=0, bone=head, k=.01)
    for y, rx in ((.215, .196), (.585, .140)): line([HC + V(math.sin(a) * rx, y, -.04 + math.cos(a) * rx) for a in np.linspace(0, 2 * math.pi, 25)], .020, head, 28)
    line([HC + V(0, .24, .160), HC + V(0, .56, .070)], .016, head); seal(HC + V(0, .36, .150), head, .050)
    for e in PM: decree(HC + V(e * .185, .14, .02), .70, .050, chest, e * .10)
    # the collar: a black fan standing behind the head, edged in gold
    c = V(0, 3.72, -.26); pt = lambda a, r: c + V(math.sin(a) * r, math.cos(a) * r, -.10 * (r / 1.0) ** 2)
    R_ = lambda i: .98 - .05 * abs(i - 6) + (.10 if i % 2 == 0 else 0)
    for i in range(12):
        a, b = -1.45 + i * .242, -1.45 + (i + 1) * .242
        B.quad(c, c, pt(b, R_(i + 1)), pt(a, R_(i)), th=.022, mat=HOOD if i % 2 else BLOOD, tex=0, bone=chest, k=.004)
        line([pt(a, R_(i)), pt(b, R_(i + 1))], .016, chest, 6)
    for i in range(0, 13, 2): a = -1.45 + i * .242; line([pt(a, .30), pt(a, R_(i) + .05)], .014, chest, 10); B.ell(pt(a, R_(i) + .08), (.030, .030, .022), mat=GILT, tex=0, bone=chest, k=.002)
    for e in PM: # a stole of decrees, and more from each shoulder
        B.tor((e * .40, 3.66, .02), .175, .050, (.45 * e, 1, 0), 1.3, mat=HOOD, tex=0, bone=chest); line([V(e * .24, 3.74, .14), V(e * .42, 3.70, .22), V(e * .56, 3.60, .12)], .016, chest)
        decree((e * .24, 3.56, .34), 1.20 if e < 0 else .95, .075, chest, e * .06); decree((e * .52, 3.60, .14), .62, .058, A['upr' if e < 0 else 'upl'], e * .12)
    line([V(-.24, 3.56, .36), V(-.09, 3.34, .42), V(0, 3.30, .43), V(.09, 3.34, .42), V(.24, 3.56, .36)], .014, chest, 20); seal((0, 3.27, .44), chest, .085); B.ell(V(0, 3.27, .485), (.030, .030, .016), mat=GLOW, tex=0, bone=chest, k=.001)
    # the book, shut and chained
    B.tor((0, 2.90, .02), .292, .040, (0, 1, 0), 1.35, mat=BLOOD, tex=0, bone=hips)
    c = V(.47, 2.40, .30); rot = (0, .35, -.10); B.box(c, (.200, .260, .078), rot, .020, mat=BLOOD, tex=0, bone=hips, k=.004); B.box(c + V(0, 0, .005), (.184, .242, .086), rot, .006, mat=PAPER, tex=0, bone=hips, k=.001); B.box(c + V(.008, 0, .055), (.204, .264, .032), rot, .014, mat=BLOOD, tex=0, bone=hips, k=.003)
    for y in (-.11, .11): line([c + V(-.22, y, .095), c + V(.22, y - .02, .110)], .017, hips, 8, IRON)
    seal(c + V(0, 0, .105), hips, .055)
    for i in range(11): u = i / 10; p = V(.20 + .27 * u, 2.90 - .28 * u - .05 * math.sin(u * math.pi), .34 - .04 * u); B.tor(p, .034, .010, (0, 0, 1) if i % 2 else (1, .3, 0), mat=IRON, tex=0, bone=hips)
    return {PORC: ('#cfc4b4', '#5c4440', '#fffaf0', 1.0, '#8c5050', .35), PAPER: ('#c4b490', '#584630', '#f4e8c8', .2, None, 0), INK: ('#1c100c', '#000000', '#3c2c24', .1, None, 0), WAX: ('#8c1c1c', '#240406', '#e06050', .9, None, 0), HOOD: ('#1c141c', '#040206', '#584458', .4, None, 0), BLOOD: ('#54141c', '#140406', '#a44048', .5, None, 0), GILT: ('#9c8448', '#2c1c0c', '#f0d890', .8, None, 0), IRON: ('#3a363a', '#0c0a0c', '#948c90', .8, None, 0)}

def namekeeper():
    """She was told to burn them. She wrote them down again, on the sleeves, on the walls, on herself."""
    def line(pts, r=.012, bone=chest, n=14, mat=INK): B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.002)
    def words(a, b, up, bone, seed=0, r=.0055): # one written name along a to b
        a, b, up = V(*a), V(*b), V(*up); x = 0.0; k = seed
        while x < .96:
            x1 = min(1, x + .16 + .09 * ((k * 3) % 4)); P = lambda u, w: a + (b - a) * u + up * w
            line([P(x, 0), P((x + x1) / 2, .012 if k % 2 else -.010), P(x1, .002)], r, bone, 5); x = x1 + .09; k += 1
    # one scroll, round and round her, written the whole way, trailing to the floor
    def band(path, w, bone, n, seed):
        P = [V(*path(i / n)) for i in range(n + 1)]; D = V(0, w, 0)
        for i in range(n):
            a, b = P[i], P[i + 1]; B.quad(a + D, b + D, b - D, a - D, th=.014, mat=PAPER, tex=0, bone=bone, k=.003)
            o = U(V(a[0] + b[0], 0, a[2] + b[2])) * .014
            for j, h in enumerate((.56, .0, -.56)):
                (i * 3 + j * 2 + seed) % 7 and [line([lerp(a, b, .06) + D * h + o * f, lerp(a, b, .5) + D * (h + .16 * ((i + j) % 2) - .05) + o * f, lerp(a, b, .86) + D * h + o * f], .0085, bone, 5) for f in (1, -1)]
    # it rises behind her in one great loop, falls past both hands and lies coiled on the floor
    spline = lambda Q: (lambda u: (lambda i, f: sum(V(*Q[max(0, min(len(Q) - 1, i + d))]) * w for d, w in ((-1, (-f ** 3 + 2 * f ** 2 - f) / 2), (0, (3 * f ** 3 - 5 * f ** 2 + 2) / 2), (1, (-3 * f ** 3 + 4 * f ** 2 + f) / 2), (2, (f ** 3 - f ** 2) / 2))))(min(int(u * (len(Q) - 1)), len(Q) - 2), u * (len(Q) - 1) - min(int(u * (len(Q) - 1)), len(Q) - 2)))
    band(spline(((.48, 3.30, .36), (1.02, 3.62, -.20), (1.10, 4.40, -.48), (.58, 4.98, -.55), (0, 5.14, -.55), (-.58, 4.98, -.55), (-1.10, 4.40, -.48), (-1.02, 3.62, -.20), (-.48, 3.30, .36))), .125, chest, 64, 0)
    band(spline(((-.48, 3.30, .36), (-.05, 3.02, .52), (.40, 2.86, .50), (.58, 2.66, .40))), .105, hips, 16, 2)
    for e, l in ((1, 1.0), (-1, .8)): band(spline(((e * .52, 2.80, .34), (e * .86, 2.20, .42), (e * .98, 1.50, .30), (e * (1.00 + .28 * l), .80, .38), (e * (.92 + .36 * l), .30, .52))), .120, hips, 30, 1)
    # quills and a knot of ribbon holding her hair
    for i, (e, a) in enumerate(((1, .35), (1, .80), (-1, .55), (-1, 1.05), (1, 1.22))):
        o = HC + V(e * .16, .20, -.16); d = U(V(e * math.sin(a), math.cos(a), -.25)); tip = o + d * (.52 - .03 * i); line([o, tip], .011, head, 6, GILT)
        side = U(np.cross(d, (0, 0, 1)))
        for k in range(6): u = .40 + .10 * k; q = o + (tip - o) * u; w = .075 * math.sin(math.pi * (k + 1) / 7); [B.quad(q, q + d * .05, q + side * f * w + d * .10, q + side * f * w * .85 + d * .05, th=.006, mat=PAPER if k < 4 else INK, tex=0, bone=head, k=.001) for f in (1, -1)]
    # the inkpots at her waist, one spilling
    B.tor((0, 2.90, .02), .285, .034, (0, 1, 0), 1.35, mat=INK, tex=0, bone=hips)
    for i, (x, l) in enumerate(((-.30, .20), (-.10, .28), (.12, .22))):
        c = V(x, 2.88 - l, .36 - abs(x) * .25); line([V(x * .9, 2.90, .31), c + V(0, .10, 0)], .006, hips, 4, GILT); B.ell(c, (.066, .078, .056), mat=INKGLASS, tex=0, bone=hips, k=.004); B.ell(c + V(0, .085, 0), (.030, .030, .028), mat=GILT, tex=0, bone=hips, k=.006)
    B.curve([V(-.10, 2.52, .34), V(-.11, 2.20, .36), V(-.09, 1.85, .34)], lambda u: .016 * (1 - u) + .006, 9, mat=GLOW, tex=0, bone=hips, k=.002)
    return {PAPER: ('#d4ccc0', '#6c5c74', '#fffcf4', .25, None, 0), INK: ('#2c2050', '#080414', '#6c58a8', .5, None, 0), INKGLASS: ('#34245c', '#0c0620', '#a894f0', 1.0, '#8c78e8', .5), GILT: ('#9c8c68', '#2c2414', '#f0e4c0', .8, None, 0)}

def mapmaker():
    """Sent to draw every border. He came to the last one and there was no other side."""
    def line(pts, r=.012, bone=chest, n=14, mat=INK): B.curve(pts, lambda u: r, n, mat=mat, tex=0, bone=bone, k=.003)
    # a gaunt old face, one material: long, high cheekbones, a straight nose, a heavy brow
    B.ell(HC + V(0, .030, -.035), (.188, .245, .200), mat=AGED, tex=0, bone=head, k=.02)
    B.ell(HC + V(0, -.095, .030), (.135, .170, .150), mat=AGED, tex=0, bone=head, k=.09)
    for e in PM:
        B.ell(HC + V(e * .105, -.040, .120), (.052, .040, .052), mat=AGED, tex=0, bone=head, k=.05)
        B.ell(HC + V(e * .068, .032, .175), (.050, .030, .042), op=1, mat=AGED, tex=0, bone=head, k=.030) # the sockets
        B.curve([HC + V(e * .014, .072, .178), HC + V(e * .075, .088, .178), HC + V(e * .150, .068, .128)], lambda u: .022 - .008 * u, 12, mat=AGED, tex=0, bone=head, k=.030)
        B.curve([HC + V(e * .018, .083, .197), HC + V(e * .078, .100, .196), HC + V(e * .158, .070, .146)], lambda u: .017 * (1 - u) + .005, 12, mat=GREY, tex=0, bone=head, k=.004)
    B.curve([HC + V(0, .062, .182), HC + V(0, .000, .212), HC + V(0, -.058, .228)], lambda u: .014 + .012 * u, 10, mat=AGED, tex=0, bone=head, k=.022)
    # one eye open and narrow behind a fine rim, the other shut
    c = HC + V(.066, .034, .160); B.ell(c, (.027, .013, .012), mat=GLOW, tex=0, bone=head, k=.001); B.ell(c + V(0, 0, .010), (.008, .010, .005), mat=INK, tex=0, bone=head, k=.001)
    line([HC + V(.030, .046, .180), HC + V(.066, .053, .182), HC + V(.106, .040, .162)], .0050, head, 8, SEPIA)
    B.tor(HC + V(.066, .030, .200), .046, .0048, (0, 0, 1), 1.0, mat=GILT, tex=0, bone=head); line([HC + V(.110, .030, .196), HC + V(.135, -.10, .185), HC + V(.105, -.27, .200)], .0030, head, 10, GILT)
    line([HC + V(-.108, .028, .162), HC + V(-.068, .022, .184), HC + V(-.030, .032, .178)], .0052, head, 8, SEPIA)
    # a leather scholar's cap, and long white hair from under it
    B.ell(HC + V(0, .165, -.050), (.208, .135, .215), mat=SEPIA, tex=0, bone=head, k=.004)
    line([HC + V(math.sin(a) * .200, .150 - .045 * (1 - math.cos(a)), -.045 + math.cos(a) * .200) for a in np.linspace(0, 2 * math.pi, 33)], .016, head, 36, GILT)
    for e in PM:
        for i in range(8): z = .055 - .044 * i; x = .185 - .010 * max(0, i - 3); B.curve([HC + V(e * x * .97, .105, z), HC + V(e * (x + .040), -.11, z - .025), HC + V(e * (x + .022), -.30 - .022 * (i % 3), z - .050)], lambda u: .030 * (1 - u * .8) + .002, 11, mat=GREY, tex=0, bone=head, k=.016)
    for i in range(5): x = (i - 2) * .055; B.curve([HC + V(x, .08, -.235), HC + V(x * 1.2, -.14, -.245), HC + V(x * 1.1, -.34, -.215)], lambda u: .034 * (1 - u * .8) + .002, 10, mat=GREY, tex=0, bone=head, k=.02)
    # a full beard to the breast, and a heavy moustache over it
    for i in range(13):
        x = (i - 6) / 6; L = .60 - .26 * x * x; o = HC + V(.145 * x, -.125 + .050 * x * x, .185 - .085 * x * x)
        B.curve([o, o + V(.020 * x, -L * .35, .105), o + V(-.010 * x, -L * .70, .155), o + V(-.045 * x, -L, .160)], lambda u: .044 * (1 - u) ** .65 + .003, 13, mat=GREY, tex=0, bone=chest, k=.022)
    for e in PM: B.curve([HC + V(e * .006, -.098, .232), HC + V(e * .072, -.118, .226), HC + V(e * .128, -.175, .196), HC + V(e * .150, -.270, .185)], lambda u: .030 * (1 - u) ** .7 + .003, 14, mat=GREY, tex=0, bone=head, k=.012)
    # the rack of rolled maps on his back
    for x in (-.40, .40): line([V(x, 2.90, -.36), V(x * 1.25, 4.20, -.46)], .034, chest, 10, SEPIA)
    for y in (3.35, 3.90): line([V(-.55, y, -.42), V(.55, y, -.42)], .028, chest, 10, SEPIA)
    for i, (x0, x1, y1, r) in enumerate(((-.30, -1.00, 4.55, .085), (-.20, -.66, 4.98, .095), (-.06, -.22, 4.78, .070), (.08, .30, 5.12, .090), (.22, .72, 4.90, .080), (.34, 1.04, 4.45, .095), (.40, 1.12, 3.95, .070), (-.40, -1.14, 4.02, .075))):
        a, b = V(x0, 3.20, -.46 - .03 * (i % 3)), V(x1, y1, -.52 - .05 * (i % 3)); d = U(b - a); B.curve([a, b], lambda u: r, 12, mat=VELLUM, tex=0, bone=chest, k=.004)
        for u in (.62, .90): B.tor(lerp(a, b, u), r * 1.08, .016, d, 1.0, mat=WAXR if i % 3 == 0 else SEPIA, tex=0, bone=chest)
        B.tor(b, r * .92, .018, d, 1.0, mat=GILT, tex=0, bone=chest); B.ell(b + d * .012, (r * .42,) * 3, mat=SEPIA, tex=0, bone=chest, k=.004)
    # a short leather mantle, edged, with a chart's border stitched along it
    for e in PM:
        P = [V(e * .20, 3.90, .06), V(e * .56, 3.83, .08), V(e * .76, 3.66, .10), V(e * .60, 3.56, .24), V(e * .36, 3.50, .33), V(e * .17, 3.48, .37)]
        for k in range(1, len(P) - 1): B.quad(P[0], P[k], P[k + 1], P[0], th=.030, mat=SEPIA, tex=0, bone=chest, k=.012)
        line([p + V(0, 0, .030) for p in P], .010, chest, 24, GILT)
        line([P[0].copy() + V(0, 0, .03) if False else lerp(P[0], p, .76) + V(0, 0, .034) for p in P[1:]], .0042, chest, 30, VELLUM)
    # the great dividers across his breast
    top = V(.02, 3.44, .46); B.ell(top, (.062, .062, .040), mat=GILT, tex=0, bone=chest, k=.006); line([top, top + V(0, .17, -.02)], .022, chest, 4, GILT)
    for e in PM: m = top + V(e * .17, -.40, .02); B.curve([top, m], lambda u: .030 - .006 * u, 8, mat=GILT, tex=0, bone=chest, k=.003); B.curve([m, m + V(e * .085, -.24, -.01)], lambda u: .020 * (1 - u) + .002, 7, mat=IRON, tex=0, bone=chest, k=.002)
    line([top + V(-.10, -.20, .02), top + V(0, -.245, .06), top + V(.10, -.20, .02)], .012, chest, 10, GILT)
    B.tor((0, 2.90, .02), .295, .044, (0, 1, 0), 1.35, mat=SEPIA, tex=0, bone=hips)
    for i, x in enumerate((-.33, -.20, .30)): c = V(x, 2.66, .31 - abs(x) * .2); B.curve([c + V(0, .17, 0), c + V(0, -.12, .01)], lambda u: .034, 8, mat=GILT if i == 2 else SEPIA, tex=0, bone=hips, k=.003); B.ell(c + V(0, .20, 0), (.040, .040, .040), mat=INK, tex=0, bone=hips, k=.003)
    return {AGED: ('#b08870', '#54301f', '#e8ccb4', .15, None, 0), GREY: ('#c4c0b8', '#58544c', '#f8f4ec', .2, None, 0), VELLUM: ('#c4ac7c', '#584428', '#f0e0b4', .3, None, 0), SEPIA: ('#5c3c24', '#1c0e06', '#a87c54', .4, None, 0), WAXR: ('#8c3424', '#240804', '#e07858', .7, None, 0), INK: ('#140c08', '#000000', '#3c2c24', .2, None, 0), GILT: ('#a8884c', '#2c1c0c', '#f8e098', .9, None, 0), IRON: ('#4c4850', '#100e12', '#a8a4b0', .9, None, 0)}

def severin():
    """His oath said he would not lower his blade. It did not say whose blade, or how many."""
    Sk(1.16, (0, -.03, 0), snout=.28, w=.98, fang=1.1, gape=.40, brow=1.3, eyes=((.112, .040, .20, 1.25),), teeth=8, mat=IRON, tex=4, nose=False); B.bone = head
    B.box(HC + V(0, .16, .26), (.028, .24, .05), (-.3, 0, 0), rnd=.01, mat=GOLD, tex=4); B.ell(HC + V(0, .04, -.10), (.285, .34, .31), k=.03, mat=IRON, tex=4)
    for e in PM: horn_([HC + V(e * .20, .12, -.02), HC + V(e * .44, .34, -.22), HC + V(e * .50, .74, -.26), HC + V(e * .34, 1.08, -.04)], .095, head); [B.quad(HC + V(e * .22, .02 - .07 * i, -.06), HC + V(e * .22, -.05 - .07 * i, -.06), HC + V(e * (.58 - .05 * i), .10 - .16 * i, -.44), HC + V(e * (.66 - .05 * i), .24 - .16 * i, -.50), th=.014, mat=IRON, tex=4) for i in range(3)]
    for i in range(10): # every sword that was ever broken against him
        e = 1 if i % 2 else -1; j = i // 2; b = B.joint(f'x_{i}', chest, (e * .14, 3.5 - .06 * j, -.36)); d = U(V(e * (.35 + .42 * j), 1.15 - .42 * j, -.22)); o = V(e * .14, 3.5 - .06 * j, -.38); l = 1.35 - .10 * j; x, y, z = basis(d); s = U(np.cross(d, (0, 0, 1))); B.fib(o, o + d * .34, .026, .026, mat=C1, tex=1, bone=b); B.curve([o + d * .34 - s * .16, o + d * .36, o + d * .34 + s * .16], lambda u: .030, 5, mat=GOLD, tex=4, bone=b); B.ell(o - d * .02, (.045,) * 3, mat=GOLD, tex=0, bone=b)
        # a straight blade with a ridge down the middle, snapped off slantwise; the crack in it still glows
        n = np.cross(d, s); W = lambda t: .074 - .016 * t; end = lambda q: 1.0 if q > 0 else .80 - .05 * (i % 3)
        for q in PM:
            for z_ in PM:
                for k in range(5): a, c = k / 5 * end(q), (k + 1) / 5 * end(q); B.quad(o + d * (.36 + l * a) + s * q * W(a), o + d * (.36 + l * c) + s * q * W(c), o + d * (.36 + l * min(c, .92)) + n * z_ * .030, o + d * (.36 + l * min(a, .92)) + n * z_ * .030, th=.010, mat=PLATE, tex=0, bone=b, k=.002)
        for z_ in PM: B.curve([o + d * (.36 + l * t) + n * z_ * .036 + s * .012 * math.sin(t * 40 + i) for t in (.60, .68, .76, .84, .90)], lambda u: .0085, 8, mat=GLOW, tex=0, bone=b)
    wound(3.04, 3.46, .16, .36, IRON); shoulders(IRON, 4, 5, .21, .46, IRON); bracers(IRON, 4, 4, .28, IRON)
    return {IRON: ('#282c3e', '#0a0a12', '#666e8c', .9, None, 0), PLATE: ('#343a50', '#10111c', '#747c98', .95, None, 0), C1: ('#3a1418', '#100406', '#7c4040', .2, None, 0)}
if __name__ == '__main__': make(B, 'x_' + NAME, globals()[NAME](), HEART, REACH, VEINS, h=.0095)
