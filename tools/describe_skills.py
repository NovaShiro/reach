#!/usr/bin/env python3
"""Writes the description of every skill, and of every hero passive, from its rules, so text and behaviour cannot disagree.
Run after changing data/skills.json:  python3 tools/describe_skills.py"""
import json, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'))
S = json.load(open('skills.json')); P = json.load(open('passives.json')); H = json.load(open('heroes.json')); E = json.load(open('enemies.json'))['list']; ST = json.load(open('statuses.json'))
ROW = ['Vanguard', 'Assault', 'Support']
PICK = {'nearest': 'the nearest enemy', 'weakest': 'the weakest enemy', 'lowest_pct': 'the most wounded enemy', 'strongest': 'the strongest enemy', 'fastest': 'the fastest enemy', 'support': 'an enemy support fighter', 'rear': 'the rearmost enemy'}
def names(l): return ' or '.join(ST[s]['name'] for s in l)
def aim(t):
    p, sh = t['pick'], t['shape']
    if t['side'] == 'ally':
        return {'dead': 'a fallen ally', 'self': 'self'}.get(p, 'the most wounded ally') if sh == 'one' else 'all allies'
    if sh == 'all': return 'all enemies'
    if sh == 'random': return 'random enemies'
    if sh == 'again': return 'whoever has the lowest health, wherever they stand'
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
            n = ST[e['id']]['name']; n += f" ({round(e['pct']*100)}%)" if e.get('pct', 9) < 1 else ''; tt = f"{turns} turn{'s' if turns > 1 else ''}"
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
        elif d == 'remove': continue # the end of its own warning
        elif d == 'revive': s = f"Brings back a fallen ally with {round(e['pct'])}% health"
        else: raise SystemExit('No words for ' + d)
        out.append(s)
    x = '. '.join(out) + '.'
    if a.get('limit'): x += f" Once per battle." if a['limit'] == 1 else f" {a['limit']} times per battle."
    return re.sub(r'\bto self\b', 'to self', x)
MOD = {'taken_phys': 'physical damage taken', 'hp': 'health', 'spd': 'Speed', 'crit': 'critical chance', 'critdmg': 'critical damage', 'acc': 'accuracy', 'eva': 'evasion', 'res': 'resistance', 'heal': 'healing done', 'healed': 'healing received', 'deal': 'damage', 'taken': 'damage taken', 'ignore': 'defence ignored', 'energy_gain': 'Resonance gain', 'dot_taken': 'damage from Burn, Bleed and Poison', 'burn_taken': 'damage from Burn', 'energy': 'Resonance each turn', 'lifesteal': 'of damage dealt returned as health'}
NOUN = {'blind': 'Blind', 'stun': 'Stun', 'freeze': 'Freeze', 'silence': 'Silence', 'chaos': 'Bewilder'}
def mods(m):
    m = dict(m); out = []
    for a, b, n in (('patk', 'satk', 'attack'), ('pdef', 'sdef', 'defence')):
        if a in m and m.get(b) == m[a]: out.append(f"{round(m.pop(a)*100):+d}% {n}"); m.pop(b)
    names2 = {'patk': 'physical attack', 'satk': 'spiritual attack', 'pdef': 'physical defence', 'sdef': 'spiritual defence', **MOD}
    for k, v in m.items(): out.append(f"{round(v*100):+d}% {names2[k]}" if isinstance(v, float) else f"{v:+d} {names2[k]}")
    return ', '.join(out)
def passive(p):
    out = []
    for x in p.get('parts', [p]):
        w = x['when']; e = (x.get('effects') or [{}])[0]
        if w == 'always':
            if x['mods'].keys() == {'regen'}: out.append(f"Allies recover {round(x['mods']['regen']*100)}% health each turn"); continue
            sc = x['scope']; c = x.get('if', {}); t = mods(x['mods'])
            if 'self_hp_above' in c: t += f" above {round(c['self_hp_above']*100)}% health"
            if 'self_hp_below' in c: t += f" below {round(c['self_hp_below']*100)}% health"
            if 'target_has' in c: t = t.replace('+15% of damage dealt returned as health', 'recovers 15% of damage dealt') + f" against enemies with {' or '.join(NOUN.get(s, ST[s]['name']) for s in c['target_has'])}"
            if 'self_has' in c: t += f" while they have {names(c['self_has'])}"
            if sc != 'self':
                g = {'allies': 'Allies', 'foes': 'Enemies'}.get(sc) or f"The {ROW[int(sc[3])]} row"
                if x.get('tones'): g = ' and '.join(k.title() for k in x['tones']) + ' allies'
                t = f"{g}: {t}"
            out.append(t[0].upper() + t[1:])
        elif w in ('on_damaged', 'on_hit'):
            n = ST[e['id']]['name']; d = f"{e['turns']} turn{'s' if e['turns'] > 1 else ''}"
            if w == 'on_hit': out.append(f"Attacks have a {x['chance']}% chance of {n} for {d}")
            elif e['to'] == 'self': out.append(f"When hit, {x['chance']}% chance to gain {n} for {d}")
            else: out.append(f"When hit, {x['chance']}% chance of {n} on the attacker for {d}")
        elif w == 'on_inflict': out.append(('Gains' if e.get('to') == 'self' else f"Gives the {ROW[int(e['to'][3])]} row") + f" {e['amount']} Resonance when the team causes {names(x['on'])}")
        elif w == 'turn': out.append(f"Recovers {e['pct']:g}% health each turn")
        elif w == 'rise': out.append(f"Once per battle, returns from defeat with {x['pct']}% health")
        elif w == 'immune': out.append('Immune to ' + ' and '.join(NOUN.get(s, ST[s]['name']) for s in x['to']))
        else: raise SystemExit('No words for ' + w)
    return '. '.join(out) + '.'
if __name__ == '__main__':
    for h in H.values():
        for k in h['passives']: P[k]['desc'] = passive(P[k])
    for h in E.values():
        for k in h['passives']:
            if P[k].get('desc', '') == '': P[k]['desc'] = passive(P[k])
    json.dump(P, open('passives.json', 'w'), ensure_ascii=False, indent=1)
    for h in H.values():
        for k in h['skills'] + list(h.get('awake', {}).values()): S[k]['desc'] = describe(S[k])
    for h in E.values():
        for k in h['skills']: S[k]['desc'] = 'Gathers strength. Its strongest attack follows next.' if any(e.get('id') == 'charge' and e['do'] == 'status' for e in S[k]['effects']) else describe(S[k])
    json.dump(S, open('skills.json', 'w'), ensure_ascii=False, indent=1)
    print(max((len(S[k]['desc']), k) for h in H.values() for k in h['skills']))
