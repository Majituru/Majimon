## Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Evolve and Fusion (one MajiMon per class,
## Round 47; Evolve and a Fusion recipe are one purchase each, Round 56 E).
class_name Spending
extends RefCounted

## Upgrade lines that are always visible.
const ALWAYS_LINES := ["mouse_attack", "hero_vitality"]


## Hard cap of every Realm Upgrade line on the run's current floor (Round 47 F; Upgrade Cap Nodes raise it, Endless
## stretches it, GDD 8.1): a row at its cap buys no more levels.
static func level_cap(run: RunState) -> int:
	return Formulas.upgrade_cap(StatSystem.add("upgrade_cap"), Profile.rebirths) + Formulas.endless_cap_bonus(run.floor_num)


## A level count no row reaches: the cap of a Fusion Power row (it has none).
const NO_CAP := 1 << 30


## Cap of one row (Round 56 E): an Evolved class's Power row goes evolve_cap_bonus past the common cap (the row keeps
## its base levels and grows on); a Fusion Power row "fp:<recipe>" has no cap.
static func line_cap(run: RunState, line: String) -> int:
	if line.begins_with("fp:"):
		return NO_CAP
	if line.begins_with("cp:") and run.is_evolved(line.trim_prefix("cp:")):
		return level_cap(run) + int(GameData.P["evolve_cap_bonus"])
	return level_cap(run)


## Price multiplier of run-priced purchases (Evolve, Fusion): the Rebirth MonCoin multiplier.
static func rebirth_mult() -> float:
	return pow(float(GameData.P["rebirth_moncoin_mult"]), Profile.rebirths)


## Fusion Power rows of the recipes bought this run, in purchase order.
static func fusion_lines(run: RunState) -> Array[String]:
	var out: Array[String] = []
	for fid: String in run.fusions:
		out.append("fp:" + fid)
	return out


## Every row auto-buy and the no-purchase hint look at: the two hero rows, the class rows, then the Fusion Power rows.
static func all_lines(run: RunState) -> Array[String]:
	var out: Array[String] = []
	out.assign(ALWAYS_LINES)
	out.append_array(class_lines(run))
	out.append_array(fusion_lines(run))
	return out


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


## Base price of an upgrade line; a MajiMon Power row costs base x its class's price x Trainer (user bug list #4).
static func base_cost(line: String) -> float:
	if line.begins_with("cp:"):
		return float(line_data(line)["base_cost"]) * float(GameData.class_by_id[line.trim_prefix("cp:")]["price"]) \
			* StatSystem.mult("power_cost_pct")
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


## Price of buying n levels of a line now (n <= 0 means none affordable). A Fusion Power row is priced from the run's
## start floor (Formulas.fusion_power_cost), like Evolve.
static func price(run: RunState, line: String, n: int) -> float:
	if line.begins_with("fp:"):
		var total := 0.0
		var density := int(StatSystem.add("wave_density"))
		for i in n:
			total += Formulas.fusion_power_cost(maxi(1, run.start_floor), density, run.level(line) + i, rebirth_mult())
		return total
	return Formulas.upgrade_cost_bulk(base_cost(line), run.level(line), n, growth(line))


## Most levels one Max purchase may buy.
const MAX_BULK := 500


## How many levels a buy mode gives: 1, 10 or -1 (Max = as many as buy_max_share of the balance allows, at least 1:
## one click never pours the whole purse into one row; decision 13 Dec 2026 (4)); never past the cap (0 at the cap).
static func amount(run: RunState, line: String, mode: int) -> int:
	var room := maxi(0, line_cap(run, line) - run.level(line))
	if mode < 0:
		var budget := run.moncoin * float(GameData.P["buy_max_share"])
		if line.begins_with("fp:"):
			var n := 0
			while n < MAX_BULK and price(run, line, n + 1) <= budget:
				n += 1
			return maxi(1, n)
		return mini(room, maxi(1, Formulas.upgrade_max_affordable(base_cost(line), run.level(line), budget,
			mini(MAX_BULK, maxi(1, room)), growth(line))))
	return mini(room, mode)


## The line reached its hard cap: no more levels this run until an Upgrade Cap Node raises it (Round 47 F).
static func at_cap(run: RunState, line: String) -> bool:
	return run.level(line) >= line_cap(run, line)


## Buys n levels of a line if affordable; returns true on success.
static func buy_upgrade(run: RunState, line: String, n: int) -> bool:
	if n <= 0 or run.level(line) + n > line_cap(run, line):
		return false
	var cost := price(run, line, n)
	if not Formulas.can_afford(run.moncoin, cost):
		return false
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.upg[line] = run.level(line) + n
	if line == "hero_vitality":
		RunManager.refresh_hero_max_hp()   # the current HP grows with it
	elif line.begins_with("cp:") or line.begins_with("pas:") or line.begins_with("sk:") or line.begins_with("fp:"):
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


## MonCoin price of the class's Evolve (Round 56 E: one purchase, no later stages); Merge Mastery and the Rebirth MonCoin
## multiplier scale it (sim.spend). It is priced at the run's start floor, so it stays the same all run and the Evolve
## bar only fills (Round 49).
static func evolve_price(run: RunState, cid: String) -> float:
	return Formulas.evolve_cost(maxi(1, run.start_floor), int(StatSystem.add("wave_density")),
		float(GameData.class_by_id[cid]["price"]), StatSystem.mult("evolve_cost_pct") * rebirth_mult())


## The class's Evolve node is owned and its MajiMon is still in its base form on the field.
static func can_evolve(run: RunState, cid: String) -> bool:
	return Profile.evolve_unlocked(cid) and int(run.base[cid]) > 0 and not run.is_evolved(cid)


## Evolves a class's MajiMon for MonCoin (Round 56 E: once): the base form becomes the Evolved form and its Power row
## carries on from the same level; Twin Evolution may add twin_evolution_levels free levels. Returns success.
static func evolve(run: RunState, cid: String) -> bool:
	if not can_evolve(run, cid):
		return false
	var fee := evolve_price(run, cid)
	if not Formulas.can_afford(run.moncoin, fee):
		return false
	var P := GameData.P
	run.moncoin = maxf(0.0, run.moncoin - fee)
	var twin := Profile.has_rb("rb_twin_evolution") and RNG.twin_rng.randf() < float(P["twin_evolution_chance"])
	var bonus := int(P["twin_evolution_levels"]) if twin else 0
	run.base[cid] = 0
	run.evolved[cid] = 1
	run.evo_base[cid] = run.level("cp:" + cid)
	if bonus > 0:
		run.upg["cp:" + cid] = run.level("cp:" + cid) + bonus
	EventBus.class_evolved.emit(cid, bonus)
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance).
static func spendable(run: RunState) -> float:
	run.fusion_bank = clampf(run.fusion_bank, 0.0, run.moncoin)
	return run.moncoin - run.fusion_bank


## Cheapest next purchase of the run (an upgrade level, an Evolve or a Fusion recipe; INF when none): the no-purchase
## hint uses it.
static func cheapest_price(run: RunState) -> float:
	var best := INF
	if FusionTable.auto_choice(run) != "":
		best = FusionTable.fee(run)
	for line in all_lines(run):
		if not at_cap(run, line):
			best = minf(best, price(run, line, 1))
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if can_evolve(run, cid):
			best = minf(best, evolve_price(run, cid))
	return best


## Auto-spend (GDD 5.4, same order as sim.spend): the cheapest affordable candidate; Evolve and a new Fusion recipe are
## weighed by evolve_spend_weight (it saves for them). It has no other limit (decision 10 Dec 2026 (6)).
## Upgrades (Fusion Power rows too) need Auto-Upgrade; Evolve needs Auto-Upgrade and Auto-Evolve (Rebirth) and skips
## Excluded Classes; a new recipe needs Auto-Fusion Favorite and is taken from the favourites; the Fusion Reserve bank is
## left for recipes. force = buy everything as the sim does (tests): no reserve, no exclusions, every recipe.
static func auto_spend(run: RunState, force := false) -> void:
	force = force or RunManager.force_spend
	var upgrades := force or (StatSystem.flag("auto_upgrade") and bool(Profile.automation["upgrades"]))
	var evolving := force or (upgrades and Profile.has_rb("rb_auto_evolve"))
	var fusing := FusionTable.unlocked() and (force or (Profile.has_rb("rb_auto_fusion") and bool(Profile.automation["fusion"])))
	if upgrades or evolving or fusing:
		_buy_loop(run, force, upgrades, evolving, fusing)


## The auto-spend loop: the cheapest open candidate (Evolve and a new Fusion recipe weighed by evolve_spend_weight), until
## the chosen one is not affordable (it then saves for it).
static func _buy_loop(run: RunState, force: bool, upgrades: bool, evolving: bool, fusing: bool) -> void:
	var weight := float(GameData.P["evolve_spend_weight"])
	var evo_cost := {}   # class -> Evolve price; it changes only when that class evolves
	if evolving:
		for c: Dictionary in GameData.classes:
			var cid := str(c["id"])
			if (force or not Profile.excluded(cid)) and can_evolve(run, cid):
				evo_cost[cid] = evolve_price(run, cid)
	var guard := 0
	while guard < 2000:
		guard += 1
		var budget := run.moncoin if force else spendable(run)
		var best := ""
		var best_cost := INF
		var best_key := INF
		if upgrades:
			for line in all_lines(run):
				if at_cap(run, line):
					continue
				var c := price(run, line, 1)
				if c < best_key:
					best_key = c
					best_cost = c
					best = line
		for cid: String in evo_cost:
			var e := float(evo_cost[cid])
			if e * weight < best_key:
				best_key = e * weight
				best_cost = e
				best = "evo:" + cid
		if fusing:
			var fid := FusionTable.auto_choice(run, not force)
			if fid != "":
				var fc := FusionTable.fee(run)
				if fc * weight < best_key:
					best_key = fc * weight
					best_cost = fc
					best = "fus:" + fid
		if best.begins_with("fus:"):
			budget = run.moncoin   # a recipe may use the Fusion Reserve
		if best == "" or not Formulas.can_afford(budget, best_cost):
			return
		var ok := false
		if best.begins_with("evo:"):
			ok = evolve(run, best.substr(4))
			evo_cost.erase(best.substr(4))   # Evolve is bought once
		elif best.begins_with("fus:"):
			ok = FusionTable.fuse(run, best.substr(4))
		else:
			ok = buy_upgrade(run, best, 1)
		if not ok:
			return
