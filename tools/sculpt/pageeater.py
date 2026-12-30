"""The Page Eater: a grub that read until it was made of reading. Every page it wears is someone's only copy."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, .75, -.75)); chest = B.joint('chest', waist, (0, 1.75, -.55)); neck = B.joint('neck', chest, (0, 2.60, -.05)); head = B.joint('head', neck, (0, 2.92, .45)); jaw = B.joint('jaw', head, (0, 2.80, .5)); TA = []
for i, q in enumerate(((.2, .5, -1.4), (.8, .4, -1.6), (1.1, .26, -1.2))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else root, q))
R = np.random.default_rng(12); BP = [(1.05, .16, -.55), (1.10, .26, -1.25), (.55, .42, -1.72), (0, .85, -.95), (0, 1.75, -.60), (0, 2.45, -.25), (0, 2.80, .30)]; P = spline(BP, 48); rad = lambda u: (.10 + .42 * math.sin(math.pi * min(1, max(0, u) * .80 + .06)) ** .8) * min(1, .12 + max(0, u) * 4.2); bn = lambda u: TA[2] if u < .13 else TA[1] if u < .25 else TA[0] if u < .40 else waist if u < .58 else chest if u < .84 else neck
pinch = lambda y, u: 1 - (.20 * math.exp(-((y - 1.16) / .20) ** 2) if u > .4 else 0) # a waist, under the ribs
for i in range(48): u = i / 48; r = rad(u) * pinch(P[i][1], u) * (1 + .10 * abs(math.sin(i * math.pi / 3))); B.fib(P[i], P[i + 1], r, rad(u + .02) * pinch(P[i + 1][1], u), k=.05, bone=bn(u), mat=SKIN, tex=1)
# belly split from throat to root: ribs, and paper pulp inside, still legible
B.curve([(0, 1.22, -.36), (0, 1.50, -.14), (0, 1.95, .02), (0, 2.35, .20)], lambda u: .10 + .07 * min(1, u * 3), 12, op=1, k=.04, mat=FLESH, tex=1, bone=chest); B.curve([(0, 1.30, -.50), (0, 1.55, -.32), (0, 2.0, -.22), (0, 2.3, -.02)], lambda u: .08 + .07 * min(1, u * 3), 10, k=.02, mat=GLOW, tex=0, bone=chest)
# a real cage of ribs, over the upper body only: narrow under the throat, widest a little below the middle, then short again and open at the bottom. Below it there is only belly.
RIBS = [(2.40, .86, 1), (2.25, .97, 1), (2.09, 1.04, 1), (1.925, 1.08, 1), (1.76, 1.09, 1), (1.61, 1.10, 0), (1.475, 1.10, 0), (1.35, 1.10, 0)] # height, how far it stands out from the body there, joined to the breastbone
def ring(y): # the middle of the body at this height, and how thick it is
    j = min(range(48), key=lambda q: abs(P[q][1] - y) + (9 if q < 22 else 0)); return P[j], rad(j / 48) * pinch(P[j][1], j / 48)
def on(y, a, out, drop=0): c, r = ring(y); r = r * out + .035; return V(c[0] + math.sin(a) * r, y - drop, c[2] + math.cos(a) * r * 1.04)
for i, (y, out, joined) in enumerate(RIBS):
    r = .046 - .0018 * i; end = (.17, .17, .16, .15, .14, .62, 1.02, 1.42)[i] # the angle at which it stops: the last ones reach less and less far round
    for e in (-1, 1): # out of the back, round the side and falling towards the front, as ribs do
        n = 9; A = [2.55 + (end - 2.55) * k / (n - 1) for k in range(n)]
        B.curve([on(y, e * a, out, -.15 + .39 * math.sin(min(1, (2.55 - a) / 2.0) * math.pi / 2) ** 1.4 - (.06 * max(0, .7 - a) / .55 if joined else 0)) for a in A], (lambda u, r=r: r * (1.08 - .26 * u)) if joined else (lambda u, r=r: r * (1.08 - .80 * u ** 2.5)), 22, k=.014, mat=BONE, tex=3, bone=chest)
B.curve([on(y, 0, o) for y, o in ((2.30, .93), (2.12, 1.02), (1.92, 1.07), (1.72, 1.08), (1.56, 1.07), (1.44, 1.03))], lambda u: (.062 + .010 * math.cos(u * 25)) * (1 - .8 * max(0, u - .72) / .28), 20, k=.03, mat=BONE, tex=3, bone=chest) # the breastbone, and its point
def book(c, n, up, w, bone, k): # a book sunk into the hide, open like a sore
    x, y, z = basis(n, up); A = lambda a, b, d: V(*c) + x * a * w + y * b * w + z * d * w
    for e in (-1, 1):
        t = .5 + .15 * math.sin(k); X = U(x * math.cos(t) * e + z * math.sin(t)); N = U(np.cross(X, y)); B.box(V(*c) + X * w * .52, (w * .52, w * .72, w * .035), axes=[X, y, N], rnd=.008, mat=(C1, C2, C3)[k % 3], tex=6, bone=bone); B.box(V(*c) + X * w * .48 + N * w * .09 * (1 if N @ z > 0 else -1), (w * .46, w * .66, w * .07), axes=[X, y, N], rnd=.006, mat=PAPER, tex=0, bone=bone)
for i in range(9):
    u = .20 + .68 * i / 9; j = int(u * 48); t = U(P[j + 1] - P[j]); s = 1 if i % 2 else -1; n = U(V(s * .55, 0, 0) + (V(0, 0, -1) if u > .5 else V(0, 1, 0))); book(P[j] + n * rad(u) * .95, n, t, .27 + .05 * (i % 3), bn(u), i)
def page(p, d, side, l, w, bone, curl=.15):
    d, side = U(d), U(side); side = U(side - d * (side @ d)); n = np.cross(side, d); a = V(*p); b = a + d * l * .5 + n * curl * l * .35; X, Y = side, U(b - a); B.box((a + b) / 2, (w / 2, l * .27, .007), axes=[X, Y, np.cross(X, Y)], rnd=.004, k=.005, mat=PAPER, tex=0, bone=bone); c = b + U(d - n * curl * 1.6) * l * .5; Y = U(c - b); B.box((b + c) / 2, (w / 2, l * .27, .007), axes=[X, Y, np.cross(X, Y)], rnd=.004, k=.005, mat=PAPER, tex=0, bone=bone)
    B.tri(c + X * w * .5, c - X * w * .5, c + Y * l * .10 + X * w * (R.random() - .5) * .6, th=.007, k=.005, mat=PAPER, bone=bone)
for i in range(120): # feathers of paper, in rows
    u = .10 + .82 * (i // 8) / 15 + .01 * R.random(); j = min(47, int(u * 48)); t = U(P[j + 1] - P[j]); x, y, z = basis(t, (0, 0, -1) if u > .45 else (0, 1, 0)); a = (i % 8 - 3.5) * .46 + .2 * ((i // 8) % 2); q = y * math.cos(a) + x * math.sin(a)
    if u > .42 and (P[j] + q * .5)[2] > P[j][2] + .28: continue
    page(P[j] + q * rad(u) * .92, -t * .8 + q * (.55 + .3 * R.random()), np.cross(t, q), .34 + .14 * R.random(), .19 + .05 * R.random(), bn(u), .1 + .25 * R.random())
for i in range(11): u = .46 + .5 * i / 11; j = int(u * 48); p = P[j] + V(0, .1, -rad(u)); e = (-1) ** i; Q = B.curve([p, p + V(e * .12, .36, -.45), p + V(e * .20, .85, -.62)], lambda q: .020, 9, mat=HORN, tex=0, bone=bn(u)); [B.quad(Q[k], Q[k + 1], Q[k + 1] + V(e * .08, -.06, -.03), Q[k] + V(e * .10, -.08, -.03), th=.009, mat=LEAF, tex=0, bone=bn(u)) for k in range(3, 9)]   # quills
# many hands, each with a pen for a claw
for i in range(4):
    u = .52 + .11 * i; j = int(u * 48); l = (.62, .85, 1.05, 1.30)[i]
    for e, s in ((-1, 'r'), (1, 'l')):
        p = P[j] + V(e * rad(u) * .85, 0, .12); el = p + V(e * .42 * l, -.10 + .10 * i, .18 * l); wr = p + V(e * .30 * l, -.30 * l + .16 * i, .80 * l)
        if i == 3: arm(B, s, chest, p, el, wr, (e * .05, -.25, 1), e, (.12, .085, .055), 1.15, thorns=2, curl=.9, spread=.34)
        else: b = bn(u); limb(B, [p, el, wr], (.075, .055, .035), [b, b], n=4, thorns=1); hand(B, wr, (-e * .1, -.4, 1), e, .62, b, [b] * 5, curl=.9)
B.bone = neck
for i in range(19): # a ruff of its favourite chapter
    a = (i - 9) / 9 * 2.0; d = U(V(math.sin(a), math.cos(a) * .95, -.35)); page(V(0, 2.82, .16) + d * .16, d + V(0, 0, -.25), np.cross(d, (0, 0, 1)), .78 - .10 * abs(a) + .08 * (i % 2), .20, neck, .05)
skull(B, (0, 3.02, .55), (0, -.32, 1), 1.42, head, jaw, snout=.54, w=.92, eyes=((.115, .035, .22, 1.0), (.165, .075, .06, .72), (.150, .13, .10, .45)), fang=1.1, gape=.48, brow=.9, teeth=10, crown=False)
B.bone = head
for e in (-1, 1): B.curve([(e * .22, 3.24, .45), (e * .55, 3.42, .15), (e * .82, 3.30, .20), (e * .86, 3.12, .52), (e * .70, 3.10, .72)], horn(.095, .85), 20, mat=HORN, tex=2, f=.7, n=(0, 1, 0)); B.curve([(e * .14, 3.34, .42), (e * .24, 3.62, .15), (e * .20, 3.95, .12)], horn(.06, .85), 12, mat=HORN, tex=2)
for i in range(7): p = V((i - 3) * .045, 2.62 - .02 * abs(i - 3), 1.05 - .04 * abs(i - 3)); B.curve([p, p + V(.02 * math.sin(i), -.25 - .1 * (i % 3), .04), p + V(.03 * math.sin(i * 2), -.50 - .28 * (i % 3), .02)], lambda u: .020 + .012 * math.sin(3 * u), 8, mat=TAR, tex=0, bone=jaw)   # ink
if __name__ == '__main__': make(B, 'pageeater', {SKIN: ('#262028', '#08060a', '#6c5c6c', .6, None, 0), C1: ('#4c161c', '#14060a', '#9c5450', .3, None, 0), C2: ('#1c2440', '#060812', '#5c6c98', .3, None, 0), C3: ('#22341e', '#080e06', '#64804c', .3, None, 0), LEAF: ('#4c5064', '#14141c', '#a4a8bc', .2, None, 0), TAR: ('#08070c', '#020203', '#4c4c68', .95, None, 0)}, (0, 1.7, -.2), 1.3)
