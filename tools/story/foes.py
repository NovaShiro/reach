#!/usr/bin/env python3
"""Enemies, bosses and heroes of chapters 2 to 10, with their skills and passives. Safe to run again: it replaces its own entries.
After it: python3 tools/describe_skills.py"""
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "data") + "/"
S = json.load(open(D + "skills.json")); E = json.load(open(D + "enemies.json")); P = json.load(open(D + "passives.json")); H = json.load(open(D + "heroes.json")); SY = json.load(open(D + "synergies.json"))
T = {"near": ("enemy", "nearest", "one"), "weak": ("enemy", "weakest", "one"), "wound": ("enemy", "lowest_pct", "one", 1), "rear": ("enemy", "rear", "one", 1), "strong": ("enemy", "strongest", "one", 1), "fast": ("enemy", "fastest", "one", 1),
 "sup": ("enemy", "support", "one", 1), "row": ("enemy", "nearest", "row"), "back": ("enemy", "support", "row", 1), "lane": ("enemy", "nearest", "lane"), "all": ("enemy", "nearest", "all"), "self": ("ally", "self", "one"), "ally": ("ally", "lowest_pct", "one"), "allies": ("ally", "self", "all"), "two": ("enemy", "weakest", "multi", 1)}
CAT = {"one": "single", "row": "row", "lane": "piercing", "all": "multi", "multi": "multi"}
GOOD = {"atk_up", "def_up", "haste", "regen", "guard", "counter", "taunt", "steadfast", "dodge", "crit_up", "clear"}

def eff(x, side):
    """'1.2p' physical, '0.8s' spiritual, 'burn2@60', '+atk_up2' to self, '*guard2' to all allies, 'shield.1', '*shield.1', 'heal1.5', '-res20', '+res30', 'strip1', 'clean2'"""
    to = {"+": "self", "*": "allies"}.get(x[0]); y = x[1:] if to else x
    if x.startswith("-res"): return {"do": "energy", "amount": -int(x[4:])}
    if x.startswith("+res"): return {"do": "energy", "amount": int(x[4:]), "to": "self"}
    if x.startswith("*res"): return {"do": "energy", "amount": int(x[4:]), "to": "allies"}
    if y.startswith("shield"): e = {"do": "shield", "hp": float(y[6:])}
    elif y.startswith("heal"): e = {"do": "heal", "coef": float(y[4:])}
    elif y.startswith("mend"): e = {"do": "heal_pct", "pct": float(y[4:])}
    elif y.startswith("strip"): return {"do": "dispel", "count": int(y[5:])}
    elif y.startswith("clean"): e = {"do": "cleanse", "count": int(y[5:])}
    elif y[0].isdigit():
        n = 1
        if "x" in y: n, y = y.split("x"); n = int(n)
        e = {"do": "damage", "coef": float(y[:-1]), "type": {"p": "phys", "s": "spirit"}[y[-1]]}
        if n > 1: e["hits"] = n
        return e
    else:
        a, _, ch = y.partition("@"); e = {"do": "status", "id": a[:-1], "turns": int(a[-1]), "chance": int(ch or 100)}
        if to is None and a[:-1] in GOOD and side == "enemy": to = "self"
    if to: e["to"] = to
    return e

def sk(id, name, kind, t, effects, fx, o=None):
    o = dict(o or {}); a = T[t]; tg = {"side": a[0], "pick": a[1], "shape": a[2]}
    if t == "two": tg["count"] = 2
    if len(a) > 3: tg["pierce"] = True
    ef = [eff(x, a[0]) for x in effects.split()]
    cast = any(e["do"] == "damage" and e["type"] == "spirit" for e in ef) or a[0] == "ally"
    S[id] = {"name": name, "desc": "", "kind": kind, "category": "special" if kind == "hidden" else "heal" if any(e["do"] in ("heal", "heal_pct") for e in ef) and a[0] == "ally" else "defence" if a[0] == "ally" else CAT[a[2]], "target": tg, "effects": ef, "anim": "cast" if cast else "attack", "fx": fx, "sfx": fx, "move": not cast and a[2] != "all"}
    if kind == "skill": S[id]["cd"] = o.pop("cd", 3)
    if kind == "ult": S[id]["cost"] = 100
    if o.pop("still", 0): S[id]["move"] = False
    S[id].update(o)

def charge(id, words, big, t, effects, fx):
    S[id + "_c"] = {"name": words, "desc": "", "kind": "skill", "category": "special", "target": {"side": "ally", "pick": "self", "shape": "one"}, "effects": [{"do": "status", "id": "charge", "turns": 2, "chance": 100}], "anim": "cast", "fx": "charge", "sfx": "charge", "move": False, "cd": 5, "ends_turn": True}
    sk(id + "_big", big, "hidden", t, effects, fx, {"still": 1, "if": {"self_has": ["charge"]}})
    S[id + "_big"]["effects"].append({"do": "remove", "id": "charge", "to": "self"})

ROLE = { # hp patk satk pdef sdef spd crit acc eva res
 "tank": (1020, 122, 60, 104, 84, 92, 5, 6, 3, 15), "blade": (780, 132, 60, 82, 70, 106, 10, 8, 9, 10), "caster": (640, 60, 122, 60, 84, 104, 5, 8, 5, 15), "healer": (660, 60, 112, 62, 88, 102, 5, 5, 5, 20), "stone": (1180, 118, 60, 132, 92, 78, 0, 5, 0, 25), "swarm": (640, 116, 100, 72, 60, 98, 5, 5, 6, 10)}
CLS = {"tank": "vanguard", "stone": "vanguard", "swarm": "vanguard", "blade": "assault", "caster": "support", "healer": "support"}
def stats(t): return dict(zip(("hp", "patk", "satk", "pdef", "sdef", "spd", "crit", "acc", "eva", "res"), t), critdmg=150)
def foe(id, name, tone, role, look, weak, skills, ai, passives=(), scale=1.0, wash=None, kind=""):
    x = {"name": name, "tone": tone, "scale": scale, "class": CLS[role], "stats": stats(ROLE[role]), "skills": skills, "passives": list(passives), "weak": weak.split(), "ai": ai}
    if look != id: x["look"] = look
    if wash: x["wash"] = wash
    x["kind"] = kind
    E["list"][id] = x
def u(id, **c): return {"use": id, **({"if": c} if c else {})}
def boss(id, name, tone, weak, hp, atk, skills, text, more, look=None, wash=None, scale=1.0, kind="", cls="vanguard", passives=("ancient",), dfn=(108, 102), spd=96, big=True, extra=()):
    """skills: [(suffix, name, target, effects, fx, opts)], the first is the basic. big: (words of warning, name, target, effects, fx)"""
    ids = []
    for i, a in enumerate(skills):
        k = "%s_%d" % (id, i + 1); ids.append(k); sk(k, a[0], "skill" if i else "basic", a[1], a[2], a[3], a[4] if len(a) > 4 else None)
    ai = [u(k) for k in ids[1:]]
    if big:
        charge(id, *big); ids += [id + "_c", id + "_big"]; ai = [u(id + "_big"), u(id + "_c", round_min=2)] + ai
    e = {"name": name, "tone": tone, "scale": scale, "class": cls, "stats": stats((hp, atk, atk, dfn[0], dfn[1], spd, 8, 12, 2, 30)), "skills": ids, "passives": list(passives), "weak": weak.split(), "ai": ai, "actions": 2,
         "phases": [{"below": 0.5, "text": text, "effects": [{"do": "status", "id": "atk_up", "turns": 3, "chance": 100, "to": "self"}] + [eff(x, "ally") for x in extra]}], "kind": kind}
    if more: e["phases"][0]["summon"] = more
    if look: e["look"] = look
    if wash: e["wash"] = wash
    E["list"][id] = e
def psv(id, name, *parts): P[id] = {"name": name, "desc": "", "parts": list(parts)}
def mods(scope="self", cond=None, **m): return {"when": "always", "scope": scope, "mods": m, **({"if": cond} if cond else {})}

# ---- what they carry inside
psv("ancient", "Older Than Fear", {"when": "immune", "to": ["stun", "freeze"]}, mods(res=5))
psv("faceless", "Nobody at All", mods(cond={"self_hp_above": .5}, eva=10))
psv("fogborn", "Made of Fog", mods(taken_phys=-.12))
psv("clockwork", "Never Switched Off", {"when": "immune", "to": ["bleed", "poison"]}, mods(pdef=.1))
psv("grown", "Bark and Root", mods(cond={"self_hp_above": .5}, taken=-.15))
psv("war_drill", "Marching Order", mods(patk=.08))
psv("still_burning", "Still Burning", {"when": "immune", "to": ["burn"]}, {"when": "on_damaged", "chance": 25, "effects": [{"do": "status", "id": "burn", "turns": 2, "chance": 100, "to": "targets"}]})
psv("unwritten", "Never Written Down", {"when": "immune", "to": ["mark", "blind"]}, mods(eva=6))
psv("light_of_order", "Borrowed Order", mods(pdef=.08, sdef=.08), {"when": "immune", "to": ["silence"]})
psv("bottomless", "Bottomless", {"when": "turn", "if": {"self_hp_below": 0.995}, "effects": [{"do": "heal_pct", "pct": 1.5, "to": "self"}]}, {"when": "immune", "to": ["stun", "freeze"]})

# colours: [saturation, brightness, tint, strength of the tint]
FOG = [.35, .95, "8ca8c8", .45]; GOLD = [.5, 1.0, "c8a868", .5]; GREEN = [.4, .95, "6c9868", .5]; ASH = [.5, .8, "a85840", .45]; WHITE = [.05, 1.25, "e0dce8", .55]; PALE = [.1, 1.12, "d0ccdc", .4]; GLASS = [.25, 1.0, "a8a0c0", .4]; VIOLET = [.6, .95, "9478c0", .4]; HOLY = [.4, 1.12, "d8c8a0", .3]; RED = [.6, .85, "b05058", .35]; PAGE = [.2, .95, "b0a080", .45]; DARK = [.55, .55, "5a4c80", .35]
g1, g2, m1, m2, b1, b2, h1, h2 = "gnawer_1", "gnawer_2", "moth_1", "moth_2", "ash_cut", "ambush", "claw", "wail"
SMALL = [
 # 2 Nocthar
 ("foghusk", "Fog Husk", "dusk", "swarm", "hushling", "dawn ember", [h1, "foghusk_2"], ["fogborn"], FOG, "Devourer"),
 ("lost", "Faceless", "dusk", "blade", "lost", "dawn gale", ["lost_1", "lost_2"], ["faceless"], None, "Remnant"),
 ("mourner", "Mourner", "dusk", "healer", "chanter", "dawn ember", ["mourner_1", "mourner_2", "mourner_3"], ["choir"], FOG, "The Remembering Dead"),
 ("restless", "Restless Blade", "stone", "blade", "blade", "gale dawn", [b1, "restless_2"], [], FOG, "The Remembering Dead"),
 ("pagemoth", "Page Moth", "dusk", "caster", "moth", "ember gale", ["pagemoth_1", "pagemoth_2"], ["stolen_glow"], PAGE, "Devourer"),
 # 3 Aurelion
 ("goldguard", "Royal Guard", "dawn", "tank", "goldguard", "dusk stone", ["goldguard_1", "goldguard_2"], ["drilled"], None, "Kingdom of Dawn"),
 ("fieldstone", "Field Warden", "stone", "stone", "cairn", "dusk tide", ["slam", "fieldstone_2"], ["clockwork"], GOLD, "Kingdom of Dawn"),
 ("ordermote", "Spark of Order", "dawn", "swarm", "emberling", "dusk tide", ["ordermote_1", "ordermote_2"], ["light_of_order"], GOLD, "Kingdom of Dawn"),
 ("numbered", "Numbered One", "dawn", "blade", "lost", "dusk ember", ["numbered_1", "numbered_2"], ["faceless"], GOLD, "Kingdom of Dawn"),
 ("dawnsinger", "Court Singer", "dawn", "healer", "cantor", "dusk gale", ["cantor_1", "dawnsinger_2", "dawnsinger_3"], ["light_of_order"], GOLD, "Kingdom of Dawn"),
 # 4 Sylvaris
 ("greenwisp", "Angry Wisp", "gale", "swarm", "emberling", "ember stone", ["greenwisp_1", "greenwisp_2"], [], GREEN, "The Living Wilds"),
 ("thornhound", "Thornhound", "gale", "blade", "gnawer", "ember dusk", ["thornhound_1", g2], ["grown"], GREEN, "The Living Wilds"),
 ("mosscairn", "Moss Cairn", "stone", "stone", "cairn", "ember gale", ["slam", "mosscairn_2"], ["grown"], GREEN, "The Living Wilds"),
 ("dreammoth", "Dream Moth", "dusk", "caster", "moth", "dawn gale", [m1, "dreammoth_2"], ["stolen_glow"], VIOLET, "Devourer"),
 ("silentone", "One Who Stopped Singing", "gale", "healer", "chanter", "ember dusk", ["mourner_1", "silentone_2", "silentone_3"], ["choir"], GREEN, "The Living Wilds"),
 # 5 Drakmor
 ("ashsoldier", "Ash Soldier", "ember", "blade", "blade", "tide stone", [b1, "ashsoldier_2"], ["war_drill"], ASH, "The Ashen Empire"),
 ("dragonhunter", "Dragon Hunter", "ember", "tank", "hunter", "tide gale", ["dragonhunter_1", "dragonhunter_2"], ["war_drill"], None, "The Ashen Empire"),
 ("forgehound", "Forge Hound", "ember", "blade", "gnawer", "tide stone", ["forgehound_1", "forgehound_2"], ["still_burning"], ASH, "The Ashen Empire"),
 ("slagcairn", "Slag Cairn", "ember", "stone", "cairn", "tide dawn", ["slam", "slagcairn_2"], ["still_burning"], ASH, "The Ashen Empire"),
 ("warpriest", "War Priest", "ember", "healer", "chanter", "tide dawn", ["warpriest_1", "warpriest_2", "warpriest_3"], ["war_drill"], ASH, "The Ashen Empire"),
 # 7 the Schism
 ("fallenangel", "Fallen Angel", "dawn", "tank", "fallenangel", "dusk ember", ["fallenangel_1", "fallenangel_2"], ["light_of_order"], None, "The Old War"),
 ("glassblade", "Glass Blade", "stone", "blade", "blade", "stone gale", [b1, "glassblade_2"], [], GLASS, "The Old War"),
 ("glasscairn", "Glass Cairn", "stone", "stone", "cairn", "stone tide", ["slam", "glasscairn_2"], ["granite"], GLASS, "The Old War"),
 ("warwisp", "Last Order", "ember", "caster", "emberling", "tide dusk", ["warwisp_1", "warwisp_2"], ["still_burning"], GLASS, "The Old War"),
 ("warecho", "Echo of a Prayer", "dusk", "healer", "chanter", "dawn ember", ["mourner_1", "mourner_2", "warecho_3"], ["choir"], GLASS, "The Old War"),
 # 8 Elysium
 ("highguard", "High Oathguard", "dawn", "tank", "oathguard", "dusk ember", ["oathguard_1", "highguard_2", "oathguard_3"], ["drilled"], HOLY, "Celestial Order"),
 ("confessor", "Confessor", "dawn", "caster", "cantor", "dusk gale", ["cantor_1", "confessor_2"], ["light_of_order"], RED, "Celestial Order"),
 ("highcantor", "High Cantor", "dawn", "healer", "cantor", "dusk gale", ["cantor_1", "highcantor_2", "cantor_3"], ["light_of_order"], HOLY, "Celestial Order"),
 ("sentencer", "Sentencer", "dawn", "blade", "severin", "dusk ember", ["sentencer_1", "sentencer_2"], ["drilled"], None, "Celestial Order"),
 # 9 the Expanse, 10
 ("unmade", "Unmade One", "dusk", "blade", "lost", "dawn ember", ["lost_1", "unmade_2"], ["unwritten"], WHITE, "Nameless"),
 ("blankhusk", "Blank", "dawn", "swarm", "hushling", "dusk ember", [h1, "blankhusk_2"], ["unwritten"], WHITE, "Nameless"),
 ("whitehound", "White Hound", "dawn", "blade", "gnawer", "dusk ember", [g1, "whitehound_2"], ["unwritten"], WHITE, "Nameless"),
 ("unmoth", "Colourless Moth", "dawn", "caster", "moth", "dusk gale", [m1, "unmoth_2"], ["unwritten"], WHITE, "Nameless"),
 ("firststone", "First Stone", "stone", "stone", "cairn", "dusk tide", ["slam", "firststone_2"], ["granite"], WHITE, "Nameless"),
 ("hollowsong", "Hollow Song", "dusk", "healer", "chanter", "dawn ember", ["mourner_1", "hollowsong_2", "hollowsong_3"], ["unwritten"], WHITE, "Nameless"),
]
B, K = "basic", "skill"
for a in [
 ("foghusk_2", "Come This Way", K, "sup", "0.8s slow2@50", "dark"), ("lost_1", "Borrowed Hands", B, "near", "1.0p", "slash"), ("lost_2", "Who Was I", K, "rear", "1.1p silence1@40", "dark", {"cd": 4}),
 ("mourner_1", "Old Grief", B, "near", "0.8s", "dark"), ("mourner_2", "Remember Him Well", K, "ally", "heal1.5", "heal", {"cd": 1}), ("mourner_3", "Sit With Us", K, "row", "0.55s atk_down2@45", "dark", {"cd": 4}),
 ("restless_2", "Unfinished Duel", K, "strong", "1.2p", "slash_big"), ("pagemoth_1", "Paper Cut", B, "weak", "0.8s bleed2@30", "spark"), ("pagemoth_2", "Eat the Sentence", K, "sup", "0.75s silence2@55", "dark"),
 ("goldguard_1", "Polite Thrust", B, "near", "1.0p", "slash"), ("goldguard_2", "For the Peace", K, "row", "0.85p +guard1", "slash_big"),
 ("fieldstone_2", "Plough", K, "lane", "0.95p slow2@50", "rock"), ("ordermote_1", "Small Correction", B, "near", "0.9s", "spark"), ("ordermote_2", "Everything in Its Place", K, "row", "0.6s root1@40", "spark"),
 ("numbered_1", "Reach", B, "near", "1.0s", "spark"), ("numbered_2", "Let Me Out", K, "all", "0.5s def_down2@30", "spark", {"cd": 4}), ("dawnsinger_2", "All Is Well", K, "ally", "heal1.5", "heal", {"cd": 1}), ("dawnsinger_3", "Nobody Is Missing", K, "all", "0.4s atk_down2@35", "spark", {"cd": 5}),
 ("greenwisp_1", "Sting", B, "near", "0.9s poison2@30", "spark"), ("greenwisp_2", "Swarm of Seeds", K, "row", "0.6s poison2@50", "slash", {"cd": 3}), ("thornhound_1", "Bramble Bite", B, "near", "1.0p bleed2@35", "slash"),
 ("mosscairn_2", "Roots Below", K, "row", "0.7p root1@55", "rock"), ("dreammoth_2", "Dust of Sleep", K, "strong", "0.7s stun1@35", "dark", {"cd": 4}), ("silentone_2", "What Is Left of the Song", K, "ally", "heal1.4 regen2", "heal", {"cd": 2}), ("silentone_3", "Silence", K, "sup", "0.7s silence2@60", "dark", {"cd": 4}),
 ("ashsoldier_2", "Over the Wall", K, "sup", "1.15p burn2@40", "fire"), ("dragonhunter_1", "Barbed Spear", B, "near", "1.0p bleed2@30", "slash"), ("dragonhunter_2", "Pin the Wing", K, "fast", "1.1p root1@60", "slash_big", {"cd": 4}),
 ("forgehound_1", "Hot Iron Bite", B, "near", "1.0p burn2@30", "fire"), ("forgehound_2", "Through the Furnace", K, "lane", "0.95p burn2@45", "fire"), ("slagcairn_2", "Spill", K, "row", "0.75p burn2@60", "fire_pillar"),
 ("warpriest_1", "Ember Verse", B, "near", "0.8s", "fire"), ("warpriest_2", "Bones to Ash, Ash to Iron", K, "ally", "heal1.3 atk_up2", "heal", {"cd": 2}), ("warpriest_3", "The Empire Is Hungry", K, "row", "0.6s burn2@60", "fire", {"cd": 4}),
 ("fallenangel_1", "Broken Lance", B, "near", "1.0p", "slash"), ("fallenangel_2", "One Wing Is Enough", K, "wound", "1.2p", "slash_big"), ("glassblade_2", "Splinter", K, "two", "0.8p bleed2@50", "slash"), ("glasscairn_2", "Shatter Outward", K, "row", "0.75p bleed2@50", "rock"),
 ("warwisp_1", "Order Received", B, "weak", "0.85s", "fire"), ("warwisp_2", "Order Repeated", K, "back", "0.7s burn2@50", "fire"), ("warecho_3", "Which Side Were You On", K, "all", "0.4s atk_down2@40", "dark", {"cd": 5}),
 ("highguard_2", "Wall of Elysium", K, "self", "taunt2 guard2", "buff", {"cd": 4}), ("confessor_2", "Admit It", K, "sup", "0.8s silence2@55 mark2@55", "spark"), ("highcantor_2", "Grace on Request", K, "ally", "heal1.6 clean1", "heal", {"cd": 1}),
 ("sentencer_1", "Clean Stroke", B, "near", "1.05p", "slash_big"), ("sentencer_2", "Sentence First", K, "wound", "1.35p", "slash_big", {"cd": 3}),
 ("unmade_2", "Make You Like Me", K, "strong", "1.1p strip1", "dark"), ("blankhusk_2", "Nothing Here", K, "row", "0.6s blind2@50", "spark"), ("whitehound_2", "Fetch the Colour", K, "lane", "1.0p def_down2@45", "slash_big"),
 ("unmoth_2", "Rub It Out", K, "all", "0.45s blind1@40", "spark", {"cd": 4}), ("firststone_2", "Before Ground", K, "row", "0.8p slow2@60", "rock"), ("hollowsong_2", "As It Was", K, "ally", "heal1.5", "heal", {"cd": 1}), ("hollowsong_3", "Before Names", K, "sup", "0.7s silence2@55", "dark", {"cd": 4})]: sk(*a)
for id, name, tone, role, look, weak, sks, ps, wash, kind in SMALL:
    ai = []
    for k in sks[1:]:
        c = S[k]
        ai.append(u(k, ally_hp_below=.7) if c["category"] == "heal" else u(k, hurt_allies=[1, .8]) if c["category"] == "defence" else u(k, front_enemies_min=2) if c["target"]["shape"] == "row" and c["target"]["pick"] == "nearest" else u(k))
    foe(id, name, tone, role, look, weak, sks, ai, ps, {"stone": 1.1}.get(role, 1.0 if look not in ("hushling",) else .9), wash, kind)

# ---- bosses. The numbers follow chapter 1: about 3300 to 5000 health before the level is counted.
NO, KD, LW, AE, AB, OW, CO, NN, DV = "The Eternal Dusk", "Kingdom of Dawn", "The Living Wilds", "The Ashen Empire", "Abyssia", "The Old War", "Celestial Order", "Nameless", "Devourer"
boss("warden", "The Lamp Carrier", "dusk", "dawn gale", 3900, 160, [("Hook of the Lamp", "near", "1.0p slow2@40", "slash"), ("This Way, Traveller", "row", "0.7s root1@50", "dark"), ("Put Out", "sup", "1.0s silence2@60", "dark", {"cd": 4})], "He opens the lamp. There is a road inside it", [["foghusk", 0, 0], ["foghusk", 0, 2]], kind=NO, scale=1.12,
 big=("The Lamp Grows Bright", "The Road That Ends", "all", "1.7s slow2@60", "fire"))
boss("kael_foe", "Kael", "dusk", "dawn ember", 3700, 168, [("Between Heartbeats", "weak", "1.05p bleed2@35", "slash"), ("I Was Behind You", "sup", "1.5p", "slash_big"), ("You Have His Eyes", "self", "atk_up2 dodge1", "buff", {"cd": 5})], "Kael stops smiling", None, look="kael", kind=NO, scale=1.05, spd=120, dfn=(94, 90), cls="assault",
 big=("He Sheathes His Blade", "One of My Deaths", "all", "1.6p bleed2@60", "dark"))
boss("judge", "The Judge of the Dead", "dusk", "dawn ember", 4700, 162, [("Gavel", "near", "1.05p", "rock"), ("Read the Charge", "row", "0.75p def_down2@60", "rock"), ("Contempt of Court", "strong", "1.1s mark2@80", "dark", {"cd": 4})], "The dead in the gallery stand up", [["mourner", 2, 0], ["mourner", 2, 2]], kind=NO, scale=1.12,
 big=("The Court Will Rise", "Nobody Leaves With That Story", "all", "1.8p stun1@30", "rock"))
boss("pageeater", "The Page Eater", "dusk", "ember dawn", 5000, 160, [("Ink-Stained Claws", "row", "0.8p", "slash", {"still": 1, "sig": "rend"}), ("Lick the Page Clean", "all", "0.55s hollow2@45", "dark", {"cd": 3}), ("Swallow a Name", "strong", "1.2s silence2@60", "dark", {"cd": 4})], "It turns to the page with your name on it", [["pagemoth", 0, 0], ["pagemoth", 0, 2]], kind=DV, scale=1.15,
 big=("It Opens an Old Book", "There Was Never Such a Place", "all", "1.85s hollow2@60", "dark"))
boss("harvester", "The Harvest Guard", "stone", "dusk tide", 4800, 162, [("Reaping Sweep", "row", "0.8p", "slash_big", {"still": 1, "sig": "rend"}), ("Bind the Sheaf", "strong", "1.0p root1@70", "rock"), ("Oil and Sunlight", "self", "shield.08 def_up2", "buff", {"cd": 5})], "Something in its chest burns white", [["ordermote", 0, 0], ["ordermote", 0, 2]], kind=KD, scale=1.1, passives=("ancient", "clockwork"),
 big=("The Blades Are Raised", "Harvest Home", "all", "1.8p bleed2@60", "slash_big"))
boss("goldcaptain", "Captain Aldric", "dawn", "dusk stone", 4300, 170, [("Halberd Drill", "row", "0.8p", "slash_big"), ("By Your Leave", "wound", "1.5p", "slash_big"), ("The Guard Does Not Fall Back", "self", "taunt2 counter2", "buff", {"cd": 5})], "He takes off his gloves", [["goldguard", 0, 0], ["goldguard", 0, 2]], kind=KD, scale=1.12,
 big=("He Salutes You", "The King's Peace", "all", "1.65p def_down2@60", "spark"))
boss("failed", "Number Forty-One", "dawn", "dusk ember", 4500, 164, [("It Hurts", "near", "1.05s", "ice"), ("Glass Fever", "all", "0.6s bleed2@50", "ice"), ("Hold My Hand", "rear", "1.2p root1@50", "ice", {"cd": 4})], "It remembers its own name, and screams it", None, kind=KD, scale=1.25, extra=("haste3",),
 big=("The Glass Begins to Sing", "I Was a Person", "all", "1.8s mark2@50", "ice"))
boss("orderking", "King Osric of Aurelion", "dawn", "dusk stone", 5200, 168, [("Royal Decree", "near", "1.05p", "spark"), ("Everyone in His Place", "all", "0.6s root1@40", "spark"), ("Tribute", "strong", "1.2s -res25", "spark", {"cd": 4}), ("Long Live the King", "self", "mend4 def_up2", "buff", {"cd": 5})], "The light behind him is not his, and it wants to go home", [["dawnsinger", 2, 0], ["dawnsinger", 2, 2]], kind=KD, scale=1.18, passives=("ancient", "light_of_order"),
 big=("The Crown Shines", "Perfect Order", "all", "1.9s stun1@30", "spark"))
boss("rootgate", "The Gatekeeper of Roots", "gale", "ember dusk", 5200, 156, [("Two Old Hands", "row", "0.8p", "rock", {"still": 1, "sig": "rend"}), ("State Your Business", "strong", "0.9p root2@70", "rock"), ("Sap and Rain", "self", "mend4 regen2", "heal", {"cd": 5})], "The gate decides to close", [["greenwisp", 0, 0], ["greenwisp", 0, 2]], kind=LW, scale=1.15, passives=("ancient", "grown"),
 big=("The Roots Draw Back", "The Forest Shuts", "all", "1.75p root1@50", "rock"))
boss("guardian", "The Great Hart", "gale", "ember dusk", 4900, 168, [("Trample", "row", "0.8p", "slash_big", {"still": 1, "sig": "rend"}), ("Antlers", "lane", "1.1p bleed2@50", "slash_big"), ("Calling, Calling", "all", "0.5s chaos1@25", "dark", {"cd": 4})], "It calls out once more. Nothing answers", [["thornhound", 0, 0], ["thornhound", 0, 2]], kind=LW, scale=1.15,
 big=("It Lowers Its Head", "The Silence Answers", "all", "1.85p slow2@60", "slash_big"))
boss("toma_foe", "Toma, Many Years From Now", "ember", "tide dawn", 4600, 176, [("Tired Swing", "near", "1.1p burn2@50", "fire"), ("I Have Done This Before", "wound", "1.5p", "fire"), ("They All Left", "all", "0.6p burn2@60", "fire_pillar", {"cd": 4})], "\"Stop getting up. I never could.\"", None, look="toma_3", wash=DARK, kind="A Possible Future", scale=1.0, spd=112, cls="assault", passives=("ancient", "still_burning"),
 big=("He Has Seen This Move", "The Last Day", "all", "1.8p burn2@100", "fire_pillar"))
boss("seer", "The Eater of Futures", "dusk", "dawn ember", 5300, 164, [("Six Patient Hands", "row", "0.8s", "dark", {"still": 1, "sig": "rend"}), ("I Saw You Lose", "strong", "1.1s hollow2@70", "dark"), ("Look Away", "all", "0.5s blind2@50", "spark", {"cd": 4})], "Every eye opens. None of them can see you", [["dreammoth", 2, 0], ["dreammoth", 2, 2]], kind=DV, scale=1.15,
 big=("The Rings Begin to Turn", "No Tomorrow", "all", "1.9s slow2@70", "dark"))
boss("hunter", "Varr, Hunter of the Last Dragon", "ember", "tide gale", 4600, 172, [("Barbed Throw", "near", "1.05p bleed2@50", "slash"), ("Net and Chain", "strong", "1.0p root2@70", "slash_big"), ("Skinner's Cut", "wound", "1.5p", "slash_big", {"cd": 4})], "\"I kept the last arrow for you, dragon.\"", [["dragonhunter", 0, 0], ["dragonhunter", 0, 2]], kind=AE, scale=1.12,
 big=("He Counts the Wind", "The Shot He Saved", "all", "1.65p bleed2@80", "slash_big"))
boss("ashcommander", "Commander Skarn", "ember", "tide stone", 5000, 172, [("Two-Headed Axe", "row", "0.85p", "fire"), ("Break the Gate", "strong", "1.4p def_down2@70", "rock"), ("Hold the Fortress", "self", "guard2 counter2", "buff", {"cd": 5})], "Skarn throws his shield away", [["ashsoldier", 1, 0], ["ashsoldier", 1, 2]], kind=AE, scale=1.12, passives=("ancient", "war_drill"),
 big=("He Raises the Axe", "Down to the Bone", "all", "1.8p def_down2@60", "fire_pillar"))
boss("forgedragon", "The Forged Dragon", "ember", "tide stone", 5500, 170, [("Iron Claws", "row", "0.8p", "slash_big", {"still": 1, "sig": "rend"}), ("Bellows", "all", "0.6s burn2@60", "fire"), ("Chain and Rivet", "strong", "1.1p stun1@40", "rock", {"cd": 4})], "The furnace door breaks open. The heart inside is still beating", [["forgehound", 0, 0], ["forgehound", 0, 2]], kind=AE, scale=1.15, passives=("ancient", "still_burning"),
 big=("The Furnace Draws Breath", "Somebody Else's Fire", "all", "1.95s burn2@100", "fire_pillar"))
boss("dragonfather", "Vorgath, Draeven's Father", "ember", "tide dawn", 5300, 178, [("Fang of the Elders", "near", "1.1p", "slash_big"), ("Stay Down, Boy", "strong", "1.4p stun1@40", "slash_big"), ("What I Did for You", "all", "0.65p burn2@60", "fire", {"cd": 4}), ("Old Scales", "self", "shield.08 counter2", "buff", {"cd": 5})], "\"You were never supposed to come back here!\"", None, kind="The Last Dragons", scale=1.12, extra=("regen3",),
 big=("The Old Dragon Breathes In", "The Fire I Kept From You", "all", "1.9p burn2@100", "fire_pillar"))
boss("swallower", "The Harbour-Eater", "tide", "stone gale", 5700, 160, [("Snap", "row", "0.85p", "slash_big", {"still": 1, "sig": "rend"}), ("Bow Wave", "all", "0.6s slow2@50", "ice"), ("Gulp", "weak", "1.3p", "dark", {"cd": 4})], "Three old ships break loose in its throat", [["hauler", 0, 0], ["hauler", 0, 2]], kind="Drowned", scale=1.1,
 big=("The Tide Runs Backwards", "Three Harbours Deep", "all", "1.85s slow2@70", "ice"))
boss("champion", "Tethis, Champion of the Queen", "tide", "stone dusk", 4900, 172, [("Tide Thrust", "lane", "0.95p", "ice"), ("Hold This Door", "self", "taunt2 guard2", "buff", {"cd": 4}), ("Undertow", "back", "0.9s root1@50", "ice")], "\"Six seals broke on my watch. Not the seventh.\"", [["shell", 0, 0], ["shell", 0, 2]], kind=AB, scale=1.12,
 big=("The Water Stands Still", "Seventh Watch", "all", "1.75p slow2@60", "ice"))
boss("deeplantern", "The Lantern of the Deep", "tide", "stone dawn", 4900, 166, [("Slow Sting", "row", "0.75s poison2@50", "spark", {"still": 1}), ("Come Closer", "strong", "1.0s stun1@45", "spark"), ("It Uses Your Voice", "all", "0.5s chaos1@25 silence1@30", "dark", {"cd": 4})], "The light goes out, and the voice goes on", [["lure", 2, 0], ["lure", 2, 2]], kind="Drowned", scale=1.7,
 big=("The Light Swells", "What You Heard When You Died", "all", "1.85s silence2@50", "spark"))
boss("prisoner", "The Prisoner", "tide", "dawn stone", 5900, 170, [("Shackled Hand", "row", "0.85p", "rock", {"still": 1, "sig": "rend"}), ("I Know You", "strong", "1.2s hollow2@80", "dark"), ("Pull the Chain", "lane", "1.0p root1@60", "rock"), ("Smile", "all", "0.55s atk_down2@50", "dark", {"cd": 4})], "The last chain breaks. It does not run. It waves", None, kind="Older Than the Seven", scale=1.12, passives=("bottomless",),
 big=("It Holds Out Its Arms", "Come Home, Little Piece", "all", "2.0s hollow2@80", "dark"))
boss("colossus", "The Last Order", "stone", "tide dusk", 5800, 166, [("Measured March", "row", "0.85p", "rock", {"still": 1, "sig": "rend"}), ("Shield of a Dead God", "self", "shield.09 taunt2", "buff", {"cd": 4}), ("Fire on My Mark", "lane", "1.05s burn2@60", "fire")], "One thousand years late, it receives an answer", [["glasscairn", 0, 0], ["glasscairn", 0, 2]], kind=OW, scale=1.1, passives=("ancient", "granite"),
 big=("The Eye of the Engine Opens", "The Blow That Made the Glass", "all", "1.9p burn2@60", "fire_pillar"))
boss("lastangel", "The Angel Who Never Surrendered", "dawn", "dusk ember", 5000, 176, [("Falling Star Cut", "near", "1.1p", "spark"), ("For a Heaven That Is Gone", "all", "0.6p def_down2@50", "spark"), ("Remember the Banner", "self", "atk_up2 haste2", "buff", {"cd": 5})], "She plants the banner. There is no one behind it", [["fallenangel", 0, 0], ["fallenangel", 0, 2]], kind=OW, scale=1.05,
 big=("She Rises on Broken Wings", "Heaven, One Last Time", "all", "1.8p mark2@70", "spark"))
boss("azrael_foe", "Azrael", "dusk", "dawn tide", 5200, 182, [("Quiet Cut", "near", "1.1p", "dark"), ("It Need Not Hurt", "wound", "1.6p", "dark"), ("Everything Ends", "all", "0.65s wither2@60", "dark", {"cd": 4})], "\"I am trying to be kind.\"", None, look="azrael_2", kind="Divinity of Destruction", scale=1.08, cls="assault", spd=108,
 big=("One Feather Falls", "The Kindest End", "all", "1.95p wither2@80", "dark"))
boss("schism", "Memory of the Schism", "dusk", "dawn gale", 6200, 174, [("Seven Spears", "row", "0.85p", "slash_big", {"still": 1, "sig": "rend"}), ("Four Said Yes", "all", "0.6s burn2@40 slow2@40", "fire"), ("Three Said No", "self", "mend4 guard2", "buff", {"cd": 5}), ("Whose Side Are You On", "strong", "1.1s chaos1@50", "dark", {"cd": 4})], "Behind the seven, something larger turns its head", None, kind=OW, scale=1.12, passives=("ancient",),
 big=("All Seven Raise Their Hands", "The Thousand-Year War", "all", "2.0s def_down2@60", "spark"))
boss("second", "Ysolde, Second of the Order", "dawn", "dusk ember", 4900, 178, [("Sister's Guard", "near", "1.1p", "spark"), ("You Taught Me This", "wound", "1.5p", "slash_big"), ("I Kept Your Place", "self", "counter2 def_up2", "buff", {"cd": 4})], "\"Why did you not take me with you?\"", [["highguard", 0, 0], ["highguard", 0, 2]], kind=CO, scale=1.08,
 big=("She Kisses the Blade", "The Oath You Broke", "all", "1.75p atk_down2@60", "spark"))
boss("inquisitor", "High Inquisitor Malachar", "dawn", "dusk gale", 5000, 172, [("Question", "near", "1.0s mark2@50", "fire"), ("Ask It Again", "all", "0.6s burn2@60", "fire"), ("Confession", "sup", "1.3s silence2@70", "spark", {"cd": 4})], "\"There are no thrones without silence!\"", [["confessor", 2, 0], ["confessor", 2, 2]], kind=CO, scale=1.12, cls="assault",
 big=("He Rings the Bell of Truth", "Burn the Question", "all", "1.85s burn2@100", "fire_pillar"))
boss("namekeeper", "The Keeper of Erased Names", "dusk", "ember dawn", 4900, 174, [("Strike From the Record", "near", "1.0s silence1@40", "dark"), ("Ten Thousand Names", "all", "0.6s", "dark"), ("Say Yours", "strong", "1.1s hollow2@80", "dark", {"cd": 4})], "She opens the one book she was told never to open", [["pagemoth", 2, 0], ["pagemoth", 2, 2]], kind=CO, scale=1.1, cls="assault",
 big=("Every Page Turns at Once", "Nobody by That Name", "all", "1.85s hollow2@70", "dark"))
boss("authority", "The Celestial Authority", "dawn", "dusk stone", 6400, 176, [("Judgement by Wheel", "row", "0.85s", "spark", {"still": 1}), ("We See You", "all", "0.6s mark2@50", "spark"), ("Six Wings", "self", "shield.08 regen2", "buff", {"cd": 5}), ("Be Not Afraid", "strong", "1.2s stun1@45", "spark", {"cd": 4})], "The mask cracks. There is only light behind it", [["highcantor", 2, 0], ["highcantor", 2, 2]], kind=CO, scale=1.12, passives=("ancient", "light_of_order"),
 big=("The Wheels Align", "By the Throne, Which Is Empty", "all", "2.0s silence1@50", "spark"))
boss("mapmaker", "The Mapmaker Who Stayed", "stone", "dusk tide", 5000, 176, [("Fold", "near", "1.0s", "spark"), ("Here Be Nothing", "all", "0.6s blind2@60", "spark"), ("Redraw the Border", "back", "0.9s root1@50", "rock", {"cd": 4})], "He rubs out the ground you are standing on", [["blankhusk", 0, 0], ["blankhusk", 0, 2]], kind=NN, scale=1.1, cls="assault",
 big=("He Unrolls the Last Map", "Not to Scale", "all", "1.85s blind2@70", "spark"))
for id, who, tone, fx, eff_, big, bfx, n2 in [("gouen", "The One Who Carried Mountains", "ember", "fire", "burn2@60", "All the Way Down", "fire_pillar", "Two Fists"), ("reiha", "The One Who Drowned", "tide", "ice", "slow2@60", "Every Hand Aboard", "ice", "Anchor"), ("bankoku", "The One Who Never Lost", "ember", "slash_big", "def_down2@60", "One Against All", "slash_big", "Glaive"), ("amakaze", "The One Who Never Missed", "gale", "spark", "bleed2@60", "Last Word", "spark", "Dead Eye"), ("hoshimi", "The One Who Cut the Thread", "dusk", "dark", "hollow2@60", "Shears", "dark", "Thread")]:
    k = "echo_" + id
    sk(k + "_1", n2, B, "near", "1.05p", fx); sk(k + "_2", "I Got This Far", K, "strong", "1.3p " + eff_, fx, {"cd": 3}); sk(k + "_3", big, K, "all", "0.75p", bfx, {"cd": 4, "still": 1})
    E["list"][k] = {"name": who, "tone": tone, "scale": 1.0, "class": "assault", "stats": stats((1900, 150, 90, 100, 96, 108, 10, 10, 6, 25)), "skills": [k + "_1", k + "_2", k + "_3"], "passives": ["unwritten"], "weak": ["dawn", "dusk"], "ai": [u(k + "_3", round_min=2), u(k + "_2")], "look": id, "wash": PALE, "kind": "Earlier Carriers"}
boss("lastwall", "The Last Wall", "stone", "dusk tide", 6800, 164, [("A Hand of Blocks", "row", "0.85p", "rock", {"still": 1, "sig": "rend"}), ("Nobody Comes In", "self", "shield.1 taunt2", "buff", {"cd": 4}), ("Nobody Goes Out", "strong", "1.1p root2@80", "rock")], "A door that was never meant to open begins to think about it", [["firststone", 0, 0], ["firststone", 0, 2]], kind=NN, scale=1.12, passives=("ancient", "granite"),
 big=("The Courses Shift", "Closed Since Before", "all", "1.9p stun1@35", "rock"))
boss("vaelthar_foe", "Vaelthar", "dusk", "dawn ember", 6300, 184, [("Eldest's Gesture", "near", "1.1s", "dark"), ("Seven Were One", "all", "0.65s atk_down2@50", "dark"), ("Consider This", "strong", "1.2s stun1@45", "spark", {"cd": 4}), ("I Have Time", "self", "mend4 clear2", "buff", {"cd": 5})], "\"Good. Now I will stop holding back.\"", None, look="vaelthar", kind="The First Betrayer", scale=1.1, cls="assault", spd=110, passives=("bottomless",),
 big=("He Closes His Hand", "Before the Stars", "all", "2.0s hollow2@70", "dark"))
boss("devourer_foe", "The Great Devourer, Remembered", "dusk", "dawn ember", 6200, 178, [("Rending Claw", "row", "0.85p", "slash", {"still": 1, "sig": "rend"}), ("Swallow the Light", "all", "0.65s atk_down2@55", "dark", {"sig": "swallow"}), ("I Am Still Hungry", "strong", "1.2p", "dark", {"cd": 4})], "It is not one beast any more. It is a mouth of something larger", [["whitehound", 0, 0], ["whitehound", 0, 2]], look="devourer", wash=PALE, kind="The First Existence", scale=1.3, passives=("starless",),
 big=("It Draws Breath", "Starless Morning", "all", "2.0s slow2@60", "dark"))
boss("starwave", "The Wave That Eats the Stars", "dusk", "dawn ember", 6700, 176, [("Undertow of Night", "row", "0.85s", "dark", {"still": 1}), ("Pull Them Down", "all", "0.65s slow2@60", "dark"), ("A Mouth in the Water", "weak", "1.4p", "dark", {"cd": 4})], "It climbs. There is no top to it", [["unmoth", 2, 0], ["unmoth", 2, 2]], kind="The First Existence", scale=1.12, passives=("bottomless",),
 big=("The Wave Leans Over", "Every Light at Once", "all", "2.05s blind2@60", "dark"))
for id, look, nm, tone, cls, a, b in [("seraphine", "seraphine", "Perfect Seraphine", "dawn", "vanguard", ("Oath Without Doubt", "row", "0.85p +guard1", "spark"), ("Never Asked Why", "all", "0.7p atk_down2@50", "spark")), ("kael", "kael", "Perfect Kael", "dusk", "assault", ("No Memory, No Regret", "wound", "1.5p", "dark"), ("Quick and Clean", "two", "0.95p bleed2@50", "slash")),
        ("draeven", "draeven_2", "Perfect Draeven", "ember", "vanguard", ("Tame Fire", "row", "0.85p burn2@50", "fire"), ("On Command", "all", "0.7p burn2@60", "fire_pillar")), ("elyndra", "elyndra", "Perfect Elyndra", "gale", "support", ("As Foreseen", "ally", "heal1.7", "heal"), ("No Surprises", "all", "0.6s slow2@50", "spark")), ("azrael", "azrael", "Perfect Azrael", "dusk", "assault", ("Without Pity", "strong", "1.5p", "dark"), ("As Ordered", "all", "0.75p wither2@60", "dark"))]:
    k = "perfect_" + id
    sk(k + "_1", "Correct Form", B, "near", "1.05p" if id != "elyndra" else "0.95s", {"seraphine": "slash", "elyndra": "spark"}.get(id, "slash_big")); sk(k + "_2", a[0], K, a[1], a[2], a[3], {"cd": 2 if id == "elyndra" else 3}); sk(k + "_3", b[0], K, b[1], b[2], b[3], {"cd": 4, "still": 1})
    E["list"][k] = {"name": nm, "tone": tone, "scale": 1.0, "class": cls, "stats": stats((2100 if cls == "vanguard" else 1700, 152, 140, 104, 98, 106, 10, 10, 6, 25)), "skills": [k + "_1", k + "_2", k + "_3"], "passives": ["unwritten"], "weak": ["dusk", "ember"] if tone != "ember" else ["tide", "dusk"], "ai": [u(k + "_3", round_min=2), u(k + "_2", ally_hp_below=.75) if id == "elyndra" else u(k + "_2")], "look": look, "wash": WHITE, "kind": "The First Existence"}
boss("first", "The First Existence", "dawn", "dusk ember", 7600, 184, [("An Open Hand", "row", "0.85s", "spark", {"still": 1}), ("Be Whole", "all", "0.65s silence1@40", "spark"), ("What Is \"You\"?", "strong", "1.3s hollow2@80", "dark", {"cd": 4}), ("Before Pain", "self", "mend4 guard2", "buff", {"cd": 5})], "For the first time since the beginning, it is not sure", None, kind="What Was Before", scale=1.15, passives=("bottomless",),
 big=("Seven Lights, and a Place for the Eighth", "Everything, Quietly", "all", "2.1s atk_down2@60", "spark"))

# ---- the heroes who join
def hero(id, name, title, tone, role, rar, st, cls, passives, bio, lines, face, hue=None):
    H[id] = {"name": name, "title": title, "tone": tone, "role": role, "rarity": rar, "stats": dict(zip(("hp", "patk", "satk", "pdef", "sdef", "spd", "crit", "critdmg", "acc", "eva", "res"), st)), "skills": [id + "_1", id + "_u"], "bio": bio, "lines": lines, "class": cls, "passives": passives, "ai": [{"use": id + "_u"}]}
    if face: H[id]["face"] = face
sk("kael_1", "Between Heartbeats", B, "weak", "1.15p bleed2@40", "slash", {"sig": "heartbeat"})
sk("kael_u", "Every Death I Remember", "ult", "all", "1.65p bleed2 +dodge1 +res20", "dark", {"still": 1})
psv("kael_p", "Already Dead Once", mods(patk=.15, eva=12), mods(cond={"target_has": ["bleed"]}, deal=.15), {"when": "rise", "pct": 25}, {"when": "on_inflict", "on": ["bleed"], "effects": [{"do": "energy", "amount": 6, "to": "self"}]})
hero("kael", "Kael", "The Hollow Blade", "dusk", "Assassin", 3, (900, 178, 90, 86, 82, 118, 20, 170, 8, 10, 10), "assault", ["kael_p"], "He has died at least once. He remembers it very well, all but the face of whoever did it. That was four hundred years ago, and he is still annoyed.", ["I've buried better plans than this one.", "Don't get attached. I tried it once."], None)
sk("draeven_1", "Bite the Chain", B, "row", "0.85p burn2@40", "fire", {"sig": "dragonbite"})
sk("draeven_u", "Last Breath of the Dragons", "ult", "all", "1.95p burn2 +taunt2 +guard2", "fire_pillar", {"still": 1})
psv("draeven_p", "Last of the Blood", mods(hp=.2, patk=.15), mods(cond={"self_hp_below": .5}, deal=.25), mods(scope="allies", taken=-.06), {"when": "immune", "to": ["burn", "root"]}, {"when": "on_damaged", "chance": 40, "effects": [{"do": "status", "id": "burn", "turns": 2, "chance": 100, "to": "targets"}]})
hero("draeven", "Draeven", "The Last Dragonblood", "ember", "Dragonblood", 4, (1300, 200, 100, 122, 108, 100, 15, 160, 5, 5, 12), "vanguard", ["draeven_p"], "Aurelion kept him in four chains. He bit through three. He does not talk about the war that ended his people, and he does not sleep with his back to a door.", ["Three chains. I was working on the fourth.", "Nobody behind me burns. Nobody."], None)
sk("elyndra_1", "It Ends Like This", B, "weak", "1.0s mark2@50", "spark", {"sig": "foreseen"})
sk("elyndra_u", "The Future I Chose", "ult", "all", "1.45s mark2@60 *mend18 *haste1", "spark", {"still": 1})
psv("elyndra_p", "Unfinished Prophecy", mods(satk=.18, spd=.1), mods(scope="allies", eva=8, healed=.12), {"when": "immune", "to": ["chaos", "blind"]}, mods(scope="allies", cond={"target_has": ["mark"]}, deal=.1))
hero("elyndra", "Elyndra", "The Forgotten Oracle", "gale", "Oracle", 4, (1080, 90, 204, 100, 116, 108, 12, 160, 8, 8, 20), "support", ["elyndra_p"], "She has seen every tomorrow there is, and arranged a few of them. Then a farm boy died and got up again, and all her tomorrows went dark. She came to find out who he thinks he is.", ["I do not know what happens next. How do you people live like this?", "I did not lie. I left something out."], None)
sk("azrael_1", "Quiet Cut", B, "near", "1.25p def_down2@50", "dark", {"sig": "quietcut"})
sk("azrael_u", "The Kindest End", "ult", "all", "2.1p wither2 def_down2@50", "dark", {"still": 1})
psv("azrael_p", "What Is Left of Destruction", mods(patk=.22, ignore=.15), mods(scope="foes", healed=-.15), {"when": "immune", "to": ["wither", "stun"]}, mods(cond={"self_hp_above": .5}, crit=12))
hero("azrael", "Azrael", "The Fallen Divinity", "dusk", "Fallen Divinity", 4, (1150, 216, 110, 108, 104, 106, 18, 165, 8, 5, 18), "assault", ["azrael_p"], "He was Destruction, and he was the one who begged the others to stop. They took his power and dropped him on the world he had tried to save. He has been walking on it ever since, carefully.", ["I have ended better things than you, and I was sorry each time.", "It need not hurt. That is all I ever offered."], None)
sk("vaelthar_1", "Eldest's Gesture", B, "strong", "1.2s hollow2@40", "dark", {"sig": "gesture"})
sk("vaelthar_u", "Before the Stars", "ult", "all", "2.05s silence1@60 strip1 *shield.08", "dark", {"still": 1})
psv("vaelthar_p", "He Was Right About Almost Everything", mods(satk=.22, res=15), mods(scope="allies", deal=.08), mods(scope="foes", res=-10), {"when": "immune", "to": ["silence", "stun", "freeze"]})
hero("vaelthar", "Vaelthar", "The First Betrayer", "dusk", "Eldest", 4, (1160, 110, 222, 108, 118, 104, 15, 165, 8, 5, 25), "support", ["vaelthar_p"], "The eldest of the seven found out what they were made of, and tried to end the world before anyone else could. They locked him away for it. He has had a long time to look for the mistake in his reasoning, and a farm boy has just walked in with it.", ["I have been wrong once. I have thought about it for four thousand years.", "Go on. Surprise me."], None)

# ---- who fights well beside whom
SY[:] = [x for x in SY if not x.get("tale")]
for id, name, needs, each, desc in [
 ("t_kael", "Two Traitors, One Road", ["kael", "seraphine"], {"kael": {"crit": 8}, "seraphine": {"taken": -.08}}, "Kael +8 critical chance. Seraphine takes 8% less damage."),
 ("t_draeven", "The Fourth Chain", ["draeven", "toma"], {"draeven": {"patk": .1}, "toma": {"patk": .1}}, "Both gain 10% physical attack."),
 ("t_elyndra", "No Longer Foreseen", ["elyndra", "toma"], {"elyndra": {"spd": .08}, "toma": {"eva": 10}}, "Elyndra +8% Speed. Toma +10 evasion."),
 ("t_azrael", "Those Who Said No", ["azrael", "seraphine"], {"azrael": {"deal": .08}, "seraphine": {"hp": .1}}, "Azrael +8% damage. Seraphine +10% health."),
 ("t_vaelthar", "Eldest and Outcast", ["vaelthar", "azrael"], {"vaelthar": {"satk": .1}, "azrael": {"patk": .1}}, "Vaelthar +10% spiritual attack. Azrael +10% physical attack.")]:
    SY.append({"id": id, "name": name, "needs": needs, "desc": desc, "each": each, "tale": 1})
json.dump(S, open(D + "skills.json", "w"), ensure_ascii=False, indent=1); json.dump(E, open(D + "enemies.json", "w"), ensure_ascii=False, indent=1); json.dump(P, open(D + "passives.json", "w"), ensure_ascii=False, indent=1); json.dump(H, open(D + "heroes.json", "w"), ensure_ascii=False, indent=1); json.dump(SY, open(D + "synergies.json", "w"), ensure_ascii=False, indent=1)
print(len(E["list"]), "enemies,", len(H), "heroes,", len(S), "skills")
