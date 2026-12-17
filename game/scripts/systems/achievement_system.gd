## Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run.
## Forms: "flag:<name>", "node:<id>", "boss:<floor>", "<counter> >= N", "<counter> <= N".
class_name AchievementSystem
extends RefCounted

## Counters a comparison condition may name.
const COUNTERS := ["evolves", "best_run_blitz_floors", "classes_unlocked", "rebirths", "fusions_made", "classes_evolved",
	"node_levels", "mythic_cards", "run_class_power", "cards_picked", "boss_kill_seconds", "fusion_collection",
	"floor_reached", "ascension", "eternal_power", "kills", "runs", "bosses_killed", "play_seconds",
	"charges_broken", "chests_opened", "wares_bought"]
## Flags a "flag:" condition may name.
const FLAGS := ["prologue_done", "crown", "rb_tree_complete", "node_tree_complete"]


## The condition is written in a known form with a known counter, flag, node or floor.
static func known(cond: String) -> bool:
	if cond.begins_with("flag:"):
		return cond.substr(5) in FLAGS
	if cond.begins_with("node:"):
		return GameData.node_by_id.has(cond.substr(5))
	if cond.begins_with("boss:"):
		return Formulas.is_boss_floor(int(cond.substr(5)))
	var p := cond.split(" ")
	return p.size() == 3 and p[0] in COUNTERS and (p[1] == ">=" or p[1] == "<=") and p[2].is_valid_float()


## The condition holds now.
static func met(cond: String) -> bool:
	if cond.begins_with("flag:"):
		return flag(cond.substr(5))
	if cond.begins_with("node:"):
		return Profile.node_level(cond.substr(5)) > 0
	if cond.begins_with("boss:"):
		return Profile.boss_killed_ever.has(int(cond.substr(5)))
	var p := cond.split(" ")
	var v := counter(p[0])
	return v >= float(p[2]) if p[1] == ">=" else v <= float(p[2])


## Value of a counter (lifetime profile values; run-only ones read the live run).
static func counter(name: String) -> float:
	var run := RunManager.run
	var live := run != null
	match name:
		"classes_unlocked":
			var n := 0
			for c: Dictionary in GameData.classes:
				if Profile.class_unlocked(str(c["id"])):
					n += 1
			return n
		"classes_evolved":
			return Profile.evolved_classes.size()
		"node_levels":
			var total := 0
			for id: String in Profile.nodes:
				total += int(Profile.nodes[id])
			return total
		"run_class_power":   # highest MajiMon Power level of the run (Round 47 A: one MajiMon per class)
			var best := 0
			if live:
				for c: Dictionary in GameData.classes:
					best = maxi(best, run.level("cp:" + str(c["id"])))
			return best
		"boss_kill_seconds":   # best kill time; no kill yet counts as never fast enough
			var s := float(Profile.stats["best_boss_kill_seconds"])
			return s if s > 0.0 else INF
		"fusion_collection":
			return Profile.fusion_collection.size()
		"floor_reached":
			return maxi(Profile.best_floor, run.floor_num if live else 0)
		"best_run_blitz_floors":
			return maxi(int(Profile.stats["best_run_blitz_floors"]), run.blitz_floors if live else 0)
		"rebirths":
			return Profile.rebirths
		"runs":
			return Profile.runs
		"bosses_killed":
			return Profile.boss_killed_ever.size()
		"ascension":
			return Profile.asc
		"eternal_power":
			return Profile.eternal_power
	return float(Profile.stats.get(name, 0))


## A named profile flag.
static func flag(name: String) -> bool:
	match name:
		"prologue_done":   # the Prologue story was seen and the first run is over
			return Profile.prologue_done and Profile.runs > 0
		"crown":
			return Profile.crown
		"rb_tree_complete":
			return Profile.rc_tree_complete()
		"node_tree_complete":
			for n: Dictionary in GameData.nodes:
				if Profile.node_level(str(n["id"])) < (n["costs"] as Array).size():
					return false
			return true
	return false


## Unlocks every achievement whose condition holds now; returns the new ids (each is announced once).
static func unlock_new() -> Array[String]:
	var got: Array[String] = []
	for a: Dictionary in GameData.achievements:
		var id := str(a["id"])
		if not Profile.achievements.has(id) and met(str(a["condition"])):
			Profile.achievements.append(id)
			got.append(id)
	if not got.is_empty():
		SaveManager.request_save()
	for id in got:
		EventBus.achievement_unlocked.emit(id)
	return got


## Progress of a counter condition as [have, need] (">=" only); empty for flags, nodes, bosses and "<=" conditions.
static func progress(cond: String) -> Array:
	var p := cond.split(" ")
	if p.size() != 3 or p[1] != ">=" or not (p[0] in COUNTERS):
		return []
	return [minf(counter(p[0]), float(p[2])), float(p[2])]


## The achievement may be shown: spoilers of Rebirth / Fusion stay hidden until the first Rebirth, those of Endless
## until the Crown (GDD 1); an unlocked one always shows.
static func revealed(a: Dictionary) -> bool:
	if Profile.achievements.has(str(a["id"])):
		return true
	match str(a.get("reveal", "")):
		"rebirth":
			return Profile.rebirths > 0 or Profile.crown
		"crown":
			return Profile.crown
	return true


## Steam API name of an achievement ("" when unknown).
static func steam_name(id: String) -> String:
	for a: Dictionary in GameData.achievements:
		if str(a["id"]) == id:
			return str(a["steam_api_name"])
	return ""
