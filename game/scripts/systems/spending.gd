## Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades and Evolve (one MajiMon per class, Round 47).
class_name Spending
extends RefCounted

## Upgrade lines that are always visible.
const ALWAYS_LINES := ["mouse_attack", "hero_vitality"]


## Hard cap of every Realm Upgrade line on the run's current floor (Round 47 F; Upgrade Cap Nodes raise it, Endless
## stretches it, GDD 8.1): a row at its cap buys no more levels.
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


## Price of buying n levels of a line now (n <= 0 means none affordable).
static func price(run: RunState, line: String, n: int) -> float:
	return Formulas.upgrade_cost_bulk(base_cost(line), run.level(line), n, growth(line))


## Most levels one Max purchase may buy.
const MAX_BULK := 500


## How many levels a buy mode gives: 1, 10 or -1 (Max = as many as buy_max_share of the balance allows, at least 1:
## one click never pours the whole purse into one row; decision 13 Dec 2026 (4)); never past the cap (0 at the cap).
static func amount(run: RunState, line: String, mode: int) -> int:
	var room := maxi(0, level_cap(run) - run.level(line))
	if mode < 0:
		var budget := run.moncoin * float(GameData.P["buy_max_share"])
		return mini(room, maxi(1, Formulas.upgrade_max_affordable(base_cost(line), run.level(line), budget,
			mini(MAX_BULK, maxi(1, room)), growth(line))))
	return mini(room, mode)


## The line reached its hard cap: no more levels this run until an Upgrade Cap Node raises it (Round 47 F).
static func at_cap(run: RunState, line: String) -> bool:
	return run.level(line) >= level_cap(run)


## Buys n levels of a line if affordable; returns true on success.
static func buy_upgrade(run: RunState, line: String, n: int) -> bool:
	if n <= 0 or run.level(line) + n > level_cap(run):
		return false
	var cost := price(run, line, n)
	if not Formulas.can_afford(run.moncoin, cost):
		return false
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.upg[line] = run.level(line) + n
	if line == "hero_vitality":
		RunManager.refresh_hero_max_hp()   # the current HP grows with it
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


## MonCoin price of the class's next Evolve stage (Round 47 B): the first Evolve, then each later star; Merge Mastery
## and the Rebirth MonCoin multiplier scale it (sim.spend). It is priced at the run's start floor, so it stays the same
## all run and the Evolve bar only fills (Round 49).
static func evolve_price(run: RunState, cid: String) -> float:
	var mult := StatSystem.mult("evolve_cost_pct") * pow(float(GameData.P["rebirth_moncoin_mult"]), Profile.rebirths)
	return Formulas.evolve_cost(maxi(1, run.start_floor), int(StatSystem.add("wave_density")), int(run.evo_stars[cid]),
		float(GameData.class_by_id[cid]["price"]), mult)


## The class's Evolve node is owned and its MajiMon is on the field (base or Evolved; a later star needs the same).
static func can_evolve(run: RunState, cid: String) -> bool:
	return Profile.evolve_unlocked(cid) and (int(run.base[cid]) > 0 or int(run.evo_stars[cid]) > 0)


## Evolves a class's MajiMon for MonCoin: the base form becomes the Evolved form, or an Evolved one gains a star; Twin
## Evolution may give 2 stars. Returns success.
static func evolve(run: RunState, cid: String) -> bool:
	if not can_evolve(run, cid):
		return false
	var fee := evolve_price(run, cid)
	if not Formulas.can_afford(run.moncoin, fee):
		return false
	var P := GameData.P
	run.moncoin = maxf(0.0, run.moncoin - fee)
	var twin := Profile.has_rb("rb_twin_evolution") and RNG.twin_rng.randf() < float(P["twin_evolution_chance"])
	var stars := 2 if twin else 1
	run.base[cid] = 0
	run.evo_stars[cid] = int(run.evo_stars[cid]) + stars
	EventBus.class_evolved.emit(cid, stars)
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance).
static func spendable(run: RunState) -> float:
	run.fusion_bank = clampf(run.fusion_bank, 0.0, run.moncoin)
	return run.moncoin - run.fusion_bank


## Cheapest next purchase of the run (an upgrade level or an Evolve stage; INF when none): the no-purchase hint uses it.
static func cheapest_price(run: RunState) -> float:
	var best := INF
	var lines: Array[String] = []
	lines.assign(ALWAYS_LINES)
	lines.append_array(class_lines(run))
	for line in lines:
		if not at_cap(run, line):
			best = minf(best, price(run, line, 1))
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if can_evolve(run, cid):
			best = minf(best, evolve_price(run, cid))
	return best


## Auto-spend (GDD 5.4, same order as sim.spend): the cheapest affordable candidate (Evolve weighed by
## evolve_spend_weight: it saves for it), Fusion last. It has no other limit (decision 10 Dec 2026 (6)).
## Upgrades need Auto-Upgrade; Evolve needs Auto-Upgrade and Auto-Evolve (Rebirth) and skips Excluded Classes; the
## Fusion Reserve bank is left for fees. Auto-Fusion Favorite fuses favourites last. force = buy everything as the sim
## does (tests): no reserve, no exclusions, every recipe fused.
static func auto_spend(run: RunState, force := false) -> void:
	force = force or RunManager.force_spend
	var upgrades := force or (StatSystem.flag("auto_upgrade") and bool(Profile.automation["upgrades"]))
	var evolving := force or (upgrades and Profile.has_rb("rb_auto_evolve"))
	if upgrades or evolving:
		_buy_loop(run, force, upgrades, evolving)
	if force:
		FusionTable.auto_fuse(run, false)
	elif Profile.has_rb("rb_auto_fusion") and bool(Profile.automation["fusion"]):
		FusionTable.auto_fuse(run, true)


## Step 2 of the auto-spend: the cheapest open candidate (Evolve weighed by evolve_spend_weight), until the chosen one is
## not affordable (it then saves for it).
static func _buy_loop(run: RunState, force: bool, upgrades: bool, evolving: bool) -> void:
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
			var lines: Array[String] = []
			lines.assign(ALWAYS_LINES)
			lines.append_array(class_lines(run))
			for line in lines:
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
		if best == "" or not Formulas.can_afford(budget, best_cost):
			return
		var ok := evolve(run, best.substr(4)) if best.begins_with("evo:") else buy_upgrade(run, best, 1)
		if not ok:
			return
		if best.begins_with("evo:"):
			evo_cost[best.substr(4)] = evolve_price(run, best.substr(4))
