## Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json.
class_name Formulas
extends RefCounted


## Params dictionary from GameData (loads it if needed).
static func _p() -> Dictionary:
	return GameData.P


## Enemy floor after the Eternal Ascension shift: never pulled below endless_enemy_floor_min; lower floors are unchanged.
static func enemy_floor(F: int, asc: int) -> int:
	var P := _p()
	var m: int = P["endless_enemy_floor_min"]
	if F > m:
		return maxi(m, F - int(P["endless_asc_floors"]) * asc)
	return F


## Front-row enemy HP on floor F.
static func hp(F: int, asc: int = 0) -> float:
	var P := _p()
	return float(P["hp_base"]) * pow(float(P["hp_growth"]), enemy_floor(F, asc) - 1)


## Price rounding (integer rule): nearest whole number below coin_round_below (half up, at least 1).
static func round_coin(x: float) -> float:
	if x < float(_p()["coin_round_below"]):
		return maxf(1.0, floorf(x + 0.5))
	return x


## Pools such as HP and Stamina are whole numbers: nearest integer (half up, at least 1).
static func round_stat(x: float) -> float:
	return maxf(1.0, floorf(x + 0.5))


## Weighted rounding for hits and coin drops: floor(x), plus 1 with the fractional part as chance (roll in [0,1)).
static func roll_int(x: float, roll: float) -> int:
	if x <= 0.0:
		return 0
	var base := floorf(x)
	var n := base + (1.0 if roll < x - base else 0.0)
	return int(maxf(1.0, n))


## Whole-number HP of one enemy: round(HP(F) x role multiplier).
static func enemy_hp(F: int, asc: int, role_mult: float) -> float:
	return round_stat(hp(F, asc) * role_mult)


## Hero Max HP = round((hero_base_hp + flat adds) x V(L) x percent multiplier).
static func hero_max_hp(hp_add: float, vitality_level: int, hp_mult: float) -> float:
	return round_stat((float(_p()["hero_base_hp"]) + hp_add) * V(vitality_level) * hp_mult)


## Per-floor difficulty (decision 13 Dec 2026 (4)): region counter that is a whole number mid-region (F5.5 = 0,
## F15.5 = 1 ...); above F200 (Endless) it stays at the middle of region 20.
static func region_pos(F: int) -> float:
	var P := _p()
	var every := float(P["boss_every"])
	var f := minf(float(F), float(P["act2_last_floor"]) - (every - 1.0) / 2.0)
	return (f - 1.0 - (every - 1.0) / 2.0) / every


## The Mouse's built-in area on floor F (decision 13 Dec 2026 (6)): mouse_area_per_region per region past
## mouse_area_from_pos, at most mouse_area_max; the Mouse area multiplier is x(1 + this), above 0 the strike hits an area.
static func mouse_floor_area(F: int) -> float:
	var P := _p()
	return minf(float(P["mouse_area_max"]), maxf(0.0, float(P["mouse_area_per_region"]) * (region_pos(F) - float(P["mouse_area_from_pos"]))))


## Mean horde members per floor slot (continuous): 1 + horde_per_region x region_pos, at least 1, at most horde_max.
static func horde_members(F: int) -> float:
	var P := _p()
	return minf(float(P["horde_max"]), maxf(1.0, 1.0 + float(P["horde_per_region"]) * region_pos(F)))


## Horde (GDD 2.3): pack size of floor slot i. The mean is horde_members(F); its fraction spreads over the slots
## (slot i rounds up with offset ((37 i) mod 100) / 100), so every floor has a few more monsters than the last.
## A pack has the damage and coin of one monster and pack_hp_mult times its HP; its members carry equal shares.
static func horde_size(F: int, i: int = 0) -> int:
	return int(minf(float(_p()["horde_max"]), floorf(horde_members(F) + float((37 * i) % 100) / 100.0)))


## Non-cycling region number 1..20 (Endless stays at 20); drives Stamina drain and the element advantage.
static func region_number(F: int) -> int:
	var P := _p()
	var per: int = P["boss_every"]
	@warning_ignore("integer_division")
	return mini((F - 1) / per + 1, int(P["act2_last_floor"]) / per)


## Base Stamina drain per second on floor F (decision 13 Dec 2026 (4), grows every floor): the larger of the linear part
## base + per_floor x (F - 1) and the exponential part r2 x growth^(region_pos - 1) (from mid region 2 on); flat above F200.
static func stamina_drain(F: int) -> float:
	var P := _p()
	var lin := float(P["stamina_drain_base"]) + float(P["stamina_drain_per_floor"]) * (minf(float(F), float(P["act2_last_floor"])) - 1.0)
	var x := region_pos(F)
	var expo := float(P["stamina_drain_r2"]) * pow(float(P["stamina_drain_growth"]), x - 1.0) if x >= 1.0 else 0.0
	return maxf(lin, expo) * stamina_late_mult(F)


## Extra Stamina drain of late Act 1 (GDD 2.6, Round 56 C): x stamina_late_growth^((F - from) / 10) from floor
## stamina_late_from to the last floor of Act 1, then back to 1 over stamina_late_fade_floors floors.
static func stamina_late_mult(F: int) -> float:
	var P := _p()
	var from := int(P["stamina_late_from"])
	var g := float(P["stamina_late_growth"])
	var last := int(P["act1_last_floor"])
	if F <= from:
		return 1.0
	if F <= last:
		return pow(g, float(F - from) / 10.0)
	var top := pow(g, float(last - from) / 10.0)
	return maxf(1.0, pow(top, 1.0 - float(F - last) / float(P["stamina_late_fade_floors"])))


## Max Stamina steps: one per Region Boss from stamina_step_from_boss up to the Record Boss (0 in Act 1, capped).
static func stamina_steps(record_boss: int) -> int:
	var P := _p()
	var n := floori(float(record_boss - int(P["stamina_step_from_boss"])) / float(int(P["boss_every"]))) + 1
	return clampi(n, 0, int(P["stamina_step_max"]))


## Max Stamina = round((stamina_base + flat adds) x percent multiplier x stamina_step_mult^steps).
static func max_stamina(stamina_add: float, stamina_mult: float, steps: int) -> float:
	var P := _p()
	return round_stat((float(P["stamina_base"]) + stamina_add) * stamina_mult * pow(float(P["stamina_step_mult"]), steps))


## Attacker cap (MC Round 18): with n enemies hitting the hero, the first attacker_cap hit fully and the rest hit for
## attacker_extra_share; every hit is scaled by this mean multiplier.
static func crowd_hit_mult(n: int) -> float:
	var cap := float(_p()["attacker_cap"])
	if float(n) <= cap:
		return 1.0
	return (cap + float(_p()["attacker_extra_share"]) * (float(n) - cap)) / float(n)


## Armor (GDD 3.5): share of hits it cuts = A / (A + armor_k x hit / Max HP), at most cap (armor points A: 0.05 = +5;
## hit = the floor's typical hit); the harder the floor hits next to the hero's Max HP, the more gets through.
static func armor_reduction(pts: float, max_hp: float, hit: float, cap: float) -> float:
	if pts <= 0.0:
		return 0.0
	if hit <= 0.0:
		return cap
	return minf(cap, maxf(float(_p()["armor_floor_share"]) * pts,   # floor: MC Round 5
		pts / (pts + float(_p()["armor_k"]) * hit / maxf(1.0, max_hp))))


## Stamina drain multiplier from Nodes, never below stamina_drain_min_mult.
static func stamina_drain_mult(pct_mult: float) -> float:
	return maxf(float(_p()["stamina_drain_min_mult"]), pct_mult)


## Regions entered in this run after its first one (0 in the run's first region).
static func run_region(F: int, S: int) -> int:
	var per: int = _p()["boss_every"]
	@warning_ignore("integer_division")
	return maxi(0, (F - 1) / per - (S - 1) / per)


## Region-start ramp (GDD 2.4, decision 13 Dec 2026): a run that starts at a region's first floor above F1 meets lighter
## first start_ramp_floors floors, factor 1 - cut x (n - k) / n (k = F - S; 1 afterwards). Enemy HP and damage use
## start_ramp_cut, Stamina drain start_ramp_drain_cut.
static func start_ramp(F: int, S: int, cut: float) -> float:
	var P := _p()
	var k := F - S
	var n := int(P["start_ramp_floors"])
	if S <= 1 or (S - 1) % int(P["boss_every"]) != 0 or k < 0 or k >= n:
		return 1.0
	return 1.0 - cut * float(n - k) / float(n)


## Boss calm opening (GDD 3.4, Round 56 B): for this many seconds of a boss fight the Boss only swings; then it enters
## Rage: its kit timers and the charged attack start. boss_calm_s, minus boss_calm_step_s per region after region
## boss_calm_from_region, at least boss_calm_min_s (late bosses die fast and would never show an ability).
static func boss_calm_s(F: int) -> float:
	var P := _p()
	var over := maxi(0, region_number(F) - int(P["boss_calm_from_region"]))
	return maxf(float(P["boss_calm_min_s"]), float(P["boss_calm_s"]) - float(P["boss_calm_step_s"]) * over)


## Run Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): Stamina drain x run_fatigue for each new region of the run.
static func run_fatigue_mult(F: int, S: int) -> float:
	return pow(float(_p()["run_fatigue"]), run_region(F, S))


## Late Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): after late_fatigue_start_s of a run the drain doubles every late_fatigue_double_s.
static func late_fatigue_mult(run_seconds: float) -> float:
	var over := maxf(0.0, run_seconds - float(_p()["late_fatigue_start_s"]))
	return pow(2.0, over / float(_p()["late_fatigue_double_s"]))


## Overrun window in seconds: overrun_s in Acts 1-2, endless_overrun_s above F200 (decision 12 Dec 2026 (7)).
static func overrun_window(F: int) -> float:
	return float(_p()["endless_overrun_s"]) if F > int(_p()["act2_last_floor"]) else float(_p()["overrun_s"])


## Region element advantage (continuous per floor, decision 13 Dec 2026 (4)): bonus + step x clamp((region_pos -
## (tier - 1) / 2) / tier, 0, 3); the old step value sits in the middle of each tier-region band.
static func region_advantage(F: int) -> float:
	var P := _p()
	var tier := float(P["region_advantage_tier"])
	var steps := minf(3.0, maxf(0.0, (region_pos(F) - (tier - 1.0) / 2.0) / tier))
	return float(P["region_advantage_bonus"]) + float(P["region_advantage_step"]) * steps


## Front-row enemy damage per hit on floor F.
static func dmg(F: int, asc: int = 0) -> float:
	var P := _p()
	var a2: int = P["act2_last_floor"]
	var ef := enemy_floor(F, asc)
	if ef > a2:
		return float(P["dmg_base"]) * pow(float(P["dmg_growth"]), a2 - 1) * pow(float(P["endless_dmg_growth"]), ef - a2)
	return float(P["dmg_base"]) * pow(float(P["dmg_growth"]), ef - 1)


## Unmultiplied front-row MonCoin drop on the real floor F.
static func moncoin(F: int) -> float:
	var P := _p()
	return float(P["moncoin_base"]) * pow(float(P["moncoin_growth"]), F - 1)


## Unmultiplied front-row NodeCoin drop; overflow uses the Node Overflow growth.
static func nodecoin(F: int, overflow: bool) -> float:
	var P := _p()
	var g: float = P["nodecoin_growth_overflow"] if overflow else P["nodecoin_growth"]
	return float(P["nodecoin_base"]) * pow(g, F - 1)


## True on boss floors (every boss_every floors and the final floor).
static func is_boss_floor(F: int) -> bool:
	var P := _p()
	return F % int(P["boss_every"]) == 0 or F == int(P["endless_last_floor"])


## True on milestone boss floors.
static func is_milestone_floor(F: int) -> bool:
	var P := _p()
	return F % int(P["milestone_every"]) == 0 or F == int(P["endless_last_floor"])


## Region index 1..20; Endless floors cycle back to region 1.
static func region_index(F: int) -> int:
	var per: int = _p()["boss_every"]
	var count: int = GameData.regions.size()
	@warning_ignore("integer_division")
	return ((F - 1) / per) % count + 1


## Boss HP on floor F (milestone bosses get an extra multiplier); a boss is one body: only horde^boss_horde_share (MC Round 14).
static func boss_hp(F: int, asc: int = 0) -> float:
	var P := _p()
	var m: float = float(P["boss_hp_mult"]) * (float(P["milestone_boss_hp_mult"]) if is_milestone_floor(F) else 1.0) * boss_hp_region(F)
	return round_stat(hp(F, asc) * m * boss_act2_mult(F) * pow(horde_hp_mult(F), float(P["boss_horde_share"])))


## HP factor of an Act 1 Region Boss by region (GDD 3.4, Round 56 C): boss_hp_act1[region - 1] up to the last floor
## of Act 1; 1 in Act 2 and Endless.
static func boss_hp_region(F: int) -> float:
	var P := _p()
	if F > int(P["act1_last_floor"]):
		return 1.0
	var table: Array = P["boss_hp_act1"]
	return float(table[clampi((F - 1) / int(P["boss_every"]) + 1, 1, table.size()) - 1])


## Price slot of an element class (GDD 6.6, Round 56 D): its place in the order the classes were unlocked (0 = first);
## the next free slot for a class that is still locked. Capped at the last slot of the price tables.
static func class_slot(order: Array, cid: String) -> int:
	var k := order.find(cid)
	if k < 0:
		k = order.size()
	return mini(k, (_p()["slot_passive_nc"] as Array).size() - 1)


## NodeCoin price of a slot-priced node (GDD 6.6, Round 56 D). kind: "unlock" (the NodeCoin fee next to its 1
## MutateCoin), "passive", "affinity" (L = level) or "evo_start"; slot from class_slot.
static func node_slot_cost(kind: String, slot: int, L: int = 1) -> float:
	var row: Variant = (_p()["slot_%s_nc" % kind] as Array)[slot]
	return float((row as Array)[L - 1]) if kind == "affinity" else float(row)


## Horde HP multiplier (Balance v5, GDD 2.3): max(1, mean members x horde_member_hp), continuous per floor; bosses
## use it to the power boss_horde_share (MC Round 14). Coins do not change (a pack splits its slot's coin among its members).
static func horde_hp_mult(F: int) -> float:
	return maxf(1.0, horde_members(F) * float(_p()["horde_member_hp"]))


## Act 2 step (continuous, decision 13 Dec 2026 (4)): 0 up to F100, then 0.1 a floor (F110 = 1, F200 = 10; the old
## whole step on Boss floors), at most boss_act2_steps_max.
static func act2_steps(F: int) -> float:
	var P := _p()
	return minf(float(P["boss_act2_steps_max"]), maxf(0.0, float(F - int(P["act1_last_floor"])) / float(P["boss_every"])))


## Threat ramp of normal monsters (GDD 2.3, Round 56 C): 1 up to threat_from_floor, linear to `top` over
## threat_span_floors floors, constant after.
static func threat(F: int, top: float) -> float:
	var P := _p()
	var k := clampf(float(F - int(P["threat_from_floor"])) / float(P["threat_span_floors"]), 0.0, 1.0)
	return 1.0 + (top - 1.0) * k


## HP factor of the floor stream's monsters (threat ramp; not the Boss).
static func threat_hp(F: int) -> float:
	return threat(F, float(_p()["threat_hp_mult"]))


## Damage factor of the floor stream's monsters (threat ramp; not the Boss).
static func threat_dmg(F: int) -> float:
	return threat(F, float(_p()["threat_dmg_mult"]))


## HP multiplier of a floor pack: the horde multiplier x act2_wave_growth^act2_steps(F) x threat_hp(F) (bosses:
## boss_act2_mult, no threat ramp).
static func pack_hp_mult(F: int) -> float:
	return horde_hp_mult(F) * pow(float(_p()["act2_wave_growth"]), act2_steps(F)) * threat_hp(F)


## Elemental Ward (Balance v5, GDD 3.1): Act 2 monsters cut the damage of Majimon that are not Fusions by
## act2_steps(F) x act2_ward_per_region (at most act2_ward_max); Fusions and the Mouse hit in full. 1 in Act 1.
static func act2_ward(F: int) -> float:
	var P := _p()
	return 1.0 - minf(float(P["act2_ward_max"]), float(P["act2_ward_per_region"]) * act2_steps(F))


## Act 2 Boss HP multiplier (GDD 7.1): boss_act2_growth^act2_steps(F) (F110 = 1 step ... F200 = 10; flat in Endless).
static func boss_act2_mult(F: int) -> float:
	return pow(float(_p()["boss_act2_growth"]), act2_steps(F))


## Enemy damage multiplier after `rebirths` Rebirths (GDD 7.1); enemy HP does not change.
static func rebirth_enemy_dmg_mult(rebirths: int) -> float:
	return pow(float(_p()["rebirth_enemy_dmg_mult"]), maxi(0, rebirths))


## Boss coin multiplier on floor F.
static func boss_coin_mult(F: int) -> float:
	var P := _p()
	return float(P["boss_coin_mult"]) * (float(P["milestone_boss_coin_mult"]) if is_milestone_floor(F) else 1.0)


## Upgrade damage curve M(L) with a continuous exponent.
static func M(L: int) -> float:
	var P := _p()
	return (1.0 + float(P["upg_dmg_linear"]) * L) * pow(float(P["upg_dmg_step"]), L / 10.0)


## Hero Vitality curve V(L).
static func V(L: int) -> float:
	var P := _p()
	return (1.0 + float(P["upg_hp_linear"]) * L) * pow(float(P["upg_hp_step"]), L / 10.0)


## Passive upgrade curve P(L).
static func passive_mult(L: int) -> float:
	return 1.0 + float(_p()["upg_passive_linear"]) * L


## Price of the next Realm Upgrade level (L = current level). The cap is hard (Round 47 F): Spending stops a row at it.
## growth > 0 is the line's own price growth (Skill Mastery); otherwise upgrade_cost_growth.
static func upgrade_cost(base_cost: float, L: int, growth: float = 0.0) -> float:
	var g := growth if growth > 0.0 else float(_p()["upgrade_cost_growth"])
	return round_coin(base_cost * pow(g, L))


## Skill Mastery curve (GDD 5.4.1): a class's skill damage x (1 + skill_mastery_bonus x L).
static func skill_mastery_mult(L: int) -> float:
	return 1.0 + float(_p()["skill_mastery_bonus"]) * L


## The Merchant comes at the end of this floor when it is fought (F5, F15, ...; GDD 5.4.1).
static func shop_floor(F: int) -> bool:
	var P := _p()
	return F % int(P["shop_every_floors"]) == int(P["shop_floor_offset"])


## Merchant price scale on floor F (decision 13 Dec 2026 (6)): shop_price_floors floors less shop_price_floors_step per
## region past the first, at least shop_price_floors_min; the offer's unit is multiplied by it (1 on F5).
static func shop_price_scale(F: int) -> float:
	var P := _p()
	var floors := maxf(float(P["shop_price_floors_min"]),
		float(P["shop_price_floors"]) - float(P["shop_price_floors_step"]) * maxf(0.0, region_pos(F)))
	return floors / float(P["shop_price_floors"])


## Price of a Merchant ware: unit = the whole MonCoin income of the offer's floor, price = the ware's factor,
## count = how many of this ware the run already holds.
static func ware_price(unit: float, price: float, count: int) -> float:
	var P := _p()
	return round_coin(unit * float(P["shop_price_floors"]) * price * pow(float(P["shop_price_growth"]), count))


## Price of n consecutive Realm Upgrade levels starting at L (sum of the rounded level prices).
static func upgrade_cost_bulk(base_cost: float, L: int, n: int, growth: float = 0.0) -> float:
	var total := 0.0
	for i in n:
		total += upgrade_cost(base_cost, L + i, growth)
	return total


## Largest n such that n levels from L are affordable (capped by max_n).
static func upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int, growth: float = 0.0) -> int:
	var n := 0
	var total := 0.0
	while n < max_n:
		total += upgrade_cost(base_cost, L + n, growth)
		if not can_afford(balance, total):
			break
		n += 1
	return n


## A MajiMon Power row's own price growth (user bug list #4): upgrade_cost_growth x price_step^class_power_growth_share.
static func class_power_growth(step: float) -> float:
	return float(_p()["upgrade_cost_growth"]) * pow(step, float(_p()["class_power_growth_share"]))


## Auto-Strike strikes per second (GDD 3.7): step x (1 + Node level) x Attack Speed, capped at auto_strike_max_mult
## times a normal player's click rate; 0 without the Node.
static func auto_strike_rate(level: int, speed_all: float = 1.0) -> float:
	if level <= 0:
		return 0.0
	return minf(float(GameData.P["mouse_normal_cps"]) * float(GameData.P["auto_strike_max_mult"]),
		float(GameData.P["auto_strike_step"]) * (1 + level) * speed_all)


## Expected Mouse strikes per second (sim and bot): the player clicks by hand until Auto-Strike is faster.
static func mouse_rate(level: int, speed_all: float = 1.0) -> float:
	return maxf(float(GameData.P["mouse_normal_cps"]) * float(GameData.P["manual_click_efficiency"]), auto_strike_rate(level, speed_all))


## Unit equivalent of a class's single MajiMon (Round 47 A): 1 + cp_unit_coef x Power level^cp_unit_exp (1 at level 0).
static func class_units(L: int) -> float:
	var P := _p()
	return 1.0 + float(P["cp_unit_coef"]) * pow(float(maxi(0, L)), float(P["cp_unit_exp"]))


## Multiplier of an Evolved row (GDD 4.3, Round 56 E): x evolve_row_growth per 10 levels of the TOTAL Power level.
static func evolve_row_mult(L: int) -> float:
	return pow(float(_p()["evolve_row_growth"]), maxi(0, L) / 10.0)


## Unit equivalent of an Evolved form (GDD 4.3, Round 56 E): Evolve is one purchase, no stars. A function of the total
## level alone (it does not matter when the class evolved): class_units(L) x evolve_power_mult x evolve_row_mult(L).
static func evolved_units(L: int) -> float:
	return class_units(L) * float(_p()["evolve_power_mult"]) * evolve_row_mult(L)


## Multiplier of a Fusion Power row "fp:<recipe>" (GDD 4.5, Round 56 E): 1 + fp_unit_coef x L^fp_unit_exp.
static func fusion_units(L: int) -> float:
	var P := _p()
	return 1.0 + float(P["fp_unit_coef"]) * pow(float(maxi(0, L)), float(P["fp_unit_exp"]))


## MonCoin price of Evolve (GDD 4.3, Round 56 E: one purchase, no later stages): evolve_cost_floors floors' income of
## floor F x the class's price x cost_mult (Rebirth MonCoin multiplier, Merge Mastery).
static func evolve_cost(F: int, density: int, price: float = 1.0, cost_mult: float = 1.0) -> float:
	return round_coin(head_start_moncoin(F, density, float(_p()["evolve_cost_floors"])) * price * cost_mult)


## MonCoin price of a Fusion recipe (GDD 4.5, Round 56 E: one purchase per recipe): fusion_cost_floors floors' income.
static func fusion_cost(F: int, density: int, cost_mult: float = 1.0) -> float:
	return round_coin(head_start_moncoin(F, density, float(_p()["fusion_cost_floors"])) * cost_mult)


## Price of level L + 1 of a Fusion Power row (GDD 4.5, Round 56 E): fp_cost_floors floors' income x fp_cost_growth^L
## x cost_mult. The row has no cap: it is where MonCoin goes in Act 2.
static func fusion_power_cost(F: int, density: int, L: int, cost_mult: float = 1.0) -> float:
	var P := _p()
	return round_coin(head_start_moncoin(F, density, float(P["fp_cost_floors"])) * pow(float(P["fp_cost_growth"]), L) * cost_mult)


## Enemy slots of a floor (GDD 2.3: no waves, a floor is one stream): floor_slots + density_slots per Crowd Density level.
static func floor_slots(density: int) -> int:
	var P := _p()
	return int(P["floor_slots"]) + int(P["density_slots"]) * density


## Front-equivalent coin units of the first `count` slots of floor F (all slots when -1).
static func floor_coin_units(density: int, F: int, count: int = -1) -> float:
	var P := _p()
	var tot := 0.0
	var n := floor_slots(density) if count < 0 else mini(count, floor_slots(density))
	for i in n:
		var role := slot_role(i, F)
		var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
		tot += float(GameData.roles[role]["coin"]) * cnt
	return tot


## Enemy role of slot i on floor F: WAVE_PATTERN[3i mod 10] (locked roles fall back to front).
static func slot_role(i: int, F: int) -> String:
	var pat: Array = GameData.wave_pattern
	var role: String = pat[(3 * i) % pat.size()]
	if F < int(GameData.role_unlock_floor[role]):
		role = "front"
	return role


## Spawn distance of floor F's map (GDD 2.3): small maps first, base + step per region, capped.
static func map_spawn_distance(F: int) -> float:
	var P := _p()
	return minf(float(P["map_spawn_max_px"]), float(P["map_spawn_base_px"]) + float(P["map_spawn_step_px"]) * (region_number(F) - 1))


## Capacity of floor F's map (GDD 2.3): at most this many packs on the field at once; the rest wait at the gate. Per floor:
## round(map_cap_base + map_cap_step x region_pos), at least map_cap_base, at most map_cap_max.
static func map_cap(F: int) -> int:
	var P := _p()
	var base := float(P["map_cap_base"])
	return int(minf(float(P["map_cap_max"]), maxf(base, floorf(base + float(P["map_cap_step"]) * region_pos(F) + 0.5))))


## Speed multiplier of floor F's map (GDD 2.3): creatures cross every map in the same time (spawn distance / base).
static func map_speed_mult(F: int) -> float:
	return map_spawn_distance(F) / float(_p()["map_spawn_base_px"])


## Groups of floor F (decision 13 Dec 2026 (4)): floor_groups on F1, rising evenly to floor_groups_dense on the first floor
## of region dense_from_region (rounded); Endless (above F200) floor_groups (decision 12 Dec 2026 (7)).
static func floor_groups(F: int) -> int:
	var P := _p()
	if F > int(P["act2_last_floor"]):
		return int(P["floor_groups"])
	var span := float(P["boss_every"]) * (float(P["dense_from_region"]) - 1.0)
	var x := minf(1.0, maxf(0.0, float(F - 1) / span))
	return int(floorf(float(P["floor_groups"]) + (float(P["floor_groups_dense"]) - float(P["floor_groups"])) * x + 0.5))


## Crowd stream (GDD 2.3): slots of one group, ceil(slots / floor_groups(F)), small on the first floors (group_first + F - 1).
static func group_size(F: int, n_slots: int) -> int:
	var P := _p()
	var groups := floor_groups(F)
	@warning_ignore("integer_division")
	var g := (n_slots + groups - 1) / groups
	return maxi(1, mini(g, int(P["group_first"]) + F - 1))


## Mean seconds from the floor's start to slot i's spawn (GDD 2.3, Round 47: random spawns, no groups): group k's
## window starts at k * group_every_s and its slots spread evenly over it (slot j in the middle of its share).
## CombatSim.add_floor moves every body a random spawn_jitter share of that spacing around the mean.
static func slot_spawn_s(i: int, F: int, n_slots: int) -> float:
	var P := _p()
	var g := group_size(F, n_slots)
	@warning_ignore("integer_division")
	var t0 := float(i / g) * float(P["group_every_s"])
	return t0 + (float(i % g) + 0.5) * float(P["group_every_s"]) / float(g)


## Seconds between two slots' mean spawns on floor F (GDD 2.3): a group window shared by its slots.
static func slot_spacing_s(F: int, n_slots: int) -> float:
	return float(_p()["group_every_s"]) / float(group_size(F, n_slots))


## Head Start (GDD 6): base MonCoin a run starts with, `floors` floors' income of its start floor F (before multipliers).
static func head_start_moncoin(F: int, density: int, floors: float) -> float:
	return moncoin(F) * floor_coin_units(density, F) * floors


## Share of damage, Max HP and Max Stamina from Resolve stacks (GDD 2.4): the first resolve_late_from stacks give
## resolve_per_stack each, every later one resolve_late_per_stack (MC Round 29: past the 3rd loss each try grows more).
static func resolve_bonus(stacks: int) -> float:
	var P := _p()
	var first := mini(stacks, int(P["resolve_late_from"]))
	return float(P["resolve_per_stack"]) * first + float(P["resolve_late_per_stack"]) * maxi(0, stacks - first)


## Resolve stacks after a run (GDD 2.4): 0 when the run killed a new Region Boss; +1 (at most resolve_max) when it
## was lost (death, exhaustion); unchanged after a Retreat, a gate, the Crown or the floor cap.
static func resolve_after_run(resolve: int, new_boss: bool, lost: bool) -> int:
	if new_boss:   # halved, rounded down (user decision 13 Dec 2026 (14); was 0)
		@warning_ignore("integer_division")
		return resolve / 2
	if lost:
		return mini(int(_p()["resolve_max"]), resolve + 1)
	return resolve


## Highest start floor (GDD 2.4): the first floor of the highest region whose boss fell this cycle (Record Boss F100 ->
## F91); 1 when no region is finished. A region opens as a start only once it is finished.
static func top_start_floor(record_boss: int) -> int:
	var every := int(_p()["boss_every"])
	@warning_ignore("integer_division")
	return maxi(1, (record_boss / every) * every + 1)


## Enemy slots of a Cruise floor with Trail Memory (round half up, at least 1).
static func trail_count(slots: int, trail_thin: float) -> int:
	var thin := clampf(trail_thin, 0.0, float(_p()["trail_thin_cap"]))
	return maxi(1, int(floor(slots * (1.0 - thin) + 0.5 + 1e-9)))


## Slots of a boss floor's stream before the boss: boss_floor_stream of them (at least 1); other floors unchanged (MC Round 10).
static func boss_floor_count(F: int, count: int) -> int:
	if not is_boss_floor(F):
		return count
	return maxi(1, int(floor(count * float(_p()["boss_floor_stream"]) + 0.5 + 1e-9)))


## Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor.
static func trail_coin_scale(density: int, F: int, count: int) -> float:
	if count >= floor_slots(density):
		return 1.0
	return floor_coin_units(density, F) / floor_coin_units(density, F, count)


## Purchase check with a relative epsilon; never compare floats with ==.
static func can_afford(balance: float, price: float) -> bool:
	return balance >= price * (1.0 - 1e-9)


## Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped.
static func crit_factor(chance: float, cdmg: float) -> float:
	var c := clampf(chance, 0.0, float(_p()["crit_chance_cap"]))
	return 1.0 + c * (cdmg - 1.0)


## Realm Upgrade soft cap (levels above it cost more) from the upgrade_cap stat bonus and rebirth count.
static func upgrade_cap(upgrade_cap_add: float, rebirths: int) -> int:
	var P := _p()
	return int(float(P["upgrade_cap_base"]) + upgrade_cap_add + int(P["upgrade_cap_per_rebirth"]) * rebirths)


## Remembered Path (GDD 7.3): highest boss floor counted as killed after Rebirth number `rebirths`
## (the gate just cleared minus remembered_path_below_gate).
static func remembered_path_floor(rebirths: int) -> int:
	var P := _p()
	return maxi(0, int(P["act1_last_floor"]) + int(P["boss_every"]) * (rebirths - 1) - int(P["remembered_path_below_gate"]))


## MutateCoin of a Region Boss first kill: tier 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II.
static func boss_mutatecoin(tier: int) -> int:
	return int(_p()["boss_mutatecoin"][clampi(tier, 0, 2)])


## Endless RC (GDD 8.1): each new 10-floor boss threshold above F200 pays endless_rc_per_threshold on its first
## kill; `rewarded` is the highest Endless boss floor already paid, so a repeat kill pays nothing.
static func endless_rc_gain(F: int, rewarded: int) -> int:
	var P := _p()
	if F <= int(P["act2_last_floor"]) or F <= rewarded:
		return 0
	return (F - rewarded) / int(P["boss_every"]) * int(P["endless_rc_per_threshold"])


## Eternal Ascension charge (GDD 8.2): an Endless boss kill or Boss Pass no more than endless_asc_band floors below
## the Endless record at run start (or above it) gives 1.
static func asc_charge(F: int, record_at_start: int) -> int:
	var P := _p()
	return 1 if F > int(P["act2_last_floor"]) and F >= record_at_start - int(P["endless_asc_band"]) else 0


## Endless stretch of the Realm Upgrade level cap: + endless_upgrade_cap_per_floor x (F - 200).
static func endless_cap_bonus(F: int) -> int:
	var P := _p()
	return int(P["endless_upgrade_cap_per_floor"]) * maxi(0, F - int(P["act2_last_floor"]))


## Next Rebirth step: the floor whose boss gives one Rebirth right (100 + 10 R). Only the first one (F100, the end of
## Act 1) ends the run; in Act 2 the run goes on (GDD 7.1).
static func gate_floor(rebirths: int) -> int:
	var P := _p()
	return int(P["act1_last_floor"]) + int(P["boss_every"]) * rebirths


## Highest reachable floor: the end of Act 1 until the first Rebirth, then the end of Act 2, F999 with the Crown.
## Act 2 has no floor limit per Rebirth.
static func max_floor(rebirths: int, crown: bool) -> int:
	var P := _p()
	if crown:
		return int(P["endless_last_floor"])
	return int(P["act1_last_floor"]) if rebirths == 0 else int(P["act2_last_floor"])


## Rebirth rights waiting (GDD 7.1): Rebirth step bosses (F100, F110 ... F190) killed in this cycle minus the Rebirths
## already made. A Rebirth uses all of them at once.
static func rebirth_rights(rebirths: int, record_boss: int) -> int:
	var P := _p()
	var first := int(P["act1_last_floor"])
	var step := int(P["boss_every"])
	if record_boss < first:
		return 0
	var steps := (int(P["act2_last_floor"]) - first) / step
	return maxi(0, mini(steps, (record_boss - first) / step + 1) - rebirths)
