"""What the bosses fight with, carved like the bosses themselves: broken ground, great weapons, claws, jaws, roots. props.py NAME [h]
Each stands on the origin, y up, seen from the front; tools/sculpt/props.mjs draws them into assets/grand."""
from kit import *
P = {}
def prop(f): P[f.__name__] = f; return f
def rock(seed):
    def f(B):
        R = np.random.default_rng(seed); c = V(0, 1, 0); B.ell(c, (.62, .55, .55), k=.02, mat=STONE, tex=8)
        for i in range(9): d = U(R.normal(size=3)); s = R.uniform(.26, .46); B.box(c + d * R.uniform(.22, .42), (s, s * R.uniform(.5, .9), s * R.uniform(.6, 1)), tuple(R.uniform(-1.4, 1.4, 3)), rnd=.05, k=.012, mat=STONE, tex=8)
        for i in range(7): d = U(R.normal(size=3) + V(0, 0, .6)); x, y, z = basis(d); B.box(c + d * .92, (.60, .30, .20), axes=[x, y, z], rnd=.02, k=.03, op=1, mat=STONE, tex=8)
        for i in range(4): a = R.uniform(0, 6.28); p = c + V(math.cos(a) * .5, math.sin(a) * .45, .55); B.curve([p, c + V(math.cos(a + .5) * .2, math.sin(a + .4) * .2, .72), c + V(math.cos(a + 2) * .5, math.sin(a + 2) * .4, .5)], lambda u: .022, 9, op=1, k=.012, mat=STONE, tex=0)
    return f
for i, n in enumerate('abc'): P['rock_' + n] = rock(i * 7 + 3)
@prop
def crater(B):
    R = np.random.default_rng(4); B.ell((0, -.16, 0), (2.5, .22, 1.7), k=.06, mat=STONE, tex=8); B.ell((0, .12, 0), (1.75, .22, 1.12), k=.05, op=1, mat=STONE, tex=8); B.ell((0, -.12, 0), (.9, .05, .55), mat=GLOW, tex=0)
    for ring, (rad, n, h) in enumerate(((1.0, 24, .95), (1.26, 20, .55))):
        for i in range(n):
            a = (i + R.uniform(-.35, .35)) / n * 6.283; s, c = math.sin(a), math.cos(a); p = V(s * 1.92 * rad, 0, c * 1.25 * rad); l = h * R.uniform(.35, 1.25) * (1 if c < .2 else .55); out = U(V(s, R.uniform(.7, 1.9), c * .8)); x, y, z = basis(out, (R.uniform(-.4, .4), .2, 1))
            B.box(p + out * l * .35, (R.uniform(.10, .26), R.uniform(.05, .13), l), axes=[x, y, z], rnd=.03, k=.012, mat=STONE, tex=8); B.box(p + out * l * 1.25 + x * .1, (.4, .3, .22), axes=list(basis(out + x * R.uniform(-.8, .8))), rnd=.01, k=.02, op=1, mat=STONE, tex=8)
    for i in range(13):
        a = i / 13 * 6.283 + R.uniform(-.15, .15); q = [(math.sin(a + R.uniform(-.14, .14)) * r * 1.9, .02 if r > .9 else -.08, math.cos(a + R.uniform(-.14, .14)) * r * 1.22) for r in (.1, .4, .7, 1.0, 1.25)]; B.curve(q, lambda u: .055 * (1 - u) + .012, 14, op=1, k=.03, mat=GLOW, tex=0)
    for i in range(26): a = R.uniform(0, 6.283); r = R.uniform(.3, 1.45); s = R.uniform(.03, .10); B.box((math.sin(a) * r * 1.9, .06 if r > .9 else -.02, math.cos(a) * r * 1.2), (s, s * .7, s), tuple(R.uniform(-1, 1, 3)), rnd=.02, mat=STONE, tex=8)
    lift(B, .5)
def haft(B, y0, y1, r=.075):
    B.curve([(0, y0, 0), (.02, (y0 + y1) / 2, 0), (0, y1, 0)], lambda u: r, 16, mat=WOOD, tex=10)
    n = int((y1 - y0) / .13)
    for i in range(n): y = y0 + .15 + i * .13; (B.tor((0, y, 0), r * 1.02, .022, (.35, 1, 0), mat=CLOTH, tex=5) if i % 9 else B.tor((0, y, 0), r * 1.1, .05, (0, 1, 0), mat=IRON))
    B.ell((0, y0, 0), (r * 1.7, r * 1.3, r * 1.7), mat=IRON, tex=4); spike(B, (0, y0 - .02, 0), (0, -1, 0), .26, r * .9, mat=IRON, tex=4)
@prop
def hammer(B):
    haft(B, 0, 3.0); B.box((0, 3.25, 0), (.86, .40, .42), rnd=.08, mat=IRON, tex=4)
    for e in (-1, 1):
        B.box((e * .92, 3.25, 0), (.14, .50, .50), rnd=.06, mat=STONE, tex=8); B.box((e * .52, 3.25, 0), (.065, .46, .48), rnd=.03, mat=GOLD, tex=4)
        for i in range(4):
            for j in range(4): spike(B, (e * 1.02, 2.90 + .235 * i, -.34 + .23 * j), (e, 0, 0), .15, .075, mat=IRON, tex=4, seg=4)
        for y in (-1, 1): [spike(B, (e * .52, 3.25 + y * .44, z), (e * .2, y, 0), .24, .06, mat=GOLD, tex=4) for z in (-.3, 0, .3)]
    skull(B, (0, 3.36, .36), (0, -.1, 1), 1.25, 0, 0, snout=.24, gape=.15, tongue=False, fang=.9)
    for e in (-1, 1): B.curve([(e * .20, 3.62, .30), (e * .46, 3.92, .20), (e * .40, 4.24, .25)], horn(.10, .8), 14, mat=HORN, tex=2)
    rag(B, (.12, 2.80, .1), (.34, 2.0, .15), .18, seed=3); rag(B, (-.10, 2.80, .1), (-.24, 2.15, .15), .14, seed=5)
def blade(B, inner, outer, th=.09, mat=IRON, edge=.03, gem=None):
    """A plate between two lines, thick at the back and thin at the edge."""
    n = 26; I, O = spline(inner, n), spline(outer, n)
    for i in range(n):
        for a, b, t in ((0, .55, th), (.45, .85, th * .55), (.8, 1.0, edge)): B.quad(lerp(I[i], O[i], a), lerp(I[i + 1], O[i + 1], a), lerp(I[i + 1], O[i + 1], b), lerp(I[i], O[i], b), th=t, k=.012, mat=mat if b < .9 else TOOTH, tex=4 if b < .9 else 0)
    return I, O
@prop
def axe(B):
    haft(B, 0, 3.5)
    for e in (-1, 1):
        blade(B, [(e * .10, 2.72, 0), (e * .22, 3.1, 0), (e * .10, 3.48, 0)], [(e * .92, 2.12, 0), (e * 1.22, 3.1, 0), (e * .92, 4.08, 0)])
        for s in (-1, 1): B.curve([(e * .12, 3.1 + s * .30, .06), (e * .40, 3.1 + s * .42, .09), (e * .62, 3.1 + s * .20, .08), (e * .48, 3.1 + s * .06, .08)], lambda u: .030 * (1 - u) + .012, 12, mat=GOLD, tex=4)
        for i in range(5): t = (i - 2) * .32; B.box((e * (1.10 - abs(t) * .16), 3.1 + t * 1.2, 0), (.05, .02 + .02 * (i % 2), .2), (0, 0, t * 2), rnd=.004, k=.01, op=1, mat=TOOTH, tex=0)
    B.ell((0, 3.1, 0), (.24, .30, .20), mat=GOLD, tex=4); eye(B, (0, 3.1, .15), (0, 0, 1), .13, lid=IRON); spike(B, (0, 3.45, 0), (0, 1, 0), .75, .10, mat=IRON, tex=4)
    for e in (-1, 1): spike(B, (e * .12, 3.42, 0), (e * .7, 1, 0), .34, .055, mat=GOLD, tex=4)
    rag(B, (.08, 2.70, .1), (.28, 1.9, .15), .16, seed=8)
@prop
def scythe(B):
    B.curve([(.55, 0, 0), (.40, 1.2, 0), (.45, 2.4, 0), (.30, 3.35, 0)], lambda u: .075, 24, mat=WOOD, tex=10)
    for i in range(14): y = .2 + i * .21; B.tor((.50 - .06 * math.sin(y), y, 0), .078, .024, (.1, 1, 0), mat=CLOTH if i % 4 else IRON, tex=5)
    blade(B, [(.30, 3.18, 0), (-.7, 3.30, 0), (-1.6, 2.85, 0), (-2.2, 1.85, 0)], [(.35, 3.62, 0), (-.9, 3.98, 0), (-2.1, 3.22, 0), (-2.22, 1.80, 0)][::1], th=.10)
    for i in range(8): u = i / 8; spike(B, spline([(.35, 3.62, 0), (-.9, 3.98, 0), (-2.1, 3.22, 0), (-2.22, 1.80, 0)], 16)[i + 1], (-.3 - u, 1 - u * .8, 0), .30 - .02 * i, .055, mat=HORN)
    skull(B, (.32, 3.42, .10), (-.5, -.1, 1), 1.15, 0, 0, snout=.34, gape=.25, fang=1.1)
    for i in range(6): p = V(-.1 - i * .27, 3.30 - .035 * i * i * .8, .07); B.ell(p, (.055,) * 3, mat=GLOW, tex=0); B.tor(p, .075, .02, (0, 0, 1), mat=GOLD)
    spike(B, (.55, .05, 0), (.1, -1, 0), .4, .07, mat=IRON, tex=4); rag(B, (.36, 3.1, .1), (.62, 2.2, .15), .2, seed=2)
@prop
def lance(B):
    """A sword the length of a spear, point down."""
    blade(B, [(0, 2.9, 0), (0, 1.5, 0), (0, .02, 0)], [(.13, 2.9, 0), (.12, 1.2, 0), (0, 0, 0)], th=.07); blade(B, [(0, 2.9, 0), (0, 1.5, 0), (0, .02, 0)], [(-.13, 2.9, 0), (-.12, 1.2, 0), (0, 0, 0)], th=.07); B.fib((0, 2.9, .03), (0, .5, .02), .030, .008, mat=GOLD, tex=0)
    for e in (-1, 1): B.curve([(0, 2.94, 0), (e * .22, 2.95, 0), (e * .36, 3.10, 0), (e * .34, 3.24, 0)], horn(.065, .6), 10, mat=GOLD, tex=4); spike(B, (e * .1, 2.92, 0), (e, -1, 0), .22, .04, mat=GOLD, tex=4)
    B.fib((0, 2.95, 0), (0, 3.62, 0), .045, .038, mat=CLOTH, tex=5); B.ell((0, 3.70, 0), (.085, .10, .085), mat=GOLD, tex=4); eye(B, (0, 2.98, .06), (0, 0, 1), .06, lid=GOLD)
@prop
def bell(B):
    R0 = np.random.default_rng(5)
    Q = [(3.02, .30), (2.96, .56), (2.80, .74), (2.4, .86), (1.7, .98), (1.0, 1.13), (.5, 1.32), (.2, 1.48), (.04, 1.62)]; [B.fib((0, a, 0), (0, b, 0), ra, rb, mat=GOLD, tex=4, k=.04) for (a, ra), (b, rb) in zip(Q, Q[1:])]
    for i in range(20):
        a = (i + .5) / 20 * 6.283; s, c = math.sin(a), math.cos(a)
        if c < .3 or abs(s) > .72: B.curve([(s * .84, 2.50, c * .84), (s * .98, 1.75, c * .98), (s * 1.12, 1.08, c * 1.12), (s * 1.27, .66, c * 1.27)], lambda u: .034, 12, mat=GOLD, tex=0, k=.012)
        B.ell((s * 1.36, .36, c * 1.36), (.075, .075, .075), mat=IRON, tex=0, k=.01); spike(B, (s * 1.58, .10, c * 1.58), (s, -.1, c), .22, .06, mat=IRON, tex=4)
    for y, r in ((2.72, .79), (2.58, .84), (.62, 1.28), (.50, 1.33), (.10, 1.60)): B.tor((0, y, 0), r, .045, (0, 1, 0), mat=GOLD, tex=4)
    for e in (-1, 1): B.curve([(e * .62, 2.70, .1), (e * 1.15, 2.95, .1), (e * 1.28, 3.45, .25), (e * .98, 3.80, .4)], horn(.19, .85), 22, mat=HORN, tex=2)
    skull(B, (0, 1.75, .78), (0, -.12, 1), 2.9, 0, 0, snout=.20, gape=.42, fang=1.2, crown=False, teeth=9) # something inside it is coming out through the bronze
    for i in range(11): # the metal tears back round it
        a = i / 11 * 6.283; q = V(math.sin(a) * .78, 1.55 + math.cos(a) * .86, .74 - .10 * abs(math.sin(a)) - .10 * math.cos(a)); o = V(math.sin(a), math.cos(a), .9); B.curve([q, q + o * .20, q + o * .32 + V(0, 0, -.06)], horn(.16, .7), 8, mat=GOLD, tex=4, k=.05)
    for i in range(9): a = (i - 4) * .30; r = 1.26; hand_y = .80; B.ell((math.sin(a) * r, .80, math.cos(a) * r * 1.0), (.10, .13, .09), mat=BONE, tex=0, k=.01); [B.ell((math.sin(a + e * .035) * (r + .09), .82, math.cos(a + e * .035) * (r + .09)), (.028, .036, .03), op=1, k=.006, mat=TAR, tex=0) for e in (-1, 1)]
    for i in range(9): a = R0.uniform(-1.3, 1.3); y = R0.uniform(.3, 2.4); r = 1.0 + max(0, 1.4 - y) * .38; B.curve([(math.sin(a) * r, y, math.cos(a) * r), (math.sin(a + .10) * r, y + .22, math.cos(a + .10) * r), (math.sin(a + .02) * r, y + .42, math.cos(a + .02) * r)], lambda u: .026 * (1 - u) + .008, 8, op=1, k=.015, mat=GLOW, tex=0)
    B.tor((0, 3.20, 0), .22, .075, (0, 0, 1), mat=IRON)
def gem(B, p, along, r, turn=0., n=6):
    """One crystal: flat sides, a little wider at the shoulder, and a point that is not quite in the middle."""
    x, y, d = basis(along); at = lambda a, k: (x * math.cos(a / n * 6.283 + turn) + y * math.sin(a / n * 6.283 + turn)) * r * k
    low = [p + at(a, .82) for a in range(n)]; mid = [p + along * (.70 + .07 * math.sin(a * 2.1 + turn)) + at(a, 1.08) for a in range(n)]; top = p + along + at(1, .3)
    B.curve([p, p + along * .4, p + along * .72], lambda u: r * (.68 + .08 * u), 8, mat=C2, tex=0, k=.004); B.curve([p + along * .66, p + along * .97], lambda u: r * .62 * (1 - u) + .003, 7, mat=C2, tex=0, k=.004)
    for a in range(n): b = (a + 1) % n; B.quad(low[a], low[b], mid[b], mid[a], th=.014, k=.003, mat=C2, tex=0); B.tri(mid[a], mid[b], top, th=.014, k=.003, mat=C2, tex=0)
@prop
def crystal(B):
    R = np.random.default_rng(9)
    for i in range(34):
        u = (i + .5) / 34 * 2 - 1; z = R.uniform(-.5, .5); l = (2.5 * (1 - u * u * .75)) * R.uniform(.6, 1.1) * (1 if z < .1 else .6); d = U(V(u * 1.15, 1, z * .4)); p = V(u * 1.1, 0, z); r = .10 + .09 * R.random()
        gem(B, p - d * .1, d * l * 1.2, r * 1.1, i * 1.7)
@prop
def claw(B):
    """An arm out of the ground, open to take."""
    limb(B, [(.25, -.5, -.2), (.45, 1.25, -.35), (-.05, 2.55, 0)], (.42, .30, .20), [0, 0], thorns=4, n=8); hand(B, V(-.05, 2.6, 0), (-.18, 1, .12), 1, 2.9, 0, [0] * 5, spread=.42, curl=.9, down=(0, .1, 1), nl=1.35)
    for i in range(7): a = i / 7 * 6.283; B.box((.2 + math.sin(a) * .62, .02, -.2 + math.cos(a) * .5), (.2, .10, .26), (.5 * math.cos(a), a, .3), mat=STONE, tex=8)
    B.curve([(.45, 1.25, -.4), (.95, 1.45, -.5), (1.15, 1.95, -.4)], horn(.16, .8), 12, mat=HORN, tex=2)
def lift(B, y):
    for q in B.p:
        q[2] += y
        if q[0] in (0, 3): q[5] += y
        if q[0] == 3: q[23] += y
def jaws(B, up):
    s = 1 if up else -1; F = [(math.sin(a) * 1.75, 0, math.cos(a) * 1.0) for a in np.linspace(-1.9, 1.9, 9)]
    B.curve([V(*q) + V(0, .10 * s, 0) for q in F], lambda u: .24, 34, mat=FLESH, tex=1, k=.05); B.curve([V(*q) * V(1.08, 1, 1.05) + V(0, .34 * s, -.05) for q in F], lambda u: .30, 34, mat=SKIN, tex=1, k=.06); B.curve([V(*q) * V(1.0, 1, .9) + V(0, .66 * s, -.15) for q in F], lambda u: .30, 34, mat=SKIN, tex=1, k=.08)
    Q = spline(F, 40); B.ell((0, .5 * s, -.15), (1.45, .55, .85), k=.08, mat=SKIN)
    for row, (n, l, r, rr) in enumerate(((19, .95, .115, 1.0), (15, .55, .085, .80))):
        for i in range(n): p = Q[int((i + .5) / n * 40)] * V(rr, 1, rr); q = l * (1.0 if i % 2 else .62) * (1.2 - .5 * abs((i + .5) / n * 2 - 1)); inn = U(-p) * .18; B.curve([p + V(0, .05 * s, 0), p + V(0, -q * .55 * s, 0) - inn * .3, p + V(0, -q * s, 0) + inn], horn(r, .6), 9, mat=TOOTH if row else BONE, tex=3 if not row else 0)
    for i in range(9): u = (i + .5) / 9; p = Q[int(u * 40)] * V(1.12, 1, 1.1) + V(0, .75 * s, -.1); spike(B, p, U(p) * .7 + V(0, .7 * s, 0), .75 if i % 2 else .45, .11)
    if up: [eye(B, V(e * x, y, z), (e * .4, .1, 1), r) for e in (-1, 1) for x, y, z, r in ((.62, .72, .98, .16), (1.12, .62, .72, .11), (.28, .95, .80, .08))]
@prop
def jaw_top(B): jaws(B, True); lift(B, 1.6)
@prop
def jaw_low(B): jaws(B, False); B.curve([(0, -.1, -.5), (.1, .1, .3), (-.1, .12, .9), (.05, .5, 1.3)], horn(.30, .7), 18, mat=FLESH, tex=5); lift(B, 2.2)
@prop
def root(B):
    R = np.random.default_rng(6)
    for i in range(8): a = i / 8 * 6.283; w = .30; B.curve([(math.sin(a) * w * 1.6, -.4, math.cos(a) * w), (math.sin(a + .8) * w, .8, math.cos(a + .8) * w), (-.25 + math.sin(a + 1.7) * w * .7, 1.8, math.cos(a + 1.7) * w * .7), (.05 + math.sin(a + 2.6) * w * .3, 2.8, math.cos(a + 2.6) * w * .3), (.75, 3.75, .1)], lambda u: .17 * (1 - u) ** .7 + .010, 26, mat=WOOD, tex=10, k=.03)
    for i in range(16): y = .3 + i * .19; a = i * 2.4; x = -.25 * math.sin(y * .85) + (max(0, y - 2.4) ** 2) * .32; spike(B, (x + math.sin(a) * .24 * (1 - y / 4.2), y, math.cos(a) * .24 * (1 - y / 4.2)), (math.sin(a), .5, math.cos(a)), .42 * (1 - y / 6), .06, mat=HORN)
    for i in range(6): y = .7 + i * .38; B.curve([(-.2, y, .3), (.05, y + .25, .34), (-.1, y + .5, .28)], lambda u: .03, 8, op=1, k=.02, mat=GLOW, tex=0)
@prop
def spire(B):
    """Bones that come up through the floor."""
    R = np.random.default_rng(8)
    for i in range(11): u = (i - 5) / 5; l = 2.7 * (1 - .45 * abs(u)) * R.uniform(.42, 1.08); z = R.uniform(-.25, .25); B.curve([(u * .75, -.3, z), (u * .95, l * .5, z), (u * 1.15 + R.uniform(-.25, .25), l, z * .5)], horn(.15, .8), 18, mat=BONE, tex=3, k=.03)
    for i in range(13): a = i / 13 * 6.283; B.box((math.sin(a) * 1.05, .0, math.cos(a) * .5), (R.uniform(.12, .26), R.uniform(.08, .16), R.uniform(.12, .24)), (.5 * math.cos(a), a, R.uniform(-.4, .4)), mat=STONE, tex=8)
@prop
def shard(B):
    """A splinter of bone that flies point first, to the right."""
    B.curve([(-.9, 1, 0), (-.2, 1.05, 0), (.5, 1.0, 0), (1.1, .97, 0)], lambda u: .16 * math.sin(math.pi * min(1, .18 + u * .82)) ** .8 + .004, 16, mat=BONE, tex=3); [spike(B, (-.55 + i * .3, 1.08, 0), (-.8, .8, .2), .34, .045) for i in range(4)]; [spike(B, (-.4 + i * .3, .93, 0), (-.8, -.8, .2), .28, .04) for i in range(3)]; B.curve([(-.7, 1.02, .13), (.1, 1.04, .15), (.7, 1, .08)], lambda u: .025, 9, op=1, k=.02, mat=GLOW, tex=0)
@prop
def icicle(B):
    """One tall splinter of clear stone, standing."""
    for i, (x, l, r, a) in enumerate(((0, 1.9, .26, .0), (-.24, 1.15, .17, .3), (.26, .95, .16, -.34), (.08, .6, .13, -.1))):
        d = U(V(-math.sin(a), math.cos(a), .06 * i)); p = V(x, .05, .06 * i)
        gem(B, p - d * .1, d * l * 1.1, r, i * 1.3 + .3)
def polar(a, r, z=0.0): return V(math.sin(a) * r, 2.2 + math.cos(a) * r, z)
@prop
def halo(B):
    """The Authority's great wheel: a thorned crown of gold, set with eyes that do not close."""
    c = (0, 2.2, 0); B.tor(c, 1.25, .11, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, .05), 1.42, .035, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, .05), 1.06, .030, (0, 0, 1), mat=GOLD, tex=4)
    for i in range(48): a = i / 48 * 6.283; B.ell(polar(a, 1.25, .11), (.028, .028, .028), mat=PALE if i % 2 else GOLD, tex=0)
    for i in range(24):
        a = i / 24 * 6.283; big = i % 2 == 0; long = i % 4 == 0; o = polar(a, 1) - V(0, 2.2, 0); s = V(o[1], -o[0], 0); l = .78 if long else .52 if big else .26
        if big: blade(B, [polar(a, 1.36), polar(a, 1.36 + l * .5), polar(a, 1.36 + l)], [polar(a, 1.36) + s * .11, polar(a, 1.36 + l * .4) + s * .15, polar(a, 1.36 + l)], th=.05, mat=GOLD); blade(B, [polar(a, 1.36), polar(a, 1.36 + l * .5), polar(a, 1.36 + l)], [polar(a, 1.36) - s * .11, polar(a, 1.36 + l * .4) - s * .15, polar(a, 1.36 + l)], th=.05, mat=GOLD); B.fib(polar(a, 1.34, .05), polar(a, 1.36 + l * .8, .04), .032, .006, mat=GLOW, tex=0)
        else: spike(B, polar(a, 1.40), o, l, .055, bend=s * .12, mat=HORN)
        if big: eye(B, polar(a, 1.25, .10), (0, 0, 1), .115 if long else .085, lid=GOLD)
        else: spike(B, polar(a, 1.05), -o, .20, .035, mat=TOOTH, tex=0)
@prop
def iris(B):
    """The wheel inside the wheel: one eye, wide open, ringed with teeth and small wings of gold."""
    B.tor((0, 2.2, 0), .86, .10, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, .06), .66, .06, (0, 0, 1), mat=FLESH, tex=1); eye(B, (0, 2.2, -.05), (0, 0, 1), .52, lid=FLESH, slit=True)
    for i in range(20): a = i / 20 * 6.283; o = polar(a, 1) - V(0, 2.2, 0); spike(B, polar(a, .74, .08), -o * .8 + V(0, 0, .45), .24, .045, mat=TOOTH, tex=0)
    for i in range(16):
        a = i / 16 * 6.283; o = polar(a, 1) - V(0, 2.2, 0); s = V(o[1], -o[0], 0); l = .66 if i % 2 == 0 else .40; [spike(B, polar(a, .92) + s * e * .03, o + s * e * .10, l, .085, bend=s * .16, mat=GOLD, tex=2) for e in (-1, 1)]; B.fib(polar(a, .94, .07), polar(a, .92 + l * .6, .04), .016, .004, mat=GLOW, tex=0)
    for i in range(32): B.ell(polar(i / 32 * 6.283, .86, .10), (.026,) * 3, mat=PALE, tex=0)
@prop
def dialface(B):
    """The clock that has run out: iron and bone, a skull where each hour was, and the last crack through all of it."""
    R = np.random.default_rng(12); B.tor((0, 2.2, 0), 1.78, .12, (0, 0, 1), mat=IRON, tex=4); B.tor((0, 2.2, .09), 1.64, .035, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, .09), 1.92, .035, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, 0), 1.02, .05, (0, 0, 1), mat=GOLD, tex=4); B.tor((0, 2.2, 0), .52, .06, (0, 0, 1), mat=IRON, tex=4)
    for i in range(60):
        a = i / 60 * 6.283; o = polar(a, 1) - V(0, 2.2, 0)
        if i % 5: B.fib(polar(a, 1.50), polar(a, 1.60), .016, .016, mat=PALE, tex=0)
    for i in range(12):
        a = i / 12 * 6.283; o = polar(a, 1) - V(0, 2.2, 0); s = V(o[1], -o[0], 0); spike(B, polar(a, 1.88), o, .40 if i % 3 == 0 else .24, .075, bend=s * .10, mat=HORN)
        skull(B, polar(a, 1.78, .12), (0, -.08, 1), .92 if i % 3 == 0 else .66, 0, 0, snout=.20, gape=.10, tongue=False, fang=.8)
        n = (3, 1, 2, 3, 2, 1, 2, 3, 4, 2, 1, 2)[i]
        for j in range(n): t = (j - (n - 1) / 2) * .085; B.fib(polar(a, 1.12) + s * t, polar(a, 1.44) + s * t, .024, .024, mat=PALE, tex=2)
        for r in (1.12, 1.44): B.fib(polar(a, r) - s * (.05 + n * .045), polar(a, r) + s * (.05 + n * .045), .016, .016, mat=GOLD, tex=0)
        B.curve([polar(a, .56), polar(a + .16, .78), polar(a, 1.0)], lambda u: .035, 10, mat=BONE, tex=2); B.curve([polar(a, .56), polar(a - .16, .78), polar(a, 1.0)], lambda u: .035, 10, mat=BONE, tex=2)
    for i in range(18): a = i / 18 * 6.283; B.box(polar(a, .60), (.045, .06, .05), (0, 0, -a), rnd=.01, mat=IRON, tex=4)
    eye(B, (0, 2.2, -.02), (0, 0, 1), .36, lid=IRON)
@prop
def dialbone(B):
    """The hand that counts: one long finger of bone, with a nail like a spear."""
    y = 0.0
    for l, r in ((.62, .10), (.56, .085), (.48, .070)): B.fib((0, y, 0), (0, y + l, 0), r * .75, r * .62, mat=BONE, tex=2); B.ell((0, y, 0), (r * 1.35, r * 1.15, r * 1.3), mat=BONE, tex=2); y += l
    B.ell((0, y, 0), (.09, .08, .09), mat=BONE, tex=2)
    spike(B, (0, y, 0), (0, 1, 0), 1.0, .13, mat=IRON, tex=2, seg=14); [spike(B, (e * .05, y + .06, 0), (e * .55, 1, 0), .34, .06, bend=(0, .1, 0), mat=IRON, tex=2) for e in (-1, 1)]
    for e in (-1, 1): B.curve([(0, .1, .06), (e * .15, .6, .06), (e * .02, 1.15, .06), (e * .09, 1.66, .05)], lambda u: .016, 18, mat=GOLD, tex=0)
    B.fib((0, y + .10, .11), (0, y + .72, .05), .022, .005, mat=GLOW, tex=0); B.tor((0, 0, 0), .19, .045, (0, 0, 1), mat=GOLD, tex=4); spike(B, (0, -.18, 0), (0, -1, 0), .30, .06, mat=HORN)
@prop
def page(B):
    """A leaf torn out of a book: curled, ragged on one side, still written on."""
    R = np.random.default_rng(2); n, m = 14, 16; rag_ = R.uniform(-.09, .05, m + 1)
    def at(u, v): # u across, v up, both -1..1
        x = u * .72; z = .34 * u * u + .16 * math.sin(v * 2.2 + u) - .20 * max(0, v - .45) ** 1.4 * 4 * (.5 + u * .5); return V(x + .10 * v, 1 + v * .95 + .07 * u * u, z)
    g = [[at(-1 + 2 * i / n + (rag_[j] if i == 0 else 0), -1 + 2 * j / m) for i in range(n + 1)] for j in range(m + 1)]
    for j in range(m):
        for i in range(n): B.quad(g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i], th=.012, k=.012, mat=PALE, tex=0)
    for l in range(13):
        v = .74 - l * .118; a = -.72
        while a < .70: w = R.uniform(.10, .30); e = min(.74, a + w); B.curve([at(a, v) + V(0, 0, .016), at((a + e) / 2, v + .008) + V(0, 0, .016), at(e, v) + V(0, 0, .016)], lambda u: .014, 5, mat=TAR, tex=0, k=.002); a = e + .06
    B.curve([at(-.70, .86) + V(0, 0, .02), at(-.45, .90) + V(0, 0, .02), at(-.1, .86) + V(0, 0, .02)], lambda u: .026, 8, mat=GLOW, tex=0, k=.002)
@prop
def feather(B):
    """A blade of a wing, quill to the left."""
    B.curve([(-1.2, 1, 0), (-.2, 1.07, 0), (1.2, 1.0, 0)], lambda u: .045 * (1 - u) + .010, 14, mat=BONE, tex=3)
    for i in range(40): u = i / 40; x = -.80 + u * 1.80; l = .30 * math.sin(math.pi * min(1, .12 + u * .84)) ** .8 + .03; [B.curve([(x, 1.05, 0), (x + .16, 1.05 + e * l * .62, .02), (x + .40, 1.05 + e * l * (1 + .16 * math.sin(i * 1.9)), .01 * (i % 3))], horn(.024, .5), 6, mat=PALE if i % 7 else IRON, tex=0, k=.003) for e in (-1, 1)]
@prop
def tentacle(B):
    Q = B.curve([(.1, -.4, 0), (-.35, .8, .1), (.35, 1.8, 0), (.30, 2.8, .1), (-.35, 3.3, .3), (-.75, 2.9, .5)], lambda u: .34 * (1 - u) ** .7 + .03, 34, mat=SKIN, tex=1)
    for i in range(1, 32, 2): u = i / 34; r = .34 * (1 - u) ** .7 + .03; t = U(Q[i + 1] - Q[i]); n = U(np.cross(t, V(0, 0, 1))); B.tor(Q[i] + V(-.2, 0, .8) * r, r * .34, r * .13, (-.2, 0, 1), mat=FLESH, tex=0); spike(B, Q[i] - n * r * .7, -n + t * .4, r * 1.5, r * .28)
    [eye(B, Q[i] + V(.25, 0, .8) * .26, (.3, .1, 1), .07) for i in (6, 11, 16)]
@prop
def skullhead(B):
    skull(B, (0, 1, 0), (0, -.05, 1), 2.4, 0, 0, snout=.26, gape=.38, fang=.9, crown=False, tongue=False, teeth=9)
    B.ell((0, 1.32, -.10), (.50, .44, .56), mat=BONE, tex=3, k=.08)
    for e in (-1, 1): B.curve([(e * .3, 1.6, 0), (e * .8, 1.85, -.1), (e * .95, 2.3, .15)], horn(.15, .8), 16, mat=HORN, tex=2)
@prop
def tomb(B):
    B.box((0, 1.25, 0), (.82, 1.35, .20), rnd=.05, mat=STONE, tex=8); B.ell((0, 2.55, 0), (.82, .62, .20), mat=STONE, tex=8)
    for y, h in ((1.55, .30), (.95, .16), (.65, .16)): B.box((0, y, .24), (.55, h * .16, .06), op=1, k=.01, mat=TAR, tex=0)
    skull(B, (0, 2.45, .14), (0, -.1, 1), 1.25, 0, 0, snout=.2, gape=.2, tongue=False, crown=False)
    for i in range(3):
        a, b = V(-.95, .7 + i * .75, .28), V(.95, 1.1 + i * .62, .28)
        for j in range(15): B.tor(lerp(a, b, j / 14), .085, .026, (0, 0, 1) if j % 2 else (.3, 1, 0), mat=IRON, tex=4)
    for i in range(9): a = i / 9 * 6.283; B.box((math.sin(a) * 1.0, .02, math.cos(a) * .4), (.2, .12, .16), (.4, a, .2), mat=STONE, tex=8)
    for e in (-1, 1): hand(B, V(e * .84, 2.0, -.1), (-e * .75, -.15, .65), -e, 1.1, 0, [0] * 5, curl=1.2, down=(0, 0, -1), mat=BONE)
@prop
def wallpiece(B):
    """A piece of the Last Wall, come to close the road."""
    R = np.random.default_rng(3); B.box((0, 1.8, -.12), (.92, 1.9, .28), mat=TAR, tex=0); y = 0
    while y < 3.7:
        h = R.uniform(.24, .36); x = -1.05 - R.uniform(0, .2)
        while x < 1.0: l = R.uniform(.34, .60); B.box((x + l / 2, y + h / 2, .1), (l / 2 + .012, h / 2 + .012, .30 + R.uniform(-.05, .08)), tuple(R.normal(0, .04, 3)), rnd=.05, k=.012, mat=STONE, tex=8); x += l
        y += h
    for i in range(12): p = V(R.uniform(-.85, .85), .4 + i * .27, .38); B.ell(p, (.13, .15, .12), mat=BONE, tex=3); [B.ell(p + V(e * .05, .02, .10), (.035, .045, .05), op=1, k=.01, mat=TAR, tex=0) for e in (-1, 1)]
    for i in range(6): spike(B, (-1.0 + i * .4, 3.75, 0), (0, 1, 0), .5, .11)
    for i in range(4): hand(B, V((-.6, .55, -.2, .4)[i], (2.9, 2.2, 1.5, .8)[i], .38), (0, -.3, 1), 1, 1.05, 0, [0] * 5, mat=BONE, curl=.8)
@prop
def slab(B):
    """The Colossus's sword: a broken black slab, still hot in the cracks. Point down."""
    R = np.random.default_rng(12)
    blade(B, [(.05, 3.0, 0), (.08, 1.6, 0), (.05, .20, 0)], [(.46, 3.05, 0), (.50, 1.5, 0), (.16, .02, 0)], th=.13); blade(B, [(-.05, 3.0, 0), (-.08, 1.6, 0), (-.05, .20, 0)], [(-.40, 3.05, 0), (-.46, 1.7, 0), (-.30, .42, 0)], th=.13)
    B.box((0, 1.65, 0), (.10, 1.40, .15), rnd=.03, k=.03, mat=IRON, tex=4)
    for i in range(15): e = 1 if i % 2 else -1; y = .45 + i * .175; B.box((e * R.uniform(.44, .56), y, 0), (.10, R.uniform(.03, .09), .3), (0, 0, R.uniform(-.8, .8)), rnd=.01, k=.012, op=1, mat=TAR, tex=0)
    for i in range(12): y = .35 + i * .22; e = 1 if i % 2 else -1; B.curve([(0, y, .17), (e * .16, y + R.uniform(-.05, .16), .15), (e * .34, y + R.uniform(.05, .22), .10)], lambda u: .030 * (1 - u) + .010, 9, op=1, k=.02, mat=GLOW, tex=0)
    B.curve([(0, .30, .17), (.03, 1.0, .18), (-.03, 1.9, .18), (0, 2.95, .18)], lambda u: .036, 22, op=1, k=.02, mat=GLOW, tex=0)
    for e in (-1, 1): B.curve([(0, 3.06, 0), (e * .40, 3.12, 0), (e * .72, 2.96, 0), (e * .84, 2.66, 0)], horn(.17, .8), 18, mat=HORN, tex=2); spike(B, (e * .3, 3.2, 0), (e * .5, 1, 0), .34, .07, mat=IRON, tex=4)
    skull(B, (0, 3.10, .14), (0, -.2, 1), 1.0, 0, 0, snout=.2, gape=.2, tongue=False)
    B.fib((0, 3.1, 0), (0, 3.95, 0), .085, .075, mat=CLOTH, tex=5); B.ell((0, 4.05, 0), (.15, .15, .15), mat=IRON, tex=4); spike(B, (0, 4.1, 0), (0, 1, 0), .30, .08, mat=IRON, tex=4)
@prop
def harpoon(B):
    """What he saved for the last dragon. It flies to the right."""
    B.fib((-2.3, 1, 0), (1.25, 1, 0), .042, .048, mat=WOOD, tex=10)
    for i in range(20): B.tor((-1.0 + i * .075, 1, 0), .052, .018, (1, .15, 0), mat=CLOTH if i % 5 else IRON, tex=5)
    for s in (-1, 1):
        blade(B, [(1.2, 1, 0), (1.75, 1, 0), (2.55, 1, 0)], [(1.15, 1 + s * .10, 0), (1.55, 1 + s * .30, 0), (2.60, 1, 0)], th=.07)
        for i in range(3): spike(B, (1.22 - i * .24, 1 + s * .04, 0), (-1, s * .75, 0), .46 - i * .07, .062, mat=BONE, tex=3)
        for i in range(2): B.curve([(1.16, 1, s * .05), (1.02 - i * .2, 1 + .12 * s, s * .10), (.80 - i * .22, 1.02 + .30 * s, .05)], horn(.05, .7), 8, mat=IRON, tex=4)
    B.curve([(1.35, 1, .07), (1.8, 1, .08), (2.3, 1, .05)], lambda u: .022, 10, op=1, k=.015, mat=GLOW, tex=0)
    rag(B, (.70, .97, .04), (-.15, .62, .1), .17, seed=4); rag(B, (.62, .98, .04), (-.35, .80, .1), .13, seed=9)
    skull(B, (1.12, 1.03, .06), (.3, 0, 1), .42, 0, 0, snout=.2, gape=.1, tongue=False, crown=False)
def fbm(x, y, f=1.0):
    v, a = 0.0, .5
    for q in range(4): v += a * (noise(x * f + 7.3, y * f + 2.1, q * 9.7) * 2 - 1); f *= 2.03; a *= .5
    return v
@prop
def land(B):
    """A piece of country, torn out whole: its ridges, dead woods, road and river on the front, raw rock and roots on the back. Stands on its near edge."""
    R = np.random.default_rng(21); W, H = 2.5, 3.5
    peaks = [(-1.80, 2.35, .85, .80), (-1.15, 2.75, .95, 1.10), (-.45, 2.55, .75, .72), (.35, 2.85, .70, .62), (1.25, 2.65, .95, 1.0), (1.95, 2.30, .75, .66), (2.05, .75, .60, .46), (-2.2, 1.0, .50, .34)]
    river = [(-2.6, 1.55, 0), (-1.7, 1.55, 0), (-1.1, 1.10, 0), (-.3, 1.20, 0), (.35, .75, 0), (1.0, .55, 0), (1.35, -.1, 0)]; Q = spline(river, 60)
    road = [(-1.4, -.1, 0), (-.9, .55, 0), (-.75, 1.4, 0), (.0, 1.75, 0), (.9, 1.45, 0), (1.7, 1.75, 0), (2.6, 1.55, 0)]; Q2 = spline(road, 60)
    dist = lambda P_, x, y: min(math.hypot(x - q[0], y - q[1]) for q in P_)
    def hill(x, y):
        z = 0.0
        for i, (a, b, r, l) in enumerate(peaks):
            dx, dy = x - a, y - b; w = math.atan2(dy, dx); d = math.hypot(dx, dy) / (r * (1 + .30 * abs(math.sin(w * 2.5 + i * 1.3)) - .12)); z = max(z, l * .72 * max(0, 1 - d) ** 1.25 * (1 + .45 * fbm(x + i, y, 2.6)))
        return z
    def high(x, y): return hill(x, y) + .07 * fbm(x, y, 1.7) - .13 * max(0, 1 - dist(Q, x, y) / .13) - .03 * max(0, 1 - dist(Q2, x, y) / .07)
    saw = lambda q: abs((q % 1) * 2 - 1) - .5; side = lambda y, e=1: W + .35 * fbm(3.3 * e, y, 1.9) + .16 * saw(y * 2.3 + e) + .06; top = lambda x: H + .55 * fbm(x, 8.8, 1.3) + .20 * saw(x * 1.7) + .15
    nx, ny = 62, 44; g = [[None] * (nx + 1) for _ in range(ny + 1)]
    for j in range(ny + 1):
        for i in range(nx + 1):
            u, v = i / nx * 2 - 1, j / ny; y = v * top(u * W); x = u * side(y, 1 if u > 0 else -1) + (R.uniform(-.018, .018) if 0 < i < nx else 0); g[j][i] = V(x, y + (R.uniform(-.018, .018) if 0 < j < ny else 0), high(x, y))
    for j in range(ny):
        for i in range(nx):
            c = (g[j][i] + g[j + 1][i + 1]) / 2; hz = hill(c[0], c[1]); m = C2 if dist(Q, c[0], c[1]) < .055 else PALE if dist(Q2, c[0], c[1]) < .035 else STONE if hz > .10 else C1; B.quad(g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i], th=.05, k=.012, mat=m, tex=8 if m in (C1, STONE) else 0)
    for i in range(8):
        for j in range(5): x = -1.78 + i * .51; B.box((x, .28 + j * .56, -.45), (.32, .33, .26), (0, 0, R.uniform(-.1, .1)), rnd=.05, k=.04, mat=C1, tex=8)
    for i in range(64): # where it broke off
        q = i / 64
        if q < .3: y = q / .3 * H * .92; x, y = side(y) - .22, y
        elif q < .7: x = 2.3 - (q - .3) / .4 * 4.6; y = top(x) - .22
        else: y = (1 - q) / .3 * H * .92; x = -side(y, -1) + .22
        s = R.uniform(.12, .24); B.box((x, max(.12, y), -.24 - .12 * R.random()), (s * 1.3, s * R.uniform(.35, .7), .20), (R.uniform(-.3, .3), R.uniform(-.3, .3), R.uniform(-.8, .8)), rnd=.01, k=.02, mat=C1, tex=8)
    for i in range(70): # cracks: it has been handled roughly
        x, y = R.uniform(-2.3, 2.3), R.uniform(.05, 3.2); a = R.uniform(0, 6.28); pts = []
        for q in range(5): pts.append((x, y, high(x, y) + .035)); a += R.uniform(-.8, .8); x += math.cos(a) * .13; y += math.sin(a) * .13
        B.curve(pts, lambda u: .020 * (1 - u) + .006, 8, op=1, k=.012, mat=C1, tex=0)
    for i in range(60): # its underside
        x = R.uniform(-W * .92, W * .92); y = R.uniform(.12, H * .92); r = R.uniform(.16, .38); B.box((x, y, -.46 - .34 * R.random() * (1 - (x / W) ** 2)), (r * 1.15, r * R.uniform(.3, .6), r * R.uniform(.6, 1.1)), tuple(R.uniform(-1.1, 1.1, 3)), rnd=.02, k=.02, mat=STONE, tex=8)
    for i in range(14): x = R.uniform(-2.2, 2.2); y = R.uniform(.9, 3.1); a = R.uniform(-1, 1); B.curve([(x, y, -.55), (x + a * .3, y - .15, -.98), (x + a * .6, y - .5, -1.02), (x + a * .7, y - .9, -.80)], lambda u: .05 * (1 - u) + .008, 12, mat=WOOD, tex=10)
    k = 0
    while k < 170:
        c = [(-2.0, .45), (.25, 1.95), (1.7, 1.25), (-.25, .40), (-1.9, 1.80), (.55, 1.12)][k % 6]; x, y = c[0] + R.normal() * .36, c[1] + R.normal() * .22; k += 1
        if abs(x) < min(side(y), side(y, -1)) - .16 and .08 < y < 3.0 and hill(x, y) < .06 and dist(Q, x, y) > .13 and dist(Q2, x, y) > .09: s = R.uniform(.7, 1.3); spike(B, (x, y, high(x, y)), (R.uniform(-.1, .1), .30, 1), .30 * s, .055 * s, mat=LEAF, tex=2, seg=4, e=.9)
@prop
def ridge(B):
    """Ground that has been shaken: its plates stand on end, all leaning the way the wave goes (to the left)."""
    R = np.random.default_rng(5)
    for row, (z, n, h) in enumerate(((-.42, 7, 1.10), (-.02, 8, .90), (.36, 9, .50))):
        for i in range(n):
            u = (i + .5) / n * 2 - 1; l = h * (1 - .5 * u * u) * R.uniform(.55, 1.15); o = U(V(-.50 + R.uniform(-.35, .25), 1, .15)); x, y, q = basis(o, (R.uniform(-.4, .4), .1, 1)); a = R.uniform(.35, .75); c, d = math.cos(a), math.sin(a); X, Q_ = x * c + q * d, q * c - x * d
            B.box(V(u * 1.05, -.05, z) + o * l * .42, (R.uniform(.20, .30), R.uniform(.05, .09), l * .52), axes=[X, y, Q_], rnd=.006, k=.008, mat=C1, tex=8)
    for i in range(18): a = R.uniform(0, 6.283); r = R.uniform(.8, 1.05); s = R.uniform(.05, .12); B.box((math.sin(a) * r * 1.2, .02, math.cos(a) * r * .55), (s, s * .7, s), tuple(R.uniform(-1, 1, 3)), rnd=.02, mat=C1, tex=8)
GROUND = ('#45423a', '#12110f', '#8c8674', .12, '#2a2822', .7)
PAL = {'land': {C1: GROUND, C2: ('#1c2a32', '#080c10', '#5c7c8a', .9, None, 0), STONE: ('#55535a', '#141217', '#b0acae', .2, '#2c2a2e', .6), LEAF: ('#1c241c', '#070a07', '#48553c', .2, None, 0), PALE: ('#8c826a', '#30291e', '#cfc4a4', .2, None, 0)}, 'ridge': {C1: GROUND, STONE: ('#3a383a', '#100e12', '#8a8688', .2, '#22201f', .6)}, 'dialbone': {IRON: ('#322c48', '#0c0a18', '#c8bcf4', 1.0, None, 0)}, 'dialface': {IRON: ('#322c48', '#0c0a18', '#a89cd8', 1.0, None, 0)}, 'page': {PALE: ('#8e7e62', '#2c2218', '#e8dcc0', .3, '#5a4630', .7)}, 'lance': {IRON: ('#646a7c', '#12141c', '#e6ecff', 1.0, None, 0)}, 'icicle': {C2: ('#7c9cc0', '#1c2a4c', '#f0fbff', 1.0, None, 0)}, 'bell': {GOLD: ('#5c4524', '#120b06', '#c09656', .7, '#24443c', .75)}, 'slab': {IRON: ('#2a2422', '#080606', '#8c6a58', 1.0, '#5a2a14', .5)}, 'crystal': {C2: ('#5a7ca0', '#101a34', '#e4f6ff', 1.0, None, 0)}, 'tentacle': {SKIN: ('#16283c', '#040a14', '#5484a4', .8, None, 0)}, 'jaw_top': {SKIN: ('#16222c', '#04080e', '#54788c', .7, None, 0)}, 'jaw_low': {SKIN: ('#16222c', '#04080e', '#54788c', .7, None, 0)}, 'feather': {PALE: ('#8c8690', '#28222c', '#f0ecf4', .5, None, 0)}, 'crater': {STONE: ('#46424a', '#100e14', '#9c949c', .15, '#2a2630', .6)}}
VEINS = {'slab': {IRON: (3.0, .035, .9)}, 'crystal': {C2: (3.6, .035, .5)}, 'claw': {SKIN: (4.4, .055, 1)}, 'crater': {STONE: (2.0, .04, .9)}, 'rock_a': {}, 'rock_b': {}, 'rock_c': {}}
SIZE = {'land': .017, 'ridge': .013, 'halo': .015, 'iris': .012, 'dialface': .015, 'crater': .016, 'lance': .011, 'wallpiece': .016, 'jaw_top': .016, 'jaw_low': .016, 'claw': .014, 'tentacle': .013, 'root': .013, 'scythe': .014, 'bell': .015, 'hammer': .013, 'axe': .013}
if __name__ == '__main__':
    n = sys.argv[1]; h = float(sys.argv[2]) if len(sys.argv) > 2 else SIZE.get(n, .011); del sys.argv[1:]; B = Body(); B.joint('root', -1, (0, 0, 0)); P[n](B); make(B, 'p_' + n, PAL.get(n), (0, 1.2 if n != 'crater' else 0, .4), 3.0 if n != 'crater' else 2.0, VEINS.get(n, {}), h=h)
