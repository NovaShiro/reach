"""The Prisoner: a starved giant in chains. Its breast has been opened like a door, and the drowned light it was locked up for burns inside."""
from sculpt import *
B = Body(); L_ = np.linalg.norm
root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.15, -.28)); chest = B.joint('chest', waist, (0, 1.75, -.25)); neck = B.joint('neck', chest, (0, 3.02, .22)); head = B.joint('head', neck, (0, 3.22, .66)); jaw = B.joint('jaw', head, (0, 3.12, .72))
ARM = {}
for e, s in ((-1, 'r'), (1, 'l')):
    sh, el, wr = V(e * .84, 2.86, .05), V(e * 1.50, 2.02, -.10), V(e * 1.42, 1.20, .82)
    u = B.joint('up_' + s, chest, sh); f = B.joint('fo_' + s, u, el); h = B.joint('ha_' + s, f, wr); fs = []
    for i in range(5): b = wr + V(e * (-.17 + .085 * i), -.10, .22) if i < 4 else wr + V(-e * .16, -.02, .02); a = B.joint(f'f{i}_{s}', h, b); fs.append((b, a))
    bs, be, bw = V(e * .46, 3.02, -.36), V(e * 1.22, 3.30, -.62), V(e * 1.12, 4.18, -.30); bu = B.joint('bu_' + s, chest, bs); bf = B.joint('bf_' + s, bu, be); bh = B.joint('bh_' + s, bf, bw); ARM[e] = (sh, el, wr, u, f, h, fs, bs, be, bw, bu, bf, bh)

# ---- out of the water: a trunk of drowned roots, and the hands of those who tried to follow it
B.bone = root
for i in range(19):
    a = i / 19 * 2 * math.pi + .1 * math.sin(i * 5); r1 = .85 + .55 * abs(math.sin(i * 2.3)); c, s_ = math.sin(a), math.cos(a) * .72; w = .3 * math.sin(i * 3.1)
    B.curve([(c * .10, 1.42, -.30 + s_ * .10), (c * .30, .92, -.26 + s_ * .30), (c * .52 + w * .3, .42, -.22 + s_ * .55), (c * r1 + w * s_, .13, -.18 + s_ * r1), (c * (r1 + .52) + w * 1.4 * s_, .02 + .10 * (i % 3 == 0), -.18 + s_ * (r1 + .5) - w * c)], lambda u: .105 * (1 - u) ** .8 + .018, 16, k=.03, tex=5, mat=TAR)
B.fib((0, .52, -.24), (0, 1.35, -.28), .40, .24, 0, k=.12, mat=TAR, tex=5)
for i, (a, hgt, t) in enumerate(((-.9, .72, .2), (.35, .60, -.2), (1.35, .86, -.35), (-1.9, .66, .3), (2.4, .9, .1))):
    c, s_ = math.sin(a), math.cos(a); p = V(c * .78, .02, -.12 + s_ * .66); w = V(c * .62, hgt * .72, -.14 + s_ * .54); n = V(c, 0, s_); side = V(s_, 0, -c)
    B.curve([p, p * .5 + w * .5 + n * .10 + side * t * .4, w], lambda u: .062 - .024 * u, 6, k=.02, mat=SKIN, tex=1); B.ell(w + V(0, .06, 0) - n * .02, (.060, .070, .040), (0, a, 0), mat=SKIN)
    for j in range(5):
        q = (j - 2) * .27; d = side * math.sin(q) + V(0, math.cos(q), 0) - n * .1; b = w + V(0, .07, 0) + d * .045; B.curve([b, b + d * .10 + n * .02, b + d * .19 - n * .07], lambda u: .019 * (1 - u) ** .5 + .006, 5, k=.012, mat=SKIN, tex=3)

# ---- trunk
B.bone = waist
B.fib((0, 1.12, -.30), (0, 1.62, -.26), .25, .21, 0, k=.10); B.fib((0, 1.02, -.52), (0, 1.75, -.50), .07, .08, k=.05, mat=BONE, tex=3)
for e in (-1, 1):
    for i in range(4): y = 1.12 + i * .155; B.ell((e * (.088 + .012 * i), y, -.045 + .025 * i), (.092, .082, .075), (.1, e * .3, 0), k=.018)
    for i in range(4): y = 1.12 + i * .16; B.fib((e * .19, y - .06, -.07 + .02 * i), (e * (.34 + .03 * i), y + .16, -.24), .050, .056, .02, k=.018)
    B.fib((e * .24, .98, -.18), (e * .36, 1.52, -.30), .10, .09, .03, k=.03)
B.bone = chest
B.ell((0, 2.42, -.10), (.60, .74, .46), (-.18, 0, 0), k=.12); B.fib((-.60, 2.88, -.02), (.60, 2.88, -.02), .22, .22, .07, k=.14)
for e in (-1, 1):
    B.fib((e * .13, 2.60, .34), (e * .72, 2.80, .20), .13, .15, .06, n=(0, .2, 1), f=.62, k=.03)          # breast, in three bands
    B.fib((e * .14, 2.76, .32), (e * .74, 2.90, .14), .08, .11, .03, n=(0, .2, 1), f=.7, k=.02); B.fib((e * .22, 2.46, .37), (e * .74, 2.72, .20), .08, .10, .03, n=(0, .2, 1), f=.65, k=.02)
    B.fib((e * .10, 3.12, .14), (e * .82, 3.00, .02), .052, .060, k=.02, mat=SKIN)                           # collarbone
    for i in range(4): B.fib((e * .16, 3.26 - .02 * i, .08 - .11 * i), (e * (.80 - .10 * i), 2.98 - .05 * i, -.02 - .12 * i), .085, .10, .04, k=.022)  # shoulders to neck
    for i in range(3): B.fib((e * (.30 + .06 * i), 1.62 + .10 * i, -.32 + .03 * i), (e * (.70 - .02 * i), 2.62, -.18 - .10 * i), .055, .13, .05, k=.022)   # the great back muscles
    for i in range(6): y = 2.50 - i * .145; B.fib((e * (.44 - .018 * i), y - .13, .29 - .03 * i), (e * (.60 - .022 * i), y + .02, .02), .040, .062, .018, k=.016)  # fingers of muscle over the ribs
    for i in range(3): B.fib((e * .10, 2.05 + .33 * i, -.50), (e * .52, 2.30 + .24 * i, -.40), .07, .09, .03, k=.02)
for i in range(11):  # the backbone breaks through
    u = i / 10; p = V(0, 1.72 + 1.42 * u, -.53 + .10 * math.sin(u * 3) + .30 * u * u); B.ell(p, (.060, .055, .070), k=.02, mat=BONE, tex=3)
    n = V(0, .30 + .5 * u, -1); n /= L_(n); l = .22 + .42 * math.sin(math.pi * min(1, u * .8 + .18)); B.curve([p, p + n * l * .5 + V(0, .02, 0), p + n * l + V(0, .10 + .12 * u, 0)], horn(.056), 9, k=.02, mat=HORN, tex=2)
    if i % 2: [B.curve([p + V(e * .05, 0, 0), p + n * l * .35 + V(e * .16, .05, 0), p + n * l * .6 + V(e * .24, .16, 0)], horn(.034), 7, k=.02, mat=HORN, tex=2) for e in (-1, 1)]
# the door in its breast
B.ell((0, 2.27, .40), (.315, .60, .40), (-.12, 0, 0), k=.035, op=1, mat=FLESH, tex=1); B.ell((0, 2.30, .10), (.34, .56, .30), k=.03, op=1, mat=FLESH, tex=1)
B.ell((0, 2.30, .06), (.215, .42, .18), k=.02, mat=GLOW, tex=0)
for i in range(7): a = i * .9; B.curve([(math.sin(a) * .28, 2.30 + math.cos(a) * .50, .02), (math.sin(a + .5) * .20, 2.30 + math.cos(a + .4) * .34, .22), (math.sin(a + 1.2) * .16, 2.30 + math.cos(a + 1.1) * .22, .25)], lambda u: .030 - .018 * u, 8, k=.02, mat=FLESH, tex=5)
for e in (-1, 1):
    for i in range(7):
        u = i / 6; y = 2.80 - u * 1.02; w = .335 + .06 * math.sin(math.pi * u); o_ = .10 * math.sin(i * 2.1 + e); l = .30 - .05 * abs(u - .5)
        B.curve([(e * (w + .14), y + .10, .14 - .04 * u), (e * (w + .06), y + .05, .38 - .05 * u), (e * (w - .06 + .03 * o_), y - .02, .56 - .05 * u), (e * (w - l + .10 * o_), y - .10, .60 - .05 * u + o_ * .4)], lambda q: .044 * (1 - q) ** .55 + .007, 11, k=.018, mat=BONE, tex=3)
# iron driven into it
for e, y, z, dx in ((-1, 3.16, -.10, .30), (1, 3.10, -.22, .42), (-1, 2.60, -.40, .5), (1, 2.05, -.05, .55)):
    p = V(e * .45, y - .1, z); q = p + V(e * dx, .46 if y > 3 else .05, -.22); B.fib(p, q, .030, .030, k=.006, mat=IRON, tex=4); B.tor(q + V(e * .04, .04, -.02), .062, .020, (0, .4, 1))
B.bone = neck
B.fib((0, 3.00, .12), (0, 3.22, .56), .20, .155, .02, k=.08)
for e in (-1, 1):
    B.fib((e * .16, 3.02, .26), (e * .12, 3.24, .62), .050, .045, .01, k=.016); B.fib((e * .06, 2.98, .32), (e * .05, 3.12, .62), .040, .036, k=.014); B.fib((e * .20, 3.12, .06), (e * .13, 3.34, .52), .070, .06, .02, k=.02)
B.tor((0, 3.05, .24), .295, .048, (0, .80, .55), 1.5); B.tor((0, 3.05, .24), .345, .018, (0, .80, .55), 1.0)
for i in range(9):
    a = i / 9 * 2 * math.pi; x, y = V(1, 0, 0), V(0, -.567, .824); d = x * math.sin(a) + y * math.cos(a); p = V(0, 3.05, .24) + d * .33; B.fib(p, p + d * .15, .030, .006, k=.006, mat=IRON, tex=4)

# ---- the head: a long demon skull with skin dried onto it
B.bone = head; hc = V(0, 3.36, .80)
B.ell(hc + V(0, .06, -.06), (.200, .185, .27), (-.12, 0, 0), k=.05, tex=3, mat=BONE); B.fib(hc + V(0, .00, .10), hc + V(0, -.10, .44), .145, .082, 0, n=(0, 1, 0), f=.85, k=.07, tex=3, mat=BONE)
for e in (-1, 1):
    B.fib(hc + V(e * .022, .070, .30), hc + V(e * .205, .150, .05), .024, .040, .012, k=.018, mat=BONE, tex=3)       # brow, drawn down in anger
    B.fib(hc + V(e * .030, .125, .21), hc + V(e * .150, .215, .00), .018, .030, .008, k=.018, mat=BONE, tex=3)
    for i in range(4): u = i / 3; p = hc + lerp(V(e * .07, .100, .26), V(e * .215, .170, .02), u); B.curve([p, p + V(e * .035, .05, .02), p + V(e * .075, .125 + .04 * u, -.03)], horn(.021, .7, .003), 6, k=.014, mat=HORN, tex=2)
    B.curve([hc + V(e * .05, .16, .16), hc + V(e * .10, .10, .235), hc + V(e * .13, -.03, .23), hc + V(e * .115, -.10, .28)], lambda u: .010, 9, k=.01, op=1, mat=TAR, tex=0)
    B.fib(hc + V(e * .205, -.035, .06), hc + V(e * .080, -.095, .34), .044, .030, .01, k=.022, mat=BONE, tex=3)     # cheek
    B.fib(hc + V(e * .20, -.02, .04), hc + V(e * .22, .06, -.18), .046, .05, k=.03, mat=BONE, tex=3)
    B.ell(hc + V(e * .118, .035, .200), (.066, .042, .085), (0, e * .5, e * .45), k=.012, op=1, mat=TAR, tex=0); B.ell(hc + V(e * .176, .075, .035), (.048, .028, .048), (0, e * 1.1, e * .5), k=.010, op=1, mat=TAR, tex=0)
    B.ell(hc + V(e * .034, -.045, .485), (.016, .032, .03), (0, 0, e * .5), k=.008, op=1, mat=TAR, tex=0)
    B.ell(hc + V(e * .112, .030, .185), (.040, .021, .042), (0, e * .5, e * .45), k=.004, mat=GLOW, tex=0); B.ell(hc + V(e * .176, .075, .028), (.026, .013, .030), (0, e * 1.1, e * .5), k=.004, mat=GLOW, tex=0)
    for i in range(7):
        u = i / 6; l = (.16, .085, .11, .07, .10, .06, .07)[i]; p = hc + V(e * (.046 + .100 * u ** .8), -.135 + .035 * u, .475 - .36 * u); B.curve([p, p + V(e * .012, -l * .55, .018), p + V(-e * .004, -l, -.006)], horn(.021 if l > .09 else .016, .7, .003), 5, k=.006, mat=TOOTH, tex=0)
    # great horns: back, out, and round to point at whoever stands before it
    B.curve([hc + V(e * .13, .15, -.02), hc + V(e * .36, .40, -.22), hc + V(e * .66, .52, -.16), hc + V(e * .80, .44, .16), hc + V(e * .66, .40, .50), hc + V(e * .50, .52, .70)], horn(.118, .95, .004), 30, k=.03, mat=HORN, tex=2, f=.72, n=(0, 1, .2))
    B.curve([hc + V(e * .08, .20, -.10), hc + V(e * .17, .46, -.30), hc + V(e * .22, .78, -.40), hc + V(e * .16, 1.04, -.30)], horn(.068, .9, .004), 18, k=.03, mat=HORN, tex=2)
    B.curve([hc + V(e * .19, -.03, -.08), hc + V(e * .34, -.03, -.20), hc + V(e * .46, .05, -.24)], horn(.042, .7), 9, k=.02, mat=HORN, tex=2); B.curve([hc + V(e * .19, -.09, .02), hc + V(e * .29, -.15, -.05), hc + V(e * .37, -.14, -.09)], horn(.030, .7), 7, k=.02, mat=HORN, tex=2)
B.curve([hc + V(.01, .24, -.10), hc + V(-.02, .20, .10), hc + V(.015, .13, .24), hc + V(-.005, .07, .33)], lambda u: .013, 9, k=.012, op=1, mat=TAR, tex=0)
B.ell(hc + V(0, -.13, .22), (.10, .045, .24), k=.02, op=1, mat=FLESH, tex=0)
for i in range(4): B.curve([hc + V(0, .20 - .02 * i, .10 - .12 * i), hc + V(0, .30, .06 - .13 * i), hc + V(0, .37 - .03 * i, -.02 - .14 * i)], horn(.030, .7), 6, k=.02, mat=HORN, tex=2)
B.bone = jaw; j0 = hc + V(0, -.20, .04)
for e in (-1, 1):
    B.curve([hc + V(e * .185, -.06, .00), j0 + V(e * .185, -.07, .06), j0 + V(e * .125, -.17, .28), j0 + V(e * .035, -.215, .46)], lambda u: .050 - .012 * u, 11, k=.02, mat=BONE, tex=3)
    for i in range(6):
        u = i / 5; l = (.15, .07, .10, .06, .08, .05)[i]; p = j0 + V(e * (.040 + .110 * u), -.185 + .075 * u, .445 - .30 * u); B.curve([p, p + V(e * .012, l * .55, .014), p + V(0, l, 0)], horn(.019, .7, .003), 5, k=.006, mat=TOOTH, tex=0)
    for i in range(3): p = j0 + V(e * (.17 - .04 * i), -.10 - .035 * i, .10 + .12 * i); B.curve([p, p + V(e * .05, -.09, -.02), p + V(e * .06, -.18 + .02 * i, -.09)], horn(.026, .7), 6, k=.016, mat=HORN, tex=2)
    B.fib(hc + V(e * .15, -.05, .02), j0 + V(e * .14, -.12, .14), .020, .018, -.006, k=.02, mat=FLESH, tex=1)
B.fib(j0 + V(0, -.13, .08), j0 + V(0, -.18, .40), .085, .050, n=(0, 1, 0), f=.35, k=.03, mat=FLESH, tex=0)
B.curve([j0 + V(0, -.09, .08), j0 + V(0, -.09, .30), j0 + V(.02, -.12, .50), j0 + V(.05, -.27, .62), j0 + V(.02, -.38, .60)], lambda u: .040 * (1 - u) ** .5 + .007, 14, k=.02, mat=FLESH, tex=5)
B.curve([j0 + V(0, -.22, .44), j0 + V(0, -.32, .46), j0 + V(0, -.44, .38)], horn(.036, .7), 8, k=.02, mat=HORN, tex=2)

P0 = V(0, 3.20, .58)
for r in B.p:
    if int(r[17]) in (head, jaw):
        q = 1.24; r[1:4] = P0 + (r[1:4] - P0) * q
        if r[0] == 0: r[4:7] = P0 + (r[4:7] - P0) * q; r[7:10] *= q; r[19:21] *= q
        else: r[4:7] *= q
        r[14] *= q
for j in (head, jaw): B.bones[j]['at'] = [float(x) for x in P0 + (V(*B.bones[j]['at']) - P0) * 1.24]

# ---- arms
def hand(e, w, bone, fs, size=1.0, reach=1.0):
    B.bone = bone; B.ell(w + V(-e * .02, -.06, .10), (.150, .066, .155), (.35, 0, 0), k=.05)
    for i, (b, jn) in enumerate(fs):
        d = V((i - 1.6) * .20 * e, -.18, 1) if i < 4 else V(-e * .85, -.35, .75); d /= L_(d); l = (.88, 1.0, .96, .84, .74)[i] * reach
        if i < 4: B.fib(w + V(e * (-.10 + .062 * i), .0, .0), b, .036, .040, .008, k=.018, bone=bone)     # sinews over the back of the hand
        k1, k2, k3 = b + d * .22 * l + V(0, .11, 0), b + d * .43 * l + V(0, .035, 0), b + d * .52 * l + V(0, -.06, 0)
        B.fib(b, k1, .046, .038, .006, k=.02, bone=jn); B.ell(b, (.050,) * 3, k=.016, bone=jn); B.fib(k1, k2, .040, .034, .005, k=.012, bone=jn); B.ell(k1 + V(0, .012, 0), (.050,) * 3, k=.014, bone=jn, mat=BONE, tex=3); B.fib(k2, k3, .036, .032, k=.012, bone=jn)
        B.curve([k2 * .4 + k3 * .6, k3 + d * .15 * l + V(0, -.05, 0), k3 + d * .27 * l + V(0, -.17, 0), k3 + d * .29 * l + V(0, -.33, 0)], horn(.047, .6, .003), 11, k=.012, mat=HORN, tex=7, f=.8, n=(1, 0, 0), bone=jn)
for e in (-1, 1):
    sh, el, wr, u, f, h, fs, bs, be, bw, bu, bf, bh = ARM[e]; ax = (el - sh) / L_(el - sh); fx = (wr - el) / L_(wr - el)
    B.bone = u
    for i, (o, r) in enumerate((((.02, .06, .15), .125), ((e * .14, .06, .02), .135), ((.02, .07, -.15), .12))): B.fib(sh + V(*o) + V(-e * .10, .08, 0), sh + ax * .46 + V(*o) * .22, r * .8, r * .42, .05, k=.022)          # shoulder in three
    B.fib(sh, el, .13, .10, k=.05); B.fib(sh + ax * .22 + V(0, 0, .10), el + V(0, .02, .05), .075, .045, .062, k=.022); B.fib(sh + ax * .30 + V(-e * .06, -.02, .06), el + V(-e * .05, .03, .03), .06, .04, .05, k=.018)
    B.fib(sh + ax * .16 + V(e * .03, 0, -.12), el + V(e * .01, .0, -.09), .08, .05, .065, k=.022); B.fib(sh + ax * .3 + V(e * .09, 0, -.03), el + V(e * .06, .02, -.03), .05, .035, .045, k=.018)
    for i in range(4): p = sh + V(e * (-.10 + .10 * i), .16 - .015 * i, -.02 - .02 * i); q = V(e * (.16 + .10 * i), .42 - .06 * i, -.10); B.curve([p, p + q * .55 + V(0, .04, 0), p + q * (1.15 - .1 * i) + V(0, .10, -.08)], horn(.064 - .006 * i, .65), 10, k=.022, mat=HORN, tex=2)
    B.bone = f; B.ell(el, (.105, .105, .105), k=.03, mat=BONE, tex=3); B.curve([el + V(0, 0, -.05), el + V(e * .06, .02, -.24), el + V(e * .04, .14, -.42)], horn(.062, .65), 10, k=.02, mat=HORN, tex=2)
    B.fib(el, wr, .10, .078, k=.04)
    for i in range(5): a = i / 5 * 2 * math.pi + .4; o = V(math.cos(a) * e, .5 * math.sin(a), .6 * math.sin(a)); B.fib(el + o * .062, wr + o * .034 - fx * .06, .055, .026, .042, k=.018)
    for i in range(3): p = lerp(el, wr, .25 + .2 * i) + V(e * .10, .06, -.02); B.curve([p, p + V(e * .08, .07, -.06), p + V(e * .12, .20, -.15)], horn(.036, .7), 7, k=.018, mat=HORN, tex=2)
    c = lerp(el, wr, .80); B.tor(c, .150, .040, fx, 2.6); B.tor(c - fx * .10, .158, .022, fx); B.tor(c + fx * .10, .158, .022, fx); B.tor(c + V(e * .02, -.20, 0), .060, .022, (1, 0, 0))
    for i in range(6): a = i / 6 * 2 * math.pi; y = np.cross(fx, V(1, 0, 0)); y /= L_(y); x = np.cross(y, fx); d = x * math.cos(a) + y * math.sin(a); B.fib(c + d * .15, c + d * .225, .026, .015, k=.005, mat=IRON, tex=4)
    hand(e, wr, h, fs)
    # the second pair: hung from the ceiling so long ago that little is left on the bone
    B.bone = bu; bx = (be - bs) / L_(be - bs); B.fib(bs, be, .070, .050, k=.04); B.fib(bs + V(0, .03, .04), be + V(0, 0, .02), .05, .026, .030, k=.018); B.fib(bs + V(0, -.05, -.02), be + V(0, -.02, 0), .05, .024, .026, k=.018)
    B.bone = bf; B.ell(be, (.068, .068, .068), k=.02, mat=BONE, tex=3); B.fib(be + V(e * .022, 0, 0), bw, .038, .030, .010, k=.014); B.fib(be - V(e * .026, 0, -.01), bw, .032, .026, .008, k=.010, mat=BONE, tex=3); B.curve([be, be + V(e * .10, -.06, -.12), be + V(e * .16, -.03, -.28)], horn(.040, .7), 7, k=.018, mat=HORN, tex=2)
    B.bone = bh; B.tor(bw - V(0, .05, 0), .080, .026, (0, 1, 0), 2.2); B.tor(bw + V(0, .09, -.04), .055, .019, (1, 0, 0)); B.ell(bw + V(0, .02, .07), (.066, .040, .075), (.6, 0, 0), k=.03)
    for i in range(5):
        d = V((i - 2) * .24, -.15 - .1 * (i % 2), 1); d /= L_(d); b = bw + V((i - 2) * .030, .0, .12); m1 = b + d * .13 + V(0, .03, 0); m2 = m1 + V(d[0] * .06, -.13, .07); m3 = m2 + V(0, -.13, -.01)
        B.fib(b, m1, .022, .019, k=.012, tex=3); B.fib(m1, m2, .021, .016, k=.010, tex=3, mat=BONE); B.curve([m2, m3, m3 + V(0, -.12, -.05)], horn(.019, .6, .003), 6, k=.008, mat=HORN, tex=7)

# ---- paint
def paint(v, n, ao, mat, P):
    m = mat[:, 0]; near, wide, edge = ao.T; big = nmap(v, 2.1, 3, 3.)[:, None]; fine = nmap(v, 17., 3, 8.)[:, None]; col = np.zeros((len(v), 3)); ex = np.zeros((len(v), 3))
    # the drowned light seen through the skin: strongest round the open breast
    c = V(0, 2.28, .30); r = np.linalg.norm((v - c) * V(1, .72, .9), axis=1); vein = cmap(v, 5.2, .55); arm = np.clip(np.abs(v[:, 0]) - .7, 0, 9)
    P_ = {SKIN: ('#262636', '#0b0a14', '#6d6c86'), BONE: ('#8f8372', '#2c1e20', '#d8ccb4'), HORN: ('#1d171c', '#070508', '#6b5c58'), IRON: ('#4a4448', '#141014', '#a49a94'), FLESH: ('#4c0c16', '#1c0408', '#b8444a'), TAR: ('#12121e', '#040409', '#4a5072'), TOOTH: ('#cfc2a4', '#5c4030', '#fff6e0'), GLOW: ('#bfe2ff', '#5a9cff', '#ffffff')}
    for k, (a, b, t) in P_.items():
        q = m == k; a, b, t = hexc(a), hexc(b), hexc(t); x = np.clip(edge[q] * -1, -1, 1)[:, None]; o = (near[q] * .75 + wide[q] * .25)[:, None]
        w = a * (1 + .22 * big[q] + .10 * fine[q]); deep = smooth(1 - o, .18, .75); w = w * (1 - deep) + b * deep; hi = smooth(-x, .055, .26) * smooth(o, .55, .95); col[q] = w * (1 - hi * .72) + t * hi * .72
    s = m == SKIN; raw = (smooth(big[:, 0] + .5 * fine[:, 0], .18, .5) * smooth(1.25 - r, 0, .6) * .8)[:, None]; col[s] = (col * (1 - raw) + hexc('#4c1822') * raw)[s]
    h_ = m == HORN; tip = smooth(mat_len(mat, P, v), .35, 1.)[:, None]; col[h_] = (col * (1 - tip * .55) + hexc('#8f7a68') * tip * .55)[h_]
    b_ = m == BONE; stain = smooth(nmap(v, 5., 4, 21.), .02, .5)[:, None] * .7; col[b_] = (col * (1 - stain) + hexc('#4a2c26') * stain)[b_]
    i_ = m == IRON; rust = smooth(nmap(v, 7., 4, 31.), .0, .4)[:, None] * .75; col[i_] = (col * (1 - rust) + hexc('#5c2c1a') * rust)[i_]
    ex[:, 0] = np.where(m == GLOW, 1, 0); live = np.where((m == SKIN) | (m == TAR), 1, 0) * smooth(vein, .075, .02) * smooth(1.15 - r, 0, .75); ex[:, 0] = np.maximum(ex[:, 0], live * .95)
    ex[:, 1] = np.select([m == SKIN, m == TAR, m == IRON, m == HORN, m == FLESH, m == TOOTH], [.55, .9, .75, .6, .9, .6], .25)
    ex[:, 2] = np.where(m == TAR, smooth(.9 - v[:, 1], 0, .8), 0) * smooth(np.hypot(v[:, 0], v[:, 2]), .5, 1.5)
    return col, ex
def mat_len(mat, P, v):
    r = P[mat[:, 1]]; return np.clip(1 - (r[:, 7] / .06), 0, 1)
if __name__ == '__main__': build(B, 'prisoner', paint, float(sys.argv[1]) if len(sys.argv) > 1 else .0125)
