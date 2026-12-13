## Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve.
class_name Spending
extends RefCounted

## Upgrade lines that are always visible.
const ALWAYS_LINES := ["mouse_attack", "hero_vitality"]


## Soft cap of every Realm Upgrade line on the run's current floor (Endless stretches it, GDD 8.1); levels above it cost more.
static func level_cap(run: RunState) -> int:
	return Formulas.upgrade_cap(StatSystem.add("upgrade_cap"), Profile.rebirths) + Formulas.endless_cap_bonus(run.floor_num)


## upgrade_lines.json record of a line key ("cp:<class>" -> class_power, "pas:<class>" -> passive).
static func line_data(line: String) -> Dictionary:
	if line.begins_with("cp:"):
		return GameData.upgrade_lines["class_power"]
	if line.begins_with("pas:"):
		return GameData.upgrade_lines["passive"]
	if line.begins_with("sk:"):
		return GameData.upgrade_lines["skill_mastery"]
	return GameData.upgrade_lines[line]


## Own price growth of a line (0 = the common upgrade_cost_growth); a MajiMon Power row grows by its class's own rate.
static func growth(line: String) -> float:
	if line.begins_with("cp:"):
		return Formulas.class_power_growth(float(GameData.class_by_id[line.trim_prefix("cp:")]["price_step"]))
	return float(line_data(line).get("growth", 0.0))


## Soft cap of a line: Skill Mastery has none (its own steep price is its limit).
static func line_cap(run: RunState, line: String) -> int:
	return -1 if line.begins_with("sk:") else level_cap(run)


## Base price of an upgrade line; a MajiMon Power row costs base x its class's price (user bug list #4).
static func base_cost(line: String) -> float:
	if line.begins_with("cp:"):
		return float(line_data(line)["base_cost"]) * float(GameData.class_by_id[line.trim_prefix("cp:")]["price"])
	return float(line_data(line)["base_cost"])


## Class Power lines of classes on the field, their Skill Mastery lines, then Passive lines of active passives
## (GDD 5.2, 5.4.1).
static func class_lines(run: RunState) -> Array[String]:
	var out: Array[String] = []
	for cid in run.present_classes():
		out.append("cp:" + cid)
	for cid in run.present_classes():
		out.append("sk:" + cid)
	for cid in run.present_classes():
		if Profile.passive_active(cid):
			out.append("pas:" + cid)
	return out


## Price of buying n levels of a line now (n <= 0 means none affordable).
static func price(run: RunState, line: String, n: int) -> float:
	return Formulas.upgrade_cost_bulk(base_cost(line), run.level(line), n, line_cap(run, line), growth(line))


## Most levels one Max purchase may buy.
const MAX_BULK := 500


## How many levels a buy mode gives: 1, 10 or -1 (Max = as many as buy_max_share of the balance allows, at least 1:
## one click never pours the whole purse into one row; decision 13 Dec 2026 (4)).
static func amount(run: RunState, line: String, mode: int) -> int:
	if mode < 0:
		var budget := run.moncoin * float(GameData.P["buy_max_share"])
		return maxi(1, Formulas.upgrade_max_affordable(base_cost(line), run.level(line), budget, MAX_BULK, line_cap(run, line),
			growth(line)))
	return mode


## The next level of a line is above the soft cap (it costs upgrade_overcap_growth more per level above).
static func over_cap(run: RunState, line: String) -> bool:
	return not line.begins_with("sk:") and run.level(line) >= level_cap(run)


## Buys n levels of a line if affordable; returns true on success.
static func buy_upgrade(run: RunState, line: String, n: int) -> bool:
	if n <= 0:
		return false
	var cost := price(run, line, n)
	if not Formulas.can_afford(run.moncoin, cost):
		return false
	run.moncoin = maxf(0.0, run.moncoin - cost)
	var before := run.max_hp
	run.upg[line] = run.level(line) + n
	if line == "hero_vitality":
		RunManager.refresh_hero_max_hp()
		run.hero_hp += run.max_hp - before
	elif line.begins_with("cp:") or line.begins_with("pas:") or line.begins_with("sk:"):
		EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## Price of a ware of the open Merchant offer (GDD 5.4.1); INF when it is not on offer.
static func ware_price(run: RunState, wid: String) -> float:
	if run.shop.is_empty() or not (run.shop["wares"] as Array).has(wid):
		return INF
	return Formulas.ware_price(float(run.shop["unit"]), float(GameData.ware_by_id[wid]["price"]), int(run.wares.get(wid, 0)))


## Buys one ware of the open Merchant offer; the offer closes. Returns true on success.
static func buy_ware(run: RunState, wid: String) -> bool:
	var cost := ware_price(run, wid)
	if not Formulas.can_afford(run.moncoin, cost):
		return false
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.wares[wid] = int(run.wares.get(wid, 0)) + 1
	run.shop = {}
	RunManager.mark_dirty()
	RunManager.refresh_hero_max_hp()
	Profile.bump("wares_bought")
	EventBus.ware_bought.emit(wid)
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## Price of the next unit of a class (counts units spent on Evolve too; Recruiter discount).
static func unit_price(run: RunState, cid: String) -> float:
	return Formulas.unit_price(int(run.purchased[cid]), StatSystem.mult("unit_cost_pct") * class_mult(run, cid))


## The class's own price multiplier for its next unit (classes.json price, price_step).
static func class_mult(run: RunState, cid: String) -> float:
	var c: Dictionary = GameData.class_by_id[cid]
	return Formulas.class_cost_mult(float(c["price"]), float(c["price_step"]), int(run.purchased[cid]))


## The class is unlocked (the army has no cap; GDD 4.2, 18).
static func can_recruit(_run: RunState, cid: String) -> bool:
	return Profile.class_unlocked(cid)


## Buys one unit of a class if possible; returns true on success.
static func buy_unit(run: RunState, cid: String) -> bool:
	if not can_recruit(run, cid):
		return false
	var cost := unit_price(run, cid)
	if not Formulas.can_afford(run.moncoin, cost):
		return false
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.purchased[cid] = int(run.purchased[cid]) + 1
	run.base[cid] = int(run.base[cid]) + 1
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## Units one MajiMon buy click takes in a buy mode (MC Round 3): x1 = 1, x10 = up to 10, Max = as many as
## buy_max_share of the balance allows, at least 1. Returns [count, total price]; count 0 when not even one is affordable.
static func unit_batch(run: RunState, cid: String, mode: int) -> Array:
	if not can_recruit(run, cid):
		return [0, unit_price(run, cid)]
	var want := 1 if mode == 1 else (10 if mode == 10 else MAX_BULK)
	var budget := run.moncoin if mode != -1 else run.moncoin * float(GameData.P["buy_max_share"])
	var cls: Dictionary = GameData.class_by_id[cid]
	var pct := StatSystem.mult("unit_cost_pct")
	var k := int(run.purchased[cid])
	var n := 0
	var total := 0.0
	while n < want:
		var p := Formulas.unit_price(k + n, pct * Formulas.class_cost_mult(float(cls["price"]), float(cls["price_step"]), k + n))
		if not Formulas.can_afford(budget if n > 0 else run.moncoin, total + p):
			break
		total += p
		n += 1
	return [n, total if n > 0 else unit_price(run, cid)]


## Buys a MajiMon buy click's units (unit_batch); returns true when at least one was bought.
static func buy_units(run: RunState, cid: String, mode: int) -> bool:
	var n := int(unit_batch(run, cid, mode)[0])
	var bought := false
	for i in n:
		if not buy_unit(run, cid):
			break
		bought = true
	return bought


## Base units needed for Evolve.
static func evolve_req() -> int:
	return Formulas.evolve_req(StatSystem.add("evolve_req"))


## Evolve fee: the next unit's price x evolve_fee_units (GDD 4.3).
static func evolve_fee(run: RunState, cid: String) -> float:
	return Formulas.unit_price(int(run.purchased[cid]), StatSystem.mult("unit_cost_pct") * float(GameData.P["evolve_fee_units"]) * class_mult(run, cid))


## Evolve node owned and enough base units (the fee is checked separately).
static func evolve_ready(run: RunState, cid: String) -> bool:
	return Profile.evolve_unlocked(cid) and int(run.base[cid]) >= evolve_req()


## Evolves a class: spends evolve_req base units and the fee; Twin Evolution may give 2 stars. Returns success.
static func evolve(run: RunState, cid: String) -> bool:
	if not evolve_ready(run, cid):
		return false
	var fee := evolve_fee(run, cid)
	if not Formulas.can_afford(run.moncoin, fee):
		return false
	var P := GameData.P
	run.moncoin = maxf(0.0, run.moncoin - fee)
	var req := evolve_req()
	run.base[cid] = int(run.base[cid]) - req
	var twin := Profile.has_rb("rb_twin_evolution") and RNG.twin_rng.randf() < float(P["twin_evolution_chance"])
	var stars := 2 if twin else 1
	run.evo_stars[cid] = int(run.evo_stars[cid]) + stars
	run.evo_units[cid] = float(run.evo_units[cid]) + req * stars
	EventBus.class_evolved.emit(cid, stars)
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance).
static func spendable(run: RunState) -> float:
	run.fusion_bank = clampf(run.fusion_bank, 0.0, run.moncoin)
	return run.moncoin - run.fusion_bank


## Cheapest next purchase of the run (an upgrade level or a unit; INF when none): the no-purchase hint uses it.
static func cheapest_price(run: RunState) -> float:
	var best := INF
	var lines: Array[String] = []
	lines.assign(ALWAYS_LINES)
	lines.append_array(class_lines(run))
	for line in lines:
		best = minf(best, price(run, line, 1))
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if can_recruit(run, cid):
			best = minf(best, unit_price(run, cid))
	return best


## Auto-spend (GDD 5.4, same order as sim.spend): Evolve first, then the cheapest affordable candidate, Fusion last. It
## has no other limit: it ignores earlier purchases and records (decision 10 Dec 2026 (6)).
## Upgrades need Auto-Upgrade; units and Evolve need the Rebirth automation nodes and skip Excluded Classes; the
## Fusion Reserve bank is left for fees. Auto-Fusion Favorite fuses favourites last. force = buy everything as the sim
## does (tests): no reserve, no exclusions, every recipe fused.
static func auto_spend(run: RunState, force := false) -> void:
	force = force or RunManager.force_spend
	var upgrades := force or (StatSystem.flag("auto_upgrade") and bool(Profile.automation["upgrades"]))
	var units_on := force or bool(Profile.automation["units"])
	var recruit := units_on and (force or Profile.has_rb("rb_auto_recruit"))
	var evolving := units_on and (force or Profile.has_rb("rb_auto_evolve"))
	if upgrades or recruit or evolving:
		_buy_loop(run, force, upgrades, recruit, evolving)
	if force:
		FusionTable.auto_fuse(run, false)
	elif Profile.has_rb("rb_auto_fusion") and bool(Profile.automation["fusion"]):
		FusionTable.auto_fuse(run, true)


## Auto-distribute (Revive stop button, decision 13 Dec 2026 (4)): the auto-spend's cheapest-first loop over upgrades,
## units and Evolve, without the automation nodes; Excluded Classes and the Fusion Reserve are kept. Returns true when
## something was bought.
static func distribute(run: RunState) -> bool:
	var before := run.moncoin
	_buy_loop(run, false, true, true, true)
	return run.moncoin < before


## Steps 1-2 of the auto-spend: Evolve when ready, else the cheapest open candidate, until nothing is affordable.
static func _buy_loop(run: RunState, force: bool, upgrades: bool, recruit: bool, evolving: bool) -> void:
	var guard := 0
	while guard < 2000:
		guard += 1
		var budget := run.moncoin if force else spendable(run)
		var did := false
		if evolving:
			for c: Dictionary in GameData.classes:
				var cid := str(c["id"])
				if (force or not Profile.excluded(cid)) and evolve_ready(run, cid) \
						and Formulas.can_afford(budget, evolve_fee(run, cid)) and evolve(run, cid):
					did = true
					budget = run.moncoin if force else spendable(run)
		if did:
			continue
		var best := ""
		var best_cost := INF
		if upgrades:
			var lines: Array[String] = []
			lines.assign(ALWAYS_LINES)
			lines.append_array(class_lines(run))
			for line in lines:
				var c := price(run, line, 1)
				if c < best_cost:
					best_cost = c
					best = line
		if recruit:
			for c: Dictionary in GameData.classes:
				var cid := str(c["id"])
				if (force or not Profile.excluded(cid)) and can_recruit(run, cid) and unit_price(run, cid) < best_cost:
					best_cost = unit_price(run, cid)
					best = "unit:" + cid
		if best == "" or not Formulas.can_afford(budget, best_cost):
			return
		var ok := buy_unit(run, best.substr(5)) if best.begins_with("unit:") else buy_upgrade(run, best, 1)
		if not ok:
			return
