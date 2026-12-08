## Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources.
extends Node

var _src: Dictionary = {}   # pct stat -> {source: sum}
var _add: Dictionary = {}   # add / count / flag stat -> sum


## Rebuilds all sources from the profile and the current run (run may be null).
func rebuild(run: RunState) -> void:
	_src.clear()
	_add.clear()
	for id: String in Profile.nodes:
		var lv: int = Profile.nodes[id]
		if lv <= 0:
			continue
		for e: Array in GameData.node_by_id[id]["effects"]:
			put("node:" + id, str(e[0]), float(e[1]) * lv)
	if Profile.eternal_power > 0:   # Eternal Power (GDD 7.4): one source, levels add up
		var ep := float(GameData.P["eternal_power_per_rc"]) * Profile.eternal_power
		put("eternal", "dmg_all_pct", ep)
		put("eternal", "hero_hp_pct", ep)
	if run != null:
		for cid: String in run.cards:
			for e: Array in GameData.card_by_id[cid]["effects"]:
				put("card:" + cid, str(e[0]), float(e[1]) * int(run.cards[cid]))
		_add_passives(run)


## Element passives of classes on the field (GDD 4.4): base x P(L) x Evolved bonus x stacking x passive power.
## An Evolved or Fusion form of the element gives the Evolved bonus; every distinct Fusion type holding the element
## stacks it (x k per type, Passive Mastery k; at least x1).
func _add_passives(run: RunState) -> void:
	var P := GameData.P
	var pp := mult("passive_power_pct")
	var k := float(P["passive_mastery_k"]) if Profile.has_rb("rb_passive_mastery") else 1.0
	for cid: String in run.present_classes():
		if not Profile.passive_active(cid):
			continue
		var pas: Dictionary = GameData.passives[cid]
		var types := run.fusion_types(cid)
		var evo := int(run.evo_stars[cid]) > 0 or types > 0
		var stack := maxf(1.0, k * types)
		var v := float(pas["base"]) * Formulas.passive_mult(run.level("pas:" + cid)) \
			* (float(P["evolved_passive_mult"]) if evo else 1.0) * stack * pp
		put("passive:" + cid, str(pas["stat"]), v)


## Adds a value from one source; "stat:a+b" is split into two class stats.
func put(source: String, stat: String, v: float) -> void:
	var parts := stat.split(":")
	if parts.size() == 2 and parts[1].contains("+"):
		for c in parts[1].split("+"):
			put(source, parts[0] + ":" + c, v)
		return
	if GameData.stat_kind(stat) == "pct":
		if not _src.has(stat):
			_src[stat] = {}
		_src[stat][source] = float(_src[stat].get(source, 0.0)) + v
	else:
		_add[stat] = float(_add.get(stat, 0.0)) + v


## Product over sources of (1 + sum within source).
func mult(stat: String) -> float:
	var m := 1.0
	for v: float in (_src.get(stat, {}) as Dictionary).values():
		m *= maxf(0.0, 1.0 + v)
	return m


## Plain sum, capped by stats.json (Endless caps are applied by callers).
func add(stat: String) -> float:
	var v: float = _add.get(stat, 0.0)
	var cap: Variant = GameData.stats[stat.split(":")[0]]["cap"]
	return v if cap == null else minf(v, float(cap))


## Plain sum without the stats.json cap (callers apply their own cap, as sim.py does).
func raw(stat: String) -> float:
	return float(_add.get(stat, 0.0))


## True when a flag stat is on.
func flag(stat: String) -> bool:
	return add(stat) >= 1.0
