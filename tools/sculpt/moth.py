"""The Lightmoth: it ate the lamps of a whole street, and keeps the last one burning in its breast to call the next. Carved at twice its size."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 2.5, 0)); chest = B.joint('chest', root, (0, 2.6, 0)); neck = B.joint('neck', chest, (0, 3.2, .1)); head = B.joint('head', neck, (0, 3.4, .3)); jaw = B.joint('jaw', head, (0, 3.3, .35)); TA = [B.joint('ta0', root, (0, 2.1, -.1))]; TA.append(B.joint('ta1', TA[0], (0, 1.5, -.2))); R = np.random.default_rng(5); PM = (-1, 1)
B.bone = chest; B.ell((0, 2.80, -.05), (.40, .50, .34), k=.08); B.bone = root; B.fib((0, 2.6, -.05), (0, 2.1, -.10), .30, .26, k=.08)
P = B.curve([(0, 2.2, -.10), (0, 1.7, -.16), (.02, 1.15, -.02), (0, .62, .30), (0, .38, .62)], lambda u: .29 * (1 - u) ** .7 + .03, 22, bones=lambda u: TA[0] if u < .4 else TA[1], k=.05)
for i in range(1, 20, 2): u = i / 22; r = .29 * (1 - u) ** .7 + .04; t = U(P[i + 1] - P[i]); [B.curve([P[i] + V(e * r * .9, .04, -r * .3), P[i] + V(e * r * .8, -.02, r * .7), P[i] + V(e * .02, -.05, r * 1.1)], horn(.040, .5), 7, mat=BONE, tex=3, bone=TA[0] if u < .4 else TA[1]) for e in PM]
spike(B, P[-1], (0, -.2, 1), .42, .055, bone=TA[1])
B.ell((0, 2.62, .24), (.24, .36, .20), op=1, k=.03, mat=FLESH, tex=1, bone=chest); B.ell((0, 2.62, .16), (.145, .22, .13), mat=GLOW, tex=0, k=.004, bone=chest)
for e in PM: [B.curve([(e * .32, 2.98 - .13 * i, .10), (e * .30, 2.94 - .13 * i, .34), (e * .03, 2.86 - .13 * i, .46)], horn(.034, .5), 8, mat=BONE, tex=3, bone=chest) for i in range(6)]
for i in range(46): a = i * 2.4; s, c = math.sin(a), math.cos(a); y = 3.18 - .10 * (i % 4); p = V(s * .26, y, c * .22 - .02); B.curve([p, p + V(s * .18, .0, c * .16), p + V(s * .26, -.30 - .06 * (i % 3), c * .24)], horn(.055, .6), 6, mat=C1, tex=5, bone=chest, k=.03)
B.fib((0, 3.1, 0), (0, 3.38, .20), .17, .14, k=.05, bone=neck)
skull(B, (0, 3.52, .32), (0, -.16, 1), 1.12, head, jaw, snout=.46, w=.98, eyes=((.120, .038, .20, 1.25), (.176, .080, .05, .8), (.10, .13, .13, .5)), fang=1.05, gape=.34, teeth=8)
B.bone = head
for e in PM: # feathered horns
    Q = B.curve([(e * .10, 3.74, .26), (e * .30, 4.10, .16), (e * .66, 4.38, .34), (e * .92, 4.30, .66)], horn(.050, .6), 18, mat=HORN, tex=2)
    for j in range(3, 18): [B.curve([Q[j], Q[j] + V(e * .06 * q, .16 * q, .02), Q[j] + V(e * .14 * q, .26 * q * (1 - j / 26), .08)], horn(.018, .6), 4, mat=C1, tex=0) for q in PM]
# wings: pieces of night with the windows it put out still in them
def pane(j, e, r0, tips, seed):
    Q = np.random.default_rng(seed); S_ = [B.curve([r0, lerp(V(*r0), V(*t), .5) + V(0, .10, -.10), t], lambda u: .050 * (1 - u) + .012, 12, mat=BONE, tex=3, bone=j) for t in tips]; [spike(B, t, V(*t) - V(*r0), .22, .030, bone=j) for t in tips]
    for a, b in zip(S_, S_[1:]):
        for k in range(1, 12):
            if k > 6 and Q.random() < .28: continue
            m = [lerp(a[q], b[q], .5) * 1.0 + V(0, .06 * q / 12, 0) for q in (k, k + 1 if k < 12 else k)] if k < 12 else None; n1 = min(12, k + 1); sag = lambda q: lerp(a[q], b[q], .5) - (lerp(a[q], b[q], .5) - V(*r0)) * (.18 * (q / 12) ** 3); B.quad(a[k], a[n1], sag(n1), sag(k), th=.013, mat=VOID, tex=0, bone=j, k=.008); B.quad(sag(k), sag(n1), b[n1], b[k], th=.013, mat=VOID, tex=0, bone=j, k=.008)
        eye(B, lerp(a[8], b[8], .5) + V(0, 0, .03), (e * .15, 0, 1), .095, lid=SKIN, bone=j); eye(B, lerp(a[5], b[5], .5) + V(0, 0, .03), (e * .15, 0, 1), .050, lid=SKIN, bone=j)
for e, s in ((-1, 'r'), (1, 'l')):
    w = B.joint('wi_' + s, chest, (e * .18, 2.95, -.22)); pane(w, e, (e * .16, 2.98, -.24), [(e * .95, 4.62, -.50), (e * 1.72, 4.42, -.58), (e * 2.18, 3.72, -.60), (e * 2.05, 3.02, -.55)], 4 + e)
    w = B.joint('wf_' + s, chest, (e * .16, 2.65, -.22)); pane(w, e, (e * .14, 2.66, -.24), [(e * 1.85, 2.62, -.42), (e * 1.72, 1.92, -.40), (e * 1.22, 1.38, -.36), (e * .72, 1.30, -.32)], 8 + e)
    arm(B, s, chest, (e * .36, 2.98, .06), (e * .74, 2.48, .16), (e * .58, 2.32, .80), (0, -.2, 1), e, (.095, .065, .045), .72, thorns=2, curl=.9); arm(B, s + 'b', chest, (e * .32, 2.58, .06), (e * .66, 2.05, .10), (e * .46, 1.78, .60), (0, -.3, 1), e, (.075, .052, .036), .58, thorns=1, curl=.9)
if __name__ == '__main__': make(B, 'moth', {SKIN: ('#17131f', '#040308', '#5a5074', .6, None, 0), C1: ('#3a3050', '#0c0814', '#9484b8', .3, None, 0), VOID: ('#120c20', '#040208', '#3a2c5c', .35, '#24122e', .8)}, (0, 2.62, .2), 1.5, {SKIN: (4.8, .055, 1), VOID: (4.2, .04, .9)}, h=.0115)
