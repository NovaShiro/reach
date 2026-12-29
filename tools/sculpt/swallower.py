"""The Swallower: it took the fleet in one bite and never spat out the wood. The wreck grows out of its back."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.3, -1.6)); chest = B.joint('chest', waist, (0, 1.6, -.6)); head = B.joint('head', chest, (0, 1.75, -.1)); jaw = B.joint('jaw', head, (0, 1.12, -.35)); lure = B.joint('lure', head, (0, 2.75, .5)); TA = [B.joint('ta0', waist, (0, 1.3, -1.9))]; TA.append(B.joint('ta1', TA[0], (.2, 1.4, -2.7)))
R = np.random.default_rng(8); W = .95
B.bone = chest; B.fib((0, 1.45, -1.9), (0, 1.62, -.5), .62, .98, .06, k=.2, mat=SKIN); B.bone = head; B.fib((0, 1.78, -.5), (0, 1.86, .75), .98, .66, .02, k=.15); B.ell((0, 1.78, 1.05), (.62, .40, .55), k=.15)
B.box((0, .75, .95), (1.4, .72, 1.35), (.10, 0, 0), rnd=.1, op=1, k=.08, mat=FLESH, tex=1); B.ell((0, 1.42, .30), (.70, .52, 1.20), k=.06, op=1, mat=FLESH, tex=1)
UP = [(-.86, 1.40, -.30), (-.80, 1.50, .45), (-.50, 1.58, 1.20), (0, 1.62, 1.55), (.50, 1.58, 1.20), (.80, 1.50, .45), (.86, 1.40, -.30)]; B.curve(UP, lambda u: .13, 36, k=.05, mat=SKIN, tex=1)
B.bone = jaw; LO = [(-.84, 1.10, -.35), (-.86, .72, .45), (-.56, .46, 1.25), (0, .40, 1.62), (.56, .46, 1.25), (.86, .72, .45), (.84, 1.10, -.35)]; B.curve(LO, lambda u: .15, 36, k=.05, mat=SKIN, tex=1); B.ell((0, .62, .45), (.80, .36, 1.05), (.18, 0, 0), k=.08); B.ell((0, .92, .50), (.68, .34, 1.05), (.18, 0, 0), k=.04, op=1, mat=FLESH, tex=1)
B.curve([(0, .62, -.2), (0, .72, .5), (.04, .72, 1.15), (.10, .52, 1.75), (.12, .30, 1.98)], lambda u: .24 * (1 - u) ** .5 + .03, 16, k=.05, mat=FLESH, tex=5, f=.6, n=(0, 1, 0))
for i in range(5): B.curve([(.5 * math.cos(i * 1.3), .55, -.05 + .2 * i), (.42 * math.cos(i * 1.3), .85, .05 + .22 * i), (.30 * math.cos(i * 1.3), 1.0, .22 + .22 * i)], horn(.05), 7, mat=FLESH, tex=5)
def teeth(path, bone, up, n, l0, back=0):
    P = spline(path, 60)
    for i in range(n):
        u = (i + .5) / n; p = P[int(u * 60)]; f = math.sin(math.pi * u); l = l0 * (.35 + .65 * f) * (1.25 if i % 3 == 0 else .7 + .3 * R.random()); inw = U(V(-p[0], 0, .2 - p[2] * .3)) * back; o = V(p[0], 0, .3 * p[2]); o = U(o) if L_(o) > .1 else V(0, 0, 1)
        q = p + inw; B.curve([q, q + V(0, up * l * .55, 0) + o * .07, q + V(0, up * l, 0) - o * .02], horn(.058 * (.6 + l), .6, .004), 8, k=.016, mat=TOOTH, tex=7, bone=bone)
teeth(UP, head, -1, 23, .62); teeth(LO, jaw, 1, 21, .60); teeth(UP, head, -1, 17, .30, .20); teeth(LO, jaw, 1, 17, .30, .22)
B.bone = head  # down the throat, rings of teeth, and the lights of a drowned town
B.ell((0, 1.32, -.52), (.36, .34, .16), k=.02, mat=GLOW, tex=0)
for j in range(3):
    for i in range(12): a = i / 12 * 2 * math.pi + j * .26; r = .58 - .08 * j; c = V(math.cos(a) * r, 1.34 + math.sin(a) * r * .8, .10 - .22 * j); spike(B, c, V(-math.cos(a), -math.sin(a), .4), .20, .034, mat=TOOTH, tex=0, seg=5)
for e in (-1, 1):
    for x, y, z, r in ((.84, 2.02, .62, .135), (.92, 1.92, .24, .10), (.74, 2.30, .40, .085), (.70, 2.14, .92, .075), (.95, 2.16, .02, .06)): p = V(e * x, y, z); p[0] *= .97; eye(B, p - V(e * .10, 0, 0), (e * .85, .15, .45), r)
    for i in range(5): z = -.45 - .20 * i; B.curve([(e * .80, 2.12, z), (e * 1.00, 1.70, z + .05), (e * .82, 1.18, z + .14)], lambda u: .035, 9, op=1, k=.03, mat=FLESH, tex=0, bone=chest)     # gills
    for i in range(5): B.fib((e * .30, 2.52 - .03 * i, .9 - .32 * i), (e * .92, 1.82, .7 - .36 * i), .07, .10, .03, k=.04)
    B.curve([(e * .62, 2.30, .78), (e * .98, 2.72, .40), (e * 1.16, 3.12, .55), (e * 1.02, 3.42, .92)], horn(.15, .8), 18, mat=HORN, tex=2, k=.04); B.curve([(e * .84, 2.36, .22), (e * 1.22, 2.66, -.15), (e * 1.42, 3.02, -.18)], horn(.11, .8), 14, mat=HORN, tex=2, k=.04)
    for i in range(5): p = V(e * (.80 - .10 * i), .62 - .06 * i, .30 + .24 * i); spike(B, p, (e * .5, -1, .15), .30 - .03 * i, .055, (0, -.1, .3), bone=jaw)
for i in range(15): # a ridge of broken fins along the brow, harpoons that did not help, and the long scars of anchors
    u = i / 14; a = (u - .5) * 2.0; spike(B, (math.sin(a) * .80, 2.02 + math.cos(a) * .40, .95 - .10 * abs(a)), (math.sin(a) * .7, .8, .5), .26 + .12 * (i % 2), .06, (0, .2, -.3), bone=head)
for a, b, c in (((-.42, 2.28, 1.36), (.05, 2.34, 1.42), (.52, 1.98, 1.46)), ((-.2, 2.05, 1.66), (.25, 1.98, 1.66), (.60, 1.72, 1.40)), ((.55, 2.52, .9), (.75, 2.30, 1.0), (.88, 1.85, .85)), ((-.6, 2.5, .8), (-.4, 2.45, 1.1), (-.35, 2.0, 1.56))): B.curve([a, b, c], lambda u: .052 * math.sin(math.pi * u) + .008, 12, op=1, k=.02, mat=FLESH, tex=1, bone=head)
for p, d in (((.55, 2.45, .75), (.35, .75, .55)), ((-.35, 2.60, .55), (-.4, 1, .1)), ((.92, 1.85, -.75), (1, .5, .1))): p, d = V(*p), U(d); B.fib(p - d * .1, p + d * .75, .024, .020, k=.01, mat=WOOD, tex=10, bone=head); B.fib(p - d * .1, p + d * .14, .04, .035, k=.01, mat=IRON, tex=4, bone=head); rag(B, p + d * .55, p + d * .45 + V(.05, -.45, .05), .16, 2, (0, 0, 1), CLOTH, .012, bone=head, seed=5)
for e in (-1, 1): B.ell((e * .16, 2.02, 1.62), (.05, .03, .08), op=1, k=.02, mat=TAR, tex=0, bone=head)
# barnacles and weed
for i in range(60):
    a = R.uniform(-1.5, 1.5); z = R.uniform(-1.8, .9); r = .97 - .10 * max(0, z) - .30 * max(0, -.6 - z); c = V(math.sin(a) * r * .98, 1.68 + math.cos(a) * r * .95, z); n = U(V(math.sin(a), math.cos(a), 0)); q = R.uniform(.025, .065); B.fib(c - n * .02, c + n * q * 1.1, q, q * .7, k=.012, mat=PALE, tex=3, bone=chest if z < -.4 else head); B.ell(c + n * q * 1.9, (q * .5,) * 3, op=1, k=.006, mat=TAR, tex=0, bone=chest if z < -.4 else head)
for i in range(16): u = (i + .5) / 16; p = spline(LO, 60)[int(u * 60)]; rag(B, p + V(0, -.05, 0), p + V(.05 * (-1) ** i, -.40 - .22 * R.random(), .02), .13, 2, (1, 0, .3), LEAF, .012, bone=jaw, seed=i, flare=.5)
# the wreck: ribs of a hull, two broken masts, a sail that still pulls
B.bone = chest
for i in range(6):
    z = -.35 - .27 * i
    for e in (-1, 1): h = 1.0 + .25 * math.sin(i * 1.9 + e); B.curve([(e * .25, 2.45, z), (e * .66, 2.68, z - .02), (e * .80, 2.68 + h * .5, z - .05), (e * .62, 2.62 + h, z - .10)], lambda u: .060 - .02 * u, 11, k=.03, mat=WOOD, tex=10)
for e in (-1, 1):
    for j in range(3): B.quad((e * .74, 2.72 + .20 * j, -.30 - .15 * j), (e * .76, 2.86 + .20 * j, -.32 - .15 * j), (e * .74, 2.88 + .18 * j, -1.45), (e * .73, 2.74 + .18 * j, -1.42), th=.025, mat=WOOD, tex=6)
def mast(a, b, r):
    B.fib(a, b, r, r * .6, k=.03, mat=WOOD, tex=10); d = U(V(*b) - V(*a)); return d
mast((0, 2.4, -.55), (-.18, 4.45, -.85), .085); mast((.05, 2.4, -1.30), (.35, 3.75, -1.75), .07); B.fib((-.90, 3.72, -.72), (.72, 3.98, -.80), .045, .035, k=.02, mat=WOOD, tex=10); B.fib((-.62, 4.20, -.80), (.38, 4.32, -.84), .035, .03, k=.02, mat=WOOD, tex=10)
rag(B, (-.12, 3.86, -.74), (-.02, 2.62, -.50), 1.30, 9, (1, .15, 0), CLOTH, .014, seed=3, tear=.75, seg=8, flare=.95, wave=.12); rag(B, (-.12, 4.28, -.80), (-.10, 3.86, -.78), .80, 5, (1, .12, 0), CLOTH, .013, seed=7, tear=.5)
for a, b in (((-.18, 4.4, -.85), (-.72, 2.6, .30)), ((-.18, 4.4, -.85), (.76, 2.55, -.1)), ((.35, 3.7, -1.72), (.60, 2.3, -1.9)), ((-.9, 3.72, -.72), (-.80, 2.3, -.9))): B.fib(a, b, .012, .012, k=.004, mat=WOOD, tex=0)
B.bone = lure; B.curve([(0, 2.55, .55), (0, 3.25, .75), (0, 3.62, 1.35), (.02, 3.36, 1.92)], lambda u: .085 - .055 * u, 18, k=.05, tex=5); c = V(.02, 3.05, 1.98); B.fib((.02, 3.36, 1.92), c + V(0, .16, 0), .016, .016, mat=IRON, tex=4); B.ell(c, (.085, .12, .085), mat=GLOW, tex=0, k=.004); B.ell(c + V(0, .15, 0), (.11, .035, .11), mat=IRON, tex=4, k=.004); B.ell(c - V(0, .15, 0), (.10, .03, .10), mat=IRON, tex=4, k=.004)
for i in range(6): a = i * 1.047; B.curve([c + V(math.cos(a) * .09, .15, math.sin(a) * .09), c + V(math.cos(a) * .14, 0, math.sin(a) * .14), c + V(math.cos(a) * .09, -.15, math.sin(a) * .09)], lambda u: .013, 6, mat=IRON, tex=0, k=.004)
for e, s in ((-1, 'r'), (1, 'l')):
    u, f, h = arm(B, s, chest, (e * .82, 1.25, -.45), (e * 1.48, .92, -.42), (e * 1.50, .30, .28), (e * .12, -.12, 1), e, (.27, .19, .14), 1.6, thorns=2, curl=.6, spread=.34)
    for i in range(3): B.quad((e * 1.48, .95 - .1 * i, -.45), (e * 1.66, .72 - .12 * i, -.80), (e * 1.62, .40 - .05 * i, -.55), (e * 1.50, .42, -.05), th=.014, mat=C1, bone=f)
P = tail(B, [(0, 1.40, -1.75), (.05, 1.15, -2.3), (.25, 1.55, -2.85), (.40, 2.35, -3.0)], lambda u: .56 * (1 - u) ** .8 + .10, TA, spines=6, l=.35); B.bone = TA[1]
for e in (-1, 1):
    r = [V(.40 + e * .1, 2.30, -3.0), V(.40 + e * .62, 2.95, -2.95), V(.40 + e * 1.10, 3.02, -2.80)]; B.curve(r, horn(.10, .6, .015), 10, mat=SKIN)
    for i in range(4): a, b = lerp(r[0], r[2], i / 4) + V(0, .12, 0), lerp(r[0], r[2], (i + 1) / 4) + V(0, .10, 0); B.quad(a, b, b + V(e * .02, -.36 + .06 * i, .05), a + V(e * .03, -.42 + .06 * i, .05), th=.018, mat=C1)
if __name__ == '__main__': make(B, 'swallower', {C1: ('#4c1c24', '#14060a', '#94606c', .5, None, 0), SKIN: ('#182a32', '#05090e', '#5c848c', .7, '#2c3428', .5), PALE: ('#6c7068', '#1c2424', '#b8bca8', .3, None, 0), CLOTH: ('#4c4a40', '#14140f', '#8c8870', .05, '#2a3a2e', .7), TAR: ('#0c1c24', '#02060a', '#3c7480', .9, None, 0)}, (0, 1.3, -.1), 1.7, {SKIN: (4.6, .05, 1)}, sway=lambda v, m: np.where((m == LEAF) | (m == CLOTH), .35, 0))
