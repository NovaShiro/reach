"""Parts every carved creature is made from: skulls, limbs, hands, ribs, wings, rags, eyes; and one painter for all of them."""
from sculpt import *
L_ = np.linalg.norm
def U(v): v = np.array(v, float); return v / (L_(v) + 1e-12)
def basis(d, up=(0, 1, 0)):
    d = U(d); up = np.array(up, float)
    if abs(U(up) @ d) > .95: up = V(0, 0, 1)
    x = U(np.cross(up, d)); return x, np.cross(d, x), d
def spike(B, p, d, l, r, bend=(0, 0, 0), mat=HORN, tex=2, seg=8, e=.7, **o):
    p, d = V(*p), U(d); return B.curve([p - d * r * .5, p + d * l * .5 + V(*bend) * l * .25, p + d * l + V(*bend) * l], horn(r, e, .004), seg, k=o.pop('k', .02), mat=mat, tex=tex, **o)
def eye(B, p, n, r, lid=SKIN, slit=True, bone=None):
    p, n = V(*p), U(n); B.ell(p - n * r * .25, (r * 1.35,) * 3, k=r * .5, mat=lid, tex=0, bone=bone); B.ell(p + n * r * .55, (r * 1.0, r * .62, r * 1.0), k=r * .15, op=1, mat=TAR, tex=0, bone=bone)
    B.ell(p + n * r * .12, (r * .80,) * 3, k=.003, mat=EYE, tex=0, bone=bone)
    if slit: x, y, z = basis(n); B.fib(p + n * r * .88 - y * r * .5, p + n * r * .88 + y * r * .5, r * .13, r * .13, r * .08, k=.002, mat=TAR, tex=0, bone=bone)
def strands(B, a, b, ra, rb, n=6, bulge=.35, mat=SKIN, tex=1, bone=None, k=.02, core=True, up=(0, 1, 0), turn=.3):
    """A limb of muscle: a core with cords lying round it."""
    a, b = V(*a), V(*b); x, y, d = basis(b - a, up)
    if core: B.fib(a, b, ra * .82, rb * .82, k=k * 2.2, mat=mat, tex=tex, bone=bone)
    for i in range(n):
        q = i / n * 2 * math.pi + turn; o = x * math.cos(q) + y * math.sin(q); q += .5 * turn; o2 = x * math.cos(q) + y * math.sin(q); s = 1 + .25 * math.sin(i * 2.7)
        B.fib(a + o * ra * .55, b + o2 * rb * .55, ra * .44, rb * .40, ra * bulge * .55 * s, k=k, mat=mat, tex=tex, bone=bone)
def limb(B, pts, rads, bones, mat=SKIN, tex=1, knob=BONE, thorns=0, n=6, bulge=.35):
    for i in range(len(pts) - 1):
        strands(B, pts[i], pts[i + 1], rads[i], rads[i + 1], n, bulge, mat, tex, bones[i], turn=.3 + i * .7)
        if i: B.ell(pts[i], (rads[i] * .98,) * 3, k=.03, mat=knob if knob is not None else mat, tex=3 if knob == BONE else tex, bone=bones[i])
        for j in range(thorns):
            u = (j + .7) / (thorns + .4); a, b = V(*pts[i]), V(*pts[i + 1]); p = lerp(a, b, u); w = U(p * V(1, 0, .4) + V(0, 0, -.5)); r = lerp(rads[i], rads[i + 1], u); spike(B, p + w * r * .8, w + V(0, .5, 0), r * (1.3 - .5 * u), r * .34, (0, .25, 0), bone=bones[i], seg=6)
def hand(B, w, d, side, size, bone, fingers, nail=HORN, mat=SKIN, spread=.24, curl=1.0, knob=BONE, down=(0, -1, 0), nl=1.0):
    """w wrist, d where it reaches, side +1/-1 where its thumb is not. fingers: bones, thumb last."""
    dn = V(*down); x, y, z = basis(d, -dn); x = x * (1 if side > 0 else -1); s = size
    B.ell(w + z * .10 * s, (.13 * s, .062 * s, .15 * s), k=.05 * s, mat=mat, bone=bone); B.p[-1][22:31] = np.array([x, y, z]).ravel(); n = len(fingers)
    for i, jn in enumerate(fingers):
        th = i == n - 1 and n > 3; u = (i - (n - 2) / 2) / max(1, (n - 2) / 2) if not th else -1; b = w + x * u * .115 * s + z * (.20 if not th else .02) * s
        f = U(z + x * u * spread * (1 if not th else 3.4) - y * .12); l = (1 - .13 * u * u) * s * (.8 if th else 1)
        k1 = b + f * .20 * l + y * .075 * curl * s; k2 = k1 + f * .17 * l - y * .075 * curl * s; k3 = k2 + f * .08 * l - y * .10 * curl * s
        B.fib(w + x * u * .06 * s, b, .032 * s, .036 * s, k=.02 * s, mat=mat, bone=bone); B.fib(b, k1, .042 * s, .035 * s, .006 * s, k=.02 * s, mat=mat, bone=jn); B.ell(k1, (.044 * s,) * 3, k=.014 * s, mat=knob, tex=3 if knob == BONE else 0, bone=jn); B.fib(k1, k2, .036 * s, .030 * s, k=.012 * s, mat=mat, bone=jn)
        B.curve([k2, k3, k3 + (f * .10 * l - y * .13 * curl * s) * nl, k3 + (f * .12 * l - y * .28 * curl * s) * nl], horn(.040 * s, .6, .003), 9, k=.012 * s, mat=nail, tex=7, f=.8, n=x, bone=jn)
def arm(B, tag, parent, sh, el, wr, reach, e, r=(.16, .11, .08), size=1.0, mat=SKIN, tex=1, nails=HORN, n=5, thorns=2, knob=BONE, curl=1.0, spread=.24, strandsn=6, nl=1.0):
    u = B.joint('up_' + tag, parent, sh); f = B.joint('fo_' + tag, u, el); h = B.joint('ha_' + tag, f, wr); fs = [B.joint(f'f{i}_{tag}', h, V(*wr) + U(reach) * .2 * size) for i in range(n)]
    limb(B, [sh, el, wr], r, [u, f], mat, tex, knob, thorns, strandsn); B.ell(sh, (r[0] * 1.15,) * 3, k=.06, mat=mat, tex=tex, bone=u)
    if n: hand(B, V(*wr), reach, e, size, h, fs, nails, mat, spread, curl, knob, nl=nl)
    return u, f, h
def ribs(B, c, n, w, h, d, r=.04, gap=.3, mat=BONE, bone=None, open_=0.0, back=-.1, lean=.1):
    """A cage in front of c: half width w, height h, depth d; gap is left open at the breastbone."""
    c = V(*c)
    for e in (-1, 1):
        for i in range(n):
            u = i / max(1, n - 1); y = h * (.5 - u); q = w * (.80 + .32 * math.sin(math.pi * min(1, u * .8 + .15))); j = .05 * math.sin(i * 2.1 + e)
            B.curve([c + V(e * q, y + .10 * h / n * 3, back * d), c + V(e * q * 1.06, y + .04, d * .45), c + V(e * (q * .72 + open_), y - .02, d * .92 - lean * u), c + V(e * (q * gap + open_ * 1.5 + j * w), y - .09, d * 1.04 - lean * u + j * .5)], lambda k: r * (1 - k) ** .5 + .007, 11, k=.018, mat=mat, tex=3, bone=bone)
def shell(B, c, rad, keep, th=.014, mat=PALE, bone=None, nu=26, nv=30, tex=0, span=(1.35, 1.35)):
    """A thin mask over the front of c: keep(u, v) says which pieces are still there (u across, v up, both -1..1)."""
    c, rad = V(*c), V(*rad); g = lambda i, j: c + rad * V(math.sin((i / nu * 2 - 1) * span[0]) * math.cos((j / nv * 2 - 1) * span[1]), math.sin((j / nv * 2 - 1) * span[1]), math.cos((i / nu * 2 - 1) * span[0]) * math.cos((j / nv * 2 - 1) * span[1]))
    for i in range(nu):
        for j in range(nv):
            if keep((i + .5) / nu * 2 - 1, (j + .5) / nv * 2 - 1): B.quad(g(i, j), g(i + 1, j), g(i + 1, j + 1), g(i, j + 1), th=th, k=.004, mat=mat, tex=tex, bone=bone)
    return g
def back_spines(B, pts, n, l, r, bone=None, lean=(0, .4, -.8), mat=HORN, twin=False, ridge=True):
    P = spline(pts, 40)
    for i in range(n):
        u = (i + .5) / n; p = P[int(u * 40)]; t = U(P[min(40, int(u * 40) + 1)] - P[max(0, int(u * 40) - 1)]); q = l * (.35 + .65 * math.sin(math.pi * min(1, u * .85 + .12))) * (1 + .18 * math.sin(i * 2.9)); b = bone(u) if callable(bone) else bone
        if ridge: B.ell(p, (r * 1.2, r * 1.1, r * 1.3), k=.03, mat=BONE, tex=3, bone=b)
        for e in ((-.35, .35) if twin else (0,)): spike(B, p, V(*lean) + V(e, 0, 0), q, r, (e * .2, .25, -.1), mat, bone=b)
def tail(B, pts, rad, bones, mat=SKIN, tex=1, seg=26, spines=0, l=.2, **o):
    P = B.curve(pts, rad, seg, bones=lambda u: bones[min(len(bones) - 1, int(u * len(bones)))], mat=mat, tex=tex, k=.03, **o)
    for i in range(spines): u = (i + .6) / (spines + .4); p = P[int(u * seg)]; r = rad(u); spike(B, p + V(0, r * .6, 0), (0, 1, -.5), l * (1 - .5 * u), r * .34, bone=bones[min(len(bones) - 1, int(u * len(bones)))], seg=6)
    return P
def rag(B, a, b, w, n=5, side=(1, 0, 0), mat=CLOTH, th=.014, bone=None, wave=.05, seed=0, tear=.6, seg=6, flare=1.3):
    """A torn strip hanging from a to b, its end in tatters."""
    a, b, side = V(*a), V(*b), U(side); nrm = U(np.cross(b - a, side)); R = np.random.default_rng(seed); cols = n; g = []
    for j in range(cols + 1):
        u = j / cols - .5; end = 1 - tear * R.random() * (.25 + .75 * (j % 2)); g.append([lerp(a, b, k / seg * end) + side * u * w * lerp(1, flare, k / seg) + nrm * wave * math.sin(k / seg * 4 + u * 9 + seed) * (k / seg) for k in range(seg + 1)])
    for j in range(cols):
        for k in range(seg): B.quad(g[j][k], g[j + 1][k], g[j + 1][k + 1], g[j][k + 1], th=th, mat=mat, bone=bone, k=.012, tex=6)
def wing(B, tag, parent, root, elbow, wrist, tips, e, r=.07, membrane=FLESH, bone_mat=SKIN, holes=.35, seed=1, claw=.3):
    """A bat wing with torn skin between long fingers; tips run from the leading finger to the body."""
    a = B.joint('wi_' + tag, parent, root); b = B.joint('wf_' + tag, a, wrist); R = np.random.default_rng(seed); root, elbow, wrist = V(*root), V(*elbow), V(*wrist)
    strands(B, root, elbow, r * 1.5, r * 1.1, 5, bone=a, mat=bone_mat); strands(B, elbow, wrist, r * 1.1, r * .8, 5, bone=a, mat=bone_mat); B.ell(elbow, (r * 1.2,) * 3, mat=BONE, tex=3, bone=a); spike(B, wrist, wrist - elbow, claw, r * .7, (0, 0, .4), bone=b)
    S_ = [B.curve([wrist, lerp(wrist, V(*q), .5) + V(0, .12, -.05), q], lambda u: r * .55 * (1 - u) + .010, 10, k=.02, mat=bone_mat, tex=1, bone=b) for q in tips]
    S_.append([lerp(elbow, root + V(0, -.25, 0), i / 10) for i in range(11)])
    for i in range(len(S_) - 1):
        for k in range(10):
            if (i == len(S_) - 2 and k > 5) or k > 3 and R.random() < holes * (k / 10): continue
            m = [lerp(S_[i][q], S_[i + 1][q], .5) * 1.0 + V(0, .10 * q / 10, 0) for q in (k, k + 1)]
            if k == 9: B.tri(S_[i][9], S_[i][10], m[0], th=.009, mat=membrane, bone=b); B.tri(S_[i + 1][9], S_[i + 1][10], m[0], th=.009, mat=membrane, bone=b); continue
            B.quad(S_[i][k], S_[i][k + 1], m[1], m[0], th=.009, mat=membrane, bone=b); B.quad(m[0], m[1], S_[i + 1][k + 1], S_[i + 1][k], th=.009, mat=membrane, bone=b)
    return a, b
def skull(B, pos, fwd, size, head, jaw, snout=.44, w=1.0, eyes=((.118, .035, .2, 1.0), (.176, .075, .03, .62)), fang=1.0, gape=0.0, brow=1.0, tongue=True, mat=BONE, up=(0, 1, 0), crown=True, teeth=7, nose=True, tex=3, beak=0.0, cheek=True):
    """A long demon skull; z forward. eyes: x, y, z, size on each side."""
    F = B.at(pos, fwd, up, size); O = V(0, 0, 0)
    with F:
        B.bone = head; s = snout / .44
        B.ell((0, .06, -.06), (.200 * w, .185, .27), (-.12, 0, 0), k=.05, tex=tex, mat=mat); B.fib((0, 0, .10), (0, -.10, snout), .145 * w, .082 * w, 0, n=(0, 1, 0), f=.85, k=.07, tex=tex, mat=mat)
        if beak: spike(B, (0, -.09, snout), (0, -.35, 1), beak, .07, (0, -.5, 0), mat=HORN)
        for e in (-1, 1):
            B.fib((e * .022, .070, .30), (e * .205 * w, .150 + .04 * brow, .05), .024 * brow, .040 * brow, .012, k=.018, mat=mat, tex=tex); B.fib((e * .030, .125, .21), (e * .150 * w, .215, .0), .018, .030, .008, k=.018, mat=mat, tex=tex)
            if cheek: B.fib((e * .205 * w, -.035, .06), (e * .080, -.095, .34 * s), .044, .030, .01, k=.022, mat=mat, tex=tex); B.fib((e * .20 * w, -.02, .04), (e * .22 * w, .06, -.18), .046, .05, k=.03, mat=mat, tex=tex)
            for x, y, z, q in eyes: a = .5 if x < .15 else 1.1; B.ell((e * x * w, y, z), (.066 * q, .042 * q, .085 * q), (0, e * a, e * .45), k=.012, op=1, mat=TAR, tex=0); B.ell((e * (x - .006) * w, y - .005, z - .015), (.040 * q, .022 * q, .042 * q), (0, e * a, e * .45), k=.004, mat=EYE, tex=0)
            if nose: B.ell((e * .034 * w, -.045, snout + .045), (.016, .032, .03), (0, 0, e * .5), k=.008, op=1, mat=TAR, tex=0)
            for i in range(teeth):
                u = i / max(1, teeth - 1); l = (.16, .085, .11, .07, .10, .06, .07, .09, .05, .06, .05)[i % 11] * fang; p = V(e * (.046 + .100 * u ** .8) * w, -.135 + .035 * u, snout + .035 - (snout - .08) * u); B.curve([p, p + V(e * .012, -l * .55, .018), p + V(-e * .004, -l, -.006)], horn(.021 if l > .09 else .016, .7, .003), 5, k=.006, mat=TOOTH, tex=0)
            if crown:
                for i in range(4): u = i / 3; p = lerp(V(e * .07, .100, .26), V(e * .215 * w, .170, .02), u); spike(B, p, (e * .4, .8, -.1), .12 + .04 * u, .021, k=.014, seg=6)
        B.ell((0, -.13, snout * .5), (.10 * w, .045, snout * .55), k=.02, op=1, mat=FLESH, tex=0)
        c, q = math.cos(gape), math.sin(gape); hinge = V(0, -.07, .0); T = lambda x, y, z: hinge + V(x, (y - hinge[1]) * c - (z - hinge[2]) * q, (y - hinge[1]) * q + (z - hinge[2]) * c); B.bone = jaw; js = snout / .44
        for e in (-1, 1):
            B.curve([T(e * .185 * w, -.06, .0), T(e * .185 * w, -.27, .10), T(e * .125 * w, -.37, .32 * js), T(e * .035, -.415, .50 * js)], lambda u: .050 - .012 * u, 11, k=.02, mat=mat, tex=tex)
            for i in range(teeth - 1):
                u = i / max(1, teeth - 2); l = (.15, .07, .10, .06, .08, .05, .07, .05, .06, .05)[i % 10] * fang; p = T(e * (.040 + .110 * u) * w, -.385 + .075 * u, (.485 - .34 * u) * js); t = T(e * (.040 + .110 * u) * w, -.385 + .075 * u + l, (.485 - .34 * u) * js); B.curve([p, lerp(p, t, .55) + V(e * .012, 0, .014), t], horn(.019, .7, .003), 5, k=.006, mat=TOOTH, tex=0)
            B.fib((e * .15 * w, -.05, .02), T(e * .14 * w, -.32, .18), .020, .018, -.006, k=.02, mat=FLESH, tex=1)
        B.fib(T(0, -.33, .12), T(0, -.38, .44 * js), .085 * w, .050, n=(0, 1, 0), f=.35, k=.03, mat=FLESH, tex=0)
        if tongue: B.curve([T(0, -.29, .12), T(0, -.29, .34 * js), T(.02, -.30, .54 * js), T(.05, -.27, .54 * js) + V(0, -.16, .12), T(.02, -.27, .54 * js) + V(0, -.27, .10)], lambda u: .040 * (1 - u) ** .5 + .007, 14, k=.02, mat=FLESH, tex=5)
    return F
BASE = {SKIN: ('#262636', '#0b0a14', '#6d6c86', .55, None, 0), BONE: ('#8f8372', '#2c1e20', '#d8ccb4', .25, '#4a2c26', .7), HORN: ('#1d171c', '#070508', '#6b5c58', .6, None, 0), IRON: ('#4a4448', '#141014', '#a49a94', .75, '#5c2c1a', .75), FLESH: ('#4c0c16', '#1c0408', '#b8444a', .9, None, 0), TAR: ('#12121e', '#040409', '#4a5072', .9, None, 0), TOOTH: ('#cfc2a4', '#5c4030', '#fff6e0', .6, None, 0), GLOW: ('#ffffff', '#ffffff', '#ffffff', 0, None, 0), EYE: ('#ffffff', '#ffffff', '#ffffff', 1, None, 0),
    GOLD: ('#7c5c2c', '#241408', '#e0c080', .95, '#3a3020', .5), WOOD: ('#3c2c22', '#120a08', '#8c7050', .2, '#22301c', .5), STONE: ('#4c4a50', '#141218', '#9a98a0', .2, '#2c2a30', .6), PLATE: ('#2c2830', '#0a080c', '#80747c', .8, '#3c1c14', .5), CLOTH: ('#3a1418', '#0c0406', '#7c3c3c', .1, '#140a10', .7), PAPER: ('#9c8c70', '#382820', '#e0d4b4', .05, '#4c3424', .7), LEAF: ('#2c3a22', '#0a1008', '#6c8048', .25, '#4a3a1c', .6), PALE: ('#8c8490', '#2c2434', '#e0dce4', .5, '#5c4450', .5), VOID: ('#07060c', '#020204', '#1c1a2c', .3, None, 0)}
def make(B, name, pal=None, heart=(0, 2, .3), reach=1.2, veins=None, h=.0105, sway=None, tips='#8f7a68'):
    """pal overrides BASE; veins: {mat: (scale, width, strength)} of light running through it, fading over reach from the heart."""
    Pm = {**BASE, **(pal or {})}; veins = {SKIN: (5.2, .06, 1)} if veins is None else veins
    def paint(v, n, ao, mat, P):
        m = mat[:, 0]; near, wide, edge = ao.T; big = nmap(v, 2.1, 3, 3.)[:, None]; fine = nmap(v, 17., 3, 8.)[:, None]; col = np.zeros((len(v), 3)); ex = np.zeros((len(v), 3)); r = L_((v - V(*heart)), axis=1); st = nmap(v, 5., 4, 21.)
        for k in np.unique(m):
            c, dk, hi, gl, sc, sa = Pm[int(k)]; q = m == k; c, dk, hi = hexc(c), hexc(dk), hexc(hi); x = np.clip(edge[q], -1, 1)[:, None]; o = (near[q] * .75 + wide[q] * .25)[:, None]
            w = c * (1 + .22 * big[q] + .10 * fine[q])
            if sc: s = (smooth(st[q], .0, .45) * sa)[:, None]; w = w * (1 - s) + hexc(sc) * s
            if k == PAPER: rr = P[mat[q, 1]]; d = v[q] - rr[:, 1:4]; ly = np.einsum('ij,ij->i', d, rr[:, 25:28]); lx = np.einsum('ij,ij->i', d, rr[:, 22:25]); ink = ((np.sin(ly * 175) > .25) & (nmap(np.stack([lx * 3, np.round(ly * 28) * 7.7, rr[:, 1] * 9], 1), 11., 1, 2.) > -.25) & (np.abs(lx) < rr[:, 4] * .82))[:, None]; w = np.where(ink, w * .30, w)
            deep = smooth(1 - o, .18, .75); w = w * (1 - deep) + dk * deep; e = smooth(x, .055, .26) * smooth(o, .55, .95) * .72; w = w * (1 - e) + hi * e
            if k == HORN: t = smooth(mat_len(mat[q], P, v[q]), .35, 1.)[:, None] * .5; w = w * (1 - t) + hexc(tips) * t
            col[q] = w; ex[q, 1] = gl
            if int(k) in veins: s, wd, a = veins[int(k)]; ex[q, 0] = smooth(cmap(v[q], s, .55), wd * 1.25, wd * .33) * smooth(reach - r[q], 0, reach * .65) * a * .95
        ex[(m == GLOW) | (m == EYE), 0] = 1
        if sway: ex[:, 2] = sway(v, m)
        return col, ex
    if len(sys.argv) > 1: h = float(sys.argv[1])
    build(B, name, paint, h)
def mat_len(mat, P, v):
    r = P[mat[:, 1]]; return np.clip(1 - (r[:, 7] / .06), 0, 1)
