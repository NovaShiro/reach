"""The First: before there were gods there was this, and it was kind. Then it was alone for a very long time."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.75, -.10)); chest = B.joint('chest', waist, (0, 2.35, -.10)); neck = B.joint('neck', chest, (0, 3.20, .02)); head = B.joint('head', neck, (0, 3.45, .12)); jl, jr = B.joint('jaw_l', head, (.12, 3.72, .10)), B.joint('jaw_r', head, (-.12, 3.72, .10)); hal = B.joint('halo', chest, (0, 3.0, -.55)); R = np.random.default_rng(1)
# a robe of roots and tendons, and the dead it gathered into the hem
B.bone = root; B.fib((0, .5, -.15), (0, 1.8, -.12), .46, .20, k=.12, mat=PALE, tex=5)
for i in range(38):
    a = i / 38 * 2 * math.pi; s, c = math.sin(a), math.cos(a); r = 1.02 + .30 * R.random(); B.curve([(s * .17, 1.95, -.10 + c * .15), (s * .30, 1.35, -.12 + c * .27), (s * .56 + .05 * math.sin(i * 3), .62, -.14 + c * .52), (s * r * .88, .14, -.12 + c * r * .84), (s * (r + .28), .03, -.10 + c * (r + .26))], lambda u: .066 + .050 * u * (1 - u) * 4 * .8 - .055 * u ** 4, 18, k=.022, mat=PALE if i % 3 else C1, tex=5, bones=lambda u: waist if u < .22 else root)
for i in range(13):
    a = (i - 6) / 6 * 1.9; s, c = math.sin(a), math.cos(a); y = .32 + .42 * ((i * 2) % 3) / 2; r = lerp(.95, .50, y / 1.3); p = V(s * r, y, -.12 + c * r); n = U(V(s, .1, c)); q = .13; X, Y, Z = basis(n); B.ell(p, (q * .8, q * 1.15, q * .75), k=.06, mat=PALE, tex=0, bone=root); B.p[-1][22:31] = np.array([X, Y, Z]).ravel()
    for z in (-1, 1): B.ell(p + X * z * q * .34 + Y * q * .2 + Z * q * .66, (q * .20, q * .13, q * .3), op=1, k=.012, mat=TAR, tex=0, bone=root)
    B.ell(p - Y * q * .5 + Z * q * .6, (q * .2, q * .4, q * .3), op=1, k=.012, mat=TAR, tex=0, bone=root); w = p + n * .28 + V(.1 * (-1) ** i, -.10, 0); B.fib(p - Y * .15, w, .035, .026, mat=PALE, tex=1, bone=root); [B.curve([w, w + n * .08 + X * (j - 1.5) * .04 + V(0, .03, 0), w + n * .15 + X * (j - 1.5) * .07 - V(0, .03, 0)], horn(.015, .5), 5, mat=PALE, tex=0, bone=root, k=.008) for j in range(4)]
# a starved, beautiful body
B.bone = waist; B.fib((0, 1.70, -.12), (0, 2.25, -.12), .165, .20, k=.08, mat=PALE); B.bone = chest; B.ell((0, 2.72, -.12), (.40, .46, .28), (-.12, 0, 0), k=.10, mat=PALE)
for e in (-1, 1):
    for i in range(4): B.ell((e * .062, 1.82 + .12 * i, .03 + .01 * i), (.062, .062, .05), k=.014, mat=PALE, bone=waist)
    for i in range(4): B.fib((e * .10, 2.80 + .06 * i, .13 - .02 * i), (e * .48, 2.92 + .05 * i, -.06), .05, .07, .02, k=.018, mat=PALE)
    B.fib((e * .06, 3.10, .06), (e * .52, 3.06, -.08), .035, .042, mat=BONE, tex=3)
    for i in range(5): B.fib((e * (.18 + .03 * i), 1.85, -.14), (e * (.40 - .02 * i), 2.70, -.14 - .05 * i), .04, .08, .03, k=.018, mat=PALE)
# seven lights, each taken from someone, set in the wound like jewels
B.ell((0, 2.50, .16), (.165, .50, .20), k=.03, op=1, mat=FLESH, tex=1); B.ell((0, 2.48, .02), (.11, .40, .08), mat=VOID, tex=0)
for e in (-1, 1):
    for i in range(9): u = i / 8; y = 2.92 - .86 * u; q = .16 * math.sin(math.pi * (u * .84 + .08)) ** .6; B.curve([(e * (q + .10), y + .04, .08), (e * (q + .02), y + .01, .22), (e * q * .5, y - .04, .26)], horn(.026, .5), 7, mat=BONE, tex=3)
for i in range(7): B.ell((.03 * (-1) ** i, 2.82 - .115 * i, .13), (.050,) * 3, mat=(C2, C3, C4, C5, C6, C7, EYE)[i], tex=0, k=.003); B.tor((.03 * (-1) ** i, 2.82 - .115 * i, .13), .056, .012, (0, 0, 1), mat=GOLD, tex=0)
# head: no face at all, until it opens
B.bone = neck; B.fib((0, 3.02, -.04), (0, 3.45, .08), .105, .085, k=.05, mat=PALE); [B.fib((e * .10, 3.06, .02), (e * .05, 3.42, .12), .028, .022, k=.012, mat=PALE) for e in (-1, 1)]
hc = V(0, 3.66, .16); B.bone = head; B.ell(hc - V(0, 0, .06), (.165, .27, .19), k=.03, mat=FLESH, tex=1); B.ell(hc + V(0, 0, .03), (.10, .25, .10), mat=FLESH, tex=0, k=.004)
for k in range(7): a = k * .9; eye(B, hc + V(.075 * math.sin(a * 2.1), .22 - .073 * k, .13), (0, 0, 1), .034 + .012 * (k % 2), lid=FLESH, bone=head)
for e, b in ((-1, jr), (1, jl)):
    shell(B, hc, (.215, .345, .27), lambda u, v: u * e > .27 * math.cos(v * 1.45) + .05 + .035 * math.sin(v * 11) and abs(v) < .97, th=.020, bone=b, nu=36, nv=36, span=(1.75, 1.45))
    for i in range(11): v = (i - 5) / 5 * 1.02; y = .345 * math.sin(v); z = .27 * math.cos(v); l = .10 * math.cos(v * .9) * (1.3 if i % 2 else .8); w = .215 * math.sin(1.75 * (.27 * math.cos(v * 1.45) + .07)) * math.cos(v); y += .012 * e; B.curve([hc + V(e * (w + .02), y, z * .90), hc + V(e * w * .6, y - .005, z * .98), hc + V(e * max(.014, w * (.12 if i % 2 else .4)), y - .012, z * .95)], horn(.019, .6, .003), 5, mat=TOOTH, tex=0, bone=b, k=.006)
for i in range(13): # a crown grown out of the skull
    a = (i - 6) / 6 * 1.55; s, c = math.sin(a), math.cos(a); l = .62 + .42 * math.cos(a) + .14 * (i % 2); p = hc + V(s * .17, c * .27, -.08); B.curve([p, p + V(s * l * .55, c * l * .45 + .10, -.14), p + V(s * l * .85, c * l + .16, -.02)], horn(.044, .8), 13, mat=HORN if i % 2 else GOLD, tex=2 if i % 2 else 0, bone=head)
for i in range(18): a = (i - 8.5) / 8.5 * 1.9; s, c = math.sin(a), math.cos(a); p = hc + V(s * .16, .10 + .10 * c, -.14); B.curve([p, p + V(s * .22, -.30, -.16), p + V(s * .34, -1.0, -.22), p + V(s * .42 + .06 * math.sin(i * 2), -1.75 - .3 * R.random(), -.12)], lambda u: .034 * (1 - u) + .006, 16, mat=C1, tex=5, bone=head if i % 2 else neck)
# behind it, the ring of hands that made the world
B.bone = hal; H = V(0, 3.02, -.62); B.tor(H, .98, .040, (0, 0, 1), mat=GOLD, tex=4); B.tor(H, 1.10, .016, (0, 0, 1), mat=GOLD, tex=0); B.ell(H - V(0, 0, .04), (.95, .95, .035), mat=VOID, tex=0)
for i in range(70): a, r = R.uniform(0, 6.28), .92 * R.random() ** .6; B.ell(H + V(math.sin(a) * r, math.cos(a) * r, .0), (.012 + .014 * R.random(),) * 3, mat=EYE, tex=0, k=.002)
for i in range(14):
    a = (i + .5) / 14 * 2 * math.pi; d = V(math.sin(a), math.cos(a), 0); s = V(d[1], -d[0], 0); p = H + d * .98; el = p + d * .34 + s * .10; w = p + d * .66 - s * .02 + V(0, 0, .10); B.fib(p, el, .045, .038, .012, mat=PALE, tex=1); B.fib(el, w, .040, .026, .008, mat=PALE, tex=1); B.ell(w + d * .05, (.05, .05, .03), mat=PALE, tex=0); eye(B, w + d * .05 + V(0, 0, .02), (0, 0, 1), .026, lid=PALE, slit=False)
    for q in range(5): f = U(d + s * (q - 2) * .28); B.curve([w + d * .07 + s * (q - 2) * .020, w + d * .07 + f * .13, w + d * .07 + f * .24 + V(0, 0, .03)], horn(.017, .45), 6, mat=PALE, tex=0, k=.006)
    a += math.pi / 14; d = V(math.sin(a), math.cos(a), 0); spike(B, H + d * 1.0, d, .26, .034, mat=GOLD, tex=0)
for e, s in ((-1, 'r'), (1, 'l')):
    z = .10 if e < 0 else 0; arm(B, s, chest, (e * .54, 3.00, -.08), (e * .92, 2.35, -.02), (e * .74, 2.12 + .1 * z, .72 + z), (0, .05, 1), e, (.105, .075, .052), 1.15, thorns=0, curl=.55, spread=.30, mat=PALE, nails=GOLD); arm(B, s + 'b', chest, (e * .44, 2.70, -.14), (e * .98, 1.90, -.12), (e * .92, 1.22, .34), (0, -.6, 1), e, (.090, .066, .045), 1.05, thorns=0, curl=.7, spread=.28, mat=PALE, nails=GOLD)
    rag(B, (e * .92, 2.35, -.06), (e * 1.06, 1.05, -.18), .34, 5, (0, 0, 1), C1, .012, bone=[j for j, b in enumerate(B.bones) if b['name'] == 'up_' + s][0], seed=3 + e, flare=1.6)
if __name__ == '__main__': make(B, 'first', {PALE: ('#5c5468', '#18121f', '#b4acc4', .55, '#4c3c58', .5), C1: ('#2c2438', '#0a0812', '#7c7094', .5, None, 0), HORN: ('#7c7488', '#2c2438', '#d4cce0', .7, None, 0), C2: ('#c03038', '#c03038', '#ff8080', .9, None, 0), C3: ('#c8641c', '#c8641c', '#ffb070', .9, None, 0), C4: ('#c0a030', '#c0a030', '#fff0a0', .9, None, 0), C5: ('#308c48', '#308c48', '#90e8a0', .9, None, 0), C6: ('#2878b0', '#2878b0', '#90d0ff', .9, None, 0), C7: ('#7040b0', '#7040b0', '#c8a0ff', .9, None, 0), VOID: ('#0a0818', '#030208', '#2c2850', .5, '#241c4c', .8)}, (0, 2.6, .2), 1.4, {PALE: (6.5, .035, 1)}, tips='#d8d0e8')
