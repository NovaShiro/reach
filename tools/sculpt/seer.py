"""The Seer: it has watched everything at once for so long that there was no room left for a face."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.0, -.55)); chest = B.joint('chest', waist, (0, 1.95, -.30)); neck = B.joint('neck', chest, (0, 2.75, -.12)); head = B.joint('head', neck, (0, 3.05, .15)); jaw = B.joint('jaw', head, (0, 2.92, .25)); hal = B.joint('halo', chest, (0, 3.2, -.55)); TA = []
for i, q in enumerate(((.9, .3, -.9), (1.1, .25, .5), (.2, .2, .95))): TA.append(B.joint(f'ta{i}', TA[-1] if TA else root, q))
BP = [(-1.35, .16, 1.05), (-.55, .15, 1.22), (.55, .20, 1.02), (1.12, .28, .15), (.75, .34, -.85), (-.25, .40, -1.12), (-.72, .58, -.45), (-.25, .85, .05), (.10, 1.10, -.40), (0, 1.60, -.42), (0, 2.15, -.24), (0, 2.75, -.12)]; P = spline(BP, 90); rad = lambda u: min(.38, .05 + u * 1.25) - .14 * smooth(u, .82, 1.0); bn = lambda u: TA[2] if u < .16 else TA[1] if u < .28 else TA[0] if u < .40 else root if u < .62 else waist if u < .82 else chest
for i in range(90): u = i / 90; B.fib(P[i], P[i + 1], float(rad(u)), float(rad(u + .011)), k=.03, bone=bn(u), mat=SKIN, tex=11)
for i in range(4, 88, 3): # belly plates and the eyes that open between the scales
    u = i / 90; t = U(P[i + 1] - P[i - 1]); x, y, z = basis(t); r = float(rad(u)); c = P[i]
    if u > .66: f = U(V(0, 0, 1) - t * t[2]); X = np.cross(f, t); [B.curve([c + X * e * r * .75 + f * r * .55, c + f * r * 1.05 - t * .05, c - f * 0 + f * r * 1.06 - t * .07], lambda q: .040, 5, mat=BONE, tex=3, bone=bn(u), k=.015) for e in (-1, 1)]
    if u < .78: o = U(V(0, 1, 0) * (.2 + .3 * (i % 2)) + U(V(c[0], 0, c[2] + .25)) * 1.0); o = U(o - t * (o @ t)); eye(B, c + o * r * .93, o, (.085, .058, .105, .07)[i // 3 % 4] * min(1, u * 5), bone=bn(u))
    if u > .10 and i % 6 == 4: o = V(0, 1, 0) if u < .6 else V(0, .4, -1); o = U(o - t * (o @ t)); spike(B, c + o * r * .8, o - t * .5, .30 + .25 * u, .055, bone=bn(u))
B.bone = chest; B.ell((0, 2.34, -.22), (.52, .46, .32), k=.10, mat=SKIN, tex=1)
for e in (-1, 1):
    for i in range(4): B.fib((e * .08, 2.42 + .07 * i, .08 - .03 * i), (e * .50, 2.50 + .05 * i, -.12), .05, .075, .03, k=.02)
ribs(B, (0, 2.12, -.18), 5, .30, .50, .32, r=.030, gap=.22, bone=chest)
eye(B, (0, 2.50, .10), (0, .1, 1), .155, bone=chest)
# the hood: a cobra's, stretched on bone, full of old stars, with an eye at the end of every finger
B.bone = neck; B.fib((0, 2.70, -.15), (0, 3.02, .10), .20, .16, k=.08); HP = []
for i in range(13):
    a = (i - 6) / 6 * 2.05; s, c = math.sin(a), math.cos(a); l = 1.02 + .16 * math.cos(a * 3); o = V(0, 2.85, -.05); tip = V(s * l * 1.02, 2.90 + c * l * 1.02, -.32 + .10 * abs(s)); HP.append(B.curve([o + V(s * .1, c * .1, 0), lerp(o, tip, .55) + V(0, 0, -.16), tip], lambda u: .042 - .018 * u, 12, mat=SKIN, tex=1)); spike(B, tip, (s, c, .35), .24, .036); eye(B, tip + V(-s * .10, -c * .10, .07), (s * .25, c * .1, 1), .062, bone=neck)
for i in range(12):
    for k in range(1, 12): m = [lerp(HP[i][q], HP[i + 1][q], .5) - V(0, 0, .03) - (V(0, 2.9, 0) - V(0, 0, 0) - HP[i][q] * V(0, 1, 0)) * 0 for q in (k, min(12, k + 1))]; B.quad(HP[i][k], HP[i][min(12, k + 1)], m[1] * (1 if k < 11 else 1), m[0], th=.012, mat=VOID, tex=0, k=.01); B.quad(m[0], m[1], HP[i + 1][min(12, k + 1)], HP[i + 1][k], th=.012, mat=VOID, tex=0, k=.01)
# where the face was: one eye, and a mouth that hangs from it
B.bone = head; hc = V(0, 3.12, .22); B.ell(hc, (.25, .28, .27), k=.06, mat=BONE, tex=3); eye(B, hc + V(0, .055, .17), (0, -.05, 1), .150, lid=FLESH, bone=head)
for i in range(16): a = i / 16 * 2 * math.pi; s, c = math.sin(a), math.cos(a); p = hc + V(s * .185, .055 + c * .185, .20); spike(B, p, (s * .8, c * .8, .8), .10 + .06 * (i % 2), .022, mat=BONE, tex=0, seg=5)
for e in (-1, 1):
    B.curve([hc + V(e * .03, .24, .14), hc + V(e * .20, .25, .08), hc + V(e * .42, .42, -.10), hc + V(e * .52, .72, -.06), hc + V(e * .42, .98, .10)], horn(.078, .85), 18, mat=HORN, tex=2); B.curve([hc + V(e * .22, -.02, .02), hc + V(e * .46, -.04, -.06), hc + V(e * .62, .08, .06)], horn(.055, .8), 10, mat=HORN, tex=2)
    for i in range(3): eye(B, hc + V(e * (.17 + .03 * i), .19 - .10 * i, .155 - .06 * i), (e * .8, .4 - .3 * i, .8), .040, bone=head)
    for i in range(6): x = .022 + .034 * i; l = (.20, .13, .17, .10, .12, .08)[i]; B.curve([hc + V(e * x, -.14 + .010 * i, .24 - .018 * i), hc + V(e * x * 1.05, -.14 - l * .6, .27 - .018 * i), hc + V(e * x, -.14 - l, .24 - .018 * i)], horn(.019, .7), 5, mat=TOOTH, tex=0)
B.bone = jaw
for e in (-1, 1):
    B.curve([hc + V(e * .21, -.10, .02), hc + V(e * .22, -.38, .10), hc + V(e * .13, -.56, .24), hc + V(e * .02, -.62, .30)], lambda u: .042, 10, mat=BONE, tex=3)
    for i in range(6): x = .022 + .034 * i; l = (.15, .10, .16, .10, .12, .08)[i]; B.curve([hc + V(e * x, -.60 + .035 * i, .30 - .022 * i), hc + V(e * x, -.60 + .035 * i + l, .31 - .022 * i)], horn(.018, .7), 4, mat=TOOTH, tex=0)
    B.quad(hc + V(e * .17, -.12, .08), hc + V(e * .21, -.36, .10), hc + V(e * .14, -.50, .18), hc + V(e * .12, -.15, .14), th=.012, mat=FLESH)
B.curve([hc + V(0, -.42, .10), hc + V(0, -.50, .32), hc + V(.04, -.72, .44), hc + V(.0, -.95, .40), hc + V(.05, -1.12, .48)], lambda u: .045 * (1 - u) ** .5 + .008, 14, mat=FLESH, tex=5); B.bone = head; B.ell(hc + V(0, -.28, .08), (.12, .18, .14), k=.03, mat=FLESH, tex=0)
# an iron ring of older eyes
B.bone = hal; H = V(0, 3.05, -.62); B.tor(H, 1.42, .034, (0, 0, 1), mat=IRON); B.tor(H, 1.55, .014, (0, 0, 1), mat=IRON)
for i in range(18):
    a = i / 18 * 2 * math.pi; d = V(math.sin(a), math.cos(a), 0); p = H + d * 1.42
    if i % 3 == 0: eye(B, p + V(0, 0, .02), (0, 0, 1), .105, lid=IRON, bone=hal)
    spike(B, p + d * .05, d, .20 + .16 * (i % 3 == 0), .036, mat=IRON, tex=4)
for e, s in ((-1, 'r'), (1, 'l')):
    arm(B, s, chest, (e * .52, 2.52, -.16), (e * .98, 2.02, -.10), (e * .92, 1.70, .62), (e * .05, -.10, 1), e, (.14, .10, .07), 1.18, thorns=2, curl=.8, spread=.32); arm(B, s + 'b', chest, (e * .42, 2.18, -.18), (e * .92, 1.50, -.20), (e * .66, 1.32, .52), (-e * .10, .10, 1), e, (.11, .08, .055), .95, thorns=1, curl=.5, spread=.34)
if __name__ == '__main__': make(B, 'seer', {SKIN: ('#1c1c32', '#05050e', '#6c74a8', .8, '#142a3c', .5), VOID: ('#120f2c', '#04030c', '#443c84', .5, '#28184c', .8), FLESH: ('#3c1434', '#10040e', '#a0508c', .85, None, 0)}, (0, 2.5, .1), 1.6, {VOID: (5.5, .05, 1), SKIN: (5, .03, .8)})
