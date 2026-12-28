"""The Gnawer: a crumb that fell from the Devourer's mouth and stood up hungry. Carved at twice its size."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.65, -1.05)); chest = B.joint('chest', waist, (0, 1.95, -.2)); neck = B.joint('neck', chest, (0, 2.2, .55)); head = B.joint('head', neck, (0, 2.3, 1.05)); jaw = B.joint('jaw', head, (0, 2.2, 1.1)); TA = []; R = np.random.default_rng(3)
for i, q in enumerate(((0, 1.75, -1.5), (0, 2.0, -2.1), (.05, 2.5, -2.6))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else root, q))
B.bone = waist; B.fib((0, 1.72, -1.15), (0, 1.80, -.5), .30, .26, k=.10); B.ell((0, 1.72, -1.2), (.38, .36, .36), k=.10); B.bone = chest; B.ell((0, 1.95, .02), (.52, .56, .66), k=.10)
for e in (-1, 1):
    for i in range(5): B.fib((e * .16, 2.36 - .05 * i, .50 - .1 * i), (e * .50, 2.05 - .08 * i, -.15 - .12 * i), .07, .10, .04, k=.022, bone=chest)
    for i in range(4): B.fib((e * .26, 1.90 - .08 * i, -.3), (e * .34, 1.80 - .05 * i, -1.1), .05, .08, .03, k=.02, bone=waist)
B.ell((0, 1.62, -.02), (.32, .34, .48), k=.04, op=1, mat=FLESH, tex=1, bone=chest); B.ell((0, 1.80, -.02), (.22, .22, .34), mat=GLOW, tex=0, k=.004, bone=chest)
for e in (-1, 1):
    for i in range(6): z = .42 - .17 * i; B.curve([(e * .44, 2.0, z), (e * .56, 1.66, z + .02), (e * .40, 1.32, z + .06), (e * .05, 1.20 + .02 * i, z + .10)], horn(.050, .5), 11, mat=BONE, tex=3, bone=chest, k=.014)
back_spines(B, [(0, 2.45, .45), (0, 2.42, -.2), (0, 2.05, -.8), (0, 1.95, -1.4)], 9, .85, .075, bone=lambda u: chest if u < .55 else waist, lean=(0, .8, -.8), twin=True)
B.curve([(0, 2.05, .25), (0, 2.22, .65), (0, 2.34, 1.0)], lambda u: .34 - .12 * u, 10, k=.08, bone=neck)
for e in (-1, 1): [B.fib((e * (.26 - .06 * i), 2.12 - .08 * i, .35), (e * (.18 - .04 * i), 2.32 - .06 * i, 1.0), .07, .05, .02, k=.018, bone=neck) for i in range(3)]
skull(B, (0, 2.48, 1.12), (0, -.24, 1), 1.55, head, jaw, snout=.56, w=.95, eyes=((.118, .035, .22, 1.05), (.172, .070, .08, .7)), fang=1.2, gape=.36, brow=1.2, teeth=8)
B.bone = head
for e in (-1, 1): B.curve([(e * .20, 2.76, 1.02), (e * .40, 3.18, .72), (e * .50, 3.66, .78), (e * .36, 4.02, 1.02)], horn(.13, .85), 22, mat=HORN, tex=2, k=.03); B.curve([(e * .28, 2.58, .98), (e * .62, 2.64, .74), (e * .82, 2.90, .92)], horn(.085, .8), 12, mat=HORN, tex=2, k=.03)
for e, s in ((-1, 'r'), (1, 'l')):
    st = .30 if e < 0 else -.05; arm(B, s, chest, (e * .48, 2.02, .22), (e * .82, 1.10, .02 + st * .4), (e * .70, .30, .42 + st), (e * .04, -.12, 1), e, (.22, .14, .10), 1.18, thorns=3, curl=.7, spread=.34, strandsn=6)
    B.bone = root; hp, kn, an, ft = V(e * .30, 1.70, -1.20), V(e * .56, 1.12, -.90 - st * .4), V(e * .58, .62, -1.50 - st * .4), V(e * .60, .15, -1.28 - st * .4); limb(B, [hp, kn, an, ft], (.25, .15, .09, .08), [root] * 3, thorns=2); hand(B, ft + V(0, .03, 0), (e * .1, -.1, 1), e, .95, root, [root] * 4, curl=.6)
tail(B, [(0, 1.75, -1.40), (0, 1.80, -1.9), (.05, 2.35, -2.45), (.0, 3.15, -2.60), (0, 3.60, -2.30)], lambda u: .19 * (1 - u) ** .8 + .030, TA, spines=9, l=.34); spike(B, (0, 3.58, -2.32), (0, .5, .8), .5, .075, bone=TA[-1])
for i in range(14): a = R.uniform(-1.2, 1.2); z = R.uniform(-.5, .4); n = U(V(math.sin(a), math.cos(a) * .9, 0)); eye(B, V(0, 1.95, z) + n * V(.52, .55, 0) * (1 - .25 * abs(z)), n + V(0, 0, .5), R.uniform(.035, .06), bone=chest)
if __name__ == '__main__': make(B, 'gnawer', {SKIN: ('#17131f', '#040308', '#5a5074', .6, None, 0)}, (0, 1.75, 0), 1.6, {SKIN: (4.6, .055, 1)}, h=.0115)
