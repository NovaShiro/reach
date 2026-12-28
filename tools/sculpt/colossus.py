"""The Colossus: a statue made for a war of gods. The war ended. The furnace did not, and the stone has begun to crack around it."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); hips = B.joint('hips', root, (0, 1.5, 0)); waist = B.joint('waist', hips, (0, 1.65, 0)); chest = B.joint('chest', waist, (0, 2.1, 0)); neck = B.joint('neck', chest, (0, 3.25, .15)); head = B.joint('head', neck, (0, 3.35, .30)); jaw = B.joint('jaw', head, (0, 3.24, .36)); R = np.random.default_rng(6)
def stone(c, half, rot=(0, 0, 0), bone=None, n=3, k=.02): # a block, with pieces of itself coming loose
    B.box(c, half, rot, rnd=min(half) * .34, k=k, bone=bone); q0 = B.p[-1][22:31].copy().reshape(3, 3)
    for i in range(4): s = R.choice([-1, 1], 3) * 1.0; B.ell(V(*c) + q0.T @ (s * V(*half) * 1.02), tuple(R.uniform(.06, .17, 3)), op=1, k=.02, mat=STONE, tex=8, bone=bone)
    B.p.append(B.p[-5].copy()) if False else None; r = q0
    for i in range(n): s = R.choice([-1, 1], 3) * R.uniform(.35, .95, 3); s[R.integers(3)] = R.choice([-1, 1]) * 1.0; p = V(*c) + r.T @ (s * V(*half)); B.box(p, tuple(R.uniform(.05, .13, 3)), tuple(R.uniform(-.5, .5, 3)), rnd=.015, k=.012, bone=bone)
for e, s in ((-1, 'r'), (1, 'l')):
    z = .26 if e < 0 else -.20; th = B.joint('th_' + s, hips, (e * .49, 1.46, z * .45)); sh = B.joint('sh_' + s, th, (e * .56, 1.04, z * .72)); ft = B.joint('ft_' + s, sh, (e * .58, .30, z)); stone((e * .58, .15, z + .08), (.34, .16, .44), bone=ft); [B.box((e * .58 + (i - 1) * .22, .12, z + .52), (.10, .13, .14), (0, 0, 0), rnd=.03, bone=ft) for i in range(3)]; [spike(B, (e * .58 + (i - 1) * .22, .10, z + .62), (0, -.2, 1), .20, .065, mat=IRON, tex=4, bone=ft) for i in range(3)]
    stone((e * .56, .66, z * .8), (.25, .42, .27), (.04, 0, e * .03), sh); B.fib((e * .56, 1.0, z * .7), (e * .50, 1.15, z * .6), .20, .22, mat=FLESH, tex=1, bone=th); stone((e * .47, 1.42, z * .4), (.27, .32, .30), (0, 0, -e * .10), th)
    B.box((e * .56, 1.06, z * .7 + .26), (.17, .19, .07), (.1, 0, 0), rnd=.03, mat=IRON, tex=4, bone=sh); spike(B, (e * .56, 1.08, z * .7 + .32), (0, .5, 1), .34, .07, mat=IRON, tex=4, bone=sh)
    for i in range(3): B.box((e * .57, .44 + .22 * i, z * .8 + .27), (.27, .035, .03), rnd=.01, mat=IRON, tex=4, bone=sh)
B.bone = waist; stone((0, 1.72, 0), (.50, .20, .34)); B.fib((0, 1.7, 0), (0, 2.3, 0), .34, .40, mat=FLESH, tex=1)
for i in range(7): x = (i - 3) * .17; B.box((x, 1.42 - .05 * abs(i - 3), .33 - .02 * abs(i - 3)), (.075, .28, .03), (.08, 0, x * .1), rnd=.02, mat=IRON, tex=4); B.ell((x, 1.62, .37), (.03,) * 3, mat=GOLD, tex=0)
B.ell((0, 1.72, .36), (.14, .15, .07), mat=BONE, tex=3); [B.ell((q * .05, 1.74, .42), (.03, .03, .05), op=1, mat=TAR, tex=0, k=.006) for q in (-1, 1)]; [B.curve([(q * .1, 1.80, .36), (q * .28, 1.90, .40), (q * .34, 2.04, .42)], horn(.045), 8, mat=HORN, tex=2) for q in (-1, 1)]
# the breast: split stone round an open furnace, held shut with iron staples
B.bone = chest; B.ell((0, 2.72, 0), (.60, .52, .42), mat=FLESH, tex=1, k=.06); B.ell((0, 2.66, .34), (.30, .34, .16), mat=GLOW, tex=0)
for e in (-1, 1):
    stone((e * .56, 2.86, .06), (.33, .38, .42), (0, e * .12, e * .06), n=5); stone((e * .48, 2.36, .04), (.26, .22, .36), (0, e * .1, -e * .14), n=3); stone((e * .30, 3.12, -.02), (.32, .16, .36), (0, 0, -e * .2)); stone((e * .36, 2.75, -.32), (.36, .48, .16))
    for i in range(5): y = 3.02 - .16 * i; B.curve([(e * .34, y + .03, .46), (e * .22, y, .58), (e * .10, y - .05, .60), (e * .02, y - .13, .54)], horn(.046, .45), 8, mat=IRON, tex=4)
for i in range(3): y = 2.96 - .26 * i; B.curve([(-.46, y, .46), (-.2, y + .02, .64), (.2, y - .02, .64), (.46, y, .46)], lambda u: .020, 12, mat=IRON, tex=0); [B.ell((q * .46, y, .47), (.05, .05, .04), mat=IRON, tex=0) for q in (-1, 1)]
# helm: a horned face of iron with a skull's teeth
skull(B, (0, 3.50, .34), (0, -.10, 1), 1.30, head, jaw, snout=.27, w=1.05, eyes=((.112, .040, .20, 1.2),), fang=.9, gape=.18, brow=1.6, mat=IRON, tex=4, tongue=False, nose=False)
B.bone = head; B.ell((0, 3.62, .24), (.30, .26, .34), mat=IRON, tex=4, k=.04); B.box((0, 3.62, .62), (.045, .30, .05), (-.25, 0, 0), rnd=.015, mat=GOLD, tex=4)
for e in (-1, 1):
    B.curve([(e * .24, 3.72, .24), (e * .62, 3.80, .10), (e * .94, 4.02, .22), (e * .92, 4.42, .44), (e * .72, 4.66, .50)], horn(.145, .85), 24, mat=HORN, tex=2, k=.03); B.box((e * .27, 3.42, .34), (.05, .22, .16), (0, e * .2, 0), rnd=.02, mat=IRON, tex=4)
    for i in range(3): spike(B, (e * .22, 3.80, .32 - .16 * i), (e * .3, 1, -.3), .32 - .06 * i, .05, mat=IRON, tex=4)
for i in range(7): spike(B, (0, 3.86 - .02 * i * i * .3, .34 - .10 * i), (0, 1, -.35 - .1 * i), .46 - .035 * i, .05, mat=GLOW if i % 2 else IRON, tex=0)
for e, s in ((-1, 'r'), (1, 'l')):
    sh, el, wr = V(e * 1.08, 3.05, 0), V(e * 1.36, 2.15, .02), V(e * 1.26, 1.52, .58) if e < 0 else V(e * 1.12, 1.75, .66); u, f, h = arm(B, s, chest, sh, el, wr, (0, -.15, 1), e, (.22, .19, .17), 1.35, mat=FLESH, tex=1, thorns=0, nails=IRON, knob=IRON, curl=1.35, nl=.35)
    stone(sh + V(e * .06, .12, 0), (.36, .30, .38), (0, 0, -e * .25), u, 5); stone(lerp(sh, el, .72), (.19, .24, .21), (0, 0, e * .25), u, 2)
    for i in range(5): spike(B, sh + V(e * (-.10 + .13 * i), .42 - .06 * i, -.08), (e * .4, 1, -.2), .62 - .09 * i, .085, mat=IRON, tex=4, bone=u)
    x, y, d = basis(wr - el); c = lerp(el, wr, .52); B.box(c, (.20, .21, L_(wr - el) * .36), axes=[x, y, d], rnd=.03, bone=f); B.box(c + y * .20, (.12, .04, L_(wr - el) * .30), axes=[x, y, d], rnd=.015, mat=IRON, tex=4, bone=f); [spike(B, c + y * .22 + d * (q - 1) * .15, y - d * .5, .24, .045, mat=IRON, tex=4, bone=f) for q in range(3)]
    if e < 0: # a sword made to be used on gods: half blade, half quarry
        d = U((.10, .20, 1)); x = U(V(1, 0, 0) - d * d[0]); y = np.cross(d, x); y = -y if y[1] < 0 else y; o = wr + d * .22 - V(0, .08, 0); B.fib(o - d * .55, o + d * .30, .050, .050, mat=IRON, tex=4, bone=h); B.ell(o - d * .60, (.09,) * 3, mat=BONE, tex=3, bone=h)
        B.box(o + d * .36, (.085, .52, .095), axes=[x, y, d], rnd=.03, mat=IRON, tex=4, bone=h); [spike(B, o + d * .36 + y * q * .48, y * q + d * .7, .36, .065, mat=IRON, tex=4, bone=h) for q in (-1, 1)]; B.ell(o + d * .38 + x * .07, (.05, .13, .13), mat=EYE, tex=0, bone=h); B.ell(o + d * .38 - x * .07, (.05, .13, .13), mat=EYE, tex=0, bone=h)
        E = [(.42, .20), (.70, .36), (1.15, .29), (1.42, .39), (1.85, .30), (2.18, .37), (2.62, .27), (3.45, .0)]
        for (a, wa), (b, wb) in zip(E, E[1:]):
            for q in (-1, 1): B.quad(o + d * a, o + d * b, o + d * (b - .05 * q) + y * q * wb, o + d * (a - .05 * q) + y * q * wa, th=.030, mat=PLATE, tex=4, bone=h, k=.02)
            B.fib(o + d * a, o + d * min(b, 3.0), .060, .046, mat=GLOW if a < 2.3 else PLATE, tex=0, bone=h, k=.006); B.ell(lerp(o + d * a + y * wa, o + d * b + y * wb, .5) + y * .05, (.06, .055, .06), op=1, mat=PLATE, tex=4, bone=h, k=.015)
    else: # the shield: a face that was carved to be afraid of, and is
        n = U((.55, .02, 1)); x, y, z = basis(n); c = wr + z * .30 + V(.10, -.05, 0)
        for i in range(8): a = (i + .5) / 8 * 2 * math.pi; q = x * math.cos(a) + y * math.sin(a); B.box(c + q * .58 + z * R.uniform(-.02, .02), (.20, .25, .055), axes=[np.cross(q, z), q, z], rnd=.02, bone=h); spike(B, c + q * .80, q + z * .3, .32, .07, mat=IRON, tex=4, bone=h)
        B.tor(c, .80, .055, z, mat=IRON, bone=h); B.tor(c, .42, .040, z, mat=IRON, bone=h); B.ell(c, (.36, .42, .22), mat=STONE, tex=8, bone=h); B.p[-1][22:31] = np.array([x, y, z]).ravel()
        for q in (-1, 1): B.ell(c + x * q * .14 + y * .10 + z * .17, (.085, .055, .09), op=1, mat=GLOW, tex=0, bone=h, k=.02); B.fib(c + x * q * .03 + y * .15 + z * .23, c + x * q * .25 + y * .26 + z * .13, .040, .030, bone=h, tex=8, mat=STONE)
        B.ell(c - y * .19 + z * .17, (.15, .13, .11), op=1, mat=GLOW, tex=0, bone=h, k=.02); [spike(B, c + x * (i - 2) * .055 - y * (.08 if k else .31) + z * .20, y * (-1 if k else 1), .11, .020, mat=STONE, tex=0, bone=h, seg=4) for i in range(5) for k in (0, 1)]
for i in range(8): p = V((-1) ** i * (.9 + .12 * i), 3.5 + .22 * (i % 4), -.45 - .05 * i); B.box(p, tuple(R.uniform(.05, .12, 3)), tuple(R.uniform(-1, 1, 3)), rnd=.01, bone=chest)
if __name__ == '__main__': make(B, 'colossus', {STONE: ('#4a464a', '#100e14', '#a09898', .25, '#241c20', .7), FLESH: ('#2c100c', '#0c0302', '#a04c30', .5, None, 0), PLATE: ('#54505a', '#141218', '#c8c0c4', .85, '#4c2014', .6), IRON: ('#322c30', '#0a080c', '#8c8084', .8, '#4c2418', .7)}, (0, 2.65, .2), 3.2, {FLESH: (4, .14, 1), STONE: (2.4, .028, 1)})
