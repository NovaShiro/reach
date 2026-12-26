#!/usr/bin/env python3
"""Writes the description of every hero skill from its rules, so text and behaviour cannot disagree.
Run after changing data/skills.json:  python3 tools/describe_skills.py"""
import json, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'))
S = json.load(open('skills.json')); H = json.load(open('heroes.json')); ST = json.load(open('statuses.json'))
ROW = ['Vanguard', 'Assault', 'Support']
PICK = {'nearest': 'the nearest enemy', 'weakest': 'the weakest enemy', 'lowest_pct': 'the most wounded enemy', 'strongest': 'the strongest enemy', 'fastest': 'the fastest enemy', 'support': 'an enemy support fighter', 'rear': 'the rearmost enemy'}
def names(l): return ' or '.join(ST[s]['name'] for s in l)
def aim(t):
    p, sh = t['pick'], t['shape']
    if t['side'] == 'ally':
        return {'dead': 'a fallen ally', 'self': 'self'}.get(p, 'the most wounded ally') if sh == 'one' else 'all allies'
    if sh == 'all': return 'all enemies'
    if sh == 'random': return 'random enemies'
    if p[:3] == 'row': return f"the enemy {ROW[int(p[3])]} row" if sh == 'row' else f"an enemy in the {ROW[int(p[3])]} row"
    if sh == 'row': return "the enemy front row" if p == 'nearest' else 'an enemy row'
    if sh == 'lane': return 'a whole line of enemies, front to back'
    if sh == 'multi': return f"the {t.get('count', 2)} weakest enemies"
    return PICK[p]
def who(e, t):
    to = e.get('to', ''); n = e.get('n', 1)
    x = {'': aim(t), 'self': 'self', 'allies': 'all allies', 'others': 'all other allies', 'foes': 'all enemies', 'foe_random': 'a random enemy' if n == 1 else f'{n} random enemies'}.get(to)
    if x is None: x = ('the enemy %s row' if to[0] == 'f' else 'the ally %s row') % ROW[int(to[-1])]
    if e.get('tones'): x = ('other ' if to == 'others' else '') + ' and '.join(c.title() for c in e['tones']) + (' allies' if to in ('allies', 'others') else ' fighters')
    return x
def cond(e, plural):
    c = e.get('if', {})
    if 'target_has' in c: return (' that are ' if plural else ' if ') + names(c['target_has'])
    return ''
def describe(a):
    out = []; t = a['target']; last = None
    for e in a['effects']:
        w = who(e, t); turns = e.get('turns', 0); ch = e.get('chance', 100); d = e['do']
        if d == 'damage':
            h = e.get('hits', 1); k = {'phys': 'physical', 'spirit': 'spiritual'}[e['type']]
            s = f"Deals {round(e['coef']*100)}% {k} damage{f' {h} times' if h > 1 else ''} to {w}" + cond(e, True)
            if e.get('vs'): s += f", {round(e['bonus']*100)}% more if {names(e['vs'])}"
            if e.get('resolve'): s += '. Breaks Resolve faster'
            last = w
        elif d == 'status':
            n = ST[e['id']]['name']; tt = f"{turns} turn{'s' if turns > 1 else ''}"
            good = ST[e['id']]['kind'] == 'buff'; tail = '' if w == last else f" {'to' if good else 'on'} {w}"
            s = (f"Gives {n}" if good else (f"{ch}% chance of {n}" if ch < 100 else f"Inflicts {n}")) + tail + cond(e, True) + f" for {tt}"
            last = w
        elif d == 'burst':
            s = f"Sets off {names([e['id']])} on {'them' if w == last else w} for {round(e['coef']*100)}% damage per stack"
        elif d == 'heal': s = f"Heals {w} for {round(e['coef']*100)}% spiritual attack"; last = w
        elif d == 'heal_pct': s = f"Restores {round(e['pct'])}% health to {w}"; last = w
        elif d == 'shield': s = f"Shields {w} for {round(e['hp']*100)}% of own health"; last = w
        elif d == 'cleanse': s = f"Removes {'all' if e['count'] > 5 else e['count']} harmful effect{'s' if e['count'] > 1 else ''}" + ('' if w == last else f" from {w}")
        elif d == 'dispel': s = f"Strips {e['count']} helpful effect{'s' if e['count'] > 1 else ''} from {w}"
        elif d == 'energy': s = f"{'Gives' if e['amount'] > 0 else 'Drains'} {abs(e['amount'])} Resonance {'to' if e['amount'] > 0 else 'from'} {w}"
        elif d == 'interrupt': s = 'Interrupts a charging attack'
        elif d == 'revive': s = f"Brings back a fallen ally with {round(e['pct'])}% health"
        else: raise SystemExit('No words for ' + d)
        out.append(s)
    x = '. '.join(out) + '.'
    if a.get('limit'): x += f" Once per battle." if a['limit'] == 1 else f" {a['limit']} times per battle."
    return re.sub(r'\bto self\b', 'to self', x)
if __name__ == '__main__':
    for h in H.values():
        for k in h['skills']: S[k]['desc'] = describe(S[k])
    json.dump(S, open('skills.json', 'w'), ensure_ascii=False, indent=1)
    print(max((len(S[k]['desc']), k) for h in H.values() for k in h['skills']))
