"""The sound effects. Each is layered from recordings and shaped air; common ones have several takes (sfx_hit_1, _2 ...)."""
from lib import *
def air(name, sec, path, q=.55, attack=.3, low=0.0):
    """Moving air: noise whose pitch follows path [(time 0-1, hz)], loudest at attack (0-1)."""
    r = rng(name); n = int(sec * SR); W = 1024; H = 256; o = np.zeros((n + W, 2)); w = np.hanning(W); f = np.fft.rfftfreq(W, 1 / SR) + 1
    for i in range(0, n, H):
        t = i / n; c = np.exp(np.interp(t, [p[0] for p in path], np.log([p[1] for p in path])))
        g = np.exp(-(np.log(f / c) / q) ** 2) + low * (f < c) * .3; e = (t / attack) ** 1.8 if t < attack else max(0, 1 - (t - attack) / (1 - attack)) ** 2.2
        for k in (0, 1): o[i:i + W, k] += np.fft.irfft(np.fft.rfft(r.standard_normal(W) * w) * g) * w * e
    o = o[:n]; return o / np.abs(o).max()
def fire(name, sec, crack=1.0):
    r = rng(name); n = int(sec * SR); b = filt(np.cumsum(r.standard_normal((n, 2)), 0), 45, 900, 2); b /= np.abs(b).max(); t = np.arange(n) / SR
    m = np.interp(t, np.arange(0, sec + .1, .045), r.uniform(.45, 1, len(np.arange(0, sec + .1, .045)))); b = b * m[:, None] + filt(r.standard_normal((n, 2)), 700, 5000) * .05 * m[:, None]
    for _ in range(int(sec * 34 * crack)):
        i = r.integers(0, n - 900); k = np.exp(-np.arange(900) / r.uniform(20, 160))[:, None] * r.standard_normal((900, 2)) * r.uniform(.08, .42); b[i:i + 900] += filt(k, r.uniform(700, 3500))
    return b
def debris(name, sec, n, lo=.35, hi=.9):
    """Stones coming down: wooden and drum knocks at odd speeds, thinning out."""
    r = rng(name); o = Mix(sec); f = find('slitdrum ff') + find('giant/hand hit_f') + find('HDrumL_HitMuted_v3')
    for i in range(n): x = play(raw(f[r.integers(len(f))]), r.uniform(lo, hi)); o.add(fade(x[:int(.22 * SR)], 0, .18), .02 + (sec - .3) * r.random() ** 1.7, r.uniform(.12, .5), r.uniform(-.6, .6), 0)
    return o.b
def glassy(name, sec, n, lo=.8, hi=1.7):
    r = rng(name); o = Mix(sec); f = find('Triangles _v1 Hit_') + find('triangle hit_mp muted') + find('BellTree_Hit') + find('wood_click_pp')
    for i in range(n): x = play(raw(f[r.integers(len(f))]), r.uniform(lo, hi)); o.add(fade(x[:int(r.uniform(.08, .5) * SR)], 0, .07), (sec - .5) * r.random() ** 2, r.uniform(.1, .4), r.uniform(-.7, .7), 0)
    return o.b
def smp(pat, i=0, rate=1.0, sec=None, a=0.0, rel=None, lo=None, hi=None, rev=False):
    f = find(pat); x = play(raw(f[i % len(f)]), rate)
    if sec: x = x[:int(sec * SR)]
    if lo or hi: x = filt(x, lo, hi)
    x = fade(x, a, rel if rel is not None else min(.4, len(x) / SR * .6)); return x[::-1] if rev else x
SMALL, HALL = room('small', .7, 6500, 2500, .004), room('sfxhall', 1.9, 5200, 1500, .012)
def make(name, sec, layers, db, ir=SMALL, peak=.89, bright=None):
    """layers: (sound, at, loudness, wet[, pan])"""
    m = Mix(sec)
    for l in layers: m.add(l[0], l[1], l[2], l[4] if len(l) > 4 else 0, l[3])
    y = m.render(ir); y = filt(y, 38)
    if bright is None: bright = 1.6 if name.split('_')[0] in ('hit', 'crit', 'heavy', 'rock', 'land', 'thunder', 'roar', 'swing', 'win', 'ult') else 0
    if bright: y = y + filt(y, 3000, None, 1) * bright
    write('sfx_' + name, fade(y, 0, min(.3, sec * .4)), db, peak, 5)
def note(inst, m, dur=None, **k): return Inst(inst).note(m, dur, **k)
BIG, DEEP = 'giant/mallet hit_f', 'Bass Drum 2/bassdrum_hit_f'
Z = 'Dan Tranh/Normal _ff_'; ZM = 'Dan Tranh/Normal _mf_'

def ui():
    for i in range(3): make(f'tap_{i+1}', .22, [(smp('wood_click_pp', i, .62, .12), 0, .7, .15), (smp('HDrumS_HitMuted_v2', i, 1.3, .12, hi=1800), 0, .5, .1)], -27)
    make('tick', .5, [(smp('claves_mp', 0, .72, .2), 0, .6, .5), (smp('wood_click_pp', 0, .4, .3), .004, .5, .4)], -24, HALL)
    make('back', .3, [(smp('wood_click_pp', 1, .45, .16), 0, .7, .2), (smp('HDrumL_HitMuted_v2', 0, .95, .16, hi=1200), .01, .6, .1), (air('back', .2, [(0, 1800), (1, 500)], .6, .2), 0, .1, .1)], -27)
    make('open', .5, [(air('open', .42, [(0, 500), (.5, 1900), (1, 900)], .7, .35), 0, .28, .3), (smp('HDrumL_HitMuted_v2', 1, .8, .2, hi=900), .05, .6, .3), (smp('LogDrumLo_MedM_v1', 0, .8, .3), .05, .25, .4)], -26)
    make('error', .5, [(smp('LogDrumLo_MedM_v1', 0, .7, .25, hi=1500), 0, .7, .2), (smp('LogDrumLo_MedM_v1', 0, .62, .3, hi=1300), .13, .75, .25)], -24)
    for i in range(2):
        r = rng('coin%d' % i); L = [(smp('sleighbell2_hit', i, 1.25, .3, lo=2500), 0, .12, .1)]
        for j in range(5): L.append((smp('triangle hit_mp muted', j, r.uniform(1.25, 1.9), .16), .012 + j * r.uniform(.028, .05), r.uniform(.2, .45), .2, r.uniform(-.3, .3)))
        L.append((smp('Finger Cymbals', 0, 1.0, .5, rel=.4), .03, .1, .3)); make(f'coin_{i+1}', .6, L, -25)
    make('buff', 1.5, [(smp('Gliss_Up_Swl_mf', 0, 1.0, .9), 0, .5, .5), (smp('Nepalese HB_2', 0, .9, 1.3), .1, .3, .5), (air('buff', .8, [(0, 500), (1, 2600)], .7, .6), 0, .1, .4)], -23, HALL)
    make('heal', 1.9, [*[(note('Concert Harp _mf', m), i * .075, .4, .5, (-.3, .3)[i % 2]) for i, m in enumerate((62, 65, 69, 72, 77, 81))], (note('Hand Chimes', 74, 1.4, rel=.5), .35, .22, .6), (smp('windchimes_fastAsc', 0, 1, 1.2), .1, .07, .5)], -23, HALL)
    make('level', 2.4, [(smp(BIG, 0, 1, .9), 0, .6, .4), *[(note(Z, m), .02 + i * .085, .5, .4, (-.25, .25)[i % 2]) for i, m in enumerate((62, 69, 74, 77, 81))], (smp('Gong/gong_hit_mp', 0, 1.25, 2.3), .42, .35, .5), (note('Hand Chimes', 74, 1.6, rel=.6), .42, .25, .5)], -22, HALL)
    make('summon', 3.4, [(smp('Suspended Cymbal 1 cresc_1.5s', 0, 1, 1.5, rel=.05), 0, .28, .3), (smp('bassdrum_cresc_short', 0, 1), 0, .4, .3), (smp('Gong/gong_hit_ff', 0, .9, 2.4), .95, .7, .5), (smp(BIG, 1, .85), .95, .8, .4), (smp('Gliss_Up_Med_ff', 0, 1, 1), .95, .4, .5), (note('Tubular Bells 1', 62, 2), 1.0, .3, .6)], -20, HALL)
    make('bell', 5.0, [(note('Tubular Bells 1', 50, 4.8, rel=2), 0, .5, .5), (smp('Gong/gong_hit_mp', 1, .62, 4.8, rel=3, hi=1500), 0, .6, .5), (smp('Nepalese HB_1', 0, .5, 4), 0, .25, .5), (smp(DEEP, 0, .9, .8), 0, .35, .2)], -20, HALL)
    make('win', 5.2, [(smp(BIG, 0, .95), 0, .8, .35), (smp(BIG, 1, 1.05), .28, .6, .35), (smp(BIG, 0, 1), .42, .7, .35), (smp(BIG, 1, .85), .84, 1, .4), (smp(DEEP, 0, .9), .84, .8, .3), (smp('Gong/gong_hit_f', 0, 1, 4), .84, .5, .5),
        *[(note('F Horn/sus _v3', m, 2.6, rel=.9), .84, g, .5, p) for m, g, p in ((50, .3, -.2), (57, .28, .2), (62, .26, 0), (66, .2, .1))], *[(note(Z, m), t, .55, .4) for t, m in ((0, 69), (.28, 69), (.42, 74), (.84, 78), (1.12, 76), (1.4, 78), (1.68, 81))], (smp('susp_hit_softmall_f', 0, 1, 3), .84, .25, .4)], -19, HALL)
    make('lose', 4.6, [(smp('Gong/gong_hit_mp', 0, .6, 4.4, rel=3), 0, .7, .5), (note('Cello Section/susvib _v1', 50, 3.4, rel=1.2, att=.2), 0, .3, .5), (note('Cello Section/susvib _v1', 51, 1.4, rel=.8, att=.3), .1, .18, .5), *[(note('Flute/expvib', m, d, rel=.35, att=.05), t, .3, .7) for t, m, d in ((.2, 69, .8), (.95, 67, .5), (1.4, 63, .7), (2.05, 62, 1.7))]], -21.5, HALL)
def blades():
    for i in range(4): # a cut: air, a short scrape of metal, a small body behind it
        make(f'slash_{i+1}', .5, [(air(f'sl{i}', .26 + .03 * (i % 2), [(0, 900), (.4, 3800 + 500 * i), (1, 1500)], .5, .38), 0, .75, .15), (air(f'sm{i}', .3, [(0, 260), (.4, 700), (1, 250)], .5, .4), 0, .45, .1), (smp('susp_FX_scrape', i, 1.7 + .12 * i, .22, .01, lo=2600), .05, .22, .3), (smp('Finger Cymbals', 0, 1.5 + .1 * i, .3, lo=3000), .08, .05, .4)], -21.5)
    for i in range(2): make(f'swing_{i+1}', .9, [(air(f'sw{i}', .75, [(0, 110), (.6, 620 + 80 * i), (1, 160)], .7, .62), 0, .9, .25), (air(f'sx{i}', .6, [(0, 500), (.65, 2300), (1, 700)], .5, .65), .06, .35, .25), (smp('gong_scrape', i, .8, .7, .3), .05, .16, .4)], -20.5)
    make('blades', 1.3, [*[(smp('susp_FX_scrape', i, 1.3 + .17 * i, .3, .01, lo=2200), i * .07, .2, .4, (-.6, .6)[i % 2]) for i in range(8)], *[(smp('Triangles Triangle3_Hit_v2', i, .8 + .09 * i, .7), .04 + i * .09, .1, .5, (.5, -.5)[i % 2]) for i in range(6)], (air('bl', 1.1, [(0, 400), (.7, 2400), (1, 1200)], .6, .7), 0, .4, .4)], -21, HALL)
def hits():
    for i in range(4): make(f'hit_{i+1}', .42, [(smp('HDrumL_Hit_v3', i, .72 + .05 * i, .3, hi=2600), 0, .9, .15), (smp('slapstick', i, .62 + .05 * i, .1, hi=5200), 0, .42, .15), (smp('giant/hand hit_f', i, .8, .25), 0, .5, .1), (smp('susp_FX_scrape', i, 1.4, .08, lo=2500), .004, .1, .1)], -21)
    for i in range(2): make(f'crit_{i+1}', 1.0, [(smp(BIG, i, .8, .7), 0, .9, .25), (smp('slapstick_rr', i, .7, .15), 0, .6, .2), (smp('Anvil_Hit2_v3', 0, 1.25 + .15 * i, .7, lo=900), .006, .16, .4), (smp('crash_hit_ff_verytight', 0, 1.0, .35), .004, .3, .25), (air(f'cr{i}', .25, [(0, 5000), (1, 900)], .7, .1), 0, .35, .2)], -18.5, HALL)
    for i in range(2): make(f'heavy_{i+1}', 1.5, [(smp(BIG, i, .72), 0, 1, .3), (smp(DEEP, 0, .75), 0, 1, .25), (smp('crash_hit_mp_loose', 0, .7, .9, hi=6000), .005, .2, .35), (debris(f'he{i}', .8, 9), .05, .5, .3), (air(f'hv{i}', .35, [(0, 2200), (1, 200)], .9, .06, 1), 0, .5, .2)], -17.5, HALL)
    make('break', 1.7, [(smp('BrakeDrum1_Hammer_v3', 0, .8, 1), 0, .5, .35), (smp('BrakeDrum2_Hammer3_v3', 0, .62, 1.2), .015, .4, .35), (glassy('brk', 1.2, 26, .6, 1.3), .02, .8, .4), (smp(BIG, 0, .85), 0, .8, .25), (smp('slapstick_rr', 1, .55, .2), 0, .6, .2)], -18.5, HALL)
def elements():
    for i in range(2): make(f'fire_{i+1}', 1.35, [(fade(fire(f'fi{i}', 1.2), .02, .8), 0, .9, .15), (air(f'fa{i}', .6, [(0, 200), (.3, 900), (1, 260)], .9, .22, 1), 0, .8, .2), (smp('giant/mallet hit_mf', 0, .6, .7, hi=700), .02, .7, .2)], -19.5, HALL)
    for i in range(2): make(f'ice_{i+1}', 1.2, [(glassy(f'ic{i}', 1.0, 18, 1.0, 2.0), 0, .8, .4), (smp('claves_mf', i, 1.6, .06), 0, .3, .3), (smp('Ratchet1_Fast', 0, 1.9, .14, lo=1800), .01, .3, .3), (air(f'ia{i}', .7, [(0, 7000), (1, 2600)], .5, .12), 0, .22, .4)], -21, HALL)
    for i in range(2): make(f'rock_{i+1}', 1.4, [(debris(f'ro{i}', 1.2, 20, .3, .75), 0, 1, .2), (smp(DEEP, 0, .7), 0, .8, .2), (smp('BrakeDrum1_YarnM_v2', 0, .4, .5, hi=900), 0, .3, .2), (air(f'ra{i}', .9, [(0, 700), (1, 130)], .9, .08, 1), 0, .45, .2)], -18.5, HALL)
    make('dark_1', 1.5, [(smp('Gong/gong_hit_mf', 0, .7, .75, rev=True, hi=3000), 0, .7, .4), (smp('Didgeridoo1_Bark1', 0, .55, .9, hi=1400), .5, .45, .5), (air('da', 1.2, [(0, 1400), (.5, 300), (1, 120)], .7, .5, .6), 0, .4, .5)], -20, HALL)
    make('dark_2', 1.5, [(smp('gong_scrape', 1, .55, 1.2, .3, hi=3500), 0, .5, .5), (smp('bassdrum_rub', 1, .7, 1.2, .1), 0, .45, .5), (air('db', 1.2, [(0, 300), (.5, 900), (1, 160)], .6, .5, .5), 0, .4, .5)], -20, HALL)
    make('wind', 1.5, [(air('w1', 1.4, [(0, 350), (.35, 1100), (.7, 600), (1, 300)], .5, .35), 0, .8, .3, -.3), (air('w2', 1.4, [(0, 700), (.5, 2300), (1, 800)], .4, .5), 0, .4, .3, .4), (smp('bassdrum_rub', 0, 1, 1), 0, .2, .3)], -20.5, HALL)
    make('water', 1.9, [(smp('OceanDrum_Sus_1', 0, 1.0, 1.8, .25, 1.0), 0, .5, .3), (air('wa', 1.5, [(0, 260), (.4, 1300), (1, 380)], .9, .4, 1), 0, .8, .3), (smp(DEEP, 0, .6, .9), .42, .5, .3), (air('wb', .8, [(0, 4500), (1, 1800)], .8, .15), .5, .3, .4)], -19, HALL)
    for i in range(2): make(f'thunder_{i+1}', 2.0, [(air(f'ta{i}', .16, [(0, 7000), (1, 1500)], 1.1, .04), 0, 1, .4), (smp('slapstick_rr', i, .8, .12), 0, .5, .4), (smp('bassdrum_roll_fast_f_rel', 0, .7, 1.8, 0, 1.6), .02, .7, .4), (air(f'tb{i}', 1.7, [(0, 420), (.2, 160), (1, 80)], 1.0, .05, 1), .02, .9, .4), (smp(DEEP, 0, .62), 0, .9, .3)], -17.5, HALL)
    make('light', 1.3, [(smp('windchimes_fastAsc', 0, 1.1, 1.0), 0, .12, .5), (note('Hand Chimes', 81, 1, rel=.5), 0, .3, .5), (smp('susCymb2_hit_pp1', 0, 1.3, 1.1), 0, .25, .4), (air('li', .6, [(0, 1400), (1, 5200)], .5, .35), 0, .28, .4)], -21.5, HALL)
def great():
    make('ult', 1.9, [(smp('Suspended Cymbal 1 cresc_1.5s', 0, 1.35, 1.1, rel=.12), 0, .25, .3), (smp(BIG, 0, .7), 0, .7, .3), (smp('Gong/gong_hit_mf', 1, .8, 1.8), .02, .5, .4), (air('ul', 1.1, [(0, 180), (.8, 1500), (1, 1900)], .7, .75), 0, .5, .3)], -20, HALL)
    make('fall', 1.0, [(air('fl', .95, [(0, 1700), (.8, 260), (1, 180)], .55, .82, .4), 0, .9, .25), (smp('bassdrum_cresc_short', 0, 1.3, .9, rel=.05), 0, .5, .3)], -21, HALL)
    make('roar', 1.8, [(np.tanh(smp('Didgeridoo1_BarkDown2', 0, .5, 1.4, .06) * 3) * .6, 0, .8, .4), (np.tanh(smp('Didgeridoo1_Bark1', 0, .38, 1.3, .1, hi=1500) * 4) * .5, .05, .6, .4), (smp('gong_scrape', 2, .5, 1.3, .1), .05, .3, .5), (air('ro', 1.4, [(0, 300), (.35, 1200), (1, 260)], .8, .35, 1), 0, .5, .4)], -18.5, HALL)
    B = lambda i=0: [(smp(BIG, i, .62), 0, 1, .35), (smp(DEEP, 0, .6), 0, 1.1, .3), (smp('Gong/gong_hit_f', 0, .7, 2.4, hi=3500), .01, .35, .5), (air('bm%d' % i, .5, [(0, 1600), (1, 110)], 1.0, .05, 1), 0, .7, .3)]
    make('land_fire', 2.6, B() + [(fade(fire('lf', 2.2, 1.3), 0, 1.6), .02, .9, .2), (air('lfa', 1.0, [(0, 1200), (1, 220)], .9, .08, 1), 0, .6, .3)], -16.5, HALL)
    make('land_ice', 2.6, B(1) + [(glassy('lg', 2.0, 46, .55, 1.7), .01, .95, .4), (smp('BrakeDrum2_Hammer3_v3', 0, 1.1, .8), 0, .2, .4), (smp('Ratchet1_Fast', 0, 1.5, .25, lo=1500), 0, .3, .3)], -16.5, HALL)
    make('land_rock', 2.6, B() + [(debris('lr', 2.2, 44, .28, .8), .02, 1.1, .25), (smp('BrakeDrum1_YarnM_v3', 0, .35, .9, hi=700), 0, .5, .3)], -16.5, HALL)
    make('land_dark', 2.8, B(1) + [(smp('Didgeridoo1_Sus2', 0, .5, 2.0, .02, 1.6, hi=900), 0, .5, .5), (smp('gong_scrape', 0, .45, 1.9, .05, 1.2, hi=2500), .1, .45, .6), (air('ld', 1.8, [(0, 700), (1, 90)], .8, .06, 1), 0, .6, .5)], -16.5, HALL)
    make('land_light', 2.8, B() + [(note('Tubular Bells 1', 62, 2.4, rel=1.2), .01, .4, .5), (note('Tubular Bells 1', 69, 2.2, rel=1.2), .03, .25, .5), (smp('susp_hit_softmall_ff', 0, 1, 2.4), 0, .35, .4), (smp('windchimes_desc', 0, 1.1, 1.6), .1, .1, .5)], -16.5, HALL)
    make('land_cut', 2.4, B(1) + [(smp('susp_FX_scrape', 1, 1.1, .5, 0, lo=1800), 0, .4, .4), (smp('Anvil_Hit3_v3', 0, .9, 1.4, lo=600), .01, .22, .5), (smp('crash_hit_fff_loose', 0, 1, 1.9), 0, .35, .4)], -16.5, HALL)
    make('land_thunder', 2.8, B() + [(air('lt', .2, [(0, 7000), (1, 1200)], 1.2, .03), 0, 1, .4), (smp('bassdrum_roll_ff_rel', 0, .65, 2.6, 0, 2.2), .02, .9, .4), (air('lu', 2.4, [(0, 500), (.2, 170), (1, 75)], 1.0, .03, 1), .02, .9, .4)], -16.5, HALL)
GROUPS = [ui, blades, hits, elements, great]
