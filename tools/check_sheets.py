#!/usr/bin/env python3
"""Does every picture sheet still belong to its frame list? A render that was stopped half way leaves the two out of step.
tools/check_sheets.py [id ...]   prints the names that must be rendered again."""
import json, os, sys, numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
M = json.load(open('data/sheets.json'))
def bad(k):
    m = M[k]; page = {}
    if 'fr' not in m: return None
    for i, f in enumerate(m['fr']): page.setdefault(sum(i >= q for q in m.get('splits', [])), []).append(f)
    for n, fr in page.items():
        fr = [f for f in fr if f[2] > 8 and f[3] > 8] # the others are drawn on purpose as nothing: it is under the floor
        if not fr: continue
        p = f"assets/units/{k}{'' if n == 0 else n + 1}.webp"
        if not os.path.exists(p): return f'{k}: {p} is missing'
        im = Image.open(p);
        a = np.asarray(im.convert('RGBA'))[::2, ::2, 3] > 60
        ins = np.zeros(a.shape, bool); cut = tot = 0
        for x, y, w, h in ((int(v) for v in f[:4]) for f in fr):
            if x + w > im.width or y + h > im.height: return f'{k}: a frame lies outside the picture'
            ins[y // 2:(y + h + 1) // 2, x // 2:(x + w + 1) // 2] = True
        out = (a & ~ins).sum() / max(1, a.sum())
        # frames are cut tight: each one should be touched by its drawing on nearly every side
        for x, y, w, h in ((int(v) for v in f[:4]) for f in fr):
            b = a[y // 2:(y + h) // 2, x // 2:(x + w) // 2]
            cut += sum(not e.any() for e in (b[:9], b[-9:], b[:, :9], b[:, -9:])); tot += 4
        if out > .002 or cut / tot > .15: return f'{k}: {out:.1%} of the picture outside its frames, {cut / tot:.0%} of the frame sides empty'
if __name__ == '__main__':
    ks = [k for k in M if not sys.argv[1:] or any(k.startswith(a + '_') for a in sys.argv[1:])]
    with ProcessPoolExecutor(4) as ex: r = [x for x in ex.map(bad, ks, chunksize=4) if x]
    print('\n'.join(r)); print(f'{len(ks)} sheets looked at, {len(r)} out of step'); sys.exit(1 if r else 0)
