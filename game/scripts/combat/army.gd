## Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1, 3.7, 3.8).
class_name Army
extends RefCounted

## Shooters on the field; rebuilt when the army, stats or floor change (timers carry over by form key).
var forms: Array[Dictionary] = []
## Highest Execute share among forms (CombatSim applies it).
var execute := 0.0
## Card mechanics read by attacks (GDD 9.5); rebuild() fills it from StatSystem and the run's cards.
var fx := {}
## Majimon skills cast this run (Cataclysmic Convergence counts them).
var skills_cast := 0
## Skills in flight (MC Round 27): {"key": form key, "left": seconds}; each resolves when its spell lands.
var casting: Array[Dictionary] = []


## Rebuilds the shooters for floor F, keeping attack and skill timers of forms that stay.
func rebuild(run: RunState, F: int) -> void:
	var old := {}
	for f in forms:
		old[f["key"]] = f
	forms = form_list(run, F)
	execute = 0.0
	for f in forms:
		execute = maxf(execute, float(f["execute"]))
		if old.has(f["key"]):
			f["atk_t"] = old[f["key"]]["atk_t"]
			f["skill_t"] = old[f["key"]]["skill_t"]
	if execute > 0.0:
		execute += StatSystem.raw("execute_threshold_add")   # Soul Siphon
	fx = card_fx(run)


## Every form on the field with its per-hit damage (boss bonus excluded), rate, crit and kit values (GDD 3.7);
## base and Evolved forms in class order, then Fusions (GDD 4.5).
static func form_list(run: RunState, F: int) -> Array[Dictionary]:
	var P := GameData.P
	var out: Array[Dictionary] = []
	var adv := str(GameData.region_for_floor(F)["advantage"])
	var crit_add := StatSystem.raw("crit_chance_add")
	var cdmg := float(P["crit_damage_base"]) + StatSystem.raw("crit_damage_add")
	var speed_all := StatSystem.mult("speed_all_pct")
	var common := StatSystem.mult("majimon_dmg_pct") * StatSystem.mult("dmg_all_pct") * decree_mult(run)
	var haste := minf(haste_cap(run, F), StatSystem.raw("skill_haste"))
	var skill_dmg := StatSystem.mult("skill_dmg_pct")
	var star_res := Profile.has_rb("rb_star_resonance")
	var backline := Profile.backline_classes(int(StatSystem.raw("backline_focus")))
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		var cm := StatSystem.mult("class_dmg_pct:" + cid) * Formulas.M(run.level("cp:" + cid)) * elem_mult(cid) \
			* Formulas.act2_ward(F)   # Elemental Ward: Act 2 monsters shrug off Majimon that are not Fusions
		var sk := Formulas.skill_mastery_mult(run.level("sk:" + cid))   # Skill Mastery (GDD 5.4.1)
		if adv == cid:
			cm *= 1.0 + Formulas.region_advantage(F)
		var rate := float(c["rate"]) * StatSystem.mult("class_speed_pct:" + cid) * speed_all
		var n := Formulas.class_units(run.level("cp:" + cid))   # one MajiMon: its unit equivalent (Round 47 A)
		if int(run.base[cid]) > 0:
			var base_form := _form(c, false, n * float(c["dmg"]) * cm * common, rate, float(c["crit"]) + crit_add, cdmg,
				haste, skill_dmg * sk, backline.has(cid))
			base_form["volley"] = true   # every MajiMon fires a volley from the start (Round 49: Focus / Spread from the start)
			out.append(base_form)
		var s := int(run.evo_stars[cid])
		if s > 0:
			var sr := 1.0 + float(P["star_resonance_per_star"]) * s if star_res else 1.0
			var per := n * Formulas.evolve_star_mult(s) * float(c["dmg"]) * float(P["evolve_power_mult"]) * cm * common * sr
			var evo_form := _form(c, true, per, rate, float(c["crit"]) + float(c["evo_crit_bonus"]) + crit_add,
				cdmg + float(c["evo_critdmg_bonus"]), haste, skill_dmg * sk, backline.has(cid))
			evo_form["volley"] = true
			out.append(evo_form)
	for fid: String in run.fusions:
		if int(run.fusions[fid]["stars"]) > 0:
			out.append(_fusion_form(run, fid, adv, Formulas.region_advantage(F), common, speed_all, crit_add, cdmg, haste, skill_dmg, star_res, backline))
	return out


## A Fusion shooter (sim.compute_power): its stars x the parts' unit equivalents x evolve_power_mult x transfer, class
## multipliers as a geometric mean with the region advantage applied once, Element Affinity of both elements in full,
## averaged speed, kit from both Evolved forms.
static func _fusion_form(run: RunState, fid: String, adv: String, adv_bonus: float, common: float, speed_all: float, crit_add: float,
		cdmg: float, haste: float, skill_dmg: float, star_res: bool, backline: Array[String]) -> Dictionary:
	var P := GameData.P
	var f: Dictionary = run.fusions[fid]
	var ab := FusionTable.elements(fid)
	var ca: Dictionary = GameData.class_by_id[ab[0]]
	var cb: Dictionary = GameData.class_by_id[ab[1]]
	var cn: Dictionary = GameData.class_by_id["naji"]
	var cm := sqrt(_class_mult_raw(run, ab[0]) * _class_mult_raw(run, ab[1]))
	if adv == ab[0] or adv == ab[1]:
		cm *= 1.0 + adv_bonus
	cm *= elem_mult(ab[0]) * elem_mult(ab[1])   # Element Affinity: a Fusion takes both of its elements in full
	var sp := (StatSystem.mult("class_speed_pct:" + ab[0]) + StatSystem.mult("class_speed_pct:" + ab[1])) * 0.5 * speed_all
	var base_rate := (float(ca["rate"]) + float(cb["rate"])) * 0.5
	# Round 47 A: each Fusion star carries the three parts' current unit equivalents (their Power levels)
	var unit_dps := int(f["stars"]) * (Formulas.class_units(run.level("cp:naji")) * float(cn["dmg"]) * float(cn["rate"])
		+ Formulas.class_units(run.level("cp:" + ab[0])) * float(ca["dmg"]) * float(ca["rate"])
		+ Formulas.class_units(run.level("cp:" + ab[1])) * float(cb["dmg"]) * float(cb["rate"]))
	var transfer := float(P["fusion_transfer_base"]) + StatSystem.raw("fusion_transfer") \
		+ (float(P["fusion_overdrive_transfer"]) if Profile.has_rb("rb_fusion_overdrive") else 0.0)
	var sr := 1.0 + float(P["star_resonance_per_star"]) * int(P["fusion_star_weight"]) * int(f["stars"]) if star_res else 1.0
	var cd := (float(ca["skill_cd"]) + float(cb["skill_cd"])) * 0.5
	return {
		"key": fid, "cid": fid, "evo": true, "fusion": true, "elems": [ab[0], ab[1]],
		"per_hit": unit_dps * float(P["evolve_power_mult"]) * transfer * cm * common * sr / base_rate,
		"rate": base_rate * sp,
		"crit": maxf(float(ca["crit"]), float(cb["crit"])) + float(P["fusion_crit_bonus"]) + crit_add, "cdmg": cdmg,
		"targets": maxi(int(ca["evo_targets"]), int(cb["evo_targets"])) + int(P["fusion_extra_targets"]),
		"sec": maxf(float(ca["evo_sec"]), float(cb["evo_sec"])),
		"dot": float(ca["evo_dot"]) + float(cb["evo_dot"]),
		"dot_by": {ab[0]: float(ca["evo_dot"]), ab[1]: float(cb["evo_dot"])},
		"mark": maxf(float(ca["evo_mark"]), float(cb["evo_mark"])),
		"shred": maxf(float(ca["evo_shred"]), float(cb["evo_shred"])),
		"execute": maxf(float(ca["evo_execute"]), float(cb["evo_execute"])),
		"cc": float(ca["evo_cc"]) + float(cb["evo_cc"]),
		"cc_by": {ab[0]: float(ca["evo_cc"]), ab[1]: float(cb["evo_cc"])},
		"skill_mult": (float(ca["evo_skill_mult"]) + float(cb["evo_skill_mult"])) * 0.5 * float(P["fusion_skill_mult"])
			* (Formulas.skill_mastery_mult(run.level("sk:" + str(ab[0]))) + Formulas.skill_mastery_mult(run.level("sk:" + str(ab[1])))) * 0.5 * skill_dmg,
		"skill_targets": maxi(int(ca["evo_skill_targets"]), int(cb["evo_skill_targets"])) + int(P["fusion_extra_skill_targets"]),
		"areas": [_area(ca, true), _area(cb, true)],
		"skill_cd": cd * (1.0 - haste), "base_cd": cd,
		"backline": backline.has(ab[0]) or backline.has(ab[1]), "volley": true, "atk_t": 0.0, "skill_t": 0.0,
	}


## Element Affinity multiplier of an element (GDD 6, decision 10 Dec 2026 (3)); NajiMon has no element.
static func elem_mult(el: String) -> float:
	return 1.0 if el == "naji" else StatSystem.mult("element_dmg_pct:" + el)


## Class damage multiplier without the region advantage: Node/card class bonus x Majimon Power level.
static func _class_mult_raw(run: RunState, cid: String) -> float:
	return StatSystem.mult("class_dmg_pct:" + cid) * Formulas.M(run.level("cp:" + cid))


## True when a form carries an element (a Fusion carries both of its own).
static func has_elem(f: Dictionary, el: String) -> bool:
	return (f["elems"] as Array).has(el)


## One shooter record; evolved forms read the evo_* columns of classes.json.
static func _form(c: Dictionary, evo: bool, per_hit: float, rate: float, crit: float, cdmg: float,
		haste: float, skill_dmg: float, backline: bool) -> Dictionary:
	var pre := "evo_" if evo else ""
	return {
		"key": str(c["id"]) + ("+" if evo else ""), "cid": str(c["id"]), "evo": evo, "fusion": false,
		"elems": [str(c["id"])], "per_hit": per_hit, "rate": rate,
		"crit": crit, "cdmg": cdmg, "targets": int(c[pre + "targets"]), "sec": float(c[pre + "sec"]),
		"dot": float(c[pre + "dot"]), "mark": float(c[pre + "mark"]), "shred": float(c[pre + "shred"]),
		"execute": float(c[pre + "execute"]), "cc": float(c[pre + "cc"]), "skill_mult": float(c[pre + "skill_mult"]) * skill_dmg,
		"skill_targets": int(c[pre + "skill_targets"]), "skill_cd": float(c["skill_cd"]) * (1.0 - haste),
		"base_cd": float(c["skill_cd"]), "areas": [_area(c, evo)],
		"backline": backline, "volley": false, "atk_t": 0.0, "skill_t": 0.0,
	}


## A class's skill area [shape, size px] (GDD 4.1, content.SKILL_SHAPES); Evolved areas are skill_shape_evo_mult larger.
static func _area(c: Dictionary, evo: bool) -> Array:
	return [str(c["skill_shape"]), float(c["skill_size"]) * (float(GameData.P["skill_shape_evo_mult"]) if evo else 1.0)]


## Card mechanics for attacks (GDD 9.5): values from StatSystem; "rate" stats grow 1 + stacks x (value - 1).
static func card_fx(run: RunState) -> Dictionary:
	return {
		"crit_vs_marked": StatSystem.raw("crit_vs_marked"),
		"naji_shock": StatSystem.raw("naji_crit_shockwave"),
		"pierce_ramp": StatSystem.raw("pierce_ramp"),
		"eternal_fire": StatSystem.flag("eternal_fire"),
		"solar_eclipse": StatSystem.flag("solar_eclipse"),
		"astral": StatSystem.raw("astral_storm"),
		"echo": StatSystem.add("skill_echo"),
		"poison_rate": CardOffer.stack_rate(run, "poison_rate_mult"),
		"shred_rate": CardOffer.stack_rate(run, "shred_rate_mult"),
		"soak_bonus": StatSystem.raw("soak_bonus"),
		"root_mult": StatSystem.mult("root_duration_pct"),
		"pull_mult": StatSystem.mult("pull_radius_pct"),
		"nova_every": int(StatSystem.raw("convergence_nova")),
	}


## Skill Haste cap: Chrono Overdrive card or Endless raises it (GDD 3.7).
static func haste_cap(run: RunState, F: int) -> float:
	var P := GameData.P
	if int(run.cards.get("chrono_overdrive", 0)) > 0 or F > int(P["act2_last_floor"]):
		return float(P["skill_haste_cap_chrono"])
	return float(P["skill_haste_cap"])


## Sovereign's Decree card: damage x(1 + decree_per_star x weighted stars; a Fusion star counts fusion_star_weight).
static func decree_mult(run: RunState) -> float:
	if int(run.cards.get("sovereigns_decree", 0)) <= 0:
		return 1.0
	return 1.0 + float(GameData.P["decree_per_star"]) * run.weighted_stars()


## Expected damage per second of a form against one target (crit averaged; used for DoT and the sim mirror).
static func form_dps(f: Dictionary) -> float:
	return float(f["per_hit"]) * float(f["rate"]) * Formulas.crit_factor(float(f["crit"]), float(f["cdmg"]))


## Mirror of sim.compute_power (test 7 checks it to 1e-9; Blitz Overrun sums its DPS). force_auto: Auto-Strike assumed.
static func expected(run: RunState, F: int, vs_boss: bool, force_auto := false) -> Dictionary:
	var P := GameData.P
	var boss_mult := StatSystem.mult("boss_dmg_pct") if vs_boss else 1.0
	var maj_st := 0.0
	var maj_aoe := 0.0
	var mark := 0.0
	var shred := 0.0
	var exe := 0.0
	var cc := 0.0
	var heal := 0.0
	for f in form_list(run, F):
		var hit := form_dps(f) * boss_mult
		var ratio := float(f["skill_mult"]) / (float(f["rate"]) * float(f["skill_cd"]))
		maj_st += hit * (1.0 + float(f["dot"]) + ratio)
		for j in range(1, 10):
			var v := 0.0
			if j < int(f["targets"]):
				v += float(f["sec"]) * hit * (1.0 + float(f["dot"]))
			if j < int(f["skill_targets"]):
				v += ratio * hit
			if v <= 0.0:
				break
			maj_aoe += v
		mark = maxf(mark, float(f["mark"]))
		shred = maxf(shred, float(f["shred"]))
		exe = maxf(exe, float(f["execute"]))
		cc += float(f["cc"])
		if f["cid"] == "life":
			heal += float(P["verdant_skill_heal" if f["evo"] else "life_skill_heal"]) / float(f["base_cd"])
	var m_rate := Formulas.mouse_rate(int(StatSystem.add("auto_strike")), StatSystem.mult("speed_all_pct"))
	var m_dmg := (float(P["mouse_base_damage"]) + StatSystem.add("mouse_dmg_add")) * Formulas.M(run.level("mouse_attack")) * StatSystem.mult("mouse_dmg_pct") \
		* StatSystem.mult("dmg_all_pct") * boss_mult
	var mouse_st := m_dmg * m_rate * Formulas.crit_factor(float(P["mouse_crit_base"]) + StatSystem.raw("crit_chance_add"),
		float(P["crit_damage_base"]) + StatSystem.raw("crit_damage_add"))
	var extra := maxf(0.0, float(P["sim_mouse_aoe_per_area"]) * (StatSystem.mult("mouse_area_pct") * (1.0 + Formulas.mouse_floor_area(F)) - 1.0))
	var mouse_aoe := 0.0
	var j2 := 0
	while extra > 1e-6 and j2 < int(P["sim_mouse_aoe_max"]):
		var w := minf(1.0, extra)
		mouse_aoe += mouse_st * w
		extra -= w
		j2 += 1
	var endless := F > int(P["act2_last_floor"])
	var max_hp := Formulas.hero_max_hp(StatSystem.add("hero_hp_add"), run.level("hero_vitality"), StatSystem.mult("hero_hp_pct"))
	var regen_cap := float(P["regen_cap_endless" if endless else "regen_cap"])
	return {
		"mouse_st": mouse_st, "mouse_aoe_sum": mouse_aoe, "maj_st": maj_st, "maj_aoe_sum": maj_aoe,
		"mark": mark, "shred": shred, "execute": exe,
		"cc_factor": (1.0 - minf(float(P["sim_cc_cap"]), cc)) * StatSystem.mult("enemy_dps_taken_pct"),
		"max_hp": max_hp,
		"regen": minf(regen_cap, StatSystem.raw("regen_pct") * StatSystem.mult("regen_mult_pct") + heal) * max_hp,
		"dr": Formulas.armor_reduction(StatSystem.raw("armor_pts"), max_hp, RunManager.floor_hit(F),
			float(P["armor_cap_endless" if endless else "armor_cap"])),
	}


## Advances attack and skill timers and resolves hits; returns the hero heal from Life skills this tick.
## Majimon cannot hit the back row while a front-row enemy is up; Backline Focus classes aim at the back row first (GDD 3.1).
func tick(dt: float, cs: CombatSim, hero_max_hp: float) -> float:
	var act := cs.active()
	if act.is_empty():
		carry = 0.0
		casting.clear()   # spells in flight when the floor empties fizzle
		for f in forms:
			f["atk_t"] = minf(float(f["atk_t"]) + dt, 1.0 / float(f["rate"]))
			f["skill_t"] = minf(float(f["skill_t"]) + dt, float(f["skill_cd"]))
		return 0.0
	var front: Array[Dictionary] = []
	var focus: Array[Dictionary] = []   # Backline Focus: back row first, then the rest
	for e in act:
		if bool(e["ranged"]):
			focus.append(e)
		else:
			front.append(e)
	focus.append_array(front)
	var heal := 0.0
	for f in forms:
		f["atk_t"] = float(f["atk_t"]) + dt
		f["skill_t"] = float(f["skill_t"]) + dt
		var interval := 1.0 / float(f["rate"])
		var due := float(f["atk_t"]) >= interval
		var skill_due := float(f["skill_t"]) >= float(f["skill_cd"])
		if not (due or skill_due):
			continue
		# enemies killed earlier in this tick are skipped (no shots wasted on the dead)
		var pool := _alive(focus if bool(f["backline"]) else front)
		if pool.is_empty():
			pool = _alive(act)
		if pool.is_empty():
			f["atk_t"] = minf(float(f["atk_t"]), interval)
			f["skill_t"] = minf(float(f["skill_t"]), float(f["skill_cd"]))
			continue
		if due:
			f["atk_t"] = float(f["atk_t"]) - interval
			_attack(f, pool, cs, false)
		if skill_due:
			pool = _alive(pool)
			if pool.is_empty():
				continue
			f["skill_t"] = 0.0
			var cast_s := float(GameData.P["skill_cast_s"])
			if cast_s > 0.0:
				casting.append({"key": f["key"], "left": cast_s})
				EventBus.majimon_skill_cast.emit(str(f["cid"]), bool(f["evo"]), pool[0], cast_s)
			else:
				heal += _resolve_skill(f, pool, cs, hero_max_hp)
	return heal + _land_skills(dt, cs, act, front, focus, hero_max_hp)


## Skill spells fly for skill_cast_s (MC Round 27); the ones that arrive resolve on the enemies alive now (same pool
## rule as a fresh attack). A form that left the field meanwhile loses its spell. Returns the hero heal of Life skills.
func _land_skills(dt: float, cs: CombatSim, act: Array[Dictionary], front: Array[Dictionary],
		focus: Array[Dictionary], hero_max_hp: float) -> float:
	if casting.is_empty():
		return 0.0
	var heal := 0.0
	var flying: Array[Dictionary] = []
	for c in casting:
		c["left"] = float(c["left"]) - dt
		if float(c["left"]) > 0.0:
			flying.append(c)
			continue
		var f := {}
		for g in forms:
			if g["key"] == c["key"]:
				f = g
				break
		if f.is_empty():
			continue
		var pool := _alive(focus if bool(f["backline"]) else front)
		if pool.is_empty():
			pool = _alive(act)
		if not pool.is_empty():
			heal += _resolve_skill(f, pool, cs, hero_max_hp)
	casting = flying
	return heal


## One skill strikes (its area, skill cards, Life heal); returns the hero heal.
func _resolve_skill(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, hero_max_hp: float) -> float:
	var base := _attack(f, pool, cs, true)
	_skill_cards(f, pool, cs, base)
	if f["cid"] == "life":
		return hero_max_hp * float(GameData.P["verdant_skill_heal" if f["evo"] else "life_skill_heal"])
	return 0.0


## Skill Echo (chance to recast at skill_echo_power) and Cataclysmic Convergence (every N-th skill: screen-wide nova).
func _skill_cards(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, base: float) -> void:
	var P := GameData.P
	if float(fx.get("echo", 0.0)) > 0.0 and RNG.combat_rng.randf() < float(fx["echo"]):
		var alive := _alive(pool)
		if not alive.is_empty():
			_attack(f, alive, cs, true, float(P["skill_echo_power"]))
			EventBus.card_effect.emit(&"echo", CombatSim.pos_of(alive[0]), 0.0)
	skills_cast += 1
	var every := int(fx.get("nova_every", 0))
	if every > 0 and skills_cast % every == 0:
		for e in _alive(cs.active()):
			var boss := StatSystem.mult("boss_dmg_pct") if bool(e["boss"]) else 1.0
			var d := cs.hit(e, base * float(P["convergence_nova_mult"]) * boss, false, true, false, str(f["key"]))
			EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, false)
			_on_hit(f, e, cs, form_dps(f) * boss, false)
		EventBus.card_effect.emit(&"nova", CombatSim.HERO_POS, 0.0)


## Wave Blast: the front formation column (first FRONT_SLOTS forms) waits longer for its skills (GDD 3.4).
func delay_front_skills(seconds: float) -> void:
	for i in mini(FRONT_SLOTS, forms.size()):
		forms[i]["skill_t"] = float(forms[i]["skill_t"]) - seconds


## Forms in the front formation column (world_view draws three per column).
const FRONT_SLOTS := 3


## Enemies of a list that are still alive.
static func _alive(list: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in list:
		if float(e["hp"]) > 0.0:
			out.append(e)
	return out


## One attack or skill: primary takes full damage, extra targets take sec (skills: full). A basic attack's extra targets
## are the enemies nearest to the primary; a skill's are picked inside its area (area_targets, GDD 4.1), and the share of
## extra targets the area could not find (of those the pool holds) lands on the primary: a skill's total damage never
## depends on where the monsters stand (sim.fight's skill flow), only where it falls.
## Volley in Spread mode (GDD 4.2): the primary share is split evenly into volley_bolts bolts over the nearest enemies
## of the pool; total damage is the same as Focus, only its spread changes. Skills are never split.
## Returns the attack's per-hit base (crit and power included) for skill cards. Card hooks: Blinding Radiance (crit vs
## marked), Solar Eclipse (Void skill sure crit on Mark + Shred), Eternal Fire (Fire/Air pierce all), Tailwind Barrage
## (Air pierce ramp), Kinetic Burst (Naji crit ripple).
func _attack(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, skill: bool, power := 1.0) -> float:
	var P := GameData.P
	var primary: Dictionary = pool[0]
	var cid := str(f["cid"])
	var n := int(f["skill_targets"]) if skill else int(f["targets"])
	if not skill and bool(fx.get("eternal_fire", false)) and (has_elem(f, "fire") or has_elem(f, "air")):
		n = pool.size()
	var areas: Array = scaled_areas(f["areas"], cs.area_scale()) if skill else []
	if skill and n > 1:
		primary = _aim(areas, pool, n - 1)
	var targets: Array[Dictionary] = [primary]
	if n > 1:
		targets.append_array(area_targets(areas, pool, primary, n - 1) if skill else _nearest(pool, primary, n - 1))
	if skill:
		var pts: Array[Vector2] = []
		for e in targets:
			pts.append(CombatSim.pos_of(e))
		EventBus.majimon_skill_area.emit(cid, bool(f["evo"]), areas, pts)
	var bolts := int(P["volley_bolts"]) if bool(f["volley"]) and not skill else 1
	var shares: Array[Array] = [[primary, 1.0]]   # a skill strikes its aimed primary
	if not skill:
		shares = volley_shares(pool, bolts, bolts > 1 and not Profile.focus_on(str(f["cid"])))
	var ch := float(f["crit"])
	if float(primary["mark_t"]) > 0.0:
		ch += float(fx.get("crit_vs_marked", 0.0))
	var crit := RNG.combat_rng.randf() < clampf(ch, 0.0, float(P["crit_chance_cap"]))
	if skill and has_elem(f, "void") and bool(fx.get("solar_eclipse", false)) and float(primary["mark_t"]) > 0.0 \
			and float(primary["shred_t"]) > 0.0:
		crit = true
	var base := float(f["per_hit"]) * (float(f["cdmg"]) if crit else 1.0) * (float(f["skill_mult"]) if skill else 1.0) * power
	var dps := form_dps(f)
	var extra := carry   # Overkill spill left over from an earlier kill
	carry = 0.0
	for s: Array in shares:
		var e: Dictionary = s[0]
		var w := float(s[1])
		var boss := StatSystem.mult("boss_dmg_pct") if bool(e["boss"]) else 1.0
		var raw := base * w * boss + extra
		var d := cs.hit(e, raw, true, true, crit, str(f["key"]))
		extra = 0.0
		EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, crit)
		_spill(e, raw, d, pool, cs, crit, str(f["key"]))
		if not skill:
			_on_hit(f, e, cs, dps * w * boss, true, w)
		EventBus.majimon_attacked.emit(cid, bool(f["evo"]), CombatSim.pos_of(e), skill, roundi(w * bolts))
		EventBus.majimon_hit.emit(cid, bool(f["evo"]), e, skill, true)
	var ramp := float(fx.get("pierce_ramp", 0.0)) if has_elem(f, "air") and not skill else 0.0
	for i in range(1, targets.size()):
		var e := targets[i]
		var w := (1.0 if skill else float(f["sec"])) * (1.0 + ramp * i)
		var boss := StatSystem.mult("boss_dmg_pct") if bool(e["boss"]) else 1.0
		var d := cs.hit(e, base * w * boss, false, true, crit, str(f["key"]))
		_spill(e, base * w * boss, d, pool, cs, crit, str(f["key"]))
		EventBus.majimon_hit.emit(cid, bool(f["evo"]), e, skill, false)
		if skill:
			EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, crit)
		else:
			_on_hit(f, e, cs, dps * w * boss, false)
	if skill:
		# the extra targets the area could not find (of those the pool holds) strike the primary one by one; once it
		# falls each goes to the next living enemy of the pool, with its own Overkill spill (as a spread skill would)
		var missing := maxi(0, mini(n - 1, pool.size() - 1) - (targets.size() - 1))
		for m in missing:
			var tgt: Dictionary = primary if float(primary["hp"]) > 0.0 else {}
			if tgt.is_empty():
				for o in pool:
					if float(o["hp"]) > 0.0:
						tgt = o
						break
			if tgt.is_empty():
				carry += base
				break
			var boss := StatSystem.mult("boss_dmg_pct") if bool(tgt["boss"]) else 1.0
			var d := cs.hit(tgt, base * boss, false, true, crit, str(f["key"]))
			_spill(tgt, base * boss, d, pool, cs, crit, str(f["key"]))
			EventBus.damage_dealt.emit(CombatSim.pos_of(tgt), d, crit)
		_on_skill(f, targets, cs, base)
	elif crit and cid == "naji" and float(fx.get("naji_shock", 0.0)) > 0.0:
		_kinetic_burst(primary, cs, base * float(fx["naji_shock"]), str(f["key"]))
	return base


## Where a skill aims (GDD 4.1): of the AIM_CANDIDATES enemies nearest the hero, the one whose area holds the most
## others (the nearest wins a tie).
static func _aim(areas: Array, pool: Array[Dictionary], k: int) -> Dictionary:
	var best: Dictionary = pool[0]
	var most := -1
	for i in mini(AIM_CANDIDATES, pool.size()):
		var got := area_targets(areas, pool, pool[i], k).size()
		if got > most:
			most = got
			best = pool[i]
	return best


## Enemies nearest the hero a skill weighs as its aim point.
const AIM_CANDIDATES := 3


## Skill areas grown with the map (CombatSim.area_scale); a cone keeps its angle, its reach grows (third entry).
static func scaled_areas(areas: Array, scale: float) -> Array:
	var out: Array = []
	for a: Array in areas:
		var shape := str(a[0])
		out.append([shape, float(a[1]) if shape == "cone" else float(a[1]) * scale, scale])
	return out


## A skill's extra targets (GDD 4.1): up to k enemies of the pool besides the primary inside the form's areas (a Fusion
## has two and takes from both in turn). Areas use field positions (the camera's far stretch does not change them).
static func area_targets(areas: Array, pool: Array[Dictionary], primary: Dictionary, k: int) -> Array[Dictionary]:
	var lists: Array = []
	for a: Array in areas:
		lists.append(_area_pick(str(a[0]), float(a[1]), pool, primary, k, float(a[2]) if a.size() > 2 else 1.0))
	if lists.size() == 1:
		return lists[0]
	var out: Array[Dictionary] = []
	var i := 0
	var more := true
	while out.size() < k and more:
		more = false
		for l: Array in lists:
			if i < l.size():
				more = true
				if out.size() < k and not _has_same(out, l[i]):
					out.append(l[i])
		i += 1
	return out


## The k targets one area picks: a chain hops from body to body; "lowest" takes the weakest inside; the rest the
## enemies inside nearest to the primary.
static func _area_pick(shape: String, size: float, pool: Array[Dictionary], primary: Dictionary, k: int, scale := 1.0) -> Array[Dictionary]:
	if shape == "chain":
		return _chain(pool, primary, size, k)
	var p0 := CombatSim.field_pos(primary)
	var inside: Array[Dictionary] = []
	for e in pool:
		if not is_same(e, primary) and in_area(shape, size, CombatSim.field_pos(e), p0, scale):
			inside.append(e)
	if shape == "lowest":
		inside.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["hp"]) < float(b["hp"]))
		return inside.slice(0, k)
	return _nearest(inside, primary, k)


## True when field point p lies in a skill area aimed at the primary at p0 (content.SKILL_SHAPES): cone from the hero
## toward p0 (size = half angle, degrees), lane band along p0's row, fissure band across the lanes at p0, ring around
## the hero, otherwise a circle around p0. scale grows the cone's reach with the map (CombatSim.area_scale).
static func in_area(shape: String, size: float, p: Vector2, p0: Vector2, scale := 1.0) -> bool:
	var h := CombatSim.HERO_POS
	match shape:
		"cone":
			var v0 := p0 - h
			var v := p - h
			if v.length() > v0.length() + float(GameData.P["skill_cone_reach_px"]) * scale:
				return false
			return v.length() < 1.0 or v0.length() < 1.0 or absf(rad_to_deg(v.angle_to(v0))) <= size
		"lane":
			return absf(p.y - p0.y) <= size and p.x >= h.x
		"fissure":
			return absf(p.x - p0.x) <= size
		"hero":
			return p.distance_to(h) <= size
	return p.distance_to(p0) <= size


## Chain (NajiMon): from the primary to the nearest enemy not yet struck within size px of the last one, k hops at most.
static func _chain(pool: Array[Dictionary], primary: Dictionary, size: float, k: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var last := CombatSim.field_pos(primary)
	while out.size() < k:
		var best: Dictionary = {}
		var bd := size * size
		for e in pool:
			if is_same(e, primary) or _has_same(out, e):
				continue
			var d2 := CombatSim.field_pos(e).distance_squared_to(last)
			if d2 <= bd:
				bd = d2
				best = e
		if best.is_empty():
			break
		out.append(best)
		last = CombatSim.field_pos(best)
	return out


## True when the list holds this very enemy record (identity, not equal contents).
static func _has_same(list: Array, e: Dictionary) -> bool:
	for o in list:
		if is_same(o, e):
			return true
	return false


## The k enemies of the pool nearest to the primary (extra targets), nearest first; each position is computed once.
static func _nearest(pool: Array[Dictionary], primary: Dictionary, k: int) -> Array[Dictionary]:
	var p0 := CombatSim.pos_of(primary)
	var best_d: Array[float] = []
	var best_e: Array[Dictionary] = []
	for e in pool:
		if is_same(e, primary):
			continue
		var d2 := CombatSim.pos_of(e).distance_squared_to(p0)
		if best_d.size() == k and d2 >= best_d[k - 1]:
			continue
		var j := best_d.size()
		while j > 0 and best_d[j - 1] > d2:
			j -= 1
		best_d.insert(j, d2)
		best_e.insert(j, e)
		if best_d.size() > k:
			best_d.pop_back()
			best_e.pop_back()
	return best_e


## Overkill spill (GDD 3.5): the part of a killing hit the target did not need goes on to the next living enemy of the
## same pool (nearest first, front-row rule kept), up to SPILL_MAX times; with nobody left in the pool it is carried to
## the army's next hit. Whole hits so waste no more than sim.fight's damage flow. No status effects ride on it.
func _spill(e: Dictionary, raw: float, dealt: float, pool: Array[Dictionary], cs: CombatSim, crit: bool, src: String) -> void:
	var left := raw
	var d := dealt
	var dead := e
	for k in SPILL_MAX:
		if float(dead["hp"]) >= 0.0 or d <= 0.0:
			return
		left *= minf(1.0, -float(dead["hp"]) / d)
		var nxt: Dictionary = {}
		for o in pool:
			if float(o["hp"]) > 0.0:
				nxt = o
				break
		if nxt.is_empty():   # nobody left to take it now: it rides on the army's next hit, as in the damage flow
			carry += left
			return
		if left < 1.0:
			return
		var boss := StatSystem.mult("boss_dmg_pct") if bool(nxt["boss"]) else 1.0
		d = cs.hit(nxt, left * boss, true, true, crit, src)
		EventBus.damage_dealt.emit(CombatSim.pos_of(nxt), d, crit)
		dead = nxt


## Times one killing hit may carry its leftover damage on (Overkill spill).
const SPILL_MAX := 3
## Leftover damage of a kill that found no next target in its pool; added to the army's next hit, dropped when the
## field is empty (between floors).
var carry := 0.0


## Kinetic Burst: a Naji crit sends a ripple around its target (damage share of the hit, small knockback).
func _kinetic_burst(src: Dictionary, cs: CombatSim, raw: float, form_key := "") -> void:
	var P := GameData.P
	var p0 := CombatSim.pos_of(src)
	for e in _alive(cs.active()):
		if is_same(e, src) or CombatSim.pos_of(e).distance_to(p0) > float(P["kinetic_radius_px"]):
			continue
		var boss := StatSystem.mult("boss_dmg_pct") if bool(e["boss"]) else 1.0
		var d := cs.hit(e, raw * boss, false, true, false, form_key)
		EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, false)
		cs.control(e, "knockback", float(P["knockback_px"]))
	EventBus.card_effect.emit(&"kinetic", p0, float(P["kinetic_radius_px"]))


## Primary damage shares [enemy, weight]: Focus (or a single bolt) puts it all on the nearest enemy; Spread deals the
## bolts round-robin over the nearest enemies, so a lone enemy (a Boss) still takes the whole volley.
static func volley_shares(pool: Array[Dictionary], bolts: int, spread: bool) -> Array[Array]:
	if not spread:
		return [[pool[0], 1.0]]
	var m := mini(bolts, pool.size())
	var out: Array[Array] = []
	for i in m:
		# bolt b goes to pool[b mod m]: enemy i gets every m-th bolt
		var k := (bolts - i + m - 1) / m
		out.append([pool[i], float(k) / bolts])
	return out


## Hit effects of the form's elements (GDD 3.8; a Fusion applies both, GDD 4.5). dps: the form's hit DPS on this
## target (DoT base).
func _on_hit(f: Dictionary, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share := 1.0) -> void:
	for el: String in f["elems"]:
		_element_hit(f, el, e, cs, dps, primary, share)


## One element's hit effect. Control on hit (Knockback, Soak, Root) triggers with chance = the element's cc, its
## effect size (GDD 4.1); share < 1 for one part of a split volley, so the expected control per attack stays the same.
## A Fusion uses each element's own Evolved DoT and cc (their sums are the form's dot and cc).
func _element_hit(f: Dictionary, el: String, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share: float) -> void:
	var P := GameData.P
	var evo: bool = f["evo"]
	var fusion := bool(f["fusion"])
	var key: String = str(f["key"]) + ("~" + el if fusion else "")
	var cc := float(f["cc_by"][el]) if fusion else float(f["cc"])
	var dot := float(f["dot_by"][el]) if fusion else float(f["dot"])
	var ctrl := RNG.combat_rng.randf() < cc * share if cc > 0.0 else false
	match el:
		"naji":
			if primary and ctrl:
				cs.control(e, "knockback", float(P["knockback_px"]))
		"fire":
			(e["dots"] as Dictionary)[key] = [dot * dps, 1, float(P["burn_duration_s"])]
		"earth":
			var mx := int(P["poison_max_stacks"])
			var cur: Array = (e["dots"] as Dictionary).get(key, [0.0, 0, 0.0])
			var stacks := mini(mx, int(cur[1]) + maxi(1, roundi(float(fx.get("poison_rate", 1.0)))))
			(e["dots"] as Dictionary)[key] = [dot / mx * dps, stacks, float(P["poison_duration_s"])]
			if evo and stacks == mx and int(cur[1]) < mx:
				cs.control(e, "stun", float(P["poison_stun_s"]))
		"water":
			if not ctrl:
				return
			e["slow"] = maxf(float(e["slow"]) if float(e["slow_t"]) > 0.0 else 0.0,
				float(P["deep_soak_slow" if evo else "soak_slow"]) + float(fx.get("soak_bonus", 0.0)))
			e["atk_slow"] = maxf(float(e["atk_slow"]) if float(e["slow_t"]) > 0.0 else 0.0,
				float(P["deep_soak_attack_slow"]) if evo else 0.0)
			e["slow_t"] = float(P["soak_duration_s"])
		"life":
			if ctrl:
				cs.control(e, "root", float(P["verdant_root_duration_s" if evo else "root_duration_s"]) * float(fx.get("root_mult", 1.0)))
			if evo:
				e["thorn_dps"] = maxf(float(e["thorn_dps"]), dot * dps)
		"light":
			e["mark"] = maxf(float(e["mark"]) if float(e["mark_t"]) > 0.0 else 0.0, float(f["mark"]))
			e["mark_t"] = float(P["mark_duration_s"])
		"void":
			e["shred"] = maxf(float(e["shred"]) if float(e["shred_t"]) > 0.0 else 0.0,
				float(f["shred"]) * float(fx.get("shred_rate", 1.0)))
			e["shred_t"] = float(P["shred_duration_s"])
		"air":
			if bool(fx.get("eternal_fire", false)):   # Eternal Fire: Air hits burn like Fire
				var fc: Dictionary = GameData.class_by_id["fire"]
				(e["dots"] as Dictionary)["fire~" + key] = [float(fc["evo_dot" if evo else "dot"]) * dps, 1, float(P["burn_duration_s"])]


## Skill side effects: Earth stuns, Air pulls toward the primary target (Astral Storm: icicles on everyone in the vortex).
## A Fusion casts the side effects of both its elements.
func _on_skill(f: Dictionary, targets: Array[Dictionary], cs: CombatSim, base: float) -> void:
	for el: String in f["elems"]:
		_element_skill(f, el, targets, cs, base)


## One element's skill side effect.
func _element_skill(f: Dictionary, el: String, targets: Array[Dictionary], cs: CombatSim, base: float) -> void:
	var P := GameData.P
	match el:
		"earth":
			for e in targets:
				cs.control(e, "stun", float(P["earth_skill_stun_s"]))
		"air":
			var p0 := CombatSim.pos_of(targets[0])
			var r := float(P["hurricane_pull_radius_px" if f["evo"] else "pull_radius_px"]) * float(fx.get("pull_mult", 1.0))
			var astral := float(fx.get("astral", 0.0))
			for e in cs.active():
				if CombatSim.pos_of(e).distance_to(p0) > r:
					continue
				if float(e["dist"]) > float(targets[0]["dist"]):
					cs.control(e, "pull", float(targets[0]["dist"]))
				if astral > 0.0 and float(e["hp"]) > 0.0:
					var boss := StatSystem.mult("boss_dmg_pct") if bool(e["boss"]) else 1.0
					EventBus.damage_dealt.emit(CombatSim.pos_of(e), cs.hit(e, base * astral * boss, false, true, false, str(f["key"])), false)
			if astral > 0.0:
				EventBus.card_effect.emit(&"astral", p0, r)
