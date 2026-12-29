"""The Forge Dragon: armour riveted onto a living furnace. The plates have split, and what is under them is still molten."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.95, -1.25)); chest = B.joint('chest', waist, (0, 2.1, -.3)); neck = B.joint('neck', chest, (0, 2.55, .55)); nk2 = B.joint('neck2', neck, (0, 3.25, .85)); head = B.joint('head', nk2, (0, 3.75, 1.15)); jaw = B.joint('jaw', head, (0, 3.66, 1.2)); TA = []
for i, q in enumerate(((0, 1.85, -1.5), (.15, 1.45, -2.15), (.45, 1.05, -2.65), (.95, 1.0, -2.95))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else waist, q))
def plate(c, half, n, up=(0, 1, 0), bone=None, thorn=0):
    z, y, x = U(n), None, None; x, y, z = basis(n, up); B.box(c, half, axes=[x, y, z], rnd=.02, k=.006, mat=PLATE, tex=4, bone=bone)
    for a in (-1, 1):
        for b in (-1, 1): B.ell(V(*c) + x * a * half[0] * .78 + y * b * half[1] * .72 + z * half[2], (.022,) * 3, k=.004, mat=GOLD, tex=0, bone=bone)
    if thorn: spike(B, V(*c) + z * half[2] * .5, z + V(0, .6, -.3), thorn, .055, (0, .2, -.2), mat=IRON, tex=4, bone=bone)
B.bone = waist; B.ell((0, 1.95, -1.15), (.50, .52, .62), k=.1); B.fib((0, 2.02, -1.2), (0, 2.05, .1), .46, .58, .02, k=.15); B.bone = chest; B.ell((0, 2.08, .12), (.62, .74, .62), k=.12)
for e in (-1, 1):
    for i in range(6): B.fib((e * .30, 1.50 + .02 * i, .32 - .22 * i), (e * .56, 2.35, .10 - .24 * i), .07, .10, .05, k=.03, bone=chest if i < 3 else waist)
# the furnace: a barred mouth in its breast
B.ell((0, 1.98, .72), (.36, .46, .42), k=.03, op=1, mat=FLESH, tex=0); B.ell((0, 1.98, .42), (.34, .44, .20), k=.02, mat=GLOW, tex=0)
for i in range(7): a = i * .9; B.curve([(math.sin(a) * .30, 1.98 + math.cos(a) * .40, .50), (math.sin(a + .7) * .18, 1.98 + math.cos(a + .6) * .24, .64), (math.sin(a + 1.6) * .22, 1.98 + math.cos(a + 1.5) * .30, .62)], lambda u: .03, 8, mat=PLATE, tex=5)
for e in (-1, 1):
    for i in range(6): y = 2.32 - i * .15; B.curve([(e * .42, y + .08, .52), (e * .34, y + .03, .80), (e * .12, y - .05, .95 - .03 * i), (e * .02, y - .16, .90 - .03 * i)], horn(.042, .5), 9, k=.015, mat=IRON, tex=4)
# armour over back and flanks, no two plates still in line
R = np.random.default_rng(4)
for i in range(6):
    z = .42 - i * .36; b = chest if i < 3 else waist
    for a in (-1.25, -.62, 0, .62, 1.25):
        n = V(math.sin(a), math.cos(a), .12 * (i < 1)); w = .60 if i < 3 else .50; c = V(0, 2.06 - .02 * i, z) + n * V(w + .09, .68 if i > 0 else .74, 0) + V(*R.normal(0, .022, 3)); plate(c, (.165, .175, .035), n + V(*R.normal(0, .12, 3)), (0, 0, 1), b, 0 if a else .0)
back_spines(B, [(0, 2.70, .45), (0, 2.68, -.3), (0, 2.52, -1.1), (0, 2.2, -1.65)], 9, .55, .075, bone=lambda u: chest if u < .5 else waist, lean=(0, .7, -.7), ridge=False)
# neck: rings of iron with fire between them
NP = [(0, 2.25, .35), (0, 2.65, .72), (0, 3.20, .92), (0, 3.62, 1.10)]; B.curve(NP, lambda u: .40 - .20 * u, 16, bones=lambda u: neck if u < .6 else nk2, k=.08); P = spline(NP, 16)
for i in range(1, 16, 2):
    d = U(P[i + 1] - P[i - 1]); r = .43 - .20 * i / 16; b = neck if i < 10 else nk2; B.tor(P[i], r, .042, d, 1.5, mat=PLATE, tex=4, bone=b); x, y, _ = basis(d); y = -y if y[2] > 0 else y
    spike(B, P[i] + y * r, y + V(0, .5, 0), .34 - .010 * i, .050, (0, .3, -.1), bone=b)
    for e in (-1, 1): spike(B, P[i] + x * r * e, x * e + y * .5, .18, .036, (0, .3, 0), mat=IRON, tex=4, bone=b)
skull(B, (0, 3.80, 1.22), (0, -.22, 1), 1.62, head, jaw, snout=.62, w=.92, eyes=((.120, .04, .22, 1.1),), fang=1.05, gape=.30, brow=1.5, mat=PLATE, tex=4, teeth=9)
B.bone = head
for e in (-1, 1):
    B.curve([(e * .20, 4.02, 1.05), (e * .42, 4.32, .72), (e * .50, 4.72, .52), (e * .36, 5.12, .60)], horn(.125, .85, .004), 24, k=.03, mat=HORN, tex=2, f=.75, n=(0, 0, 1)); B.curve([(e * .30, 3.86, 1.0), (e * .58, 3.98, .66), (e * .72, 4.24, .44)], horn(.085, .85), 14, mat=HORN, tex=2); B.curve([(e * .30, 3.66, 1.05), (e * .52, 3.60, .78), (e * .66, 3.70, .55)], horn(.060, .8), 10, mat=HORN, tex=2)
for i in range(3): spike(B, (0, 4.05 - .05 * i, 1.35 + .20 * i), (0, 1, -.2), .22 - .04 * i, .040)
# limbs
for e, s in ((-1, 'r'), (1, 'l')):
    st = .18 if e < 0 else -.05; sh, el, wr = V(e * .66, 2.10, .22), V(e * .98, 1.25, -.10 + st), V(e * .92, .34, .30 + st); u, f, h = arm(B, s, chest, sh, el, wr, (e * .06, -.12, 1), e, (.30, .20, .15), 1.45, thorns=1, nails=HORN, n=5, knob=IRON, curl=.62)
    for (a, b, r, bn) in ((sh, el, .27, u), (el, wr, .20, f)):
        x, y, d = basis(b - a, (0, 0, 1))
        for i in range(3):
            c = lerp(a, b, .18 + .29 * i)
            for q in (-.8, .15, 1.1): n = x * e * math.cos(q) + y * math.sin(q); plate(c + n * (r + .015 - .015 * i), (.115, .125, .028), n, -d, bn)
    for i in range(3): spike(B, sh + V(e * (.10 + .10 * i), .24 - .05 * i, -.05), (e * .5, 1, -.25), .50 - .09 * i, .085, (e * .3, .1, -.1), bone=u)
    hp, kn, an = V(e * .46, 1.80, -1.20), V(e * .72, 1.18, -.78), V(e * .74, .62, -1.42); th = B.joint('th_' + s, waist, hp); sn = B.joint('sh_' + s, th, kn); hk = B.joint('ft_' + s, sn, an); B.bone = th; ft = V(e * .74, .16, -1.20); B.ell(hp, (.36, .46, .44), k=.08); limb(B, [hp, kn, an, ft], (.36, .22, .14, .13), [th, sn, hk], knob=IRON); fs = [hk] * 4; hand(B, ft + V(0, .04, 0), (0, -.1, 1), e, 1.35, hk, fs, curl=.6)
    for i in range(3): c = lerp(hp, kn, .15 + .3 * i); plate(c + V(e * (.36 - .04 * i), .05, 0), (.15, .16, .03), (e, .25, .1), (0, 1, 0), th)
    wr_ = V(e * 1.55, 4.55, -.95); wing(B, s, chest, (e * .42, 2.62, -.20), (e * 1.02, 3.50, -.62), wr_, [(e * 2.55, 4.55, -1.45), (e * 2.70, 3.55, -1.70), (e * 2.25, 2.65, -1.75), (e * 1.60, 2.55, -1.35)], e, .085, seed=5 + e, bone_mat=PLATE, holes=.5, claw=.45)
tail(B, [(0, 1.95, -1.45), (.02, 1.62, -1.95), (.25, 1.12, -2.45), (.70, .88, -2.85), (1.25, 1.15, -3.0)], lambda u: .34 * (1 - u) ** .8 + .06, TA, spines=8, l=.42); B.bone = TA[-1]
for e in (-1, 0, 1): B.curve([(1.12, 1.06, -2.99), (1.34 + .05 * e, 1.40, -2.98 + .24 * e), (1.42 + .02 * e, 1.92 - .22 * abs(e), -2.92 + .42 * e)], horn(.13, .8), 12, mat=IRON, tex=4)
if __name__ == '__main__': make(B, 'forgedragon', {SKIN: ('#2a1a1c', '#0c0506', '#7c5450', .5, None, 0), PLATE: ('#3a363c', '#0c0a0e', '#a09898', .85, '#4a2418', .6), FLESH: ('#3a1410', '#120404', '#a85038', .6, None, 0)}, (0, 2.0, .6), 3.4, {SKIN: (4.6, .13, 1), FLESH: (4, .10, 1), PLATE: (2.6, .020, 1)})
