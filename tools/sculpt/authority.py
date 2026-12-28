"""The Authority: the voice that says thou shalt. Its face is porcelain, so that no one will ask what is wearing it."""
from kit import *
B = Body(); root = B.joint('root', -1, (0, 2.45, 0)); chest = B.joint('chest', root, (0, 2.3, -.1)); head = B.joint('head', chest, (0, 2.5, 0)); fl = B.joint('jaw', head, (.18, 2.35, .2)); r1 = B.joint('ring1', root, (0, 1.42, 0)); r2 = B.joint('ring2', root, (0, 2.55, -.55)); r3 = B.joint('ring3', root, (0, 2.55, -.32)); C0 = V(0, 2.45, 0); R = np.random.default_rng(31)
# three wheels, their rims full of eyes that do not blink together
for b, n, r, m in ((r1, (0, 1, 0), 1.30, 14), (r2, (0, 0, 1), 1.95, 16), (r3, (0, 0, 1), 1.30, 12)):
    x, y, z = basis(n); C0 = V(0, 1.42, 0) if b == r1 else V(0, 2.55, -.55 if b == r2 else -.32); B.tor(C0, r, .058, n, 2.0, mat=GOLD, bone=b); B.tor(C0 + z * .115, r + .015, .022, n, mat=GOLD, tex=0, bone=b); B.tor(C0 - z * .115, r + .015, .022, n, mat=GOLD, tex=0, bone=b)
    for i in range(m):
        a = i / m * 2 * math.pi; d = x * math.cos(a) + y * math.sin(a); eye(B, C0 + d * (r + .03), d, .090 if i % 2 else .115, lid=FLESH, bone=b); a += math.pi / m; d = x * math.cos(a) + y * math.sin(a); spike(B, C0 + d * r, d, .30, .040, mat=GOLD, tex=4, bone=b); spike(B, C0 + d * r, -d, .16, .030, mat=GOLD, tex=0, bone=b)
        for q in (-1, 1): B.curve([C0 + d * (r + .05) + z * q * .10, C0 + d * (r + .14) + z * q * .18, C0 + d * (r + .28) + z * q * .10], horn(.024), 5, mat=GOLD, tex=0, bone=b)
# what is behind the face
B.bone = head; H = V(0, 2.55, .10); B.ell(H - V(0, 0, .10), (.36, .50, .30), k=.06, mat=FLESH, tex=1); B.ell(H + V(.10, .02, .16), (.24, .34, .20), k=.03, op=1, mat=TAR, tex=0)
eye(B, H + V(.17, .10, .13), (.55, .02, 1), .165, lid=FLESH, bone=head)
for i in range(5): eye(B, H + V((.05, .25, .27, .06, .20)[i], (-.10, -.06, .26, .30, -.20)[i], .12), (.4, 0, 1), (.055, .062, .045, .05, .042)[i], lid=FLESH, bone=head)
for i in range(13): a = i / 13 * 2 * math.pi; s, c = math.sin(a), math.cos(a); p = H + V(.12 + s * .23, .02 + c * .36, .20); spike(B, p, (-s, -c * .8, .35), .15, .022, mat=TOOTH, tex=0, seg=5)
# the mask: half still smiling. The other half is held on by what it covers
hole = lambda u, v, x, y, a, b: ((u - x) / a) ** 2 + ((v - y) / b) ** 2 < 1
shell(B, H, (.42, .62, .46), lambda u, v: u < .10 + .16 * math.sin(v * 7 + .6) + .07 * math.sin(v * 19) and not hole(u, v, -.34, .10, .19, .045) and not hole(u, v, -.20, -.40, .20, .025), th=.018, bone=head, nu=40, nv=44)
B.curve([H + V(-.04, .12, .45), H + V(-.05, -.02, .49), H + V(-.06, -.10, .47)], lambda u: .028, 6, mat=PALE, tex=0, k=.03)
for a, b in (((-.17, .06), (-.19, -.34)), ((-.13, .06), (-.13, -.18)), ((-.22, .07), (-.27, -.14))): B.curve([H + V(a[0], a[1], .43), H + V(b[0], b[1], .37 - .1 * abs(b[1]))], lambda u: .011, 8, mat=FLESH, tex=0, k=.003)
for a in ((-.06, .52, -.20, .30, -.10, .12), (-.30, .30, -.24, .16, -.33, .05), (-.02, -.05, -.12, -.12, -.2, -.35)): B.curve([H + V(a[0], a[1], .36), H + V(a[2], a[3], .42), H + V(a[4], a[5], .42)], lambda u: .007, 9, op=1, mat=GOLD, tex=0, k=.003)
for i in range(8): # splinters, still hanging where the smile was
    v = R.uniform(-.42, .55); u = .16 + .36 * R.random(); c = H + V(u, v, .40 - .35 * u); q = R.uniform(.03, .085); n = U((u * 1.4, v * .5, 1)); X, Y, Z = basis(n); a = R.uniform(0, 6.28); p = [c + (X * math.cos(a + w) + Y * math.sin(a + w)) * q * r for w, r in ((0, 1.5), (2.3, .8), (4.2, 1.1))]; B.tri(*p, th=.011, k=.003, mat=PALE, tex=0, bone=fl)
for i in range(11): a = (i - 5) / 5 * 1.25; spike(B, H + V(math.sin(a) * .36, math.cos(a) * .52, -.02), (math.sin(a), math.cos(a) * 1.1, .05), .42 + .24 * (i % 2) + .12 * math.cos(a), .046, mat=GOLD, tex=4, bone=head)
for e in (-1, 1): B.curve([H + V(e * .30, .34, -.05), H + V(e * .66, .56, -.16), H + V(e * .80, .96, .0), H + V(e * .60, 1.26, .16)], horn(.10, .85), 20, mat=BONE, tex=2, bone=head)
# spine and hanging things where a body would be
B.bone = chest
for i in range(11): u = i / 10; p = V(.05 * math.sin(i), 2.05 - 1.35 * u, -.10 + .16 * math.sin(u * 4)); B.ell(p, (.095 - .055 * u, .055, .085 - .045 * u), k=.02, mat=BONE, tex=3); [B.curve([p, p + V(e * .20, .03, .08), p + V(e * (.26 - .1 * u), -.12, .24)], horn(.036 * (1 - .5 * u), .5), 7, mat=BONE, tex=3) for e in (-1, 1) if i < 8]
for i in range(9): a = i * .7; B.curve([(math.sin(a) * .16, 2.10, -.10 + .14 * math.cos(a)), (math.sin(a) * .28, 1.5, -.08 + .24 * math.cos(a)), (math.sin(a + .5) * .22, .95 - .1 * (i % 3), .05), (math.sin(a + 1) * .34, .45 - .14 * (i % 3), .02)], lambda u: .040 * (1 - u) + .008, 16, mat=FLESH, tex=5)
for i in range(6): a = i * 1.05; rag(B, (math.sin(a) * .14, 1.98, math.cos(a) * .12 - .10), (math.sin(a) * .42, .35 + .2 * (i % 2), math.cos(a) * .30), .20, 3, (math.cos(a), 0, -math.sin(a)), CLOTH, .011, seed=i, flare=1.5)
# six wings of knives, with eyes where the down should be
for w, (e, up, l, z) in enumerate(((-1, 1.05, 1.55, -.30), (1, 1.05, 1.55, -.30), (-1, .10, 1.45, -.42), (1, .10, 1.45, -.42), (-1, -.85, 1.25, -.30), (1, -.85, 1.25, -.30))):
    a = B.joint(f'w{w}', chest, (e * .2, 2.35, -.2)); B.bone = a; d = U((e, up, -.15)); A = B.curve([(e * .15, 2.35, -.20), V(e * .2, 2.4, z) + d * l * .45 + V(0, .14, 0), V(e * .2, 2.4, z) + d * l], lambda u: .075 - .04 * u, 14, mat=FLESH, tex=1)
    for i in range(12):
        u = .12 + .88 * i / 11; p = A[int(u * 14)]; f = U(d * (.35 + 1.0 * u) + V(e * .15, -1.0 if up > -.5 else -.6, 0) * (1.15 - u) + V(0, 0, -.10)); q = (.62 + .45 * u) * (.9 + .2 * R.random()); s = U(np.cross(f, (0, 0, 1))); W = .085
        for k in range(5): g, h = k / 5, (k + 1) / 5; wd = lambda t: W * (1 - t) ** .6 * (1.0 + .15 * math.sin(t * 20)) + .004; B.quad(p + f * q * g + s * wd(g), p + f * q * h + s * wd(h), p + f * q * h - s * wd(h), p + f * q * g - s * wd(g), th=.010, k=.004, mat=PALE if i % 4 else GOLD, tex=6)
        B.fib(p, p + f * q * .9, .014, .006, mat=GOLD, tex=0, k=.004)
        if i % 3 == 1: eye(B, p + V(0, 0, .07), (e * .2, 0, 1), .065, lid=FLESH, bone=a)
if __name__ == '__main__': make(B, 'authority', {GOLD: ('#7c5c2c', '#221408', '#f0d088', .95, '#4c1c14', .5), FLESH: ('#38080e', '#120204', '#84343a', .8, None, 0), PALE: ('#746c74', '#241e2c', '#d4ccd0', .85, '#6c4448', .35), CLOTH: ('#340a10', '#0c0204', '#742c34', .1, None, 0)}, (0, 2.5, .3), 1.1, {FLESH: (6, .04, 1)})
