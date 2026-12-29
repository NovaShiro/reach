# Tells the editor that pictures imported by tools/import.sh are up to date, so exporting does not import them all again.
# Only pictures whose source and result both match their recorded checksums are marked; one marked before is read again only if its files are newer.
import glob, hashlib, os, re
def md5(p): return hashlib.md5(open(p, 'rb').read()).hexdigest()
def number(uid):
    n = 0
    for c in uid: n = n * 34 + (ord(c) - 97 if c.isalpha() else ord(c) - 48 + 25)
    return n & 0x7FFFFFFFFFFFFFFF
def note(f):
    try:
        l = OLD.get(f, '')
        if l:
            q = l.split('::'); t = os.path.getmtime(f); dest = l.split('<>res://')[1].rstrip(':')
            if q[3] == str(int(t)) and q[4] == str(int(os.path.getmtime(f + '.import'))) and t <= os.path.getmtime(dest) <= os.path.getmtime(F[0]): return l
        i = open(f + '.import').read()
        dest = re.search(r'^path="res://(.*)"', i, re.M).group(1)
        m = open(re.sub(r'\.[a-z0-9]+$', '.md5', dest)).read()
        if 'source_md5="%s"' % md5(f) not in m or 'dest_md5="%s"' % md5(dest) not in m: return ''
        uid = number(re.search(r'^uid="uid://(.*)"', i, re.M).group(1))
        return '%s::CompressedTexture2D::%d::%d::%d::1::::<><><>0<>0<>%s<>res://%s::' % (os.path.basename(f), uid,
            os.path.getmtime(f), os.path.getmtime(f + '.import'), md5(f + '.import'), dest)
    except Exception: return ''
F = glob.glob('.godot/editor/filesystem_cache*'); OLD = {}
if F:
    d = ''
    for l in open(F[0]).read().split('\n'):
        if l.startswith('::res://'): d = l.split('::')[1][6:]
        elif l.split('::')[0].endswith('.webp'): OLD[d + l.split('::')[0]] = l
    todo = {}
    for f in sorted(glob.glob('assets/**/*.webp', recursive=True)): todo.setdefault(os.path.dirname(f) + '/', []).append(f)
    d = ''; out = []; ok = bad = 0
    def add(d):
        global ok, bad
        for f in todo.pop(d, []):
            l = note(f)
            if l: out.append(l); ok += 1
            else: print('to import again:', f); bad += 1
    for l in open(F[0]).read().rstrip('\n').split('\n'):
        if l.startswith('::res://'): d = l.split('::')[1][6:]; out.append(l); add(d); continue
        if l.split('::')[0].endswith('.webp'):
            if '-v' in os.sys.argv and l not in out: print('changed', l[:150])
            continue
        out.append(l)
    for d in list(todo): out.append('::res://%s::0' % d); add(d)
    open(F[0], 'w').write('\n'.join(out) + '\n'); print(ok, 'pictures up to date,', bad, 'not')
