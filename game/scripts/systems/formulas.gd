## Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json.
class_name Formulas
extends RefCounted


## Params dictionary from GameData (loads it if needed).
static func _p() -> Dictionary:
	return GameData.P


## Enemy floor after Eternal Ascension shift (never below the first Endless floor).
static func enemy_floor(F: int, asc: int) -> int:
	var P := _p()
	var a2: int = P["act2_last_floor"]
	if F > a2:
		return maxi(a2 + 1, F - int(P["endless_asc_floors"]) * asc)
	return F


## Front-row enemy HP on floor F.
static func hp(F: int, asc: int = 0) -> float:
	var P := _p()
	return float(P["hp_base"]) * pow(float(P["hp_growth"]), enemy_floor(F, asc) - 1)


## Front-row enemy damage per hit on floor F.
static func dmg(F: int, asc: int = 0) -> float:
	var P := _p()
	var a2: int = P["act2_last_floor"]
	if F > a2:
		return float(P["dmg_base"]) * pow(float(P["dmg_growth"]), a2 - 1) \
			* pow(float(P["endless_dmg_growth"]), enemy_floor(F, asc) - a2)
	return float(P["dmg_base"]) * pow(float(P["dmg_growth"]), F - 1)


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


## Boss HP on floor F (milestone bosses get an extra multiplier).
static func boss_hp(F: int, asc: int = 0) -> float:
	var P := _p()
	var m: float = float(P["boss_hp_mult"]) * (float(P["milestone_boss_hp_mult"]) if is_milestone_floor(F) else 1.0)
	return hp(F, asc) * m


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


## Price of the next Realm Upgrade level (L = current level).
static func upgrade_cost(base_cost: float, L: int) -> float:
	return base_cost * pow(float(_p()["upgrade_cost_growth"]), L)


## Closed-form price of n consecutive Realm Upgrade levels starting at L.
static func upgrade_cost_bulk(base_cost: float, L: int, n: int) -> float:
	var g: float = _p()["upgrade_cost_growth"]
	return base_cost * pow(g, L) * (pow(g, n) - 1.0) / (g - 1.0)


## Largest n such that n levels from L are affordable (capped by max_n).
static func upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int) -> int:
	var n := 0
	while n < max_n and can_afford(balance, upgrade_cost_bulk(base_cost, L, n + 1)):
		n += 1
	return n


## MonCoin price of the k-th unit of a class in this run (the k^2 term is the army's natural brake).
static func unit_cost(k: int) -> float:
	var P := _p()
	return float(P["unit_cost_base"]) * pow(float(P["unit_cost_growth"]), k) \
		* pow(float(P["unit_cost_accel"]), float(k) * float(k))


## Front-equivalent coin units of the first `waves` waves of floor F (all waves when -1).
static func floor_coin_units(density: int, F: int, waves: int = -1) -> float:
	var P := _p()
	var tot := 0.0
	var slots: int = int(P["wave_base_slots"]) + density
	var n: int = int(P["waves_per_floor"]) if waves < 0 else waves
	for w in n:
		for i in slots:
			var role := wave_role(w, i, F)
			var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
			tot += float(GameData.roles[role]["coin"]) * cnt
	return tot


## Enemy role of slot i in wave w on floor F (locked roles fall back to front).
static func wave_role(w: int, i: int, F: int) -> String:
	var pat: Array = GameData.wave_pattern
	var role: String = pat[(w + 3 * i) % pat.size()]
	if F < int(GameData.role_unlock_floor[role]):
		role = "front"
	return role


## Last Blitz floor for record boss B (0 means no Blitz zone).
static func blitz_last_floor(record_boss: int, blitz_level: int, swift_return: bool) -> int:
	var P := _p()
	var tbl: Array = P["blitz_cruise_floors"]
	var n := int(tbl[clampi(blitz_level, 0, tbl.size() - 1)])
	if swift_return:
		n = maxi(int(P["blitz_min_cruise"]), n - int(P["swift_return_reach"]))
	return maxi(0, record_boss - n)


## Wave count of a Cruise floor with Trail Memory (round half up).
static func trail_waves(trail_thin: float) -> int:
	var P := _p()
	var thin := clampf(trail_thin, 0.0, float(P["trail_thin_cap"]))
	return maxi(1, int(floor(int(P["waves_per_floor"]) * (1.0 - thin) + 0.5 + 1e-9)))


## Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor.
static func trail_coin_scale(density: int, F: int, waves: int) -> float:
	if waves >= int(_p()["waves_per_floor"]):
		return 1.0
	return floor_coin_units(density, F) / floor_coin_units(density, F, waves)


## Purchase check with a relative epsilon; never compare floats with ==.
static func can_afford(balance: float, price: float) -> bool:
	return balance >= price * (1.0 - 1e-9)


## Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped.
static func crit_factor(chance: float, cdmg: float) -> float:
	var c := clampf(chance, 0.0, float(_p()["crit_chance_cap"]))
	return 1.0 + c * (cdmg - 1.0)


## Realm Upgrade level cap from the upgrade_cap stat bonus and rebirth count.
static func upgrade_cap(upgrade_cap_add: float, rebirths: int) -> int:
	var P := _p()
	return int(float(P["upgrade_cap_base"]) + upgrade_cap_add + int(P["upgrade_cap_per_rebirth"]) * rebirths)


## Units needed for an Evolve (evolve_req stat is negative).
static func evolve_req(evolve_req_add: float) -> int:
	var P := _p()
	return maxi(int(P["evolve_req_min"]), int(float(P["evolve_req_base"]) + evolve_req_add))


## Fusion fee (GDD 4.5): fusion_fee_front_drops x the floor's base Front-row MonCoin drop (no Rebirth or Coin Gain).
static func fusion_fee(F: int) -> float:
	return float(_p()["fusion_fee_front_drops"]) * moncoin(F)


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


## Floor whose boss opens the next Rebirth (gate).
static func gate_floor(rebirths: int) -> int:
	var P := _p()
	return int(P["act1_last_floor"]) + int(P["boss_every"]) * rebirths


## Highest reachable floor in this cycle.
static func max_floor(rebirths: int, crown: bool) -> int:
	var P := _p()
	if crown:
		return int(P["endless_last_floor"])
	return mini(int(P["act2_last_floor"]), gate_floor(rebirths))
