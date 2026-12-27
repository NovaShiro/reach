#!/bin/bash
# Imports changed pictures in several small projects side by side, far faster than one long import.
# tools/import.sh WORKERS [name part ...]   Only files whose import is missing or out of date are done.
cd "$(dirname "$0")/.."; R=$PWD; N=$1; shift; T=$(mktemp -d)
python3 - "$T" "$N" "$@" <<'P'
import sys,glob,os,hashlib,re,shutil
T,N,pat=sys.argv[1],int(sys.argv[2]),sys.argv[3:]
todo=[]
for f in sorted(glob.glob('assets/**/*.webp',recursive=True)):
    if pat and not any(p in f for p in pat): continue
    try:
        i=open(f+'.import').read(); d=re.search(r'^path="res://(.*)"',i,re.M).group(1)
        m=open(re.sub(r'\.[a-z0-9]+$','.md5',d)).read(); s=hashlib.md5(open(f,'rb').read()).hexdigest()
        old='source_md5="%s"'%s in m and os.path.exists(d) and os.path.getmtime(d)>=os.path.getmtime(f)
    except Exception: old=False
    if not old: todo.append(f)
todo.sort(key=lambda f:-os.path.getsize(f)*(4 if '_sheet' in f else 1))
for k,f in enumerate(todo):
    w=k%(2*N); w=w if w<N else 2*N-1-w
    d=f'{T}/{w}/'+f; os.makedirs(os.path.dirname(d),exist_ok=True); shutil.copy2(f,d)
    if os.path.exists(f+'.import'): shutil.copy2(f+'.import',d+'.import')
print(len(todo),'pictures to import')
P
[ -n "$(ls "$T")" ] || { rm -rf "$T"; exit 0; }
for w in "$T"/*/; do (cd "$w" || exit 1; grep -vE "^(GameTheme|theme/|run/main)" "$R/project.godot" | sed '/^\[autoload\]/,/^\[/{/^[A-Za-z]*="\*/d}' > project.godot; godot --headless --import >log.txt 2>&1; grep -iE "error" log.txt | head -5
 mkdir -p "$R/.godot/imported"; cp -p .godot/imported/* "$R/.godot/imported/"; (cd assets; find . -name "*.import" -exec cp --parents -p {} "$R/assets/" \;)) & done; wait; rm -rf "$T"; cd "$R"; python3 tools/import_note.py
