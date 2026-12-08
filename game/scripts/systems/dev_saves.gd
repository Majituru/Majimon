## Late-game test profiles (GDD 12.5): R1 start, R5 at F150 and Crown at F201, built from the data so they follow
## balance changes. Developer only: main.gd loads one with --test-save=r1|r5|crown (no save file is touched).
class_name DevSaves
extends RefCounted

## Profile kinds and their Rebirth count / record boss floor.
const KINDS := {"r1": [1, 0], "r5": [5, 150], "crown": [10, 200]}


## Replaces the profile with a test profile; false for an unknown kind.
static func apply(kind: String) -> bool:
	if not KINDS.has(kind):
		return false
	var P := GameData.P
	var R: int = KINDS[kind][0]
	var record: int = KINDS[kind][1]
	Profile.reset()
	Profile.profile_seed = 12345
	Profile.prologue_done = true
	Profile.runs = 20 * (R + 1)
	Profile.rebirths = R
	Profile.best_floor = maxi(record, Formulas.gate_floor(R - 1))
	Profile.rc_earned = R
	Profile.rebirthcoin = R
	_buy_rb_tree(kind == "crown")
	var every := int(P["boss_every"])
	for f in range(every, record + 1, every):
		Profile.boss_killed_cycle.append(f)
		Profile.boss_killed_ever.append(f)
		Profile.mutatecoin += Formulas.boss_mutatecoin(Profile.mutate_tier())
	Profile.nodecoin = climb_nodecoin(record, R)
	_fill_nodes()
	if kind == "crown":
		Profile.take_relic()
		Profile.endless_record = int(P["act2_last_floor"])
		Profile.endless_rewarded = int(P["act2_last_floor"])
	EventBus.nodes_changed.emit()
	return true


## NodeCoin of one climb from F1 to F (every floor's waves and boss, Rebirth multiplier): the test profile's budget.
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
