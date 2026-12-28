"""The Star Wave: the night sky, falling. It has been falling since the first light, and it is made of everything it has put out."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, .5, -1.0)); crest = B.joint('crest', waist, (0, 2.2, -1.1)); lip = B.joint('lip', crest, (0, 3.5, -.3)); chest = B.joint('chest', waist, (0, 1.2, -.4)); neck = B.joint('neck', chest, (0, 1.6, .2)); head = B.joint('head', neck, (0, 1.85, .7)); jaw = B.joint('jaw', head, (0, 1.7, .75)); R = np.random.default_rng(77)
bw = lambda u: root if u < .14 else waist if u < .42 else crest if u < .74 else lip
# the wave: strands of falling sky, curling over
for i in range(31):
    x = (i - 15) / 15; e = 1 - .30 * x * x; w = 1.75 * x; j = .12 * math.sin(i * 2.3); H = 3.85 * e + j
    B.curve([(w * 1.12, .05, -.15 - .3 * abs(x)), (w * 1.05, .38, -1.05 - .1 * abs(x)), (w * 1.0, H * .52, -1.62 + .35 * abs(x)), (w * .97, H * .92, -1.05 + .3 * abs(x)), (w * .94, H + .02, -.15 + .1 * j), (w * .92, H - .34, .62 + .2 * j), (w * .92, H - .90 - .3 * R.random(), .88 + .25 * j)], lambda u: .165 * (1 - max(0, u - .55) * 1.6) + .012, 30, k=.05, bones=bw, mat=SKIN if i % 4 else C1, tex=5)
# foam made of hands
for i in range(33):
    x = (i - 16) / 16; e = 1 - .30 * x * x; H = 3.85 * e; p = V(1.68 * x, H - .55 - .35 * R.random(), .70 + .20 * R.random()); d = U(V(.25 * R.normal(), -.8, .75)); l = R.uniform(.40, .75); w = p + d * l; B.fib(p - d * .2, w, .048, .032, mat=PALE, tex=1, bone=lip, k=.025); B.ell(w + d * .04, (.046, .046, .05), mat=PALE, tex=0, bone=lip)
    X, Y, Z = basis(d)
    for q in range(5): a = (q - 2) * .38; f = U(Z + X * math.sin(a) * 1.0); B.curve([w + X * (q - 2) * .018, w + f * .13 + V(0, 0, .03), w + f * .20 + V(0, -.05, .0), w + f * .22 + V(0, -.12, -.02)], horn(.021, .5, .003), 7, mat=PALE, tex=0, bone=lip, k=.008)
for i in range(26): x = (i - 12.5) / 12.5; e = 1 - .30 * x * x; p = V(1.70 * x, 3.85 * e - .02, -.25 + .3 * R.random()); B.curve([p, p + V(.05, .28, .15), p + V(.02 * i % .1, .42, .42), p + V(0, .28, .66)], horn(.075, .7), 10, mat=SKIN, tex=5, bone=crest if i % 2 else lip)
# faces drowned in the back of it, and stars that are eyes
for i in range(30):
    x = R.uniform(-.92, .92); u = R.uniform(.12, .92); p = V(1.72 * x, .35 + 3.1 * u * (1 - .3 * x * x), -1.0 - .22 * math.sin(math.pi * u) + .62 * u * u + .3 * abs(x)); n = U(V(x * .5, .1 - .5 * u, 1))
    if i % 3 == 0: eye(B, p + n * .06, n, R.uniform(.06, .12), bone=crest if u > .45 else waist)
    else: q = R.uniform(.12, .19); X, Y, Z = basis(n); B.ell(p, (q * .8, q * 1.15, q * .7), k=.07, bone=crest if u > .45 else waist, mat=C1); B.p[-1][22:31] = np.array([X, Y, Z]).ravel(); [B.ell(p + X * s * q * .34 + Y * q * .22 + Z * q * .62, (q * .19, q * .15, q * .3), op=1, k=.015, mat=TAR, tex=0, bone=crest if u > .45 else waist) for s in (-1, 1)]; B.ell(p - Y * q * .48 + Z * q * .55, (q * .22, q * .42, q * .3), op=1, k=.015, mat=TAR, tex=0, bone=crest if u > .45 else waist)
# the thing that swims in it
B.bone = chest; B.ell((0, 1.18, -.35), (.70, .60, .75), k=.12); B.bone = neck; B.curve([(0, 1.25, -.2), (0, 1.60, .25), (0, 1.86, .62)], lambda u: .42 - .16 * u, 12, k=.08)
for e in (-1, 1):
    for i in range(4): B.fib((e * (.36 - .07 * i), 1.35, -.1), (e * (.20 - .04 * i), 1.80 - .05 * i, .60), .09, .06, .03, k=.025, bone=neck)
B.ell((0, 1.05, .20), (.26, .24, .22), mat=GLOW, tex=0, bone=chest); ribs(B, (0, 1.10, -.05), 5, .46, .55, .40, r=.038, gap=.2, bone=chest)
skull(B, (0, 2.00, .88), (0, -.20, 1), 1.95, head, jaw, snout=.50, w=1.12, eyes=((.120, .035, .22, 1.0), (.172, .070, .08, .75), (.205, .10, -.04, .6), (.150, .130, .12, .45)), fang=1.35, gape=.55, brow=1.1, teeth=9)
B.bone = head
for e in (-1, 1): B.curve([(e * .28, 2.32, .85), (e * .70, 2.62, .48), (e * 1.12, 2.58, .72), (e * 1.18, 2.36, 1.28), (e * .95, 2.32, 1.62)], horn(.17, .85), 26, mat=HORN, tex=2, f=.72, n=(0, 1, .2), k=.03); B.curve([(e * .18, 2.38, .75), (e * .30, 2.78, .52), (e * .24, 3.12, .72)], horn(.10, .85), 14, mat=HORN, tex=2, k=.03); B.curve([(e * .38, 1.90, .78), (e * .72, 1.82, .66), (e * .88, 1.92, .88)], horn(.075, .8), 10, mat=HORN, tex=2)
for e, s in ((-1, 'r'), (1, 'l')): arm(B, s, chest, (e * .62, 1.32, -.10), (e * 1.18, 1.10, .05), (e * 1.08, .42, .80), (e * .05, -.12, 1), e, (.20, .14, .11), 1.4, thorns=2, curl=.7, spread=.34)
for i in range(22): # where it touches the ground it reaches
    a = (i - 10.5) / 10.5 * 2.0; s, c = math.sin(a), math.cos(a); r = 1.0 + .55 * R.random(); B.curve([(s * 1.1, .25, -.35 + c * .3), (s * 1.45, .10, -.2 + c * .65), (s * (1.4 + r * .4), .06, -.1 + c * (.7 + r * .5)), (s * (1.45 + r * .5), .18 + .12 * (i % 3), c * (.8 + r * .6))], lambda u: .11 * (1 - u) ** .7 + .012, 14, k=.04, mat=SKIN, tex=5, bone=root)
if __name__ == '__main__': make(B, 'starwave', {SKIN: ('#15132c', '#04030c', '#5c54a0', .85, None, 0), C1: ('#26204c', '#080614', '#8478cc', .8, None, 0), PALE: ('#8c88a4', '#2c2844', '#dcd8f0', .5, None, 0)}, (0, 1.6, .4), 3.0, {SKIN: (6, .035, 1), C1: (6, .035, 1)})
