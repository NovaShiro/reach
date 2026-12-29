# Makes build/phone: a copy of the project with pictures sized for a phone screen, which is what the APK is built from.
# The full-size art in assets/ is never touched. Only changed pictures are done again.
# Battle sheets become 0.66 of full size: a fighter is then about 260 px tall, what a 1080p phone shows.
import glob, json, os, re, shutil, subprocess
from multiprocessing import Pool
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
K, OUT = 0.66, 'build/phone/'
KF = 0.75 # the walkers in town are never drawn larger than 0.62 of full size; cells are multiples of 4, so the grid stays whole
GIANTS = ('pageeater', 'harvester', 'failed', 'rootgate', 'guardian', 'seer', 'forgedragon', 'swallower', 'prisoner', 'colossus', 'schism', 'authority', 'lastwall', 'starwave', 'first') # the great bosses of chapters 2 to 10
SEA = tuple(k + '_sheet' for k in ('eel', 'shell', 'lure', 'choir', 'hushling', 'emberling', 'chanter', 'cairn', 'gong', 'gnawer', 'moth', 'belfry', 'devourer', 'deeplantern') + GIANTS) # creatures, drawn as large as the fighters
BIG = {k + '_sheet': 0.8 for k in ('belfry', 'devourer', 'deeplantern') + GIANTS} # these fill half the screen
SKIP = ('assets/bg/flats.webp', 'assets/places/map2.webp') # not shown until their chapter is written
KEEP = ('icons', 'ui', 'menu', 'fx') # small crisp things stay exactly as they are
S = json.load(open('data/sheets.json'))
def sized(f):
    m = re.match(r'assets/units/(.+_(?:sheet|guard|fall|big))\d*\.webp$', f)
    return bool(m) and ('tip' in S.get(m[1], {}) or m[1] in SEA)
def small(k): return BIG.get(k, K)
def scale(f): return small(re.match(r'assets/units/(.+_(?:sheet|guard|fall|big))', f)[1]) if sized(f) else KF if f.endswith('_field.webp') else 1
def newer(a, b): return not os.path.exists(b) or os.path.getmtime(a) > os.path.getmtime(b)
def stale(f, o): # done again when the picture is newer, or was made at another size
    if newer(f, o): return True
    return scale(f) != 1 and Image.open(o).width != round(Image.open(f).width * scale(f))
def one(f):
    o = OUT + f
    if stale(f, o):
        os.makedirs(os.path.dirname(o), exist_ok=True)
        if scale(f) != 1:
            im = Image.open(f).convert('RGBa')
            im = im.resize((round(im.width * scale(f)), round(im.height * scale(f))), Image.LANCZOS).convert('RGBA')
            # Transparency in steps of 8 of 255: cannot be seen, and it takes a quarter off the file.
            im.putalpha(im.getchannel('A').point(lambda v: v if v == 255 else min(255, round(v / 8) * 8)))
            im.save(o, lossless=True, method=1)
        else: shutil.copy(f, o)
    t = open(f + '.import').read()
    if sized(f) and 'edge' in S.get(re.match(r'assets/units/(.+_(?:sheet|guard|fall|big))', f)[1], {}): pass # many pages at once: these stay packed in memory, a quarter of what they would take
    elif (sized(f) or not f.endswith('_sheet.webp')) and f.split('/')[1] not in KEEP:
        t = re.sub(r'compress/mode=\d', 'compress/mode=1', t)
        t = re.sub(r'compress/lossy_quality=\S+', 'compress/lossy_quality=' + ('0.81' if sized(f) else '0.86'), t)
        if sized(f): t = re.sub(r'mipmaps/generate=\w+', 'mipmaps/generate=false', t) # already the size they are shown at
    if os.path.exists(o + '.import') and re.findall(r'^(?:compress|mipmaps).*', open(o + '.import').read(), re.M) == re.findall(r'^(?:compress|mipmaps).*', t, re.M): return
    open(o + '.import', 'w').write(t)
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    open('build/.gdignore', 'a').close()
    rest = [f for f in subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True, check=True).stdout.split('\n')
        if f and os.path.exists(f) and f.split('/')[0] not in ('tools', 'docs', '.gitignore', '.gitattributes') and not f.endswith(('.webp', '.webp.import'))]
    for d, sub, names in os.walk(OUT):
        if d == OUT and '.godot' in sub: sub.remove('.godot')
        for n in names:
            f = os.path.join(d, n)[len(OUT):]
            if not f.endswith(('.webp', '.webp.import')) and f not in rest: os.remove(OUT + f)
    for f in rest:
        os.makedirs(os.path.dirname(OUT + f) or OUT, exist_ok=True)
        if newer(f, OUT + f): shutil.copy2(f, OUT + f)
    F = glob.glob('assets/**/*.webp', recursive=True)
    F = [f for f in F if f not in SKIP]
    for f in glob.glob(OUT + 'assets/**/*.webp', recursive=True):
        if f[len(OUT):] not in F: os.remove(f); os.path.exists(f + '.import') and os.remove(f + '.import')
    with Pool(4) as p: p.map(one, F, 4)
    for k, v in S.items():
        if k.endswith('_field'):
            for a in ('w', 'h', 'px', 'py', 'ppm'): v[a] *= KF
            v['w'], v['h'] = round(v['w']), round(v['h'])
        if not (k.endswith(('_sheet', '_guard', '_fall', '_big')) and ('tip' in v or k in SEA)): continue
        if k in SEA: v['ppm0'] = v['ppm'] # what the game's sizes for creatures were made for
        for a in [a for a in ('py', 'ppm') if a in v]: v[a] *= small(k)
        for a in [a for a in ('fr', 'tip', 'edge') if a in v]: v[a] = [[round(x * small(k), 3) for x in q] for q in v[a]]
    json.dump(S, open(OUT + 'data/sheets.json', 'w'))
