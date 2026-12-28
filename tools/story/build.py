#!/usr/bin/env python3
"""Writes all ten chapters into data/stages.json."""
import importlib, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chapter1, kit
out = [chapter1.build()]
for ch in range(2, 11):
    if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), "chapter%d.py" % ch)): out.append(kit.build(ch, importlib.import_module("chapter%d" % ch)))
json.dump({"chapters": out}, open(kit.D + "stages.json", "w"), ensure_ascii=False, indent=1)
if __name__ == "__main__":
  for c in out: print(c["id"], c["name"], len(c["stages"]), "stages,", sum(1 for s in c["stages"] if "pre" in s or "post" in s), "with scenes, levels", c["stages"][0]["lv"], "to", max(s["lv"] for s in c["stages"]))
