class_name BattleLog
## Turns battle events into plain sentences.
static func line(e: Dictionary, names: Array, db: Dictionary) -> String:
	var a: String = names[e.src] if e.has("src") else ""
	var d: String = names[e.dst] if e.has("dst") else ""
	match e.t:
		"round": return "— Round %d —" % e.n
		"skill": return "%s uses %s" % [a, db.skills[e.id].name]
		"blade": return "The spirit blade answers: %s" % e.skill
		"dmg":
			if e.has("dot"): return "%s loses %d to %s" % [d, e.amt, db.statuses[e.dot].name]
			return "%s takes %d%s%s" % [d, e.amt, ", critical" if e.get("crit", false) else "", ", weak point" if e.get("weak", false) else ""]
		"miss": return "%s dodges %s" % [d, a if a != "" else "the spirit"]
		"heal": return "%s recovers %d" % [d, e.amt] if e.amt > 0 else ""
		"shield": return "%s gains a %d shield" % [d, e.amt]
		"status": return "%s: %s" % [d, db.statuses[e.id].name] if e.on else ""
		"resist": return "%s resists %s" % [d, db.statuses[e.id].name]
		"skip": return "%s cannot act (%s)" % [d, db.statuses[e.why].name]
		"wait": return "%s waits" % d
		"passive": return "%s: %s" % [a, db.passives[e.id].name]
		"intercept": return "%s steps in front of %s" % [a, d]
		"counter": return "%s strikes back" % a
		"interrupt": return "%s is interrupted" % d
		"break": return "%s is Broken!" % d
		"phase": return e.text
		"summon": return "%s appears" % e.card.name
		"revive": return "%s returns to the fight" % d
		"death": return "%s falls" % d
		"end": return e.why
	return ""
