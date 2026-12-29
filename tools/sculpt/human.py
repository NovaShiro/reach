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
def goldcaptain():
    """The gold asked for a mouth. He gave it his."""
    Sk(1.24, (0, -.02, 0), snout=.30, w=1.08, fang=1.0, gape=.42, brow=1.5, eyes=((.112, .040, .20, 1.15),), teeth=8, mat=GOLD, tex=4, nose=False); B.bone = head
    for e in PM: horn_([HC + V(e * .22, .12, .0), HC + V(e * .62, .16, -.06), HC + V(e * .86, .40, .10), HC + V(e * .78, .70, .30)], .125, head, mat=GOLD); [spike(B, HC + V(e * .24, -.02 - .10 * i, .04), (e * 1, .1, .1), .22 - .04 * i, .036, mat=GOLD, tex=0) for i in range(3)]; B.box(HC + V(e * .25, -.20, .14), (.03, .20, .13), (0, e * .15, 0), rnd=.02, mat=GOLD, tex=4)
    for i in range(9): a = i / 8; B.curve([HC + V(0, .24 - .02 * i, .16 - .075 * i), HC + V(0, .60 - .05 * i, .06 - .10 * i), HC + V(.02 * (-1) ** i, .82 - .10 * i, -.16 - .12 * i)], horn(.058, .7), 9, mat=C1, tex=5, bone=head)
    wound(3.02, 3.52, .22, .44, GOLD); shoulders(GOLD, 4, 5, .27, .50, GOLD); [small((e * .64, 3.72, .24), (e * .6, 0, 1), .16, chest, GOLD) for e in PM]
    for i in range(9): x = (i - 4) * .11; B.curve([(x, 2.96, .42), (x * 1.05, 2.78 - .1 * (i % 3), .45), (x * 1.05, 2.62 - .16 * (i % 3), .44)], lambda u: .034 + .016 * u, 7, mat=GOLD, tex=0, bone=hips, k=.03)
    bracers(GOLD, 4, 5, .30, GOLD); return {C1: ('#5c1418', '#1c0406', '#b04840', .3, None, 0), GOLD: ('#80602c', '#281808', '#ecd090', .95, '#4c1814', .45)}
def orderking():
    """Everything in its place. Everyone in their place. Nothing left alive to be out of it."""
    Sk(1.22, (0, -.02, 0), snout=.27, w=1.0, fang=.75, gape=.16, brow=1.2, eyes=((.112, .040, .20, 1.2),), teeth=9, mat=PALE, tongue=False, crown=False); B.bone = head
    for i in range(15): a = i / 15 * 2 * math.pi; s, c = math.sin(a), math.cos(a); p = HC + V(s * .27, .24, -.03 + c * .30); l = .74 if i == 0 else (.42, .62, .34)[i % 3]; B.curve([p - V(0, .05, 0), p + V(s * .12, l * .5, c * .10), p + V(s * .06, l, c * .04)], horn(.050, .7), 9, mat=GOLD, tex=4)
    B.tor(HC + V(0, .22, -.03), .29, .045, (0, 1, 0), 1.6, mat=GOLD); eye(B, HC + V(0, .24, .28), (0, .1, 1), .070, lid=GOLD, bone=head)
    for e in PM: B.curve([HC + V(e * .10, .02, .27), HC + V(e * .10, -.12, .29), HC + V(e * .12, -.34, .20)], lambda u: .017, 7, mat=GOLD, tex=0)
    wound(2.98, 3.54, .23, .46, GOLD); shoulders(GOLD, 4, 4, .28, .55, GOLD); [eye(B, (e * .66, 3.76, .22), (e * .6, .1, 1), .115, lid=GOLD, bone=chest) for e in PM]
    for i, (e, y, el, wr) in enumerate(((-1, 3.62, (-1.10, 4.05, -.50), (-1.42, 4.72, -.35)), (1, 3.62, (1.10, 4.05, -.50), (1.42, 4.72, -.35)), (-1, 3.35, (-1.25, 3.35, -.55), (-1.95, 3.72, -.40)), (1, 3.35, (1.25, 3.35, -.55), (1.95, 3.72, -.40)))): extra(f'x{i}', e, (e * .34, y, -.34), el, wr, U((e * .25, 1, .35)), .72, mat=GOLD, nails=GOLD, tex=1, thorns=2, curl=.35, spread=.30)
    bracers(GOLD, 4, 4, .26, GOLD); return {PALE: ('#a09480', '#3c2c1c', '#f4e8d0', .7, '#5c4018', .4)}
def hunter():
    """He wore the beasts he killed until one of them was still alive."""
    Sk(1.34, (0, -.02, .04), snout=.60, w=.92, fang=1.15, gape=.42, brow=1.1, eyes=((.118, .035, .20, 1.1),), teeth=9); B.bone = head
    for e in PM:
        P = horn_([HC + V(e * .16, .20, -.08), HC + V(e * .50, .52, -.24), HC + V(e * .82, .82, -.12), HC + V(e * .80, 1.24, .08)], .085, head, n=24); [horn_([P[j], P[j] + V(e * d[0], d[1], d[2]) * .5, P[j] + V(e * d[0], d[1] + .06, d[2])], .046, head, n=8) for j, d in ((7, (.02, .36, .26)), (12, (.34, .16, .10)), (16, (-.18, .34, .18)))]
        for j in range(4): B.curve([HC + V(e * (.22 + .02 * j), .06 - .09 * j, -.14), HC + V(e * (.34 + .04 * j), .06 - .14 * j, -.26), HC + V(e * (.40 + .03 * j), -.10 - .18 * j, -.34)], horn(.055, .6), 6, mat=C1, tex=5)
    back_spines(B, [(0, 3.95, -.34), (0, 3.45, -.44), (0, 2.90, -.38)], 6, .44, .055, bone=chest, lean=(0, .7, -1), twin=True)
    for i in range(20): a = (i - 9.5) / 9.5 * 2.6; s, c = math.sin(a), math.cos(a); p = V(s * .42, 3.78, c * .32 - .02); B.curve([p, p + V(s * .16, -.10, c * .15), p + V(s * .20, -.34 - .1 * (i % 3), c * .20)], horn(.075, .6), 7, mat=C1, tex=5, bone=chest, k=.03)
    for i, (x, y) in enumerate(((-.34, 2.70), (0, 2.62), (.34, 2.70))): small((x, y, .40), (x, 0, 1), .13, hips); B.curve([(x, 2.95, .38), (x, 2.80, .42)], lambda u: .014, 4, mat=IRON, tex=0, bone=hips)
    shoulders(BONE, 3, 3, .20, .50); bracers(BONE, 3, 5, .34); return {C1: ('#2c211c', '#0c0706', '#84705c', .15, None, 0)}
def ashcommander():
    """There is no man under the armour. There is a fire that remembers his rank."""
    Sk(1.36, (0, -.02, 0), snout=.32, w=1.10, fang=1.35, gape=.36, brow=1.9, eyes=((.112, .040, .20, 1.25),), teeth=7, mat=IRON, tex=4, nose=False, tongue=False); B.bone = head; B.ell(HC + V(0, -.22, .16), (.15, .12, .14), mat=GLOW, tex=0, k=.004); B.box(HC + V(0, .16, .30), (.035, .22, .04), (-.35, 0, 0), rnd=.01, mat=GOLD, tex=4)
    for e in PM: horn_([HC + V(e * .22, .14, .02), HC + V(e * .54, .26, -.08), HC + V(e * .74, .62, .02), HC + V(e * .62, 1.04, .22)], .140, head); horn_([HC + V(e * .24, .0, .0), HC + V(e * .52, -.02, .04), HC + V(e * .62, .14, .26)], .080, head, n=12)
    for i in range(7): B.curve([HC + V((i - 3) * .05, .24, .02), HC + V((i - 3) * .09, .56 + .06 * (i % 2), -.10), HC + V((i - 3) * .10, .92 - .05 * abs(i - 3) + .1 * (i % 2), -.26)], horn(.062, .7), 8, mat=GLOW if i % 2 else C1, tex=0, bone=head, k=.02)
    wound(2.94, 3.56, .28, .44, IRON); shoulders(IRON, 4, 6, .30, .66, IRON); [small((e * .68, 3.72, .28), (e * .6, 0, 1), .19, chest, IRON) for e in PM]; [horn_([(e * .72, 3.92, .10), (e * 1.00, 4.10, .06), (e * 1.06, 4.42, .20)], .085, chest, n=12) for e in PM]
    back_spines(B, [(0, 3.95, -.40), (0, 3.3, -.52), (0, 2.8, -.44)], 5, .55, .070, bone=chest, lean=(0, .6, -1), twin=True); bracers(IRON, 4, 5, .36, IRON); return {C1: ('#c04818', '#5c1404', '#ffc060', .5, None, 0), IRON: ('#322e34', '#0a080c', '#94888c', .85, '#54200f', .7)}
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
    """The sea promised to keep him. The sea keeps everything."""
    Sk(1.34, (0, -.02, .02), snout=.40, w=1.18, fang=1.55, gape=.52, brow=.6, eyes=((.150, .040, .14, 1.7),), teeth=11, mat=SKIN, tex=1, crown=False, nose=False); B.bone = head
    L = B.curve([HC + V(0, .22, .06), HC + V(0, .72, .10), HC + V(0, .92, .46), HC + V(0, .66, .74)], lambda u: .042 - .022 * u, 20, mat=SKIN, tex=5); B.ell(HC + V(0, .56, .76), (.085, .10, .085), mat=GLOW, tex=0, k=.01); [spike(B, HC + V(0, .60, .76), (math.sin(i * 2.1), -.6, math.cos(i * 2.1)), .16, .016, mat=SKIN, tex=0) for i in range(3)]
    for i in range(9):
        a = (i - 4) / 4 * 1.2; p = HC + V(0, .22 * math.cos(a), .02 - .26 * math.sin(a) - .04); d = U(V(0, math.cos(a) + .3, -math.sin(a) - .3)); l = .62 - .05 * abs(i - 3); B.curve([p, p + d * l * .6, p + d * l], horn(.030, .6), 6, mat=C1, tex=2)
        if i < 8: a2 = (i - 3) / 4 * 1.2; p2 = HC + V(0, .22 * math.cos(a2), .02 - .26 * math.sin(a2) - .04); d2 = U(V(0, math.cos(a2) + .3, -math.sin(a2) - .3)); B.quad(p, p2, p2 + d2 * l * .72, p + d * l * .72, th=.014, mat=C1, tex=6)
    for e in PM:
        for i in range(4): d = U(V(e * 1, .55 - .42 * i, -.55)); p = HC + V(e * .24, .04 - .07 * i, -.04); B.curve([p, p + d * .24, p + d * (.52 - .05 * i)], horn(.028, .6), 6, mat=C1, tex=2); i < 3 and B.quad(p, p + V(0, -.07, 0), p + V(0, -.07, 0) + U(V(e, .13 - .42 * i, -.55)) * .34, p + d * .36, th=.012, mat=C1, tex=6)
    for i in range(9): x = (i - 4) * .062; B.curve([HC + V(x, -.46, .36 - abs(x)), HC + V(x * 1.8, -.72, .50), HC + V(x * 2.2 + .05 * math.sin(i * 2), -1.0, .40), HC + V(x * 2.4 + .10 * math.sin(i * 3), -1.22 - .08 * (i % 3), .56)], lambda u: .050 * (1 - u) ** .7 + .007, 14, mat=SKIN if i % 2 else C2, tex=5, bone=jaw)
    for i in range(16): e = 1 if i % 2 else -1; p = V(e * R.uniform(.36, .74), R.uniform(3.55, 3.88), R.uniform(-.1, .30)); q = R.uniform(.05, .11); B.ell(p, (q, q, q), mat=C2, tex=8, bone=chest, k=.03); B.ell(p + U(p - V(0, 3.5, 0)) * q, (q * .5,) * 3, op=1, mat=TAR, tex=0, bone=chest, k=.01) if i % 3 else eye(B, p + V(e * .02, .02, .05), (e * .5, .1, 1), q * .8, lid=C2, bone=chest)
    shoulders(C2, 8, 5, .22, .46, C1); wound(2.98, 3.46, .22, .42); bracers(SKIN, 11, 5, .32, C1)
    for i, (e, y) in enumerate(((-1, 3.3), (1, 3.3), (-1, 2.95), (1, 2.95))):
        j = B.joint(f'x_{i}', chest, (e * .24, y, -.36)); Q = B.curve([(e * .20, y, -.32), (e * .62, y + .20, -.66), (e * 1.08, y - .02, -.56), (e * 1.42, y + .28, -.40), (e * (1.70 - .1 * (i > 1)), y + .16, -.20)], lambda u: .105 * (1 - u) ** .7 + .012, 24, mat=SKIN, tex=5, bone=j); [B.tor(Q[k] + V(0, -.05, .04), .030, .012, (0, -1, .6), mat=C2, bone=j) for k in range(5, 22, 2)]
    return {SKIN: ('#1f4048', '#06141a', '#6ca4a4', .9, None, 0), C1: ('#5c2a28', '#1c0808', '#b8786c', .6, None, 0), C2: ('#5c5448', '#1c1814', '#a89c88', .3, '#1c4444', .5)}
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
    """She said yes to it once, to save someone. Half of her has been saying no ever since."""
    B.bone = head; F = HC + V(0, -.06, -.02)
    shell(B, F, (.265, .37, .30), lambda u, v: u > .06 + .10 * math.sin(v * 8) + .04 * math.sin(v * 21) and v > -.86 and v < .92 and not ((u - .36) / .20) ** 2 + ((v - .02) / .10) ** 2 < 1, th=.020, bone=head, nu=36, nv=40, mat=C1); eye(B, F + V(.115, .01, .175), (.35, 0, 1), .080, lid=TAR, bone=head)
    for i in range(5): x = .055 + .036 * i; B.curve([F + V(x, -.155 + .010 * i, .275 - .02 * i), F + V(x, -.215 + .010 * i, .27 - .02 * i)], horn(.015, .6), 4, mat=TOOTH, tex=0)
    horn_([HC + V(.16, .18, .06), HC + V(.42, .42, -.06), HC + V(.52, .80, .0), HC + V(.34, 1.12, .16)], .105, head, mat=C1); horn_([HC + V(.22, .08, .0), HC + V(.48, .14, -.10), HC + V(.62, .38, -.04)], .062, head, mat=C1, n=12)
    for i in range(26): # crystal, coming through the armour on one side only
        p = V(R.uniform(.30, .72), R.uniform(3.48, 3.86), R.uniform(-.24, .26)); d = U(p - V(.10, 3.35, 0)); spike(B, p, d, R.uniform(.22, .62), R.uniform(.045, .085), mat=C2 if i % 3 else C1, tex=0, bone=chest, seg=2, e=1.0)
    for i in range(16): x = .98 + .038 * i; a = i * 2.4; o = V(0, math.cos(a), math.sin(a)); spike(B, V(x, 3.62, .0) + o * .06, o + V(.4, .3, 0), .20 + .10 * (i % 3), .045, mat=C2 if i % 2 else C1, tex=0, bone=A['fol'], seg=2, e=1.0)
    w = B.joint('x_w', chest, (.20, 3.62, -.36)); P = B.curve([(.16, 3.55, -.34), (.62, 4.10, -.62), (1.22, 4.38, -.66), (1.62, 4.10, -.60)], lambda u: .062 - .035 * u, 20, mat=C1, tex=3, bone=w)
    for i in range(13): u = .16 + .84 * i / 12; p = P[int(u * 20)]; d = U(V(.25 + .75 * u, -1, -.05)); l = (1.10 - .35 * u) * (.75 + .25 * (i % 2)); s = U(np.cross(d, (0, 0, 1))); [B.quad(p + d * l * k / 4 + s * q * .075 * (1 - k / 4) ** .7, p + d * l * (k + 1) / 4 + s * q * .075 * (1 - (k + 1) / 4) ** .7, p + d * l * (k + 1) / 4, p + d * l * k / 4, th=.014, mat=C2 if i % 3 else C1, tex=0, bone=w, k=.008) for k in range(4) for q in PM]
    wound(3.10, 3.46, .11, .30, C1, 5)
    return {C1: ('#7c7884', '#242030', '#e4e0ec', .85, None, 0), C2: ('#344c80', '#0c1430', '#a4c4f4', .95, None, 0)}
def inquisitor():
    """He asked the same question until there was no one left who could answer, and then he asked himself."""
    B.bone = head; B.ell(HC - V(0, .02, .07), (.23, .34, .23), mat=FLESH, tex=1); B.ell(HC + V(0, -.02, .09), (.10, .27, .11), mat=GLOW, tex=0, k=.004)
    for e in PM:
        b = B.joint('jaw_' + 'rxl'[e + 1], head, (e * .10, 4.24, -.10)); shell(B, HC + V(e * .02, -.03, 0), (.27, .42, .33), lambda u, v: u * e > .22 * math.cos(v * 1.4) + .03 and v < .72 and not ((u * e - .50) / .13) ** 2 + ((v - .12) / .05) ** 2 < 1, th=.020, bone=b, nu=36, nv=40)
        for i in range(10): v = (i - 4.6) / 5 * .95; y = .42 * math.sin(v * 1.35); q = .27 * math.sin(1.35 * (.22 * math.cos(v * 1.4) + .06)) * math.cos(v * 1.35) + .02; z = .33 * math.cos(v * 1.35); y += .014 * e; B.curve([HC + V(e * (q + .035), y - .03, z * .90), HC + V(e * q * .6, y - .035, z * .99), HC + V(e * max(.012, q * (.1 if i % 2 else .4)), y - .045, z * .95)], horn(.021, .6, .003), 5, mat=TOOTH, tex=0, bone=b, k=.006)
        for i in range(7): p = HC + V(e * (.15 + .035 * (i % 3)), .22 - .10 * i, .25 - .03 * (i % 3)); d = U(V(e * .6, .1, 1)); B.fib(p - d * .03, p + d * .13, .010, .010, mat=IRON, tex=0, bone=b); B.ell(p + d * .14, (.026,) * 3, mat=IRON, tex=0, bone=b, k=.004)
        horn_([HC + V(e * .22, .10, -.06), HC + V(e * .54, .06, -.16), HC + V(e * .72, .30, -.04), HC + V(e * .64, .58, .14)], .090, head)
    for i in range(12): e = 1 if i % 2 else -1; x, y = e * R.uniform(.10, .40), 3.62 - .085 * i; eye(B, (x, y, .40 - abs(x) * .35), (x * .8, 0, 1), R.uniform(.050, .085), lid=FLESH, bone=chest if y > 2.95 else hips)
    shoulders(IRON, 4, 5, .22, .50, IRON); bracers(IRON, 4, 5, .26, IRON)
    for i, (e, y, el, wr) in enumerate(((-1, 3.4, (-.98, 3.72, -.52), (-1.02, 4.30, -.10)), (1, 3.4, (.98, 3.72, -.52), (1.02, 4.30, -.10)))): u, f, h = extra(f'x{i}', e, (e * .30, y, -.32), el, wr, U((-e * .2, .7, .7)), .62, mat=FLESH, nails=IRON, thorns=1, curl=.9)
    return {PALE: ('#94866c', '#34241a', '#ecdcb8', .7, '#64201c', .5), FLESH: ('#48101a', '#180408', '#a84848', .85, None, 0)}
def namekeeper():
    """She keeps every name she takes. She had to have somewhere to put the faces."""
    B.bone = head; B.ell(HC - V(0, 0, .08), (.21, .32, .22), mat=TAR, tex=0)
    small(HC + V(0, -.02, .12), (0, 0, 1), .30, head, PALE, teeth=False); [B.curve([HC + V(x, -.14, .33), HC + V(x + .012, -.21, .35), HC + V(x - .006, -.30, .31)], lambda u: .009, 5, mat=TAR, tex=0, bone=head) for x in (-.06, -.03, 0, .03, .06)]
    for i in range(9): # the ones that did not fit
        a = (i - 4) / 4 * 1.75; s, c = math.sin(a), math.cos(a); b = B.joint(f'x_m{i}', head, HC + V(s * .5, c * .5, -.1)); p = HC + V(s * (.62 + .10 * (i % 2)), .06 + c * (.66 + .12 * (i % 2)), -.04 - .10 * (i % 2)); small(p, (s * .25, c * .1, 1), .155 + .02 * (i % 3), b, PALE, U((s * .7, 1, 0)), teeth=i % 2 == 0); B.curve([HC + V(s * .26, c * .30, -.12), lerp(HC, p, .6) + V(.05 * math.cos(i), 0, -.16), p - V(0, 0, .08)], lambda u: .026, 9, mat=FLESH, tex=5, bone=b)
    wound(3.02, 3.46, .16, .36)
    for i, (e, y, el, wr) in enumerate(((-1, 3.5, (-1.0, 3.98, -.46), (-1.50, 4.30, .05)), (1, 3.5, (1.0, 3.98, -.46), (1.50, 4.30, .05)), (-1, 3.2, (-1.05, 3.10, -.46), (-1.45, 3.05, .20)), (1, 3.2, (1.05, 3.10, -.46), (1.45, 3.05, .20)))): # each finger a pen
        u, f, h = extra(f'x{i}', e, (e * .24, y, -.30), el, wr, U((e * .1, -.45, 1)), .55, mat=PALE, nails=TAR, thorns=0, curl=.6, spread=.34, nl=2.2)
    for e in PM: B.ell((e * .46, 3.68, .0), (.17, .13, .18), mat=PAPER, tex=0, bone=chest); [B.box((e * (.46 + .02 * j), 3.74 + .035 * j, .02 * (j % 2)), (.19, .012, .15), (0, .25 * j * e, .1 * e), rnd=.004, mat=PAPER, bone=chest) for j in range(6)]; small((e * .50, 4.02, .08), (e * .4, 0, 1), .12, chest)
    return {PALE: ('#8c8480', '#2c2428', '#e4dcd4', .6, '#4c3c4c', .5)}
def mapmaker():
    """There was one place he could not draw. He looked into it for so long that it learned his face."""
    B.bone = head; B.ell(HC - V(0, .03, .04), (.24, .36, .25), mat=VOID, tex=0); eye(B, HC + V(0, .02, .14), (0, 0, 1), .165, lid=FLESH, bone=head)
    for i in range(16): a = i / 16 * 2 * math.pi; s, c = math.sin(a), math.cos(a); p = HC + V(s * .19, .02 + c * .21, .21); spike(B, p, (s * .7, c * .7, .55), .09 + .11 * (i % 4 == 0), .020, mat=GOLD if i % 4 == 0 else TOOTH, tex=0, seg=5)
    for i in range(24): x = (i - 11.5) / 11.5; z = .26 * math.sqrt(1 - .8 * x * x); B.curve([HC + V(.22 * x, -.20 + .10 * x * x, z), HC + V(.30 * x, -.56, z + .06), HC + V(.34 * x + .06 * math.sin(i * 2), -.92 - .10 * (i % 3), z + .02), HC + V(.30 * x + .10 * math.sin(i * 3), -1.28 - .20 * ((i * 7) % 4) / 2, z + .10)], lambda u: .040 * (1 - u) ** .7 + .006, 14, mat=C1 if i % 3 else TAR, tex=5, bone=jaw)
    for e in PM: horn_([HC + V(e * .28, .34, -.10), HC + V(e * .62, .56, -.20), HC + V(e * .84, .92, -.06), HC + V(e * .70, 1.20, .10)], .080, head, mat=C2)
    wound(2.98, 3.30, .22, .40, C2, 5, VOID); [B.ell((R.uniform(-.09, .09), R.uniform(3.02, 3.26), .41), (.014,) * 3, mat=EYE, tex=0, bone=chest, k=.002) for i in range(12)]
    for e in PM:
        for i in range(8): a = i * .8; p = V(e * (.40 + .05 * (i % 3)), 3.76, .22 - .07 * i); B.curve([p, p + V(e * .22, .18, .02), p + V(e * (.38 + .04 * i), .08 + .26 * math.sin(i * 2), .05), p + V(e * (.52 + .05 * i), .30 + .30 * math.sin(i * 2), .10)], horn(.055, .7), 12, mat=C1, tex=5, bone=chest)
    bracers(C1, 5, 5, .28, C2); return {C1: ('#544c44', '#181410', '#a49c90', .2, None, 0), C2: ('#847c70', '#2c2820', '#d8d0c4', .4, None, 0), VOID: ('#040308', '#020204', '#1c1a2c', .8, None, 0), GOLD: ('#6c6454', '#201c14', '#d4ccb8', .95, None, 0)}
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
