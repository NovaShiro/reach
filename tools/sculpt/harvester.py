"""The Harvest Guard: a bronze reaper that was never told the harvest was over. It ran out of wheat a long time ago."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 0, 0)); waist = B.joint('waist', root, (0, 1.55, 0)); chest = B.joint('chest', waist, (0, 1.95, 0)); neck = B.joint('neck', chest, (0, 2.85, .12)); head = B.joint('head', neck, (0, 3.05, .30)); jaw = B.joint('jaw', head, (0, 2.95, .36))
def shell(c, rad, n, bone, half=.5, th=.03): # a beaten sheet: the outside of a ball, cut away behind
    n = U(n); B.ell(c, rad, k=.01, mat=GOLD, tex=4, bone=bone); B.ell(V(*c) - n * th * 1.6, tuple(V(*rad) - th * .4), k=.008, op=1, mat=IRON, tex=0, bone=bone); B.ell(V(*c) - n * (max(rad) * (1 + half)), tuple(V(*rad) * 1.25), k=.01, op=1, mat=IRON, tex=0, bone=bone)
# belly: a cage in which the last ones it reaped are still burning
B.bone = waist; B.tor((0, 1.50, 0), .42, .075, (0, 1, 0), 1.3, mat=GOLD); B.tor((0, 1.50, 0), .52, .03, (0, 1, 0), mat=IRON)
B.bone = chest; B.tor((0, 2.28, 0), .56, .070, (0, 1, 0), 1.2, mat=GOLD); B.ell((0, 1.90, 0), (.30, .30, .30), mat=GLOW, tex=0); B.fib((0, 1.4, -.12), (0, 2.6, -.12), .11, .13, mat=IRON, tex=4)
for i in range(16): a = i / 16 * 2 * math.pi; s, c = math.sin(a), math.cos(a); B.curve([(s * .40, 1.52, c * .40), (s * .56, 1.72, c * .56), (s * .60, 2.02, c * .60), (s * .54, 2.28, c * .54)], lambda u: .030, 9, k=.012, mat=IRON if i % 2 else GOLD, tex=4)
for i in range(5): # hands and faces between the bars
    a = -.9 + i * .55; s, c = math.sin(a), math.cos(a); p = V(s * .42, 1.84 + .12 * math.sin(i * 2.4), c * .42); B.ell(p, (.085, .11, .08), (0, a, .2 * math.sin(i)), mat=BONE, tex=3)
    for q in (-1, 1): B.ell(p + V(c * q * .032 + s * .07, .02, -s * q * .032 + c * .07), (.022, .026, .03), op=1, k=.006, mat=TAR, tex=0)
    B.ell(p + V(s * .07, -.062, c * .07), (.02, .032, .03), op=1, k=.006, mat=TAR, tex=0); a += .27; s, c = math.sin(a), math.cos(a); w = V(s * .60, 1.74 + .1 * (i % 2), c * .60); B.fib((s * .3, 1.62, c * .3), w, .030, .026, mat=BONE, tex=3)
    for j in range(4): q = (j - 1.5) * .3; B.curve([w, w + V(c * q * .15, .07, -s * q * .15) + V(s, 0, c) * .06, w + V(c * q * .30, .06, -s * q * .3) + V(s, 0, c) * .11], horn(.014), 5, k=.008, mat=BONE, tex=0)
# breast: cracked bronze with a sun beaten into it; behind the crack, ribs
B.ell((0, 2.56, 0), (.60, .36, .46), k=.03, mat=GOLD, tex=4); B.ell((.26, 2.52, .42), (.22, .17, .24), (0, 0, .5), op=1, k=.01, mat=FLESH, tex=1)
for i in range(4): B.curve([(.08 + .06 * i, 2.42 + .02 * i, .36), (.12 + .06 * i, 2.54, .45), (.18 + .06 * i, 2.68, .34)], lambda u: .022, 6, mat=BONE, tex=3)
for i in range(11): a = i / 11 * 2 * math.pi; c = V(-.14, 2.58, .44); d = V(math.cos(a), math.sin(a), -.1 - .25 * abs(math.cos(a))); spike(B, c + d * .07, d, .15 + .05 * (i % 2), .024, mat=GOLD, tex=0, seg=5)
B.ell((-.14, 2.58, .44), (.075, .075, .05), mat=EYE, tex=0)
for i in range(18): a = i / 18 * 2 * math.pi; B.ell((math.sin(a) * .61, 2.40, math.cos(a) * .47), (.026,) * 3, k=.004, mat=IRON, tex=0)
for e in (-1, 1):
    for i in range(4): spike(B, (e * (.20 + .12 * i), 2.84 - .04 * i, -.18), (e * .4, 1, -.5), .55 - .06 * i, .055, (0, .2, -.2), mat=IRON, tex=4)
# head: a horned skull wearing half of the kind face they gave it
B.bone = neck
for i in range(5): B.tor((0, 2.84 + .045 * i, .10 + .03 * i), .15 - .008 * i, .026, (0, 1, .3), mat=IRON)
skull(B, (0, 3.18, .34), (0, -.12, 1), 1.18, head, jaw, snout=.30, w=1.0, eyes=((.110, .035, .20, 1.15),), fang=.95, gape=.30, brow=1.2, tongue=False)
B.bone = head; shell((-.13, 3.20, .50), (.19, .32, .26), (-.35, 0, 1), head, .28); B.ell((-.16, 3.25, .78), (.055, .022, .12), op=1, k=.006, mat=TAR, tex=0); B.ell((-.12, 3.03, .76), (.060, .014, .1), (0, 0, .3), op=1, k=.006, mat=TAR, tex=0); B.curve([(-.02, 3.48, .66), (-.06, 3.30, .78), (.0, 3.16, .78), (-.03, 2.92, .70)], lambda u: .014, 8, op=1, k=.006, mat=TAR, tex=0)
for i in range(15): # a crown of wheat gone to thorns
    a = (i - 7) / 7 * 1.9; s, c = math.sin(a), math.cos(a); p = V(s * .23, 3.42, .22 + c * .15); d = U(V(s * .55, 1.25, c * .18 - .25)); l = .85 + .35 * math.cos(a * .8) + .12 * math.sin(i * 5); P = B.curve([p, p + d * l * .5, p + d * l + V(s * .16, -.02, -.10)], lambda u: .020, 12, k=.01, mat=GOLD, tex=0)
    for j in range(6):
        for q in (-1, 1): spike(B, P[6 + j], d + V(q * .7, .1, q * .3), .13, .022, mat=GOLD if (i + j) % 4 else FLESH, tex=0, seg=4)
B.tor((0, 3.40, .24), .25, .045, (0, 1, -.1), 1.5, mat=GOLD)
for e in (-1, 1): B.curve([(e * .20, 3.40, .22), (e * .52, 3.52, .08), (e * .74, 3.42, .32), (e * .70, 3.30, .66)], horn(.085, .85), 18, mat=HORN, tex=2, f=.75, n=(0, 1, 0))
# four legs like a harvest spider, hung with what they walked through
for ex, ez in ((-1, 1), (1, 1), (-1, -1), (1, -1)):
    h, k, f = V(ex * .40, 1.52, ez * .32), V(ex * 1.02, 1.98, ez * .92 - .05), V(ex * 1.28, .10, ez * 1.18); m = lerp(k, f, .5) + V(ex * .10, 0, ez * .08); s = ('f' if ez > 0 else 'b') + ('r' if ex < 0 else 'l'); th = B.joint('th_' + s, waist, h); sn = B.joint('sh_' + s, th, k); ft = B.joint('ft_' + s, sn, f); limb(B, [h, k, m, f], (.13, .11, .085, .03), [th, sn, sn], mat=IRON, tex=4, knob=GOLD, n=4)
    for a, b, r, bn in ((h, k, .15, th), (k, m, .15, sn), (m, f, .11, sn)):
        x, y, d = basis(b - a)
        for i in range(3): c = lerp(a, b, .25 + .22 * i) + y * r * .55; B.box(c, (r * .72, .035, L_(b - a) * .13), axes=[x, y, d], rnd=.02, mat=GOLD, tex=4, bone=bn); spike(B, c, y + d * .4, r * 1.3, r * .24, mat=IRON, tex=4, bone=bn, seg=5)
    B.curve([m, lerp(m, f, .5) + V(ex * .08, 0, 0), f + V(ex * .02, -.06, .08)], horn(.10, .6), 10, mat=IRON, tex=4, f=.45, n=(0, 0, 1), bone=sn)
    for i in range(3): rag(B, lerp(h, k, .3 + .25 * i), lerp(h, k, .3 + .25 * i) + V(.03, -.55 - .1 * i, 0), .20, 3, (.6, 0, ez), CLOTH, .012, bone=th, seed=i + int(9 * ex + ez) + 12, flare=.9)
# the scythes: they are its forearms now
for e, s in ((-1, 'r'), (1, 'l')):
    sh, el, wr = V(e * .72, 2.58, .02), V(e * 1.22, 1.98, -.06), V(e * 1.18, 1.86, .70); u, f, h = arm(B, s, chest, sh, el, wr, (0, 0, 1), e, (.17, .13, .10), mat=IRON, tex=4, n=0, knob=GOLD, thorns=2, strandsn=4)
    B.ell(sh + V(e * .05, .06, 0), (.27, .22, .27), (0, 0, -e * .4), mat=GOLD, tex=4, bone=u, k=.01); B.ell(sh + V(e * .05, -.16, 0), (.30, .18, .30), (0, 0, -e * .4), op=1, mat=IRON, tex=0, bone=u, k=.01)
    for i in range(3): spike(B, sh + V(e * (.02 + .10 * i), .24 - .05 * i, 0), (e * .5, 1, -.2), .42 - .08 * i, .055, mat=IRON, tex=4, bone=u)
    B.tor(wr, .115, .035, (0, 0, 1), 1.6, mat=GOLD, bone=h); Q = spline([wr + V(0, .06, .02), wr + V(e * .06, .46, .52), wr + V(e * .02, .28, 1.18), wr + V(-e * .10, -.46, 1.52), wr + V(-e * .12, -1.05, 1.42)], 26)
    for i in range(26):
        a, b = Q[i], Q[i + 1]; ua, ub = i / 26, (i + 1) / 26; W = lambda q: .30 * math.sin(math.pi * min(1, q * .72 + .20)) ** .8 * (1 - q) ** .35 + .012; ta = U(Q[min(26, i + 1)] - Q[max(0, i - 1)]); tb = U(Q[min(26, i + 2)] - Q[i]); na, nb = np.cross(V(1, 0, 0), ta), np.cross(V(1, 0, 0), tb)
        B.quad(a, b, b + nb * W(ub), a + na * W(ua), th=.012, k=.004, mat=PALE, tex=4, bone=h); B.fib(a, b, .040 * (1 - ua * .7), .040 * (1 - ub * .7), k=.006, mat=IRON, tex=4, bone=h)
        if i % 5 == 2: spike(B, a, -na, .16, .030, mat=IRON, tex=4, bone=h, seg=5)
    for i in range(4): rag(B, wr + V(0, .05, .05 * i), wr + V(.04 * i, -.6 - .12 * i, .05 + .08 * i), .12, 2, (0, 0, 1), CLOTH, .012, bone=h, seed=i + 60, flare=.7)
if __name__ == '__main__': make(B, 'harvester', {GOLD: ('#6c4e24', '#1c1006', '#d0ac68', .95, '#2c4038', .7), IRON: ('#2c2624', '#0a0808', '#84746c', .75, '#4c2414', .7), PALE: ('#8c8c94', '#282830', '#f0ece4', .95, '#4c1a14', .6), CLOTH: ('#4a3418', '#140c06', '#8c6c3c', .05, '#3a1414', .7)}, (0, 1.9, 0), 1.2, {GOLD: (3.4, .018, 1)})
