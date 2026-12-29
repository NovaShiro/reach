"""Carves the great creatures as one dense body instead of putting them together from tubes.
A creature is a list of shapes (muscle fibres, bones, horns, iron) that flow into each other, with grooves, pits and strands cut into the surface.
The result is a mesh whose every point knows its paint, how deep it lies in a fold, and which bones move it. tools/models/sculpted.js poses and draws it."""
import math, struct, sys, os, json, re
import numpy as np
from numba import njit, prange
OUT = os.path.dirname(os.path.abspath(__file__)) + '/../models/'
N = 32  # numbers per shape
SKIN, BONE, IRON, GLOW, FLESH, HORN, TAR, TOOTH, GOLD, WOOD, STONE, PLATE, CLOTH, PAPER, LEAF, PALE, C1, C2, C3, C4, C5, C6, C7, VOID, EYE = range(25)

class Body:
    def __init__(s): s.p, s.bones, s.bone, s.seed = [], [], 0, 0
    def joint(s, name, parent, at):
        s.bones.append(dict(name=name, parent=parent, at=[float(x) for x in at])); return len(s.bones) - 1
    def _row(s, ty, k, op, mat, bone, tex):
        r = np.zeros(N); r[0] = ty; r[14] = k; r[15] = op; r[16] = mat; r[17] = s.bone if bone is None else bone; r[18] = tex; r[21] = s.seed; s.p.append(r); return r
    def fib(s, a, b, ra, rb, bulge=0, n=None, f=1.0, k=.03, op=0, mat=SKIN, bone=None, tex=1, s0=0, s1=None):
        """A strand from a to b: radii at the ends, bulge in the middle, flattened by f along n."""
        r = s._row(0, k, op, mat, bone, tex); a, b = np.array(a, float), np.array(b, float); r[1:4] = a; r[4:7] = b; r[7], r[8], r[9] = ra, rb, bulge
        if n is None: n = [0, 0, 1]
        n = np.array(n, float); n /= np.linalg.norm(n); r[10:13] = n; r[13] = f; r[19] = s0; r[20] = s0 + np.linalg.norm(b - a) if s1 is None else s1; return r
    def ell(s, c, rad, rot=(0, 0, 0), k=.03, op=0, mat=SKIN, bone=None, tex=1):
        r = s._row(1, k, op, mat, bone, 1 if tex == 10 else tex); r[1:4] = c; r[4:7] = rad; x, y, z = rot; X = np.array([[1, 0, 0], [0, math.cos(x), -math.sin(x)], [0, math.sin(x), math.cos(x)]]); Y = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]]); Z = np.array([[math.cos(z), -math.sin(z), 0], [math.sin(z), math.cos(z), 0], [0, 0, 1]]); r[22:31] = (Z @ Y @ X).T.ravel(); return r
    def tor(s, c, R, q, n=(0, 1, 0), tall=1.0, k=.006, op=0, mat=IRON, bone=None, tex=4):
        r = s._row(2, k, op, mat, bone, tex); r[1:4] = c; r[4], r[5], r[6] = R, q, tall; n = np.array(n, float); r[10:13] = n / np.linalg.norm(n); return r
    def tri(s, a, b, c, th=.02, k=.008, op=0, mat=CLOTH, bone=None, tex=6):
        r = s._row(3, k, op, mat, bone, tex); r[1:4] = a; r[4:7] = b; r[22:25] = c; r[7] = th; return r
    def quad(s, a, b, c, d, **o): s.tri(a, b, c, **o); s.tri(a, c, d, **o)
    def box(s, c, half, rot=(0, 0, 0), rnd=.02, k=.008, op=0, mat=STONE, bone=None, tex=8, axes=None):
        r = s.ell(c, half, rot, k, op, mat, bone, tex); r[0] = 4; r[7] = min(rnd, min(half) * .9)
        if axes is not None: r[22:31] = np.array(axes).ravel()
        return r
    def at(s, pos, fwd=(0, 0, 1), up=(0, 1, 0), size=1.0, flip=False): return Frame(s, pos, fwd, up, size, flip)
    def curve(s, pts, rad, seg=14, bones=None, **o):
        """A tapering bow through points; rad(u) is its thickness."""
        P = spline(pts, seg); l = 0
        n0 = len(s.p); kk = o.pop('k', .02); s.seed += 1
        for i in range(seg):
            d = float(np.linalg.norm(P[i + 1] - P[i])); u, v = i / seg, (i + 1) / seg
            s.fib(P[i], P[i + 1], rad(u), rad(v), k=kk if i == 0 else min(kk, .012), s0=l, s1=l + d, bone=bones(u) if bones else o.get('bone'), **{q: w for q, w in o.items() if q != 'bone'}); l += d
        for r in s.p[n0:]: r[31] = l
        return P

class Frame:
    """Everything made inside is turned toward fwd, scaled and set down at pos."""
    def __init__(s, b, pos, fwd, up, size, flip):
        z = np.array(fwd, float); z /= np.linalg.norm(z); x = np.cross(np.array(up, float), z); x /= np.linalg.norm(x); y = np.cross(z, x); s.R = np.array([-x if flip else x, y, z]).T; s.b, s.p, s.k = b, np.array(pos, float), size
    def __enter__(s): s.n, s.j = len(s.b.p), len(s.b.bones); return s
    def pt(s, q): return s.p + s.R @ (np.array(q, float) * s.k)
    def __exit__(s, *a):
        for r in s.b.p[s.n:]:
            r[1:4] = s.pt(r[1:4]); r[14] *= s.k
            if r[0] in (0, 3): r[4:7] = s.pt(r[4:7])
            else: r[4:7] *= s.k if r[0] != 2 else np.array([s.k, s.k, 1])
            r[10:13] = s.R @ r[10:13]; r[7:10] *= s.k; r[19:21] *= s.k; r[31] *= s.k
            if r[0] == 3: r[22:25] = s.pt(r[22:25])
            elif r[0] in (1, 4): r[22:31] = (r[22:31].reshape(3, 3) @ s.R.T).ravel()
        for j in s.b.bones[s.j:]: j['at'] = [float(x) for x in s.pt(j['at'])]

def spline(pts, seg):
    p = [np.array(x, float) for x in pts]; p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]; n = len(p) - 3; out = []
    for i in range(seg + 1):
        u = i / seg * n; j = min(n - 1, int(u)); t = u - j; a, b, c, d = p[j:j + 4]
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out
def horn(r, e=.75, tip=.006): return lambda u: r * (1 - u) ** e + tip
def V(*a): return np.array(a, float)
def lerp(a, b, u): return a + (b - a) * u

@njit(cache=True, fastmath=True)
def h3(x, y, z):
    n = (x * 374761393 + y * 668265263 + z * 2147483647 % 1000003 * 1274126177) & 0x7fffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
    return ((n ^ (n >> 16)) & 0xffffff) / 16777215.0
@njit(cache=True, fastmath=True)
def noise(x, y, z):
    a, b, c = math.floor(x), math.floor(y), math.floor(z); i, j, k = int(a), int(b), int(c); x -= a; y -= b; z -= c
    x = x * x * (3 - 2 * x); y = y * y * (3 - 2 * y); z = z * z * (3 - 2 * z); v = 0.0
    for q in range(8):
        dx, dy, dz = q & 1, (q >> 1) & 1, q >> 2
        v += h3(i + dx, j + dy, k + dz) * (x if dx else 1 - x) * (y if dy else 1 - y) * (z if dz else 1 - z)
    return v * 2 - 1
@njit(cache=True, fastmath=True)
def fbm(x, y, z, o):
    v, a = 0.0, .5
    for _ in range(o): v += a * noise(x, y, z); x = x * 2.03 + 7.1; y = y * 2.03 + 3.7; z = z * 2.03 + 5.3; a *= .5
    return v
@njit(cache=True, fastmath=True)
def cells(x, y, z):
    """Distance to the border between two cells: thin lines like cracks or veins."""
    i, j, k = int(math.floor(x)), int(math.floor(y)), int(math.floor(z)); f1, f2 = 9.0, 9.0
    for a in range(-1, 2):
        for b in range(-1, 2):
            for c in range(-1, 2):
                p, q, r = i + a, j + b, k + c; d = math.sqrt((p + h3(p, q, r) - x) ** 2 + (q + h3(p + 57, q, r) - y) ** 2 + (r + h3(p, q + 91, r) - z) ** 2)
                if d < f1: f2 = f1; f1 = d
                elif d < f2: f2 = d
    return f2 - f1
@njit(cache=True, fastmath=True)
def one(r, x, y, z):
    ty = r[0]
    if ty == 0:
        bx, by, bz = r[4] - r[1], r[5] - r[2], r[6] - r[3]; px, py, pz = x - r[1], y - r[2], z - r[3]; l = bx * bx + by * by + bz * bz + 1e-12; t = (px * bx + py * by + pz * bz) / l; t = 0.0 if t < 0 else 1.0 if t > 1 else t
        px -= bx * t; py -= by * t; pz -= bz * t; f = r[13]; rad = r[7] + (r[8] - r[7]) * t + r[9] * (4 * t * (1 - t)) ** .8
        if f != 1:
            c = px * r[10] + py * r[11] + pz * r[12]; e = c / f - c; px += r[10] * e; py += r[11] * e; pz += r[12] * e
            return (math.sqrt(px * px + py * py + pz * pz) - rad) * min(1.0, f ** .6)
        return math.sqrt(px * px + py * py + pz * pz) - rad
    if ty == 1:
        px, py, pz = x - r[1], y - r[2], z - r[3]; a = (r[22] * px + r[23] * py + r[24] * pz) / r[4]; b = (r[25] * px + r[26] * py + r[27] * pz) / r[5]; c = (r[28] * px + r[29] * py + r[30] * pz) / r[6]
        k0 = math.sqrt(a * a + b * b + c * c); k1 = math.sqrt((a / r[4]) ** 2 + (b / r[5]) ** 2 + (c / r[6]) ** 2) + 1e-9
        return k0 * (k0 - 1) / k1 if k0 > .02 else -min(r[4], r[5], r[6])
    if ty == 3:
        ax, ay, az = r[1], r[2], r[3]; bx, by, bz = r[4], r[5], r[6]; cx, cy, cz = r[22], r[23], r[24]
        ux, uy, uz = bx - ax, by - ay, bz - az; vx, vy, vz = cx - ax, cy - ay, cz - az; wx, wy, wz = x - ax, y - ay, z - az
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx; nn = nx * nx + ny * ny + nz * nz + 1e-14
        g = ((uy * wz - uz * wy) * nx + (uz * wx - ux * wz) * ny + (ux * wy - uy * wx) * nz) / nn; b_ = ((wy * vz - wz * vy) * nx + (wz * vx - wx * vz) * ny + (wx * vy - wy * vx) * nz) / nn
        if nn > 1e-10 and g >= 0 and b_ >= 0 and g + b_ <= 1: return abs(wx * nx + wy * ny + wz * nz) / math.sqrt(nn) - r[7]
        d2 = 1e9
        for q in range(3):
            if q == 0: ox, oy, oz, ex, ey, ez = ax, ay, az, ux, uy, uz
            elif q == 1: ox, oy, oz, ex, ey, ez = ax, ay, az, vx, vy, vz
            else: ox, oy, oz, ex, ey, ez = bx, by, bz, cx - bx, cy - by, cz - bz
            fx, fy, fz = x - ox, y - oy, z - oz; t = (fx * ex + fy * ey + fz * ez) / (ex * ex + ey * ey + ez * ez + 1e-14); t = min(1.0, max(0.0, t)); d2 = min(d2, (fx - ex * t) ** 2 + (fy - ey * t) ** 2 + (fz - ez * t) ** 2)
        return math.sqrt(d2) - r[7]
    if ty == 4:
        px, py, pz = x - r[1], y - r[2], z - r[3]; q = r[7]; a = abs(r[22] * px + r[23] * py + r[24] * pz) - r[4] + q; b = abs(r[25] * px + r[26] * py + r[27] * pz) - r[5] + q; c = abs(r[28] * px + r[29] * py + r[30] * pz) - r[6] + q
        return math.sqrt(max(a, 0.0) ** 2 + max(b, 0.0) ** 2 + max(c, 0.0) ** 2) + min(max(a, b, c), 0.0) - q
    px, py, pz = x - r[1], y - r[2], z - r[3]; h = px * r[10] + py * r[11] + pz * r[12]; q = math.sqrt(max(0.0, px * px + py * py + pz * pz - h * h)) - r[4]
    return math.sqrt(q * q + (h / r[6]) ** 2) - r[5]
@njit(cache=True, fastmath=True)
def field(P, idx, n, x, y, z):
    d = 9.0; who = -1; near = 9.0
    for ii in range(n):
        i = idx[ii]; r = P[i]; e = one(r, x, y, z); k = r[14]
        if r[15] == 0:
            if e < near: near = e; who = i
            h = max(k - abs(d - e), 0.0) / k; d = min(d, e) - h * h * k * .25
        else:
            e = -e; h = max(k - abs(d - e), 0.0) / k; d = max(d, e) + h * h * k * .25
            if d > near + .004: # the inside of a hole wears the paint of whatever cut it
                if e > d - .01 and r[16] >= 0: who = i; near = d
    return d, who
@njit(cache=True, fastmath=True)
def carve(P, who, x, y, z):
    """What the surface looks like up close: strands, rings, pits, hammer marks."""
    if who < 0: return 0.0
    r = P[who]; tex = r[18]; sd = r[21] * 3.7
    if tex == 0: return 0.0
    if tex == 1 or tex == 5: # strands of muscle running with the shape
        if r[0] == 0:
            bx, by, bz = r[4] - r[1], r[5] - r[2], r[6] - r[3]; l = math.sqrt(bx * bx + by * by + bz * bz) + 1e-9; bx /= l; by /= l; bz /= l; px, py, pz = x - r[1], y - r[2], z - r[3]; t = px * bx + py * by + pz * bz
        else: bx, by, bz = r[25], r[26], r[27]; px, py, pz = x - r[1], y - r[2], z - r[3]; t = px * bx + py * by + pz * bz
        qx, qy, qz = px - bx * t * .95, py - by * t * .95, pz - bz * t * .95; f = 24.0
        s = noise(qx * f + sd, qy * f, qz * f); s2 = noise(qx * f * 2.1 + sd, qy * f * 2.1, qz * f * 2.1 + 9)
        return -.017 * (1 - abs(s)) ** 5 - .005 * (1 - abs(s2)) ** 4 + .004 * fbm(x * 5, y * 5, z * 5, 2)
    if tex == 2: # horn: rings, long cracks, a worn edge
        t = r[19]; bx, by, bz = r[4] - r[1], r[5] - r[2], r[6] - r[3]; l2 = bx * bx + by * by + bz * bz + 1e-12; t += min(1.0, max(0.0, ((x - r[1]) * bx + (y - r[2]) * by + (z - r[3]) * bz) / l2)) * (r[20] - r[19])
        rad = max(.01, (r[7] + r[8]) * .5); w = .5 + .5 * math.sin(t * 150 + 3.0 * noise(x * 7 + sd, y * 7, z * 7)); w = w * w; amp = min(.0085, rad * .13) * (1 - .8 * min(1.0, t / max(.05, r[31])))
        return -amp * w * w - .35 * amp * (1 - abs(noise(x * 26 + sd, y * 9, z * 26))) ** 4
    if tex == 3: # old bone: pits and hairline cracks
        c = cells(x * 9 + sd, y * 9, z * 9); return -.007 * max(0.0, 1 - c * 9) - .007 * max(0.0, noise(x * 30, y * 30, z * 30) - .25) + .006 * fbm(x * 8, y * 8, z * 8, 2)
    if tex == 4: # iron: dents, a bitten edge
        return .007 * noise(x * 16, y * 16, z * 16) - .006 * max(0.0, noise(x * 34 + 4, y * 34, z * 34) - .2)
    if tex == 7: # claw: smooth, with a few long splits
        return -.004 * (1 - abs(noise(x * 34 + sd, y * 7, z * 34))) ** 6
    if tex == 8: # stone: chipped, split
        c = cells(x * 4.6 + sd, y * 4.6, z * 4.6); return .030 * fbm(x * 4.5 + sd, y * 4.5, z * 4.5, 2) - .018 * max(0.0, 1 - c * 14) - .012 * max(0.0, noise(x * 11 + sd, y * 11, z * 11) - .1) + .007 * fbm(x * 13, y * 13, z * 13, 3)
    if tex == 11: # scales
        c = cells(x * 13, y * 13, z * 13); return .010 * min(1.0, c * 2.4) - .010
    if tex == 10 and r[0] == 0: # bark
        bx, by, bz = r[4] - r[1], r[5] - r[2], r[6] - r[3]; l = math.sqrt(bx * bx + by * by + bz * bz) + 1e-9; bx /= l; by /= l; bz /= l; px, py, pz = x - r[1], y - r[2], z - r[3]; t = (px * bx + py * by + pz * bz) * .84
        qx, qy, qz = px - bx * t, py - by * t, pz - bz * t; return -.024 * (1 - abs(noise(qx * 15 + sd, qy * 15, qz * 15))) ** 4 - .010 * (1 - abs(noise(qx * 34 + sd, qy * 34, qz * 34))) ** 3
    if tex == 6: return .012 * fbm(x * 14, y * 14, z * 14, 3)
    return 0.0
@njit(cache=True, parallel=True, fastmath=True)
def fill(P, lo, h, nx, ny, nz):
    g = np.full((nx, ny, nz), .2, np.float32); B = 8; bx, by, bz = (nx + B - 1) // B, (ny + B - 1) // B, (nz + B - 1) // B; m = len(P)
    for q in prange(bx * by * bz):
        a, b, c = q // (by * bz), q // bz % by, q % bz; x, y, z = lo[0] + (a * B + 3.5) * h, lo[1] + (b * B + 3.5) * h, lo[2] + (c * B + 3.5) * h; reach = B * h * .87 + .06; idx = np.empty(m, np.int64); n = 0; best = 9.0
        for i in range(m):
            e = one(P[i], x, y, z)
            if e < reach * 2.2 + P[i, 14]: idx[n] = i; n += 1
            if P[i, 15] == 0 and e < best: best = e
        if best > reach * 1.6: continue
        for i in range(a * B, min(nx, a * B + B)):
            for j in range(b * B, min(ny, b * B + B)):
                for k in range(c * B, min(nz, c * B + B)):
                    x, y, z = lo[0] + i * h, lo[1] + j * h, lo[2] + k * h; d, w = field(P, idx, n, x, y, z)
                    if abs(d) < .06: d -= carve(P, w, x, y, z)
                    g[i, j, k] = d
    return g
@njit(cache=True, fastmath=True)
def at(g, lo, h, x, y, z):
    x = (x - lo[0]) / h; y = (y - lo[1]) / h; z = (z - lo[2]) / h; i, j, k = int(x), int(y), int(z)
    if i < 0 or j < 0 or k < 0 or i >= g.shape[0] - 1 or j >= g.shape[1] - 1 or k >= g.shape[2] - 1: return .2
    x -= i; y -= j; z -= k; v = 0.0
    for q in range(8): a, b, c = q & 1, (q >> 1) & 1, q >> 2; v += g[i + a, j + b, k + c] * (x if a else 1 - x) * (y if b else 1 - y) * (z if c else 1 - z)
    return v
@njit(cache=True, parallel=True, fastmath=True)
def study(P, g, lo, h, v, nb):
    """For every point: normal, shade in folds (near and wide), sharpness of the edge, paint, bones."""
    n = len(v); nor = np.zeros((n, 3), np.float32); ao = np.zeros((n, 3), np.float32); mat = np.zeros((n, 2), np.int32); W = np.zeros((n, 4), np.float32); J = np.zeros((n, 4), np.int32); al = np.zeros(n, np.float32); m = len(P)
    for q in prange(n):
        x, y, z = v[q, 0], v[q, 1], v[q, 2]; e = h * 1.1
        a = at(g, lo, h, x + e, y, z) - at(g, lo, h, x - e, y, z); b = at(g, lo, h, x, y + e, z) - at(g, lo, h, x, y - e, z); c = at(g, lo, h, x, y, z + e) - at(g, lo, h, x, y, z - e); l = math.sqrt(a * a + b * b + c * c) + 1e-9; a /= l; b /= l; c /= l; nor[q, 0] = a; nor[q, 1] = b; nor[q, 2] = c
        s = 0.0; w = 0.0
        for i, dd in enumerate((.02, .045, .08)): s += max(0.0, dd - at(g, lo, h, x + a * dd, y + b * dd, z + c * dd)) / dd * (1 - i * .2); w += 1 - i * .2
        ao[q, 0] = 1 - s / w; s = 0.0
        for dd in (.12, .19): s += max(0.0, dd - at(g, lo, h, x + a * dd, y + b * dd, z + c * dd)) / dd
        ao[q, 1] = 1 - s / 2; s = 0.0; r = h * 2.2
        for i in range(6): s += at(g, lo, h, x + (r if i == 0 else -r if i == 1 else 0), y + (r if i == 2 else -r if i == 3 else 0), z + (r if i == 4 else -r if i == 5 else 0))
        ao[q, 2] = s / 6 / h
        bw = np.zeros(nb); near = 9.0; who = 0; idx = np.empty(m, np.int64); c0 = 0
        for i in range(m):
            e = one(P[i], x, y, z)
            if e < .30: idx[c0] = i; c0 += 1
        d, w0 = field(P, idx, c0, x, y, z); w0 = max(0, w0); hard = P[w0, 18] in (0., 2., 3., 4., 6., 7., 8., 11.) or P[w0, 16] in (3., 24.)
        if hard: bw[int(P[w0, 17])] = 1
        else:
            for ii in range(c0):
                i = idx[ii]
                if P[i, 15] == 0 and P[i, 18] in (1., 5., 10.): e = max(0.0, one(P[i], x, y, z)); bw[int(P[i, 17])] += math.exp(-e * 26) * (.3 + min(1.0, 12 * (P[i, 7] if P[i, 0] == 0 else P[i, 5])))
        mat[q, 0] = int(P[w0, 16]); mat[q, 1] = w0; al[q] = P[w0, 19]
        for i in range(4):
            k = int(np.argmax(bw)); J[q, i] = k; W[q, i] = bw[k]; bw[k] = 0
        s = W[q].sum() + 1e-9; W[q] /= s
    return nor, ao, mat, J, W
def near(bones):
    """Which bones may share skin. Parts that only touch at rest (a claw against a leg, one wheel inside another) must come apart when they move."""
    n = len(bones); par = [b['parent'] for b in bones]; nm = [b['name'] for b in bones]; at = np.array([b['at'] for b in bones], float); N = np.eye(n, dtype=bool); limb = lambda s: re.match(r'(fo|ha|f\d)_', s); arm = lambda s: re.match(r'(up|fo|ha|f\d)_', s)
    for a in range(n):
        p, k = par[a], 1
        while p >= 0 and k <= 2:
            if not (limb(nm[a]) and not arm(nm[p])) and not (k > 1 and nm[a].startswith(('up_', 'ring'))): N[a, p] = N[p, a] = True
            p = par[p]; k += 1
        for b in range(n):
            if par[a] == par[b] and np.linalg.norm(at[a] - at[b]) < .25 and not nm[a].startswith(('ring', 'jaw_')): N[a, b] = N[b, a] = True
    return N
def build(body, name, paint, h=.0115, pad=.12):
    from skimage.measure import marching_cubes
    P = np.array(body.p); lo, hi = V(9, 9, 9), V(-9, -9, -9)
    for r in P:
        if r[15]: continue
        for c, q in (((r[1:4], r[4:7]), max(r[7], r[8]) + r[9]),) if r[0] == 0 else (((r[1:4], r[4:7], r[22:25]), r[7]),) if r[0] == 3 else (((r[1:4],), max(r[4:7]) * 1.5),) if r[0] in (1, 4) else (((r[1:4],), r[4] + r[5] * 2),):
            for e in c: lo = np.minimum(lo, e - q); hi = np.maximum(hi, e + q)
    lo -= pad; hi += pad; n = [int(x) for x in np.ceil((hi - lo) / h)]; print(name, len(P), 'shapes', n, flush=True)
    g = fill(P, lo, h, *n); v, f, _, _ = marching_cubes(g, 0.0); v = v * h + lo; f = f[:, ::-1] if False else f
    nor, ao, mat, J, W = study(P, g, lo, h, v, len(body.bones))
    # The skin of a wing gives: near the arm it follows the arm, further out the hand, so it never tears away when the wing beats.
    for k, q in enumerate(body.bones):
        if not q['name'].startswith('wf_') or not body.bones[q['parent']]['name'].startswith('wi_'): continue
        o, e = V(*body.bones[q['parent']]['at']), V(*q['at']); c = (J[:, 0] == k) & (W[:, 0] > .99) & (P[mat[:, 1], 18] == 6); u = np.clip(((v[c] - o) @ (e - o)) / ((e - o) @ (e - o)), 0, 1); d = np.linalg.norm(v[c] - o - u[:, None] * (e - o), axis=1); y = smooth(d, .06, .91)
        y = np.maximum(y, np.clip((u - .72) / .28, 0, 1)); J[c] = 0; W[c] = 0; J[c, 0] = k; J[c, 1] = q['parent']; W[c, 0] = y; W[c, 1] = 1 - y
    N = near(body.bones); J = J.astype(int); D = J[np.arange(len(v)), W.argmax(1)]; W = W * N[D[:, None], J]; W = W / W.sum(1, keepdims=True)
    f = f[N[D[f[:, 0]], D[f[:, 1]]] & N[D[f[:, 1]], D[f[:, 2]]] & N[D[f[:, 0]], D[f[:, 2]]]]
    col, extra = paint(v, nor, ao, mat, P)  # col 0..1 rgb; extra: glow, shine, sway
    with open(OUT + name + '.sculpt', 'wb') as o:
        o.write(struct.pack('<II', len(v), len(f))); o.write(v.astype('<f4').tobytes()); o.write((nor * 127).astype('i1').tobytes()); o.write((np.clip(col, 0, 1) * 255).astype('u1').tobytes()); o.write((np.clip(np.concatenate([extra, ao[:, :2]], 1), 0, 1) * 255).astype('u1').tobytes()); q = 8 * len(v) + 0
        o.write(J.astype('u1').tobytes()); o.write(np.round(W * 255).astype('u1').tobytes()); o.write(f.astype('<u4').tobytes())
    json.dump(body.bones, open(OUT + name + '.bones.json', 'w')); print(len(v), 'points', len(f), 'faces', flush=True)
@njit(cache=True, parallel=True)
def nmap(v, s, o, sd):
    r = np.empty(len(v))
    for i in prange(len(v)): r[i] = fbm(v[i, 0] * s + sd, v[i, 1] * s, v[i, 2] * s, o)
    return r
@njit(cache=True, parallel=True)
def cmap(v, s, wob):
    r = np.empty(len(v))
    for i in prange(len(v)):
        x, y, z = v[i]; r[i] = cells(x * s + wob * noise(x * 5, y * 5, z * 5), y * s + wob * noise(x * 5 + 9, y * 5, z * 5), z * s + wob * noise(x * 5, y * 5 + 7, z * 5))
    return r
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def hexc(s): return np.array([int(s[i:i + 2], 16) / 255 for i in (1, 3, 5)])
