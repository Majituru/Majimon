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


## Horde (GDD 2.3): pack size of one wave slot. Region 1 is 1, then +horde_per_region a region, at most horde_max.
## A pack has the damage and coin of one monster and pack_hp_mult times its HP; its members carry equal shares.
static func horde_size(F: int) -> int:
	var P := _p()
	return mini(int(P["horde_max"]), 1 + (region_number(F) - 1) * int(P["horde_per_region"]))


## Non-cycling region number 1..20 (Endless stays at 20); drives Stamina drain and the element advantage.
static func region_number(F: int) -> int:
	var P := _p()
	var per: int = P["boss_every"]
	@warning_ignore("integer_division")
	return mini((F - 1) / per + 1, int(P["act2_last_floor"]) / per)


## Base Stamina drain per second on floor F (region 1: base; region r: round(r2 x growth^(r-2))).
static func stamina_drain(F: int) -> float:
	var P := _p()
	var r := region_number(F)
	if r <= 1:
		return float(P["stamina_drain_base"])
	return floorf(float(P["stamina_drain_r2"]) * pow(float(P["stamina_drain_growth"]), r - 2) + 0.5)


## Max Stamina steps: one per Region Boss from stamina_step_from_boss up to the Record Boss (0 in Act 1, capped).
static func stamina_steps(record_boss: int) -> int:
	var P := _p()
	var n := floori(float(record_boss - int(P["stamina_step_from_boss"])) / float(int(P["boss_every"]))) + 1
	return clampi(n, 0, int(P["stamina_step_max"]))


## Max Stamina = round((stamina_base + flat adds) x percent multiplier x stamina_step_mult^steps).
static func max_stamina(stamina_add: float, stamina_mult: float, steps: int) -> float:
	var P := _p()
	return round_stat((float(P["stamina_base"]) + stamina_add) * stamina_mult * pow(float(P["stamina_step_mult"]), steps))


## Armor (GDD 3.5): share of hits it cuts = A / (A + armor_k x hit / Max HP), at most cap (armor points A: 0.05 = +5;
## hit = the floor's typical hit); the harder the floor hits next to the hero's Max HP, the more gets through.
static func armor_reduction(pts: float, max_hp: float, hit: float, cap: float) -> float:
	if pts <= 0.0:
		return 0.0
	if hit <= 0.0:
		return cap
	return minf(cap, pts / (pts + float(_p()["armor_k"]) * hit / maxf(1.0, max_hp)))


## Stamina drain multiplier from Nodes, never below stamina_drain_min_mult.
static func stamina_drain_mult(pct_mult: float) -> float:
	return maxf(float(_p()["stamina_drain_min_mult"]), pct_mult)


## Regions entered in this run after its first one (0 in the run's first region).
static func run_region(F: int, S: int) -> int:
	var per: int = _p()["boss_every"]
	@warning_ignore("integer_division")
	return maxi(0, (F - 1) / per - (S - 1) / per)


## Floor-clear Stamina refund share (GDD 2.6, decision 12 Dec 2026 (5)): floor_clear_stamina in the run's first region,
## floor_clear_decay less in each new region of the run (never below 0).
static func floor_refund(F: int, S: int) -> float:
	var P := _p()
	return maxf(0.0, float(P["floor_clear_stamina"]) - float(P["floor_clear_decay"]) * run_region(F, S))


## Run Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): Stamina drain x run_fatigue for each new region of the run.
static func run_fatigue_mult(F: int, S: int) -> float:
	return pow(float(_p()["run_fatigue"]), run_region(F, S))


## Late Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): after late_fatigue_start_s of a run the drain doubles every late_fatigue_double_s.
static func late_fatigue_mult(run_seconds: float) -> float:
	var over := maxf(0.0, run_seconds - float(_p()["late_fatigue_start_s"]))
	return pow(2.0, over / float(_p()["late_fatigue_double_s"]))


## Boss Streak balance (GDD 2.4, decision 12 Dec 2026 (7)): the smaller of the NodeCoin spent on Stamina and on HP / Armor Nodes over the larger (0..1).
static func streak_balance(stamina_nc: float, survival_nc: float) -> float:
	var big := maxf(stamina_nc, survival_nc)
	return 0.0 if big <= 0.0 else minf(stamina_nc, survival_nc) / big


## Boss Streak damage per stack: streak_dmg + streak_bal_bonus x balance (a one-sided build stays at the base).
static func streak_dmg_per(balance: float) -> float:
	return float(_p()["streak_dmg"]) + float(_p()["streak_bal_bonus"]) * balance


## Overrun window in seconds: overrun_s in Acts 1-2, endless_overrun_s above F200 (decision 12 Dec 2026 (7)).
static func overrun_window(F: int) -> float:
	return float(_p()["endless_overrun_s"]) if F > int(_p()["act2_last_floor"]) else float(_p()["overrun_s"])


## Boss Streak stat value (GDD 2.4, decision 12 Dec 2026 (5)): (1+per)^min(stacks, streak_max) - 1; stacks multiply.
static func streak_pct(stacks: int, per: float) -> float:
	return pow(1.0 + per, mini(stacks, int(_p()["streak_max"]))) - 1.0


## Region element advantage: bonus + step x ((region - 1) / tier).
static func region_advantage(F: int) -> float:
	var P := _p()
	@warning_ignore("integer_division")
	return float(P["region_advantage_bonus"]) + float(P["region_advantage_step"]) * float((region_number(F) - 1) / int(P["region_advantage_tier"]))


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


## Boss HP on floor F (milestone bosses get an extra multiplier).
static func boss_hp(F: int, asc: int = 0) -> float:
	var P := _p()
	var m: float = float(P["boss_hp_mult"]) * (float(P["milestone_boss_hp_mult"]) if is_milestone_floor(F) else 1.0)
	return round_stat(hp(F, asc) * m * boss_act2_mult(F) * horde_hp_mult(F))


## Horde HP multiplier (Balance v5, GDD 2.3): members carry their own HP, max(1, pack size x horde_member_hp); bosses
## grow with it too. Coins do not change (a pack splits its slot's coin among its members).
static func horde_hp_mult(F: int) -> float:
	return maxf(1.0, horde_size(F) * float(_p()["horde_member_hp"]))


## HP multiplier of a wave pack: the horde multiplier x act2_wave_growth per region above F100 (bosses: boss_act2_mult).
static func pack_hp_mult(F: int) -> float:
	var P := _p()
	var steps := mini(int(P["boss_act2_steps_max"]), maxi(0, (F - 1) / 10 - 9))
	return horde_hp_mult(F) * pow(float(P["act2_wave_growth"]), steps)


## Elemental Ward (Balance v5, GDD 3.1): Act 2 monsters cut the damage of Majimon that are not Fusions by
## act2_ward_per_region per region above F100 (at most act2_ward_max); Fusions and the Mouse hit in full. 1 in Act 1.
static func act2_ward(F: int) -> float:
	var P := _p()
	var steps := mini(int(P["boss_act2_steps_max"]), maxi(0, (F - 1) / 10 - 9))
	return 1.0 - minf(float(P["act2_ward_max"]), float(P["act2_ward_per_region"]) * steps)


## Act 2 Boss HP multiplier (GDD 7.1): boss_act2_growth per region above F100, at most boss_act2_steps_max steps.
static func boss_act2_mult(F: int) -> float:
	var P := _p()
	var steps := mini(int(P["boss_act2_steps_max"]), maxi(0, (F - 1) / 10 - 9))
	return pow(float(P["boss_act2_growth"]), steps)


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


## Price of the next Realm Upgrade level (L = current level). The cap is soft: with cap >= 0 every level above it
## multiplies the price by upgrade_overcap_growth once more (cap < 0 = no cap).
## growth > 0 is the line's own price growth (Skill Mastery); otherwise upgrade_cost_growth.
static func upgrade_cost(base_cost: float, L: int, cap: int = -1, growth: float = 0.0) -> float:
	var P := _p()
	var over := 0 if cap < 0 else maxi(0, L - cap + 1)
	var g := growth if growth > 0.0 else float(P["upgrade_cost_growth"])
	return round_coin(base_cost * pow(g, L) * pow(float(P["upgrade_overcap_growth"]), over))


## Skill Mastery curve (GDD 5.4.1): a class's skill damage x (1 + skill_mastery_bonus x L).
static func skill_mastery_mult(L: int) -> float:
	return 1.0 + float(_p()["skill_mastery_bonus"]) * L


## The Merchant comes at the end of this floor when it is fought (F5, F15, ...; GDD 5.4.1).
static func shop_floor(F: int) -> bool:
	var P := _p()
	return F % int(P["shop_every_floors"]) == int(P["shop_floor_offset"])


## Price of a Merchant ware: unit = the whole MonCoin income of the offer's floor, price = the ware's factor,
## count = how many of this ware the run already holds.
static func ware_price(unit: float, price: float, count: int) -> float:
	var P := _p()
	return round_coin(unit * float(P["shop_price_floors"]) * price * pow(float(P["shop_price_growth"]), count))


## Price of n consecutive Realm Upgrade levels starting at L (sum of the rounded level prices).
static func upgrade_cost_bulk(base_cost: float, L: int, n: int, cap: int = -1, growth: float = 0.0) -> float:
	var total := 0.0
	for i in n:
		total += upgrade_cost(base_cost, L + i, cap, growth)
	return total


## Largest n such that n levels from L are affordable (capped by max_n).
static func upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int, cap: int = -1, growth: float = 0.0) -> int:
	var n := 0
	var total := 0.0
	while n < max_n:
		total += upgrade_cost(base_cost, L + n, cap, growth)
		if not can_afford(balance, total):
			break
		n += 1
	return n


## Price multiplier of a class for its k-th unit: its base price x its step per unit already bought (GDD 4.2).
static func class_cost_mult(price: float, step: float, k: int) -> float:
	return price * pow(step, k)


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


## Paid price of the k-th unit: round_coin(unit_cost(k) x Recruiter multiplier).
static func unit_price(k: int, cost_mult: float = 1.0) -> float:
	return round_coin(unit_cost(k) * cost_mult)


## Unrounded MonCoin price curve of the k-th unit of a class in this run (the k^2 term is the army's natural brake).
static func unit_cost(k: int) -> float:
	var P := _p()
	return float(P["unit_cost_base"]) * pow(float(P["unit_cost_growth"]), k) \
		* pow(float(P["unit_cost_accel"]), float(k) * float(k))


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


## Capacity of floor F's map (GDD 2.3): at most this many packs on the field at once; the rest wait at the gate.
static func map_cap(F: int) -> int:
	var P := _p()
	return int(minf(float(P["map_cap_max"]), float(P["map_cap_base"]) + float(P["map_cap_step"]) * (region_number(F) - 1)))


## Speed multiplier of floor F's map (GDD 2.3): creatures cross every map in the same time (spawn distance / base).
static func map_speed_mult(F: int) -> float:
	return map_spawn_distance(F) / float(_p()["map_spawn_base_px"])


## Crowd stream (GDD 2.3): slots of one group, ceil(slots / groups), small on the first floors (group_first + F - 1); from region dense_from_region up to F200 the floor comes in floor_groups_dense groups.
static func group_size(F: int, n_slots: int) -> int:
	var P := _p()
	var dense := region_number(F) >= int(P["dense_from_region"]) and F <= int(P["act2_last_floor"])
	var groups := int(P["floor_groups_dense"]) if dense else int(P["floor_groups"])
	@warning_ignore("integer_division")
	var g := (n_slots + groups - 1) / groups
	return maxi(1, mini(g, int(P["group_first"]) + F - 1))


## Seconds from the floor's start to slot i's spawn (GDD 2.3): group k comes at k * group_every_s, members spread over
## group_spread_s; Swarm slots run in behind the group (spread + swarm_delay_s).
static func slot_spawn_s(i: int, F: int, n_slots: int) -> float:
	var P := _p()
	var g := group_size(F, n_slots)
	@warning_ignore("integer_division")
	var t0 := float(i / g) * float(P["group_every_s"])
	if slot_role(i, F) == "swarm":
		return t0 + float(P["group_spread_s"]) + float(P["swarm_delay_s"])
	return t0 + float(i % g) * float(P["group_spread_s"]) / float(g)


## Head Start (GDD 6): base MonCoin a run starts with, `floors` floors' income of its start floor F (before multipliers).
static func head_start_moncoin(F: int, density: int, floors: float) -> float:
	return moncoin(F) * floor_coin_units(density, F) * floors


## Resolve stacks after a run (GDD 2.4): 0 when the run killed a new Region Boss; +1 (at most resolve_max) when it
## was lost (death, exhaustion); unchanged after a Retreat, a gate, the Crown or the floor cap.
static func resolve_after_run(resolve: int, new_boss: bool, lost: bool) -> int:
	if new_boss:
		return 0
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


## Units needed for an Evolve (evolve_req stat is negative).
static func evolve_req(evolve_req_add: float) -> int:
	var P := _p()
	return maxi(int(P["evolve_req_min"]), int(float(P["evolve_req_base"]) + evolve_req_add))


## Fusion fee (GDD 4.5): fusion_fee_front_drops x the floor's base Front-row MonCoin drop (no Rebirth or Coin Gain).
static func fusion_fee(F: int) -> float:
	return round_coin(float(_p()["fusion_fee_front_drops"]) * moncoin(F))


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
