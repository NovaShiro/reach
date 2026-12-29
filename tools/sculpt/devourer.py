"""The Great Devourer: hunger given a body. It has a mouth for what it sees, a mouth for what it smells, and one that opens in its breast for what it wants."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.5, -1.45)); chest = B.joint('chest', waist, (0, 2.2, -.5)); neck = B.joint('neck', chest, (0, 2.95, .35)); head = B.joint('head', neck, (0, 3.2, .85)); jaw = B.joint('jaw', head, (0, 3.05, .95)); ml, mr = B.joint('maw_l', chest, (.62, 2.0, .15)), B.joint('maw_r', chest, (-.62, 2.0, .15)); TA = []
for i, q in enumerate(((0, 1.35, -1.75), (-.1, 1.0, -2.4), (-.1, 1.25, -2.95), (0, 1.95, -3.1))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else waist, q))
B.bone = waist; B.fib((0, 1.45, -1.55), (0, 2.25, -.45), .42, .62, k=.15); B.bone = chest; B.ell((0, 2.40, -.15), (.86, .86, .74), (-.3, 0, 0), k=.15); B.ell((0, 2.95, -.12), (.66, .46, .52), k=.12)
for e in (-1, 1):
    for i in range(5): B.fib((e * .20, 1.62 + .10 * i, -1.35 + .1 * i), (e * (.86 - .05 * i), 2.65 + .06 * i, -.15 - .16 * i), .07, .17, .07, k=.03, bone=chest if i > 1 else waist)
    for i in range(4): B.fib((e * .14, 3.12 - .02 * i, .28 - .15 * i), (e * .92, 2.92 - .03 * i, .05 - .13 * i), .10, .15, .05, k=.03)
    for i in range(5): y = 1.95 - .10 * i; B.fib((e * .80, y + .42, -.12), (e * .36, y - .20, -.30 - .1 * i), .08, .06, .03, k=.02)
# the mouth in its breast: two rows of ribs that have learned to be teeth, and a night full of light behind them
B.ell((0, 2.05, .50), (.44, .72, .52), k=.05, op=1, mat=FLESH, tex=1); B.ell((0, 2.10, .20), (.36, .56, .30), k=.03, op=1, mat=FLESH); B.ell((0, 2.08, .10), (.25, .44, .22), k=.02, mat=GLOW, tex=0)
for i in range(22): # a second ring of teeth, further in
    a = i / 22 * 2 * math.pi; p = V(math.sin(a) * .39, 2.08 + math.cos(a) * .60, .33); q = V(math.sin(a) * .20, 2.08 + math.cos(a) * .36, .47); B.curve([p, lerp(p, q, .5) + V(0, 0, .06), q], horn(.040, .6), 6, mat=TOOTH, tex=0, k=.01)
for i in range(9): a = i * .7; B.curve([(math.sin(a) * .42, 2.06 + math.cos(a) * .66, .20), (math.sin(a + .5) * .26, 2.06 + math.cos(a + .4) * .40, .36), (math.sin(a + 1.4) * .16, 2.06 + math.cos(a + 1.2) * .26, .40)], lambda u: .042 - .026 * u, 9, mat=FLESH, tex=5)
for e, b in ((-1, mr), (1, ml)):
    B.curve([(e * .24, 2.86, .50), (e * .54, 2.52, .52), (e * .62, 2.05, .52), (e * .50, 1.55, .42), (e * .14, 1.20, .28)], lambda u: .10 + .03 * math.sin(math.pi * u), 14, k=.05, mat=FLESH, tex=1, bone=b)
    for i in range(9):
        u = i / 8; p = spline([(e * .22, 2.84, .54), (e * .52, 2.50, .58), (e * .60, 2.05, .58), (e * .48, 1.55, .48), (e * .12, 1.22, .34)], 16)[int(u * 16)]; l = .52 * (.45 + .55 * math.sin(math.pi * u)) * (1.12 if i % 2 else .8); d = U(V(-e * 1, (2.0 - p[1]) * .25, .55)); B.curve([p - d * .04, p + d * l * .55 + V(0, 0, .10), p + d * l + V(0, -.03, -.02)], horn(.060, .65), 9, k=.02, mat=BONE, tex=3, bone=b)
    for i in range(5): u = (i + .5) / 5; p = V(e * (.74 + .06 * math.sin(3 * u)), 2.62 - 1.1 * u, .34); eye(B, p + V(e * .06, 0, .05), (e * .8, .1, .7), (.058, .038, .064, .040, .050)[i], bone=chest)
for i in range(26): # the faces of what it ate, still pushing at the hide
    a = (i * .618 % 1) * 2.2 - 1.1; z = -.9 + 1.0 * (i * .377 % 1); e = 1 if a > 0 else -1
    if abs(a) < .35: continue
    n = U(V(math.sin(a), math.cos(a) * .8, .25)); c = V(0, 2.40, -.15 if z > -.5 else -.75) + n * V(.90, .90, .6) + V(0, 0, z * .5); q = .085 + .04 * (i % 3) / 2; x, y, d = basis(n); b = chest if z > -.6 else waist
    B.ell(c, (q, q * 1.35, q * .8), k=.05, bone=b); B.p[-1][22:31] = np.array([x, y, d]).ravel()
    for s in (-1, 1): B.ell(c + x * s * q * .40 + y * q * .30 + d * q * .75, (q * .24,) * 3, op=1, k=.012, mat=TAR, tex=0, bone=b)
    B.ell(c - y * q * .55 + d * q * .72, (q * .28, q * .42, q * .3), op=1, k=.012, mat=TAR, tex=0, bone=b)
back_spines(B, [(0, 3.40, .15), (0, 3.38, -.35), (0, 2.75, -1.0), (0, 1.75, -1.65)], 12, 1.05, .10, bone=lambda u: chest if u < .6 else waist, lean=(0, .9, -.7), twin=True)
B.bone = neck; B.fib((0, 2.95, .20), (0, 3.18, .80), .36, .24, k=.12)
for e in (-1, 1):
    for i in range(3): B.fib((e * (.30 - .08 * i), 2.92 - .10 * i, .25), (e * (.19 - .05 * i), 3.18 - .08 * i, .88), .08, .06, .02, k=.02)
skull(B, (0, 3.32, 1.02), (0, -.20, 1), 1.95, head, jaw, snout=.52, w=1.06, eyes=((.116, .035, .24, 1.0), (.168, .070, .10, .72), (.150, .125, .13, .5), (.196, .03, -.02, .5)), fang=1.25, gape=.42, brow=1.3, teeth=8)
B.bone = head
for e in (-1, 1):
    B.curve([(e * .26, 3.62, .95), (e * .74, 3.98, .55), (e * 1.18, 4.00, .85), (e * 1.20, 3.78, 1.50), (e * .88, 3.86, 2.00)], horn(.21, .85, .004), 32, k=.04, mat=HORN, tex=2, f=.72, n=(0, 1, .2)); B.curve([(e * .20, 3.70, .82), (e * .36, 4.20, .45), (e * .42, 4.72, .45), (e * .26, 5.10, .70)], horn(.13, .85), 22, k=.03, mat=HORN, tex=2)
    B.curve([(e * .38, 3.20, .90), (e * .72, 3.10, .72), (e * .92, 3.20, .92)], horn(.085, .8), 10, mat=HORN, tex=2); B.curve([(e * .34, 3.02, 1.05), (e * .58, 2.86, 1.00), (e * .70, 2.82, 1.25)], horn(.065, .8), 9, mat=HORN, tex=2)
for e, s in ((-1, 'r'), (1, 'l')):
    st = .30 if e < 0 else 0; sh, el, wr = V(e * .98, 2.78, .02), V(e * 1.62, 1.75, -.18 + st * .4), V(e * 1.40, .46, .62 + st); u, f, h = arm(B, s, chest, sh, el, wr, (e * .04, -.10, 1), e, (.34, .24, .16), 1.75, thorns=3, curl=.7, spread=.34, strandsn=8)
    for i in range(4): spike(B, sh + V(e * (.0 + .13 * i), .30 - .05 * i, -.10), (e * .45, 1, -.4), .72 - .12 * i, .105, (e * .2, .2, -.2), bone=u)
    B.curve([el + V(0, 0, -.1), el + V(e * .16, .10, -.45), el + V(e * .08, .42, -.78)], horn(.13, .8), 12, mat=HORN, tex=2, bone=f)
    for i in range(3): eye(B, lerp(sh, el, .25 + .22 * i) + V(e * .20, .10, .12), (e * .7, .3, .7), .045 - .008 * i, bone=u)
    hp, kn, an, ft = V(e * .36, 1.40, -1.55), V(e * .80, 1.02, -1.10), V(e * .84, .48, -1.70), V(e * .86, .14, -1.45); th = B.joint('th_' + s, waist, hp); sn = B.joint('sh_' + s, th, kn); hk = B.joint('ft_' + s, sn, an); B.bone = th; B.ell(hp, (.30, .36, .38), k=.08); limb(B, [hp, kn, an, ft], (.28, .19, .12, .11), [th, sn, hk], thorns=1); hand(B, ft + V(0, .04, 0), (e * .1, -.1, 1), e, 1.3, hk, [hk] * 4, curl=.6)
tail(B, [(0, 1.5, -1.65), (-.05, 1.02, -2.15), (-.15, 1.05, -2.75), (-.05, 1.70, -3.15), (.10, 2.45, -2.95)], lambda u: .30 * (1 - u) ** .7 + .09, TA, spines=9, l=.45)
B.bone = TA[-1]; c = V(.12, 2.58, -2.86)  # even the tail bites
for i in range(4):
    a = i / 4 * 2 * math.pi + .6; o = V(math.cos(a), .25, math.sin(a)); B.curve([c - V(0, .18, .05), c + o * .22 + V(0, .10, 0), c + o * .30 + V(0, .42, 0), c + o * .10 + V(0, .72, .08)], horn(.095, .6), 11, mat=FLESH, tex=1)
    for j in range(4): p = c + o * (.24 - .02 * j) + V(0, .16 + .12 * j, 0); spike(B, p, -o + V(0, .4, 0), .13, .024, mat=TOOTH, tex=0, seg=4)
B.ell(c + V(0, .12, 0), (.09, .09, .09), mat=GLOW, tex=0)
if __name__ == '__main__': make(B, 'devourer', {FLESH: ('#4c0c16', '#1c0408', '#a83c44', .8, None, 0), SKIN: ('#17131f', '#040308', '#5a5074', .6, None, 0)}, (0, 2.1, .3), 2.3, {SKIN: (4.4, .055, 1)})
