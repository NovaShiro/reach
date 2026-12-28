"""Shared by chapters 2 to 10. A chapter file gives NAME, LV (first and last level), MAPS (name, battlefield) and ST: 40 stages of [name, "foes", {extras}].
Foes are words: "foghusk lost! judge*" (! elite, * boss). Everybody stands in the row of their class.
Scenes are texts, one line each: "T: words". "-: words" is the narrator."""
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "data") + "/"
E = json.load(open(D + "enemies.json"))["list"]
WHO = {"T": "toma", "S": "seraphine", "K": "kael", "W": "draeven", "Y": "elyndra", "Z": "azrael", "Q": "vaelthar", "D": "daigo", "R": "rin", "H": "shiori", "A": "akane", "U": "suzune", "V": "voice", "-": ""}
ROADS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "roads.json")))
SHARDS = {13, 16, 18, 22, 24, 26, 28, 32, 34, 36, 38, 39}
# who can be found on the road of each chapter: three fighters, four times each
FIND = {2: ["kiku", "jinpei", "itoha"], 3: ["ringo", "koharu", "ayame"], 4: ["yohei", "sora", "tsubame"], 5: ["tetsu", "ayaka", "raizo"], 6: ["sayo", "isamu", "hisame"], 7: ["genji", "rokuro", "ganpachi"], 8: ["chiyo", "teruhiko", "amane"], 9: ["michiru", "suiren", "mitsuha"], 10: ["kosuke", "tsukasa", "shirotae"]}

def scene(t, boss):
    out = []
    for l in t.strip().split("\n"):
        w, x = l.strip().split(":", 1)
        out.append([WHO[w] if w in WHO else boss if w == "B" else w, x.strip()])
        assert out[-1][0] == "" or out[-1][0] in E or out[-1][0] in WHO.values(), w
    return out

def place(words):
    boss = next((w[:-1] for w in words.split() if w.endswith("*")), None)
    used, out = {}, []
    if boss:
        for p in E[boss].get("phases", []):
            for s in p.get("summon", []): used[(s[1], s[2])] = 0
    groups = {0: [], 1: [], 2: []}
    for w in words.split():
        i = w.rstrip("!*"); r = {"vanguard": 0, "assault": 1, "support": 2}[E[i]["class"]]
        groups[1 if w.endswith("*") else r].append((i, "boss" if w.endswith("*") else "elite" if w.endswith("!") else ""))
    if not groups[0] and not boss: # somebody has to stand in front
        k = 1 if groups[1] else 2; groups[0], groups[k] = groups[k][:3], groups[k][3:]
    for r in (0, 1, 2):
        g = sorted(groups[r], key=lambda x: {"boss": 0, "elite": 1, "": 2}[x[1]])
        lanes = [1, 0, 2] if len(g) != 2 or g[0][1] else [0, 2]
        for i, rank in g:
            c = next(((rr, l) for rr in (r, 1, 0, 2) for l in lanes + [x for x in (0, 2, 1) if x not in lanes] if (rr, l) not in used), None)
            assert c, words
            used[c] = 1; out.append([i, c[0], c[1]] + ([rank] if rank else []))
    return sorted(out, key=lambda f: 0 if len(f) > 3 else 1)

def build(ch, m):
    out = []
    a, b = m.LV
    for i, (name, foes, *o) in enumerate(m.ST):
        n = i + 1; o = dict(o[0]) if o else {}
        f = place(foes); boss = next((x[0] for x in f if x[3:] == ["boss"]), None); elite = any(x[3:] == ["elite"] for x in f)
        lv = a + (b - a) * i / 39 - (LESS if boss else 1 if elite else 0) + m.TUNE.get(n, 0)
        d = {"id": "%d-%d" % (ch, n), "name": name, "bg": m.MAPS[i // 10][1], "lv": max(1, round(lv)), "music": o.pop("music", "boss" if boss else "battle"), "foes": f, "par": o.pop("par", 12 if boss else 9)}
        hard = HARD[ch] if not boss else BOSS[ch]
        fix = FIX.get(d["id"], (1, 1))
        d["health"], d["force"] = round(hard[0] * fix[0], 2), round(hard[1] * fix[1], 2)
        if elite and not boss: d["elite"] = True
        if boss: d["boss"] = True; d["objective"] = {"type": "leader"}
        for k in ("pre", "post"):
            if k in o: d[k] = scene(o.pop(k), boss)
        if "choice" in o:
            o["choice"] = {"ask": o["choice"]["ask"], "options": [{**x, "scene": scene(x["scene"], boss)} for x in o["choice"]["options"]]}
        d.update(o)
        if n % 10 == 0: d["gold"] = 300
        if n in SHARDS: d["shard"] = FIND[ch][sorted(SHARDS).index(n) % 3]
        out.append(d)
    assert len(out) == 40, len(out)
    return {"id": ch, "name": m.NAME, "roads": [{"map": "places/road_%d_%d" % (ch, r + 1), "name": m.MAPS[r][0], "spots": ROADS["%d_%d" % (ch, r + 1)]} for r in range(4)], "stages": out}
LESS = 2
# how much more health and attack the enemies of a chapter have than their level alone gives: they face teams with trained skills and full equipment
HARD = {ch: (1.8 + 0.12 * (ch - 2), 1.45 + 0.05 * (ch - 2)) for ch in range(2, 11)}
BOSS = {ch: (1.6 + 0.08 * (ch - 2), 1.2 + 0.03 * (ch - 2)) for ch in range(2, 11)}
# single battles that the simulation (tests/story.sh) found too hard or too easy
FIX = {"2-10": (.9, .9), "6-30": (.88, .88), "6-40": (.85, .85), "7-30": (.92, .92), "8-30": (.9, .9), "8-40": (.8, .85), "9-19": (.85, .9), "9-20": (.55, .55), "9-40": (.85, .88), "10-10": (.85, .88), "10-20": (.75, .78), "10-30": (.62, .65), "10-40": (1.3, 1.15)}
