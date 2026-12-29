"""The Bell That Walks: a village hid in its own bell tower. Something heard the bell, and put the tower on."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.2, 0)); chest = B.joint('chest', waist, (0, 2.0, 0)); roof = B.joint('head', chest, (0, 3.35, -.55)); bell = B.joint('bell', chest, (0, 4.0, .05)); jaw = B.joint('jaw', bell, (0, 3.35, .15)); R = np.random.default_rng(12); PM = (-1, 1)
W = lambda y: .98 - .085 * y # the tower narrows
# the tower: four walls of old stone, leaning, split by what is inside
row = 0; y = .95
while y < 3.10:
    h = R.uniform(.20, .27); w = W(y)
    for f in range(4):
        n = V(*((0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0))[f]); s = V(n[2], 0, -n[0]); x = -w - (row % 2) * .12
        while x < w:
            l = R.uniform(.26, .42); c = x + l / 2; hole = f == 0 and (c / .56) ** 2 + ((y + h / 2 - 1.72) / .62) ** 2 < 1 or abs(c) < .15 and f != 2 and 2.42 < y + h / 2 < 2.98
            if not hole and abs(c) < w + .05: B.box(s * c + n * (w - .05) + V(.05 * math.sin(y * 2), y + h / 2, 0), (l / 2 + .010, h / 2 + .010, .13 + R.uniform(-.02, .035)) if f % 2 == 0 else (.13 + R.uniform(-.02, .035), h / 2 + .010, l / 2 + .010), tuple(R.normal(0, .035, 3)), rnd=.045, k=.010, mat=STONE, tex=8, bone=waist if y < 1.6 else chest)
            x += l
    y += h; row += 1
B.box((0, 1.85, -.05), (.66, .80, .62), rnd=.1, mat=VOID, tex=0, bone=chest)
for f, n in ((0, V(0, 0, 1)), (1, V(1, 0, 0)), (3, V(-1, 0, 0))): # windows with something looking out
    s = V(n[2], 0, -n[0]); c = n * (W(2.7) - .03) + V(0, 2.70, 0)
    eye(B, c - n * .02, n, .135, lid=FLESH, bone=chest); [B.box(c + s * q * .20 + n * .10, (.05, .34, .05), rnd=.02, mat=WOOD, tex=10, bone=chest) for q in PM]; B.curve([c + s * -.22 + V(0, .30, 0) + n * .10, c + V(0, .44, 0) + n * .14, c + s * .22 + V(0, .30, 0) + n * .10], lambda u: .055, 8, mat=STONE, tex=8, bone=chest)
# the wound in the wall: where it got in, and what it looks out of
z0 = W(1.7) + .02; B.ell((0, 1.72, z0 - .30), (.52, .58, .28), mat=FLESH, tex=1, bone=chest, k=.03); B.ell((0, 1.72, z0 - .02), (.40, .46, .28), op=1, mat=FLESH, tex=1, bone=chest, k=.04)
eye(B, (0, 1.78, z0 - .22), (0, .1, 1), .215, lid=FLESH, bone=chest); [eye(B, (math.sin(a) * .31, 1.74 + math.cos(a) * .36, z0 - .16), (math.sin(a) * .3, 0, 1), .060 + .025 * (i % 2), lid=FLESH, bone=chest) for i, a in enumerate((.7, 1.5, 2.4, 3.6, 4.6, 5.6))]
for i in range(16): a = i / 16 * 2 * math.pi; s, c = math.sin(a), math.cos(a); l = .34 + .18 * (i % 2); p = V(s * .55, 1.72 + c * .61, z0 - .02); B.curve([p, p + V(-s * l * .4, -c * l * .4, .16), p + V(-s * l * .95, -c * l * .95, .10)], horn(.058, .6), 9, mat=BONE if i % 3 else HORN, tex=3, bone=chest)
# the belfry is a mouth: the rail is the lower jaw, the roof is the upper, and the bell is what it speaks with
for f in range(4):
    n = V(*((0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0))[f]); s = V(n[2], 0, -n[0]); B.box(n * .84 + V(0, 3.16, 0), (.98, .09, .14) if f % 2 == 0 else (.14, .09, .98), rnd=.03, mat=STONE, tex=8, bone=chest)
    for i in range(7): x = (i - 3) * .255; l = (.40 + .20 * (i % 2)) * (.45 if abs(i - 3) < 3 else 1); p = s * x + n * .86 + V(0, 3.20, 0); B.curve([p, p + n * .09 + V(0, l * .5, 0), p + V(0, l, 0) - n * .03], horn(.070, .6), 8, mat=BONE, tex=3, bone=chest)
    for i in range(8): x = (i - 3.5) * .27; l = (.40 + .22 * ((i + 1) % 2)) * (.55 if abs(i - 3.5) < 2.6 else 1); p = s * x + n * 1.06 + V(0, 4.32, 0); B.curve([p, p + n * .06 - V(0, l * .5, 0), p - V(0, l, 0) - n * .06], horn(.068, .6), 8, mat=BONE, tex=3, bone=roof)
for sx in PM: # what holds the roof on is not wood any more
    for sz in PM: P = B.curve([(sx * .72, 3.16, sz * .72), (sx * .80, 3.55, sz * .80), (sx * .74, 3.95, sz * .74), (sx * .84, 4.36, sz * .84)], lambda u: .085 + .02 * math.sin(u * 12), 14, mat=FLESH, tex=1, bones=lambda u: chest if u < .5 else roof); spike(B, P[7], (sx, .2, sz), .22, .04, bone=chest)
B.bone = roof; B.box((0, 4.40, 0), (1.14, .07, 1.14), rnd=.03, mat=WOOD, tex=10)
for k in range(9): # scales, that were tiles
    u = k / 9; w = 1.20 * (1 - u) ** 1.35 + .07; y = 4.42 + 1.50 * u; m = max(2, int(w / .125))
    for f in range(4):
        n = V(*((0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0))[f]); s = V(n[2], 0, -n[0]); up = U(V(0, 1.0, 0) - n * (.95 - .55 * u)); X, Y, Z = s, up, np.cross(s, up)
        for i in range(m): x = (i + .5) / m * 2 - 1; B.box(s * x * w + n * w * .97 + V(0, y + R.uniform(-.012, .012), 0), (w / m * .98, .125, .028), axes=[X, Y, Z], rnd=.02, mat=C1, tex=4, k=.008) if R.random() > .06 else spike(B, s * x * w + n * w * .95 + V(0, y, 0), n + V(0, .5, 0), .30, .05)
B.ell((0, 4.40, 0), (.98, .09, .98), k=.02, mat=FLESH, tex=5); B.ell((0, 4.34, -.05), (.30, .06, .26), op=1, k=.05, mat=VOID, tex=0) # and under the tiles it is the roof of a mouth
for i in range(6):
    z = .82 - i * .30
    for e in PM: B.curve([(e * .05, 4.335, z + .04), (e * .42, 4.345, z + .10), (e * .86, 4.36, z - .04)], lambda u: .050 * (1 - u) + .018, 9, mat=FLESH, tex=1, k=.03)
for i in range(9): a = i * 2.399; q = .34 + .07 * (i % 3); B.curve([(math.sin(a) * q, 4.34, math.cos(a) * q), (math.sin(a) * q * .8, 4.27, math.cos(a) * q * .8)], horn(.040, .6), 6, mat=TOOTH, tex=0)
for sx in PM:
    for sz in PM: B.curve([(sx * 1.10, 4.44, sz * 1.10), (sx * 1.50, 4.52, sz * 1.42), (sx * 1.72, 4.86, sz * 1.50), (sx * 1.58, 5.26, sz * 1.36)], horn(.135, .85), 16, mat=HORN, tex=2, k=.03)
B.curve([(0, 5.75, 0), (.03, 6.15, -.04), (-.04, 6.50, .06)], horn(.085, .7), 9, mat=IRON, tex=4); back_spines(B, [(0, 5.7, -.12), (0, 5.0, -.50), (0, 4.5, -1.08)], 5, .5, .06, bone=roof, lean=(0, .5, -1))
# the bell has a face. It was cast with one; it did not use to move
B.bone = bell; P = [(4.13, .12), (4.09, .27), (3.98, .35), (3.80, .405), (3.62, .445), (3.48, .505), (3.38, .565)]; Z = .05; PR = lambda y: float(np.interp(y, [q[0] for q in P][::-1], [q[1] for q in P][::-1]))
[B.tor((0, y, Z), PR(y) - .040, .046, (0, 1, 0), mat=GOLD, tex=4, k=.03) for y in np.arange(3.38, 4.00, .034)]; B.ell((0, 4.02, Z), (.345, .13, .345), mat=GOLD, tex=4, k=.03) # hollow, as a bell is
for y, w in ((3.385, .062), (3.50, .024), (3.56, .016), (3.955, .024), (4.00, .014)): B.tor((0, y, Z), PR(y) + (.0 if w > .05 else .012), w, (0, 1, 0), mat=GOLD, tex=4 if w > .05 else 0, k=.012)
for i in range(22): # letters nobody taught it
    a = i / 22 * 2 * math.pi; q = PR(3.53) + .018; c = V(math.sin(a) * q, 3.53, Z + math.cos(a) * q); d = V(math.cos(a), 0, -math.sin(a))
    if abs(a - 0) > .01: B.fib(c - d * .02 * (i % 3 - 1) + V(0, .018, 0), c + d * .025 * (i % 2 * 2 - 1) - V(0, .020, 0), .011, .008, mat=IRON, tex=0, k=.004)
for a0 in (1.2, 2.5, 3.9, 5.2): # cracked, and lit from inside
    B.curve([(math.sin(a0 + k * .09 * (-1) ** k) * (PR(3.42 + k * .10) + .010), 3.42 + k * .10, Z + math.cos(a0 + k * .09 * (-1) ** k) * (PR(3.42 + k * .10) + .010)) for k in range(6)], lambda u: .018 * (1 - u) + .006, 12, op=1, mat=EYE, tex=0, k=.01)
for i in range(4): # four hands of bronze hold its crown
    a = i * math.pi / 2 + .5; B.curve([(math.sin(a) * .30, 4.02, Z + math.cos(a) * .30), (math.sin(a) * .27, 4.14, Z + math.cos(a) * .27), (math.sin(a) * .05, 4.20, Z + math.cos(a) * .05)], lambda u: .042 - .016 * u, 9, mat=GOLD, tex=4)
B.tor((0, 4.19, Z), .055, .024, (1, 0, 0), mat=IRON, tex=0, k=.01)
f = lambda x, y, o=0.: V(x, y, Z + math.sqrt(max(.01, (PR(y) + o) ** 2 - x * x))) # on its cheek
for e in PM:
    B.ell(f(e * .165, 3.80), (.105, .066, .10), (0, e * .4, e * .42), op=1, k=.02, mat=TAR, tex=0); B.ell(f(e * .160, 3.795, -.05), (.052, .034, .05), (0, 0, e * .35), mat=EYE, tex=0, k=.003)
    B.curve([f(e * .035, 3.79, .02), f(e * .15, 3.865, .035), f(e * .30, 3.94, .015)], lambda u: .040 - .018 * u, 8, mat=GOLD, tex=4, k=.02); B.curve([f(e * .07, 3.72, .012), f(e * .20, 3.70, .02), f(e * .27, 3.60, .012), f(e * .26, 3.47, .01)], lambda u: .026 - .010 * u, 10, mat=GOLD, tex=4, k=.02)
B.curve([f(0, 3.86, .02), f(0, 3.78, .055), f(0, 3.71, .045)], lambda u: .026 + .012 * u, 6, mat=GOLD, tex=4, k=.02)
B.ell(f(0, 3.55, .0), (.215, .105, .15), op=1, k=.02, mat=TAR, tex=0)
for i in range(9): x = (i - 4) * .047; B.curve([f(x, 3.645, .008), f(x, 3.565 - .02 * (i % 2), .03)], horn(.023, .6), 5, mat=TOOTH, tex=0); B.curve([f(x, 3.455, .010), f(x, 3.525 + .02 * (i % 2), .03)], horn(.022, .6), 5, mat=TOOTH, tex=0)
B.bone = jaw; B.curve([(0, 3.66, .05), (.02, 3.54, .15), (-.02, 3.53, .30), (.02, 3.59, .56), (.05, 3.68, .86), (.02, 3.50, 1.14), (.04, 3.18, 1.22)], lambda u: .100 * (1 - u) ** .5 + .018, 20, mat=FLESH, tex=5, k=.02)
# what wears it
B.bone = waist; B.ell((0, 1.05, 0), (.88, .42, .86), k=.12, mat=SKIN)
for i in range(18): a = i * 2.4; r = .55 + .30 * ((i * 3) % 5) / 5; B.curve([(math.sin(a) * r, 1.0, math.cos(a) * r), (math.sin(a) * r * 1.1, .62, math.cos(a) * r * 1.1), (math.sin(a) * r * .8 + .06, .30 - .14 * (i % 2), math.cos(a) * r * .9)], lambda u: .060 * (1 - u) + .008, 9, mat=FLESH, tex=5)
for e, s in ((-1, 'r'), (1, 'l')):
    z = .22 if e < 0 else 0; arm(B, s, waist, (e * .82, 1.28, .52), (e * 1.52, 1.72, .72 + z * .4), (e * 1.34, .42, 1.30 + z), (e * .02, -.12, 1), e, (.26, .20, .14), 1.65, thorns=3, curl=.7, spread=.34)
    for i, (x, zz, h) in enumerate(((1.70, .38, 1.85), (1.82, -.42, 2.05), (1.45, -1.20, 1.75))):
        K = [(e * .66, 1.12, zz * .55), (e * x * .72, h, zz * .95), (e * x * 1.02, h * .60, zz * 1.25), (e * x * 1.08, .02, zz * 1.42)]; th = B.joint(f'th_{i}{s}', waist, K[0]); sn = B.joint(f'sh_{i}{s}', th, K[1]); ft = B.joint(f'ft_{i}{s}', sn, K[3]); limb(B, K, (.19, .135, .095, .03), [th, sn, sn], thorns=2, n=5); spike(B, K[1], (e * .3, 1, 0), .50, .075, bone=th); eye(B, lerp(V(*K[0]), V(*K[1]), .6) + V(0, .02, .15), (e * .4, .2, 1), .055, bone=th)
for i in range(7): a = (i - 3) / 3 * 1.1; p = V(math.sin(a) * W(3) * 1.0, 1.05, math.cos(a) * W(3) * 1.02); B.curve([p, p + V(math.sin(a) * .22, .12, math.cos(a) * .24), p + V(math.sin(a) * .20, .46, math.cos(a) * .20)], horn(.075, .7), 9, mat=HORN, tex=2, bone=waist)
if __name__ == '__main__': make(B, 'belfry', {STONE: ('#38363e', '#0c0a10', '#84808c', .2, '#1c2420', .7), C1: ('#262a3a', '#08080e', '#6c7490', .7, '#1c2a24', .6), SKIN: ('#17131f', '#040308', '#5a5074', .6, None, 0), GOLD: ('#6c4c22', '#1c0f04', '#dcb468', .95, '#1c3028', .75)}, (0, 1.75, 1.0), 1.7, {SKIN: (4.4, .055, 1), STONE: (3, .02, .8)})
