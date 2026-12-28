"""The Last Wall: every stone in it was someone who said 'no further'. It has forgotten what it was keeping out."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, .6, -.2)); chest = B.joint('chest', waist, (0, 1.8, -.2)); head = B.joint('head', chest, (0, 2.9, .2)); jaw = B.joint('jaw', head, (0, 2.0, .3)); R = np.random.default_rng(44)
def skullstone(c, n, q, bone, mat=BONE):
    n = U(n); X, Y, Z = basis(n, (R.uniform(-.3, .3), 1, 0)); c = V(*c); B.ell(c, (q, q * 1.15, q * .9), k=.02, mat=mat, tex=3, bone=bone); B.p[-1][22:31] = np.array([X, Y, Z]).ravel(); B.ell(c - Y * q * .75 + Z * q * .25, (q * .62, q * .5, q * .6), k=.03, mat=mat, tex=3, bone=bone)
    for s in (-1, 1): B.ell(c + X * s * q * .40 + Z * q * .82, (q * .27, q * .27, q * .35), op=1, k=.01, mat=TAR, tex=0, bone=bone)
    B.ell(c - Y * q * .40 + Z * q * .92, (q * .10, q * .16, q * .2), op=1, k=.006, mat=TAR, tex=0, bone=bone); [B.box(c + X * q * .15 * (i - 2) - Y * q * .80 + Z * q * .82, (q * .055, q * .14, q * .06), axes=[X, Y, Z], rnd=.004, mat=TOOTH, tex=0, bone=bone, k=.004) for i in range(5)]
gate = lambda x, y: abs(x) < .62 and y < 2.35 and (y < 1.9 or x * x + (y - 1.85) ** 2 < .38)
# the courses: big rough blocks, none of them straight any more
y = .0; row = 0
while y < 3.75:
    h = R.uniform(.30, .42); x = -1.32 - (row % 2) * .18 + .10 * math.sin(row)
    while x < 1.30:
        w = R.uniform(.34, .58); cx, cy = x + w / 2, y + h / 2; b = root if cy < .6 else waist if cy < 1.8 else chest
        if not gate(cx, cy) and not (cy > 3.2 and (row + int(cx * 3)) % 2): B.box((cx, cy, -.25 + R.normal(0, .05)), (w / 2 + .012, h / 2 + .012, .46 + R.uniform(-.05, .08)), tuple(R.normal(0, .045, 3)), rnd=.075, k=.012, mat=STONE, tex=8, bone=b)
        x += w
    y += h; row += 1
B.box((0, 1.8, -.42), (1.15, 1.6, .26), rnd=.1, mat=VOID, tex=0, bone=waist)
for i in range(34): # the garrison
    a = R.uniform(-1, 1) * 1.25; yy = R.uniform(.25, 3.15)
    if gate(a * .85, yy) or abs(a) < .75 and yy > 2.3: continue
    skullstone((a, yy, .24 + R.uniform(-.02, .06)), (a * .3, R.uniform(-.2, .3), 1), R.uniform(.095, .15), root if yy < .6 else waist if yy < 1.8 else chest)
# the gate is a throat
B.ell((0, 1.45, .02), (.46, .80, .30), k=.02, op=1, mat=FLESH, tex=1, bone=waist); B.ell((0, 1.35, -.22), (.34, .72, .10), mat=GLOW, tex=0, bone=waist, k=.004)
B.curve([(-.62, .05, .22), (-.64, 1.2, .26), (-.58, 1.95, .28), (0, 2.38, .32), (.58, 1.95, .28), (.64, 1.2, .26), (.62, .05, .22)], lambda u: .095, 34, k=.03, mat=IRON, tex=4, bone=chest)
for i in range(9): x = (i - 4) * .125; t = 2.30 - .9 * x * x; l = .62 - .22 * abs(i - 4) / 4 + .14 * (i % 2); B.curve([(x, t, .30), (x * 1.02, t - l * .5, .42), (x * .96, t - l, .36)], horn(.056, .6), 9, mat=IRON if i % 2 else BONE, tex=4, bone=head)
for i in range(8): x = (i - 3.5) * .135; l = .42 + .16 * (i % 2); B.curve([(x, .02, .30), (x, l * .5, .44), (x * .98, l, .36)], horn(.056, .6), 8, mat=IRON if i % 2 else BONE, tex=4, bone=jaw)
for i in range(6): # hands from inside
    e = -1 if i % 2 else 1; yy = .75 + .24 * i; w = V(e * (.40 - .04 * i), yy, .42); B.fib((e * .22, yy - .1, -.15), w, .045, .036, mat=PALE, tex=1, bone=waist); [B.curve([w, w + V((j - 1.5) * .035, .05, .07), w + V((j - 1.5) * .06, -.03, .15)], horn(.020, .5), 5, mat=PALE, tex=0, bone=waist, k=.01) for j in range(4)]
# a face above it, too big for one skull
B.bone = head
for e in (-1, 1):
    B.ell((e * .42, 2.78, .26), (.22, .125, .22), (0, 0, e * .32), op=1, k=.03, mat=TAR, tex=0); B.ell((e * .42, 2.77, .16), (.125, .060, .10), (0, 0, e * .32), mat=EYE, tex=0, k=.004)
    B.curve([(e * .08, 2.72, .36), (e * .36, 2.98, .40), (e * .78, 3.18, .26)], lambda u: .115 - .04 * u, 10, k=.03, mat=STONE, tex=8)
    B.curve([(e * .66, 3.12, .10), (e * 1.20, 3.45, .0), (e * 1.52, 3.95, .22), (e * 1.34, 4.45, .55), (e * 1.00, 4.62, .80)], horn(.20, .85), 26, k=.04, mat=HORN, tex=2, f=.8, n=(0, 0, 1)); B.curve([(e * .40, 3.35, .05), (e * .55, 3.80, -.12), (e * .48, 4.25, .05)], horn(.13, .85), 16, k=.04, mat=HORN, tex=2)
    for i in range(4): spike(B, (e * (.95 + .10 * i), 3.35 - .5 * i, .12), (e * 1, .5, .4), .50, .075, mat=IRON, tex=4, bone=chest)
    # banners nobody took down
    rag(B, (e * .98, 2.66, .30), (e * 1.02, 1.05, .46), .42, 5, (1, 0, -.15 * e), CLOTH, .014, seed=5 + e, tear=.6, flare=1.0, bone=waist); B.fib((e * .72, 2.68, .30), (e * 1.24, 2.68, .26), .028, .028, mat=IRON, tex=4, bone=waist)
for i in range(3): B.ell((0, 2.60 - .02 * i, .36), (.07, .10, .06), k=.03, op=1, mat=TAR, tex=0)
for i in range(7): spike(B, ((i - 3) * .30, 3.45, -.15), ((i - 3) * .12, 1, -.1), .75 + .2 * (i % 2), .065, mat=IRON, tex=4, bone=chest); 
for i in (1, 3, 5): x = (i - 3) * .32; skullstone((x, 4.02, -.14), (x * .3, 0, 1), .12, chest)
# arms: towers pulled out of the ground
for e, s in ((-1, 'r'), (1, 'l')):
    z0 = .10 if e < 0 else -.10; sh, el, wr = V(e * 1.38, 2.75, -.10), V(e * 1.85, 1.80, .10 + z0), V(e * 1.62, .92, .80 + z0); u, f, h = arm(B, s, chest, sh, el, wr, (0, -.35, 1), e, (.24, .20, .16), 1.55, mat=PALE, tex=1, thorns=0, nails=IRON, knob=IRON, curl=.8, spread=.34)
    for a, b, bn, r in ((sh, el, u, .28), (el, wr, f, .24)):
        X, Y, d = basis(b - a)
        for i in range(5):
            c = lerp(a, b, .06 + .19 * i)
            for q in range(4): g = q * math.pi / 2 + .5 * i; o = X * math.cos(g) + Y * math.sin(g); B.box(c + o * r * .72, (.15, .11, .095), axes=[np.cross(o, d), o, d], rnd=.045, k=.012, mat=STONE, tex=8, bone=bn) if (i + q) % 5 else skullstone(c + o * r, o, .10, bn)
    for i in range(4): spike(B, sh + V(e * (-.05 + .13 * i), .25 - .06 * i, -.05), (e * .4, 1, -.2), .6 - .08 * i, .085, mat=IRON, tex=4, bone=u)
    B.tor(lerp(el, wr, .82), .24, .05, wr - el, 1.8, bone=f)
for i in range(12): a = R.uniform(-1.6, 1.6); B.box((a, .07, .35 + .35 * R.random()), tuple(R.uniform(.05, .15, 3)), tuple(R.uniform(-1, 1, 3)), rnd=.03, bone=root)
if __name__ == '__main__': make(B, 'lastwall', {STONE: ('#38363c', '#0c0a10', '#84808c', .2, '#1c2420', .7), PALE: ('#54505c', '#141018', '#a49cac', .3, None, 0), CLOTH: ('#280c12', '#0a0406', '#54282c', .05, '#0c080c', .7), HORN: ('#1c1a20', '#060508', '#64606c', .6, None, 0)}, (0, 1.6, .2), 1.5, {STONE: (3, .022, 1)})
