"""Makes all music and sound effects: python3 tools/audio/make_audio.py [name ...]
Everything is composed and layered here for this game and played on real recorded instruments (lib.py says which).
The recordings are not in this repository: tools/audio/get_samples.sh fetches them into build/samples (2 GB)."""
import sys
from concurrent.futures import ProcessPoolExecutor
from lib import *
N = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
def mid(s): return N[s[0]] + (1 if '#' in s else -1 if 'b' in s else 0) + 12 * int(s[-1]) + 12
_i = {}
def I(p):
    if p not in _i: _i[p] = Inst(p)
    return _i[p]
ZITHER, ZSOFT, ZVIB, HARP = 'Dan Tranh/Normal _ff_', 'Dan Tranh/Normal _mf_', 'Dan Tranh/Vibrato _ff', 'Concert Harp _mf'
CELLO, VIOLA, VIOLIN, BASS = 'Cello Section/susvib _v1', 'Viola Section/susvib _v1', 'Violin Section/susVib _v1', 'Contrabass/SusVib _v1'
CELLOL, VIOLINL = 'Cello Section/susvib _v3', 'Violin Section/susVib _v2'
CSPIC, VSPIC, BSPIC, NSPIC = 'Cello Section/spic _v2', 'Viola Section/spic _v2', 'Contrabass/Spic _v', 'Violin Section/Spic _v2'
CTREM, VTREM, BTREM = 'Cello Section/trem _v1', 'Violin Section/Trem _v', 'Contrabass/Trem _v1'
HORN, TROMB, FLUTE, FLSTAC = 'F Horn/sus _v3', 'Trombone/sus _v3', 'Flute/expvib', 'Flute/stac _v2'
CPIZZ, BPIZZ, VPIZZ, CHIME, TUBULAR, GLASS = 'pizzT _v2', 'Contrabass/Pizz _v1', 'Violin Section/Pizz _v1', 'Hand Chimes', 'Tubular Bells 1', 'Wine Glasses/Sustains/Slow'

class Song(Mix):
    def __init__(s, name, bpm, bars, ir=None): s.name = name; s.B = 60 / bpm; s.r = rng(name); s.ir = ir if ir is not None else room(name); super().__init__(s.B * 4 * bars, True)
    def at(s, beat, loose=.008): return beat * s.B + s.r.normal(0, loose) + .02
    def n(s, inst, m, beat, dur=None, g=.5, pan=0.0, wet=.3, **k): s.add(I(inst).note(mid(m) if isinstance(m, str) else m, dur * s.B if dur else None, s.r.uniform(.88, 1.0), **k), s.at(beat), g, pan, wet)
    def line(s, inst, txt, beat, g=.5, pan=0.0, wet=.35, hold=1.0, up=0, **k):
        """'A4:3 Bb4:1 -:2' : note and beats; a leading ' marks a quick grace note from above."""
        for w in txt.split():
            if w == '|': continue
            m, d = w.split(':'); d = float(d)
            if m[0] != '-':
                gr = m[0] == "'"; m = mid(m.strip("'")) + up
                if gr: s.n(inst, m + 2, beat - .12, .12 if inst in (FLUTE,) else None, g * .5, pan, wet)
                s.n(inst, m, beat, d * hold if inst not in (ZITHER, ZSOFT, ZVIB, HARP, CPIZZ, BPIZZ, VPIZZ) else None, g, pan, wet, **k)
            beat += d
    def hit(s, pat, beat, g=.5, pan=0.0, wet=.25, rate=1.0, sec=None, loose=.006):
        f = find(pat); x = raw(f[s.r.integers(len(f))]); x = play(x, rate * s.r.uniform(.985, 1.015))
        if sec: x = fade(x[:int(sec * SR)], 0, sec * .5)
        s.add(x, s.at(beat, loose), g * s.r.uniform(.88, 1), pan, wet)
    def swell(s, pat, beat, g=.4, wet=.4, pan=0.0):
        """A cymbal or gong roll that peaks exactly on the beat."""
        x = raw(find(pat)[0]); k = int(np.argmax(np.convolve(np.abs(x).max(1), np.ones(2000) / 2000, 'same'))); s.add(x, beat * s.B - k / SR, g, pan, wet)
    def done(s, db=-20, hi=None, air=1.0):
        y = s.render(s.ir); y = y + filt(y, 1500, None, 1) * .9 * air + filt(y, 4500, None, 1) * 1.1 * air; # phones have small speakers: more of the pluck, bow and breath
        y = filt(np.concatenate([y[-SR:], y]), 32, hi)[SR:]; write('music_' + s.name, y, db); print(s.name, round(s.len / SR, 1), 's')
BIG, STICK, HAND = 'giant/mallet hit_f', 'giant/sticks hit_m', 'giant/hand hit_m'
DEEP, FRAME, FMUTE = 'Bass Drum 2/bassdrum_hit_f', 'HDrumL_Hit_v3', 'HDrumS_HitMuted_v3'

def m_title():
    s = Song('title', 63, 24, room('hall', 3.6, 4200, 1200)); ch = [('D2', 'A2', 'D3', 'F3'), ('Bb1', 'F2', 'D3', 'F3'), ('G1', 'D2', 'Bb2', 'D3'), ('A1', 'E2', 'A2', 'D3')]
    for b in range(0, 24, 2):
        c = ch[(b // 2) % 4]; t = b * 4
        s.n(BASS, c[0], t, 8.2, .2, 0, .4, att=1.0, rel=1.6)
        for m, p in zip(c[1:], (-.35, .3, .1)): s.n(CELLO, m, t, 8.2, .15 if b >= 4 else .1, p, .5, att=1.6, rel=2.0)
        if b >= 8: s.n(VIOLIN, mid(c[3]) + 12, t, 8.2, .06 + .03 * (b >= 16), -.4, .7, att=2.5, rel=2.0)
        if b % 8 == 0: s.hit('Gong/gong_hit_p', t, .3, .2, .6, .8); s.n(TUBULAR, 'D3', t, None, .2, -.2, .8)
        if b >= 8 and b % 4 == 0: s.hit(DEEP, t, .3, 0, .5, .9)
    z = [(0, "A4:1.5 Bb4:.5 A4:2 -:4"), (8, "'D5:1.5 Bb4:.5 A4:1 G4:1 A4:4"), (16, "D4:1 G4:1 A4:1 Bb4:1 'A4:4"), (24, "G4:1 'F4:1 E4:1 D4:1 A3:4"), (64, "A4:.5 D5:.5 E5:1 F5:2 E5:1 D5:3"), (72, "D5:.5 F5:.5 A5:1 G5:2 F5:4"), (80, "Bb4:1 D5:1 'G5:2 F5:1 D5:3"), (88, "E5:1 D5:1 A4:2 D4:4")]
    for b, t in z: s.line(ZVIB, t, b, .42, .18, .5)
    for b in range(8, 24):
        c = ch[(b // 2) % 4]
        for i, k in enumerate((1, 2, 3, 2)): s.n(HARP, mid(c[k]) + (12 if i == 2 else 0), b * 4 + i, None, .15, -.3, .5)
    s.line(FLUTE, "A4:3 Bb4:1 A4:2 G4:2 | F4:1.5 G4:.5 D4:5 -:1 | D4:1 G4:1 Bb4:3 A4:1 G4:2 | A4:7 -:1", 32, .3, -.1, .7, rel=.35, att=.06)
    s.line(FLUTE, "D5:3 C5:1 A4:4 | Bb4:2 A4:1 G4:1 F4:4 | G4:2 Bb4:2 D5:3 C5:1 | A4:7 -:1", 64, .26, -.1, .7, rel=.35, att=.06)
    s.done(-20.5)

def m_town():
    s = Song('town', 76, 32, room('street', 2.4, 4600, 1500)); ch = [('D2', 'A3', 'D4', 'F4', 'A4'), ('Bb1', 'F3', 'Bb3', 'D4', 'F4'), ('C2', 'G3', 'C4', 'E4', 'G4'), ('A1', 'E3', 'A3', 'C4', 'E4')] * 2
    ch[4:8] = [('G1', 'G3', 'Bb3', 'D4', 'G4'), ('D2', 'A3', 'D4', 'F4', 'A4'), ('Eb2', 'G3', 'Bb3', 'Eb4', 'G4'), ('A1', 'E3', 'A3', 'D4', 'E4')]
    for b in range(32):
        c = ch[b % 8]; t = b * 4; full = b >= 8
        s.n(BPIZZ, c[0], t, None, .3, 0, .25)
        if b % 2: s.n(BPIZZ, mid(c[0]) + 7, t + 2.5, None, .18, 0, .25)
        for i, k in enumerate((1, 3, 2, 4, 3, 2) if b % 4 < 3 else (1, 2, 3, 4, 3, 1)): s.n(ZSOFT, c[k], t + (0, .5, 1, 2, 2.5, 3)[i], None, (.24, .15, .17, .22, .14, .15)[i], (.35, .45)[i % 2], .35)
        if full:
            for m, p in ((c[1], -.4), (c[3], .3)): s.n(VIOLA, m, t, 4.1, .085, p, .5, att=.7, rel=.9)
            s.n(CELLO, mid(c[0]) + 12, t, 4.1, .1, .05, .45, att=.6, rel=.9)
        s.hit('HDrumL_Hand', t, .22, -.15, .3, .9)
        if full: s.hit('HDrumS_Hand', t + 2.5, .1, .25, .3); s.hit('LogDrumLo_MedM_v1', t + 3, .09, .4, .4)
        if b % 8 == 0: s.hit('Nepalese HB_', t, .12, -.5, .7, .75)
        if b % 8 == 7: s.hit('Mark Trees windchimes_slowAsc', t + 1, .06, .5, .6)
    m = "A4:1.5 D5:.5 C5:1 A4:1 | F4:1 G4:.5 F4:.5 D4:2 | E4:1.5 G4:.5 C5:1 G4:1 | A4:3 -:1 | Bb4:1.5 A4:.5 G4:1 D4:1 | F4:1 G4:1 A4:2 | G4:1 Bb4:1 'Eb5:1 D5:1 | A4:3 -:1"
    s.line(FLUTE, m, 32, .27, -.15, .55, rel=.2, att=.03); s.line(ZVIB, m, 64, .4, .1, .45); s.line(FLUTE, m, 96, .22, -.15, .55, rel=.2, att=.03)
    s.line(VIOLIN, "D5:4 | Bb4:4 | C5:4 | C5:2 A4:2 | D5:4 | D5:4 | Bb4:4 | E4:2 A4:2", 96, .09, .35, .6, rel=.6, att=.4)
    s.done(-21)

def m_market():
    s = Song('market', 104, 32, room('shop', 1.5, 5000, 1800)); r = ['G1', 'G1', 'Eb2', 'D2', 'G1', 'C2', 'Eb2', 'D2']; ch = [('G3', 'Bb3', 'D4'), ('G3', 'Bb3', 'D4'), ('G3', 'Bb3', 'Eb4'), ('F#3', 'A3', 'D4'), ('G3', 'Bb3', 'D4'), ('G3', 'C4', 'Eb4'), ('G3', 'Bb3', 'Eb4'), ('F#3', 'A3', 'C4')]
    for b in range(32):
        t = b * 4; c = ch[b % 8]; a = mid(r[b % 8])
        for q, k in ((0, 0), (1.5, 7), (2, 12), (3, 7)): s.n(BPIZZ, a + k, t + q, None, .2 if q == 0 else .13, 0, .15)
        for q in (1, 2.5, 3.5) if b % 2 else (1, 3):
            for m, p in zip(c, (-.3, 0, .3)): s.n(CPIZZ, m, t + q, None, .15, p, .25)
        for i in range(8): s.hit('Shaker, Small' if False else "Camo's Shaker", t + i * .5, .05 + .05 * (i % 2), .5, .15)
        s.hit('Woodblock wood_click_mp', t + 1.5, .1, -.5, .3, .8); s.hit('LogDrumHi_MedM_v2', t + 3, .12, -.35, .3); s.hit('HDrumL_HitMuted_v2', t, .13, 0, .2)
        if b % 4 == 3: s.hit('LogDrumLo_MedM_v2', t + 3.5, .14, .35, .3); s.hit('Finger Cymbals', t + 2, .06, .6, .5)
        if b >= 16: s.n(VIOLA, c[2], t, 4, .06, .3, .4, att=.4, rel=.5)
    m = "G4:.5 Bb4:.5 D5:1 C#5:.5 D5:.5 Bb4:1 | G4:1 -:.5 F#4:.5 G4:2 | Bb4:.5 Eb5:.5 G5:1 F5:.5 Eb5:.5 Bb4:1 | A4:1.5 F#4:.5 D4:2 | D5:.5 D5:.5 G5:1 F5:.5 D5:.5 Bb4:1 | C5:1 Eb5:1 'G5:2 | F5:.5 Eb5:.5 D5:.5 Bb4:.5 G4:1 Bb4:1 | A4:.5 C5:.5 F#4:1 D4:2"
    s.line(ZITHER, m, 32, .34, .15, .3); s.line(FLSTAC, m, 64, .26, -.2, .4, hold=.7); s.line(ZITHER, m, 96, .3, .15, .3); s.line(FLSTAC, m, 96, .18, -.2, .4, hold=.7)
    s.done(-21)

def m_deep():
    s = Song('deep', 60, 24, room('cave', 5.0, 2600, 900, .04)); r = ['D2', 'D2', 'Eb2', 'D2', 'Bb1', 'C2']
    for b in range(0, 24, 2):
        t = b * 4; a = mid(r[(b // 2) % 6])
        s.n(BTREM, a - 12 if a - 12 >= 28 else a, t, 8.5, .15, 0, .5, att=2, rel=2.5); s.n(CELLO, a + 7, t, 8.5, .12, -.3, .6, att=2, rel=2.5); s.n(CELLO, a + 12, t + 2, 6, .08, .3, .6, att=2, rel=2.5)
        if b % 4 == 2: s.n(GLASS, 'D5' if b % 8 == 2 else 'Eb5', t, 7, .05, (-.6, .6)[b % 8 == 2], .9, att=2, rel=2)
        s.hit('Bass Drum 2/bassdrum_hit_pp', t, .42, 0, .5, .8); s.hit('Bass Drum 2/bassdrum_hit_pp', t + .62, .26, 0, .5, .8)
        if b % 8 == 0: s.hit('Gong/gong_hit_pp', t, .3, .2, .7, .7)
        if b % 8 == 4: s.hit('susp_FX_scrape_1', t + 3, .05, -.5, .9, .6); s.hit('Nepalese HB_1', t + 5, .1, .5, .9, .6)
    for b, t in ((8, "A4:1 Bb4:3 -:4"), (22, "'D5:1.5 Bb4:.5 A4:4"), (40, "Eb4:1 D4:1 Bb3:4"), (54, "A4:.5 Bb4:.5 D5:2 'A4:3"), (72, "G4:1 Eb4:1 D4:4"), (84, "Bb4:1 A4:5")): s.line(ZVIB, t, b, .3, .25, .8)
    s.line(FLUTE, "D4:4 Eb4:2 D4:6 -:4 Bb3:3 C4:1 D4:8", 56, .16, -.3, .9, rel=.8, att=.4)
    s.done(-22.5)

def drums(s, b, kind, lead=False):
    """One bar of the big drums. kind: 0 soft pulse, 1 march, 2 full."""
    t = b * 4
    for q, v in {0: [(0, 1), (2.5, .5)], 1: [(0, 1), (1.5, .6), (2, .75), (3.5, .55)], 2: [(0, 1), (.75, .55), (1.5, .8), (2.5, .9), (3, .5), (3.5, .7)]}[kind]: s.hit(BIG, t + q, 1.05 * v, 0, .25, .92 if q else .85); 
    s.hit(DEEP, t, .62 if kind else .4, 0, .25)
    if kind == 2: s.hit(DEEP, t + 2.5, .38, 0, .25)
    for i in range(16 if kind == 2 else 8):
        q = i * (.25 if kind == 2 else .5)
        if kind and q % 1: s.hit(STICK, t + q, (.2 if i % 2 else .3) * (1.2 if kind == 2 else 1), (-.45, .45)[i % 2], .25, 1.25, .5)
    if kind:
        for q in (1, 3): s.hit(FRAME, t + q, .5, .2, .3, .95); s.hit('claves_mp', t + q, .11, -.3, .35, .7)
    if lead:
        for i in range(8): s.hit(BIG if i % 2 else FRAME, t + 2 + i * .25, .16 + .05 * i, -.4 + .11 * i, .3, 1.15 - .03 * i)

def fight(name, bpm, form, roots, osti, tune, tune2, zith, low, db):
    """form: one letter per 4 bars. i: drums and strings, a: tune in the horns, b: zither, c: drums alone, A: tune with everything."""
    s = Song(name, bpm, len(form) * 4, room('field', 2.2, 5200, 1500)); L = len(roots); seen = {}
    for g, f in enumerate(form):
        for j in range(4):
            b = g * 4 + j; t = b * 4; a = mid(roots[(b if L > 4 else j) % L]) if f not in 'c' else mid(roots[0])
            drums(s, b, {'i': 1, 'a': 1, 'b': 1, 'c': 2, 'A': 2, 'o': 0}[f], j == 3 and g % 2 == 1)
            if f != 'o':
                for i in range(16):
                    m = a + osti[i % len(osti)]; acc = i % 4 == 0
                    s.n(CSPIC, m, t + i * .25, .3, (.36 if acc else .22), -.25, .2, rel=.08)
                    if f in 'Ai' and i % 2 == 0: s.n(VSPIC, m + 12, t + i * .25, .3, .19, .35, .25, rel=.08)
                for q in (0, 1.5, 2.5) if f != 'c' else (0, 2): s.n(BSPIC, a, t + q, 5e-1, .46, .05, .15, rel=.1)
            if f in 'aAbo':
                for m, p in ((a + 12, -.3), (a + 19, .3)): s.n(CELLOL if f == 'A' else CELLO, m, t, 4, .09, p, .4, att=.08, rel=.4)
            if f == 'b' or f == 'A': s.n(VTREM, a + 36 if a + 36 < 84 else a + 24, t, 4, .075, -.4, .5, att=.2, rel=.4)
            if low and f in 'Aai': s.n(TROMB, a + 12 if a < 38 else a, t, 1.4, .17, .15, .4, rel=.25); s.n(TROMB, a + 12 if a < 38 else a, t + 2.5, 1.2, .12, .15, .4, rel=.25)
        t = g * 16; k = seen.get(f, 0); seen[f] = k + 1
        if f in 'aA':
            m = tune[k % 2] if f == 'a' else tune2[k % 2]
            s.line(HORN, m, t, .29 if f == 'a' else .32, -.12, .45, rel=.18, att=.015)
            if f == 'A': s.line(VIOLINL, m, t, .17, .3, .45, up=12, rel=.18, att=.02); s.line(TROMB, m, t, .15, .15, .4, up=-12 if low else 0, rel=.18)
        if f in 'bo': s.line(ZITHER, zith[k % len(zith)], t, .42, .15, .3)
        if g % 2 == 0: s.hit('susp_hit_softmall_f', t, .14, .3, .4)
        if f in 'Ac' or g == 0: s.hit('Gong/gong_hit_mf', t, .3 if low else .2, -.2, .5, .85)
        if form[(g + 1) % len(form)] in 'aA' and f not in 'aA': s.swell('Suspended Cymbal 1 cresc_2s', t + 16, .16)
    s.done(db)
def m_battle():
    fight('battle', 138, 'iiaabbciAA', ['D2', 'D2', 'Bb1', 'G1', 'D2', 'G1', 'C2', 'A1'], [0, 0, 7, 0, 12, 7, 0, 7],
        ["D4:1.5 A4:1.5 G4:1 | F4:3 E4:1 | F4:1.5 G4:1.5 A4:1 | Bb4:2 A4:2", "D5:1.5 C5:1.5 A4:1 | G4:3 F4:1 | G4:1.5 A4:1.5 C5:1 | A4:4"],
        ["D4:1.5 A4:1.5 G4:1 | F4:3 E4:1 | F4:1.5 G4:1.5 A4:1 | Bb4:2 A4:2", "D5:1.5 C5:1.5 A4:1 | G4:2 Bb4:2 | C5:1.5 Bb4:.5 A4:1 G4:1 | A4:4"],
        ["D5:.5 A4:.5 Bb4:.5 A4:.5 D5:1 F5:1 | E5:.5 D5:.5 A4:.5 D5:.5 F4:1 A4:1 | Bb4:.5 D5:.5 F5:.5 D5:.5 'G5:1 F5:1 | D5:.5 Bb4:.5 G4:.5 Bb4:.5 A4:2",
         "A5:.5 G5:.5 F5:.5 D5:.5 'A5:1 F5:1 | G5:.5 F5:.5 D5:.5 Bb4:.5 D5:2 | E5:.5 G5:.5 C5:.5 E5:.5 D5:.5 C5:.5 A4:1 | A4:.5 Bb4:.5 A4:.5 G4:.5 E4:1 A4:1"], False, -20)
def m_boss():
    fight('boss', 152, 'oiaabciaAAc', ['D2', 'Eb2', 'D2', 'C2', 'Bb1', 'C2', 'Eb2', 'A1'], [0, 0, 1, 0, 0, 7, 6, 0],
        ["D4:3 Eb4:1 | Bb3:2 G3:2 | A3:3 Bb3:1 | C4:2 G3:2", "D4:3 F4:1 | Eb4:2 C4:2 | Bb3:2 Eb4:2 | 'E4:2 C#4:2"],
        ["D4:2 A4:2 | Bb4:3 G4:1 | A4:2 F4:1 D4:1 | Eb4:2 C4:2", "D5:3 Bb4:1 | C5:2 G4:2 | Bb4:2 G4:1 Eb4:1 | E4:2 C#4:2"],
        ["D4:1.5 Eb4:.5 A4:2 | Bb4:1 G4:1 Eb4:2 | D4:1 A4:1 'Bb4:2 | G4:1 Eb4:1 C4:2", "D5:.5 Eb5:.5 D5:.5 A4:.5 Bb4:1 F4:1 | G4:.5 Bb4:.5 C5:.5 Eb5:.5 'C5:2 | Eb5:.5 D5:.5 Bb4:.5 G4:.5 Eb4:2 | E4:.5 A4:.5 C#5:.5 E5:.5 C#5:1 A4:1"], True, -19.5)
def m_arena():
    fight('arena', 124, 'cibbaAbA', ['D2', 'D2', 'C2', 'C2', 'Bb1', 'C2', 'D2', 'D2'], [0, 12, 7, 12, 0, 12, 7, 5],
        ["D4:1 F4:1 G4:1 A4:1 | 'A4:3 G4:1 | E4:1 G4:1 C5:1 G4:1 | E4:4", "D4:1 F4:1 Bb4:2 | C5:1 Bb4:1 G4:2 | A4:3 G4:1 | D4:4"],
        ["A4:1 D5:1 C5:1 A4:1 | G4:1 F4:1 D4:2 | E4:1 G4:1 C5:2 | Bb4:1 G4:1 E4:2", "F4:1 Bb4:1 D5:2 | C5:1.5 Bb4:.5 G4:2 | A4:2 C5:2 | D5:4"],
        ["D5:.5 C5:.5 A4:.5 G4:.5 A4:1 D5:1 | F5:.5 D5:.5 C5:.5 A4:.5 'D5:2 | E5:.5 D5:.5 C5:.5 G4:.5 C5:1 E5:1 | G5:.5 E5:.5 D5:.5 C5:.5 G4:2", "F5:.5 D5:.5 Bb4:.5 D5:.5 F5:1 G5:1 | E5:.5 G5:.5 C5:.5 E5:.5 G4:2 | A4:.5 C5:.5 D5:.5 F5:.5 'A5:1 G5:1 | F5:.5 D5:.5 C5:.5 A4:.5 D5:2"], False, -20.5)
MUSIC = [m_title, m_town, m_market, m_deep, m_battle, m_boss, m_arena]

if __name__ == '__main__':
    import sounds
    want = sys.argv[1:]; os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as ex:
        for f in [ex.submit(g) for g in MUSIC + sounds.GROUPS if not want or g.__name__ in want]: f.result()
