"""The Great Devourer: hunger given a body. One mouth, one throat, and a belly that is never full."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.5, -1.45)); chest = B.joint('chest', waist, (0, 2.2, -.5)); neck = B.joint('neck', chest, (0, 2.95, .35)); head = B.joint('head', neck, (0, 3.2, .85)); jaw = B.joint('jaw', head, (0, 3.05, .95)); TA = []
for i, q in enumerate(((0, 1.35, -1.75), (-.1, 1.0, -2.4), (-.1, 1.25, -2.95), (0, 1.95, -3.1))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else waist, q))
B.bone = waist; B.fib((0, 1.45, -1.55), (0, 2.25, -.45), .42, .62, k=.15); B.bone = chest; B.ell((0, 2.40, -.15), (.86, .86, .74), (-.3, 0, 0), k=.15); B.ell((0, 2.95, -.12), (.66, .46, .52), k=.12)
for e in (-1, 1):
    for i in range(5): B.fib((e * .20, 1.62 + .10 * i, -1.35 + .1 * i), (e * (.86 - .05 * i), 2.65 + .06 * i, -.15 - .16 * i), .07, .17, .07, k=.03, bone=chest if i > 1 else waist)
    for i in range(4): B.fib((e * .14, 3.12 - .02 * i, .28 - .15 * i), (e * .92, 2.92 - .03 * i, .05 - .13 * i), .10, .15, .05, k=.03)
    for i in range(5): y = 1.95 - .10 * i; B.fib((e * .80, y + .42, -.12), (e * .36, y - .20, -.30 - .1 * i), .08, .06, .03, k=.02)
# what it eats has to go somewhere: a deep belly under plates of horn, from the throat down
B.ell((0, 2.02, .06), (.66, .74, .58), k=.12); B.ell((0, 1.62, -.30), (.56, .46, .56), k=.12)
G = [(0, 2.80, .60), (0, 2.52, .70), (0, 2.18, .70), (0, 1.84, .60), (0, 1.52, .36), (0, 1.32, .02), (0, 1.26, -.36)]
for i in range(11): # each plate lies over the next
    u = i / 10; p = spline(G, 40)[int(u * 40)]; w = .34 + .20 * math.sin(math.pi * min(1, u * 1.15 + .08)); t = .115 - .025 * u
    B.curve([p + V(-w, .11, -.30), p + V(-w * .62, .03, -.07), p + V(0, -.03, .03), p + V(w * .62, .03, -.07), p + V(w, .11, -.30)], lambda q: t * (.45 + .55 * math.sin(math.pi * q)), 16, k=.022, mat=HORN, tex=2, f=.62, n=(0, .5, 1), bone=chest if u < .8 else waist)
for e in (-1, 1):
    for i in range(6): y = 2.66 - .20 * i; B.fib((e * .88, y + .16, -.18), (e * .44, y - .10, .46 - .035 * i * i), .085, .055, .035, k=.03) # ribs under the hide
for i in range(26): # the faces of what it ate, still pushing at the hide
    a = (i * .618 % 1) * 2.2 - 1.1; z = -.9 + 1.0 * (i * .377 % 1); e = 1 if a > 0 else -1
    if abs(a) < .35: continue
    n = U(V(math.sin(a), math.cos(a) * .8, .25)); c = V(0, 2.40, -.15 if z > -.5 else -.75) + n * V(.90, .90, .6) + V(0, 0, z * .5); q = .085 + .04 * (i % 3) / 2; x, y, d = basis(n); b = chest if z > -.6 else waist
    B.ell(c, (q, q * 1.35, q * .8), k=.05, bone=b); B.p[-1][22:31] = np.array([x, y, d]).ravel()
    for s in (-1, 1): B.ell(c + x * s * q * .40 + y * q * .30 + d * q * .75, (q * .24,) * 3, op=1, k=.012, mat=TAR, tex=0, bone=b)
    B.ell(c - y * q * .55 + d * q * .72, (q * .28, q * .42, q * .3), op=1, k=.012, mat=TAR, tex=0, bone=b)
back_spines(B, [(0, 3.40, .15), (0, 3.38, -.35), (0, 2.75, -1.0), (0, 1.75, -1.65)], 12, 1.05, .10, bone=lambda u: chest if u < .6 else waist, lean=(0, .9, -.7), twin=True)
B.bone = neck; B.fib((0, 2.95, .20), (0, 3.18, .80), .36, .24, k=.12)
B.fib((0, 2.62, .02), (0, 3.02, .56), .46, .34, k=.12) # the throat
B.curve([(0, 2.40, .30), (0, 2.72, .56), (0, 2.98, .86), (0, 3.06, 1.14)], lambda u: .40 - .13 * u, 16, k=.10); B.ell((0, 3.02, .72), (.34, .24, .44), k=.10) # and the loose hide under it, that stretches when the head goes back
for i in range(5): u = i / 4; c = lerp(V(0, 2.84, .72), V(0, 3.00, 1.02), u); w = .28 - .07 * u; B.curve([c + V(-w, .13, -.18), c + V(0, -.02, .02), c + V(w, .13, -.18)], lambda q: .075 * (.5 + .5 * math.sin(math.pi * q)), 10, k=.02, mat=HORN, tex=2, f=.62, n=(0, -.6, 1))
for e in (-1, 1): B.curve([(e * .50, 2.70, .10), (e * .40, 2.96, .42), (e * .26, 3.10, .80)], lambda u: .11 - .04 * u, 10, k=.05)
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
B.bone = TA[-1]; c = V(.10, 2.42, -2.94) # a club of bone and thorns
B.ell(c, (.19, .24, .19), k=.05, mat=BONE, tex=3); B.curve([c + V(0, .10, 0), c + V(.02, .46, .04), c + V(-.02, .86, .22)], horn(.135, .7), 12, k=.04, mat=HORN, tex=2)
for i in range(9): a = i * 2.399; h = -.12 + .032 * i; B.curve([c + V(math.cos(a) * .12, h, math.sin(a) * .12), c + V(math.cos(a) * .30, h + .08, math.sin(a) * .30), c + V(math.cos(a) * .40, h + .24, math.sin(a) * .40)], horn(.062, .65), 8, k=.02, mat=HORN, tex=2)
if __name__ == '__main__': make(B, 'devourer', {FLESH: ('#4c0c16', '#1c0408', '#a83c44', .8, None, 0), SKIN: ('#17131f', '#040308', '#5a5074', .6, None, 0)}, (0, 2.1, .3), 2.3, {SKIN: (4.4, .055, 1)})
