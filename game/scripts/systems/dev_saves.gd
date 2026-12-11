## Test profiles (GDD 12.5), taken from the sim player so they have a real player's strength: Act 1 with record
## Boss F50 or F90 (Rebirth 0), just after the first Rebirth, the Act 2 frontier (the run where its record first
## passed F150, before it was reborn) and Crown at F201. Developer only: main.gd loads one with
## --test-save=f50|f100|r1|act2|crown (no save file is touched).
class_name DevSaves
extends RefCounted

## Profile kinds and their fallback Rebirth count / record boss floor (used only when the sim data lacks the kind).
const KINDS := {"f50": [0, 50], "f100": [0, 90], "r1": [1, 0], "act2": [1, 150], "crown": [10, 200]}


## The sim player's profiles (tools/sim_report.py::dev_profiles): its Nodes, coins and Rebirth tree at those moments.
const SIM_PROFILES := "res://data/dev_profiles.json"


## Replaces the profile with a test profile; false for an unknown kind.
static func apply(kind: String) -> bool:
	if not KINDS.has(kind):
		return false
	var P := GameData.P
	var all_sim: Variant = JSON.parse_string(FileAccess.get_file_as_string(SIM_PROFILES))
	var sim: Dictionary = (all_sim as Dictionary).get(kind, {}) if all_sim is Dictionary else {}
	var R: int = int(sim.get("rebirths", KINDS[kind][0]))
	var record: int = int(sim.get("record", KINDS[kind][1]))
	Profile.reset()
	Profile.profile_seed = 12345
	Profile.prologue_done = true
	Profile.runs = int(sim.get("runs", 20 * (R + 1)))
	Profile.rebirths = R
	Profile.best_floor = record if R == 0 else maxi(record, Formulas.gate_floor(R - 1))
	Profile.rc_earned = int(sim.get("rc_earned", R))
	Profile.rebirthcoin = int(sim.get("rebirthcoin", R))
	if sim.has("rb") and kind != "crown":
		for id: Variant in sim["rb"]:
			Profile.rb[str(id)] = true
	else:
		_buy_rb_tree(kind == "crown")   # Crown keeps the whole RC tree so every Endless feature can be tried
	var every := int(P["boss_every"])
	var killed: Array = sim.get("killed", range(every, record + 1, every))
	var ever: Array = sim.get("killed_ever", killed)
	for f: Variant in killed:
		Profile.boss_killed_cycle.append(int(f))
	for f: Variant in ever:
		Profile.boss_killed_ever.append(int(f))
	Profile.cycle_cleared = int(sim.get("cycle_cleared", record))
	if sim.is_empty():
		for _f in killed.size():
			Profile.mutatecoin += Formulas.boss_mutatecoin(Profile.mutate_tier())
		Profile.nodecoin = climb_nodecoin(record, R)
		_fill_nodes()
	else:
		for id: String in sim["nodes"]:
			Profile.nodes[id] = int(sim["nodes"][id])
		Profile.nodecoin = float(sim["nodecoin"])
		Profile.mutatecoin = int(sim["mutatecoin"])
		Profile.resolve = int(sim["resolve"])
	if kind == "crown":
		Profile.take_relic()
		Profile.endless_record = int(P["act2_last_floor"])
		Profile.endless_rewarded = int(P["act2_last_floor"])
	EventBus.nodes_changed.emit()
	return true


## NodeCoin of one climb from F1 to F (every floor's stream and boss, Rebirth multiplier): the test profile's budget.
static func climb_nodecoin(F: int, R: int) -> float:
	var P := GameData.P
	var total := 0.0
	for f in range(1, maxi(F, int(P["act1_last_floor"])) + 1):
		var units := Formulas.floor_coin_units(0, f)
		if Formulas.is_boss_floor(f):
			units += Formulas.boss_coin_mult(f)
		total += Formulas.nodecoin(f, false) * units
	return total * pow(float(P["rebirth_nodecoin_mult"]), R)


## Spends the profile's RC on the Rebirth tree in data order, parents first; `all` owns the whole RC tree.
static func _buy_rb_tree(all: bool) -> void:
	if all:
		for n: Dictionary in GameData.rebirth_nodes:
			if str(n["path"]) != "hidden":
				Profile.rb[str(n["id"])] = true
		Profile.rebirthcoin = 0
		return
	var bought := true
	while bought:
		bought = false
		for n: Dictionary in GameData.rebirth_nodes:
			if Profile.can_buy_rb(str(n["id"])) and not bool(n["repeatable"]):
				Profile.buy_rb(str(n["id"]))
				bought = true
				break


## Buys Node levels cheapest first with the budget (template slot 5 = every Node at max level, then emptied).
static func _fill_nodes() -> void:
	var want := {}
	for n: Dictionary in GameData.nodes:
		want[str(n["id"])] = (n["costs"] as Array).size()
	var slot := Profile.TEMPLATE_SLOTS - 1
	Profile.templates[slot] = {"nodes": want}
	Profile.fill_template(slot)
	Profile.templates[slot] = null
