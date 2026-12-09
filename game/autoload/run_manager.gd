## Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5).
extends Node

## Run states; transitions only through _enter(). Boss Pass is instant (no state of its own).
enum State { IDLE, BLITZ, WAVE, WAVE_GAP, BOSS, FLOOR_TRANSITION, END }
## Momentum Climb zone of the current floor (GDD 2.4).
enum Zone { NEW_GROUND, CRUISE, BLITZ }

## Fixed simulation step (60 Hz physics).
const DT := 1.0 / 60.0

var state: State = State.IDLE
var run: RunState = null
var combat := CombatSim.new()
var army := Army.new()
var speed := 1                       # x1 / x2 / x4: steps per physics frame
var wave := 0                        # current wave index (0-based)
var waves_this_floor := 0
var state_t := 0.0                   # time spent in the current state
var continuous_wave := true          # player switch; works only with the Continuous Wave node
var cursor := Vector2(-9999, -9999)  # mouse position in world pixels
var cursor_inside := false
var dev_cursor := Vector2.INF        # developer: a fixed cursor position in world pixels (screenshots)
var click_at := Vector2.ZERO         # world point of the last manual click
var click_left := 0.0                # seconds the last manual click still waits for the cooldown (input buffer)
var bolts: Array[Dictionary] = []    # Mouse spells in flight: {at, e (followed enemy or empty), single, radius, left, total}
var force_auto_strike := false       # tests: strike the primary target as if Auto-Strike were on
var stamina_free := false            # tests/developer: Stamina never drains
var mouse_cd := 0.0
var paused := false
var zone: Zone = Zone.NEW_GROUND
var coin_scale := 1.0                # Trail Memory per-kill coin scale on Cruise floors
var blitz_overrun := false           # army melts the whole Blitz floor at once
var blitz_rest: Array = []           # Blitz guard: leftover enemies grouped by wave, fought as normal waves
var dev_bonus: Dictionary = {}       # tests/developer: extra stat source "dev" {stat: value}
var card_open := false               # Card Pick screen is open (the game waits)
var frenzy_t := 0.0                  # Soul Siphon: damage window after an execute
var overheal := 0.0                  # Circle of Rebirth: overflow heal, fading over overheal_window_s
var chain_n := 0                     # Chain Strike: Mouse strikes counted
var heal_acc := 0.0                  # integer rule: fraction of healing waiting to become a whole point
var intro_left := 0.0               # Revive intro: real seconds the run still waits before its first step (display only)
var floor_snapshot: Dictionary = {}  # run state at the start of the current floor (save resumes from it; GDD 14.3)
var _stats_dirty := true


## Runs combat steps at the fixed rate, speed times per frame.
func _physics_process(_delta: float) -> void:
	if run == null or paused or card_open or state == State.IDLE or state == State.END:
		return
	if intro_left > 0.0:   # the hero's Revive clip plays; nothing moves and no Stamina is spent
		intro_left -= _delta
		return
	for i in speed:
		combat_step(DT)
		if state == State.END:
			return


## Starts a new run from floor 1 with 0 MonCoin (Revive, GDD 2.4).
func start_run() -> void:
	run = RunState.new()
	run.record_boss = Profile.record_boss()
	run.record_at_start = Profile.endless_record
	run.floor_num = 1
	_reset_run_side()
	_stats_dirty = true
	_refresh_stats()
	run.hero_hp = run.max_hp
	run.stamina = run.max_stamina
	blitz_rest = []
	EventBus.currency_changed.emit(&"moncoin", 0.0)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	_begin_floor()


## Revive: holds the fresh run for revive_pause_s while the hero's intro clip plays (real time, display only; the
## simulation and its clocks do not move). kind: revive, or get_up after a death.
func begin_intro(kind: StringName) -> void:
	intro_left = float(GameData.P["revive_pause_s"])
	EventBus.run_intro.emit(kind, intro_left)


## Clears the per-run helpers of RunManager (combat, army, card timers).
func _reset_run_side() -> void:
	combat.clear()
	army = Army.new()
	mouse_cd = 0.0
	click_left = 0.0
	bolts.clear()
	frenzy_t = 0.0
	overheal = 0.0
	chain_n = 0
	heal_acc = 0.0
	card_open = false
	paused = false
	intro_left = 0.0
	floor_snapshot = {}


## Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and
## the floor's NodeCoin already paid (that part is not paid twice).
func resume(saved: Dictionary) -> void:
	var snap: Dictionary = saved["snapshot"]
	var live: Dictionary = saved["live"]
	run = RunState.new()
	run.unpack(snap["run"])
	run.unpack(live)
	_reset_run_side()
	continuous_wave = bool(snap.get("continuous_wave", true))
	var rng: Dictionary = snap["rng"]
	RNG.set_states({"combat": str(rng["combat"]).to_int(), "card": str(live["card_rng"]).to_int(),
		"twin": str(live["twin_rng"]).to_int()})
	_stats_dirty = true
	_refresh_stats()
	if not (snap["run"] as Dictionary).has("stamina"):   # a save from before Stamina existed
		run.stamina = run.max_stamina
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	_begin_floor()
	run.nc_floor_paid = float(live.get("nc_floor_paid", 0.0))


## The run part of the save: floor snapshot plus live card state; null between runs.
func save_dict() -> Variant:
	if run == null or floor_snapshot.is_empty() or state == State.END or state == State.IDLE:
		return null
	var live := run.pack(RunState.LIVE_KEYS)
	live["nc_floor_paid"] = run.nc_floor_paid
	live["card_rng"] = str(RNG.card_rng.state)
	live["twin_rng"] = str(RNG.twin_rng.state)
	return {"snapshot": floor_snapshot, "live": live}


## Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start).
func suspend() -> void:
	paused = false
	card_open = false
	combat.clear()
	_enter(State.IDLE)


## Ends the run safely (Retreat button).
func retreat() -> void:
	if run != null and state != State.END and state != State.IDLE:
		_end(&"retreat")


## Recomputes hero max HP after a Vitality change (a whole number, GDD 3.9).
func refresh_hero_max_hp() -> void:
	run.max_hp = Formulas.hero_max_hp(StatSystem.add("hero_hp_add"), run.level("hero_vitality"), StatSystem.mult("hero_hp_pct"))


## Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6).
func refresh_max_stamina() -> void:
	run.max_stamina = Formulas.max_stamina(StatSystem.add("stamina_add"), StatSystem.mult("stamina_pct"),
		Formulas.stamina_steps(Profile.record_boss()))


## Stamina is draining now: waves, wave gaps and floor transitions cost Stamina; Blitz floors and Boss fights do not.
func stamina_draining() -> bool:
	if run == null or stamina_free:
		return false
	match state:
		State.WAVE, State.WAVE_GAP:
			return true
		State.FLOOR_TRANSITION:
			return zone != Zone.BLITZ and run.floor_num < Formulas.max_floor(Profile.rebirths, Profile.crown)
	return false


## Stamina spent per second on the current floor (region rate x Node multiplier); also shown on the HUD.
func stamina_drain_per_s() -> float:
	return Formulas.stamina_drain(run.floor_num) * Formulas.stamina_drain_mult(StatSystem.mult("stamina_drain_pct"))


## Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended.
func _stamina_tick(dt: float) -> bool:
	if not stamina_draining():
		return false
	run.stamina = maxf(0.0, run.stamina - stamina_drain_per_s() * dt)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	if run.stamina > 0.0:
		return false
	_end(&"exhausted")
	return true


## A Boss kill or Boss Pass refills Stamina (boss_kill_stamina_pct of the maximum).
func _refill_stamina() -> void:
	run.stamina = maxf(run.stamina, Formulas.round_stat(run.max_stamina * float(GameData.P["boss_kill_stamina_pct"])))
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)


## One fixed combat step in the GDD 15.4 order.
func combat_step(dt: float) -> void:
	_refresh_stats()
	run.time += dt
	state_t += dt
	Profile.stats["play_seconds"] = float(Profile.stats["play_seconds"]) + dt
	if _stamina_tick(dt):
		return
	match state:
		State.WAVE_GAP:
			army.tick(dt, combat, run.max_hp)   # no enemies: Majimon reload between waves
			_mouse_tick(dt, false)
			if state_t >= _wave_gap():
				if zone == Zone.BLITZ:
					_next_rest_group()
				else:
					_start_wave(wave + 1)
			_hero_tick(dt, 0.0)
			return
		State.FLOOR_TRANSITION:
			army.tick(dt, combat, run.max_hp)
			_mouse_tick(dt, false)
			if state_t >= _transition_time():
				run.floor_num += 1
				_begin_floor()
			return
	# 1-2 spawn and move
	combat.advance(dt)
	if state == State.BLITZ and blitz_overrun and state_t >= float(GameData.P["blitz_overrun_floor_s"]):
		for e in combat.enemies:
			e["hp"] = 0.0
	# 3-5 targets, mouse, Majimon attacks and skills
	_mouse_tick(dt)
	_card_tick(dt)
	var heal := army.tick(dt, combat, run.max_hp)
	if heal > 0.0:
		_heal(heal)
	# 6 status effects (DoT, timers, Execute)
	combat.status_tick(dt)
	if combat.executed > 0:
		_on_executes(combat.executed)
		combat.executed = 0
	# 7 deaths and coins
	_collect_dead()
	# 8-10 rage, enemy attacks, hero health
	var incoming := combat.enemy_attacks(dt, rage_mult(), damage_reduction(), StatSystem.mult("ranged_dmg_taken_pct"))
	incoming += _boss_kit_tick(dt)
	_hero_tick(dt, incoming)
	if state == State.END:
		return
	# Blitz guard: unfinished Blitz floor sends its leftovers as normal, harmful waves
	if state == State.BLITZ and not combat.enemies.is_empty() and state_t >= float(GameData.P["blitz_guard_s"]):
		_blitz_guard()
		return
	# 11 wave end (a boss kill already moved the state on)
	if (state == State.WAVE or state == State.BLITZ) and combat.enemies.is_empty():
		_on_segment_cleared()


## Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits;
## Wave Blast delays the front-row Majimon skills.
func _boss_kit_tick(dt: float) -> float:
	var ai := combat.boss_ai
	if ai == null:
		return 0.0
	var res := ai.tick(dt, combat)
	if float(res["skill_delay"]) > 0.0:
		army.delay_front_skills(float(res["skill_delay"]))
	var total := 0.0
	for m: float in res["hits"]:
		var per := float(ai.boss["dmg"]) * m * (1.0 - damage_reduction()) * rage_mult()
		total += CombatSim.whole(maxf(float(GameData.P["min_damage_per_hit"]), per))
	return total


## A manual click at a world point. It strikes at once when the cooldown is over; otherwise it waits at most
## mouse_click_buffer_s and is then dropped, so a fast double click never turns into a late strike (GDD 3.7).
func click(at: Vector2) -> void:
	if run == null or paused or card_open or state == State.IDLE or state == State.END:
		return
	click_at = at
	click_left = float(GameData.P["mouse_click_buffer_s"])


## Mouse strike (GDD 3.7): a manual click or Auto-Strike under the cursor casts a spell when the cooldown is over, and
## spells in flight land. fighting = false (between waves): only manual clicks cast.
func _mouse_tick(dt: float, fighting := true) -> void:
	var P := GameData.P
	mouse_cd = maxf(0.0, mouse_cd - dt)
	_bolt_tick(dt)
	var fire := click_left > 0.0
	click_left = maxf(0.0, click_left - dt)
	var target := click_at
	if fighting and not fire:
		if force_auto_strike:
			var act := combat.active()
			if not act.is_empty():
				target = CombatSim.pos_of(_sim_mouse_target(act))
				fire = true
		elif StatSystem.flag("auto_strike") and cursor_inside:
			target = cursor
			fire = true
	if mouse_cd > 0.0 or not fire:
		return
	click_left = 0.0
	mouse_cd = mouse_interval()
	_cast(target)


## Seconds between two Mouse strikes right now.
func mouse_interval() -> float:
	return 1.0 / (float(GameData.P["mouse_strike_rate"]) * StatSystem.mult("speed_all_pct"))


## True while the Mouse strike hits one target only: no Mouse area bonus yet (GDD 3.7).
func mouse_single() -> bool:
	return StatSystem.mult("mouse_area_pct") <= 1.0 + 1.0e-6


## Casts one Mouse strike at a world point: the spell leaves the hero and lands after mouse_bolt_s. A single-target
## spell follows the enemy under the point; a boss projectile under the point is aimed at first.
func _cast(target: Vector2) -> void:
	var P := GameData.P
	var single := mouse_single()
	var aimed: Dictionary = {}
	var base := float(P["mouse_base_radius_px"])
	if single and not (combat.boss_ai != null and combat.boss_ai.projectile_near(target, base)):
		aimed = combat.pick(target)
	bolts.append({
		"at": target, "e": aimed, "single": single, "radius": base * StatSystem.mult("mouse_area_pct"),
		"left": float(P["mouse_bolt_s"]), "total": float(P["mouse_bolt_s"]),
	})
	EventBus.mouse_cast.emit(target)


## Moves the spells in flight (a single-target spell follows its enemy) and lands those that arrive.
func _bolt_tick(dt: float) -> void:
	if bolts.is_empty():
		return
	var flying: Array[Dictionary] = []
	for b in bolts:
		var e: Dictionary = b["e"]
		if not e.is_empty() and float(e["hp"]) > 0.0:
			b["at"] = CombatSim.pos_of(e)
		b["left"] = float(b["left"]) - dt
		if float(b["left"]) > 0.0:
			flying.append(b)
		else:
			_land(b)
	bolts = flying


## A Mouse spell lands: damage to its target (single) or to every enemy in its circle (area), Chain Strike, and boss
## projectiles shot down.
func _land(b: Dictionary) -> void:
	var P := GameData.P
	var at: Vector2 = b["at"]
	var single := bool(b["single"])
	var radius := float(P["mouse_base_radius_px"]) if single else float(b["radius"])
	var struck: Array[Dictionary] = []
	if single:
		var e: Dictionary = b["e"]
		if not e.is_empty() and (float(e["hp"]) <= 0.0 or not combat.holds(e)):
			e = combat.pick(at)   # the target fell on the way: whoever stands there now
		if not e.is_empty():
			struck.append(e)
	else:
		struck = combat.in_radius(at, radius)
	EventBus.mouse_struck.emit(at, radius)
	for e in struck:
		var raw := _mouse_damage(bool(e["boss"]))
		if bool(e["ranged"]):
			raw *= StatSystem.mult("mouse_vs_ranged_pct")   # Backline Hunter
		var crit := RNG.combat_rng.randf() < clampf(float(P["mouse_crit_base"]) + StatSystem.add("crit_chance_add"), 0.0, float(P["crit_chance_cap"]))
		if crit:
			raw *= float(P["crit_damage_base"]) + StatSystem.add("crit_damage_add")
		var d := combat.hit(e, raw, true, false, crit)
		EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, crit)
	_chain_strike(at, struck)
	if combat.boss_ai != null and not (single and not struck.is_empty()):
		for p in combat.boss_ai.mouse_hit(at, radius, _mouse_damage(true)):
			EventBus.projectile_destroyed.emit(p)


## Mouse target of the simulated player (sim.fight): the nearest Back Row enemy while a front row stands (Majimon
## cannot reach it), otherwise the nearest enemy.
func _sim_mouse_target(act: Array[Dictionary]) -> Dictionary:
	var back: Dictionary = {}
	var front := false
	for e in act:
		if bool(e["ranged"]):
			if back.is_empty():
				back = e
		else:
			front = true
	return back if front and not back.is_empty() else act[0]


## Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle.
func _chain_strike(at: Vector2, struck: Array[Dictionary]) -> void:
	var P := GameData.P
	var v := StatSystem.raw("chain_strike")
	if v <= 0.0:
		return
	chain_n += 1
	if chain_n % int(P["chain_strike_every"]) != 0:
		return
	var near: Array[Dictionary] = []
	for e in combat.active():
		if float(e["hp"]) > 0.0 and not struck.any(func(s: Dictionary) -> bool: return is_same(s, e)):
			near.append(e)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return CombatSim.pos_of(a).distance_squared_to(at) < CombatSim.pos_of(b).distance_squared_to(at))
	for e in near.slice(0, int(P["chain_strike_targets"])):
		var d := combat.hit(e, _mouse_damage(bool(e["boss"])) * v, false)
		EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, false)
		EventBus.card_effect.emit(&"chain", CombatSim.pos_of(e), 0.0)


## Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier.
func _card_tick(dt: float) -> void:
	var P := GameData.P
	frenzy_t = maxf(0.0, frenzy_t - dt)
	overheal = maxf(0.0, overheal - overheal * dt / float(P["overheal_window_s"]))
	var m := 1.0
	if frenzy_t > 0.0:
		m *= 1.0 + StatSystem.raw("execute_frenzy")
	var cap := StatSystem.raw("overheal_to_dmg")
	if cap > 0.0 and run.max_hp > 0.0:
		m *= 1.0 + minf(cap, overheal / run.max_hp)
	combat.mods["all"] = m


## Heals the hero in whole points (the fraction waits in heal_acc); the part above max HP feeds Circle of Rebirth.
func _heal(amount: float) -> void:
	heal_acc += amount
	amount = floorf(heal_acc)
	heal_acc -= amount
	if amount <= 0.0:
		return
	var room := maxf(0.0, run.max_hp - run.hero_hp)
	if amount > room:
		overheal += amount - room
	run.hero_hp = minf(run.max_hp, run.hero_hp + amount)


## Executes this step: Circle of Rebirth heal, Soul Siphon frenzy.
func _on_executes(n: int) -> void:
	var heal := StatSystem.raw("execute_heal")
	if heal > 0.0:
		_heal(heal * n * run.max_hp)
	if StatSystem.raw("execute_frenzy") > 0.0:
		frenzy_t = float(GameData.P["frenzy_duration_s"])
		EventBus.card_effect.emit(&"frenzy", CombatSim.HERO_POS, 0.0)


## Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick.
func _card_mods() -> Dictionary:
	var P := GameData.P
	var k := CardOffer.stacks_with(run, "chill_field")
	return {
		"mark_bonus": StatSystem.raw("mark_bonus"),
		"low_hp": StatSystem.mult("dmg_vs_low_hp_pct"),
		"slowed": StatSystem.mult("dmg_vs_slowed_pct"),
		"zero_res": StatSystem.mult("true_dmg_at_zero_resist"),
		"rooted": StatSystem.mult("dmg_vs_rooted_pct"),
		"all": float(combat.mods.get("all", 1.0)),
		"chill": StatSystem.add("chill_field"),
		"chill_radius": float(P["chill_radius_px"]) * (1.0 + float(P["chill_area_per_stack"]) * (k - 1)) if k > 0 else 0.0,
		"permafrost": StatSystem.flag("permafrost"),
		"magma": StatSystem.raw("magma_tempest"),
		"poison_wave": StatSystem.flag("stun_poison_wave"),
	}


## Mouse hit damage before crit and resistance (GDD 3.7).
func _mouse_damage(vs_boss: bool) -> float:
	var m := (float(GameData.P["mouse_base_damage"]) + StatSystem.add("mouse_dmg_add")) * Formulas.M(run.level("mouse_attack")) \
		* StatSystem.mult("mouse_dmg_pct") * StatSystem.mult("dmg_all_pct")
	if vs_boss:
		m *= StatSystem.mult("boss_dmg_pct")
	return m


## Removes dead enemies and pays coins (NodeCoin goes to the profile at once).
func _collect_dead() -> void:
	var F := run.floor_num
	var vamp := StatSystem.raw("heal_per_10_kills")
	for e in combat.take_dead():
		run.kills += 1
		Profile.stats["kills"] = int(Profile.stats["kills"]) + 1
		var lucky := 2.0 if RNG.combat_rng.randf() < StatSystem.add("lucky_drop") else 1.0
		var units := float(e["coin"]) * coin_scale if not bool(e["boss"]) else Formulas.boss_coin_mult(F)
		if bool(e.get("crit_hit", false)):
			units *= 1.0 + StatSystem.raw("crit_coin_bonus")   # Golden Crit
		combat.spread_burn(e, int(StatSystem.raw("burn_spread")))   # Wildfire Spread
		if vamp > 0.0 and run.kills % int(GameData.P["vampiric_kills"]) == 0:
			_heal(vamp * run.max_hp)   # Vampiric Harvest
			EventBus.card_effect.emit(&"vampiric", CombatSim.HERO_POS, 0.0)
		var mc := _pay(units * lucky)
		EventBus.enemy_fell.emit(CombatSim.pos_of(e), StringName(str(e["role"])), bool(e["boss"]))
		EventBus.enemy_killed.emit(StringName(str(e["role"])), mc, bool(e["boss"]))
		if bool(e["boss"]):
			combat.dismiss_adds()
			combat.boss_ai = null
			_on_boss_killed()
	Spending.auto_spend(run)


## Pays front-equivalent coin units of the current floor; returns the MonCoin paid.
func _pay(units: float) -> float:
	var P := GameData.P
	var F := run.floor_num
	var mc := Formulas.moncoin(F) * units * StatSystem.mult("moncoin_pct") \
		* pow(float(P["rebirth_moncoin_mult"]), Profile.rebirths)
	var nc := Formulas.nodecoin(F, Profile.has_rb("rb_node_overflow")) * units * StatSystem.mult("nodecoin_pct") \
		* pow(float(P["rebirth_nodecoin_mult"]), Profile.rebirths)
	mc = CombatSim.whole(mc)   # whole coins (weighted rounding, GDD 3.9)
	nc = CombatSim.whole(nc)
	run.moncoin += mc
	if FusionTable.unlocked():   # Fusion Reserve: this share of income is kept for Fusion fees (GDD 5.4)
		run.fusion_bank += mc * float(Profile.automation["fusion_reserve"])
	# a resumed floor pays only the NodeCoin above what this floor already paid before the quit (GDD 14.3)
	run.nc_floor_seen += nc
	var give := maxf(0.0, run.nc_floor_seen - run.nc_floor_paid)
	run.nc_floor_paid += give
	run.nc_earned += give
	Profile.add_nodecoin(give)
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return mc


## Hero HP regenerated per second (capped share of max HP); also shown on the HUD.
func regen_per_s() -> float:
	var cap := float(GameData.P["regen_cap_endless" if _endless() else "regen_cap"])
	return minf(cap, StatSystem.raw("regen_pct") * StatSystem.mult("regen_mult_pct")) * run.max_hp


## Regen then damage; Second Wind once per run; death ends the run.
func _hero_tick(dt: float, incoming: float) -> void:
	var P := GameData.P
	_heal(regen_per_s() * dt)
	run.hero_hp -= incoming
	if run.hero_hp <= 0.0:
		if StatSystem.flag("second_wind") and not run.second_wind_used:
			run.second_wind_used = true
			run.hero_hp = Formulas.round_stat(run.max_hp * float(P["second_wind_hp"]))
		else:
			run.hero_hp = 0.0
			EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)
			_end(&"death")
			return
	EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)


## Wave or boss rage multiplier for the current segment (GDD 3.4).
func rage_mult() -> float:
	var P := GameData.P
	if state == State.BLITZ:
		return 1.0
	var pre := "boss" if state == State.BOSS else "wave"
	var start := float(P[pre + "_rage_start_s"])
	if state_t <= start:
		return 1.0
	return pow(float(P[pre + "_rage_mult"]), 1 + int(floor((state_t - start) / float(P[pre + "_rage_step_s"]))))


## Hero damage reduction from armor (capped); also shown on the HUD.
func damage_reduction() -> float:
	return minf(float(GameData.P["armor_cap_endless" if _endless() else "armor_cap"]), StatSystem.raw("armor_pts"))


## The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1).
func _endless() -> bool:
	return run != null and run.floor_num > int(GameData.P["act2_last_floor"])


## Seconds between waves (Continuous Wave node shortens it).
func _wave_gap() -> float:
	var P := GameData.P
	var gap := float(P["wave_gap_s"])
	if continuous_wave and StatSystem.flag("continuous_wave"):
		gap = float(P["continuous_wave_gap_s"])
	if zone != Zone.NEW_GROUND:
		gap = minf(gap, float(P["cruise_wave_gap_s"]))
	return gap


## Floor transition time by zone (Blitz / Cruise / normal).
func _transition_time() -> float:
	var P := GameData.P
	match zone:
		Zone.BLITZ:
			return float(P["blitz_floor_transition_s"])
		Zone.CRUISE:
			return float(P["cruise_floor_transition_s"])
	return float(P["floor_transition_s"])


## Sets up a new floor and picks its Momentum Climb zone (GDD 2.4).
func _begin_floor() -> void:
	var P := GameData.P
	var F := run.floor_num
	var B := run.record_boss
	floor_snapshot = {"run": run.pack(RunState.SNAPSHOT_KEYS), "rng": {"combat": str(RNG.combat_rng.state)},
		"continuous_wave": continuous_wave}
	run.nc_floor_paid = 0.0
	run.nc_floor_seen = 0.0
	SaveManager.request_save()
	_stats_dirty = true   # region advantage changes with the floor
	_refresh_stats()
	var density := int(StatSystem.add("wave_density"))
	coin_scale = 1.0
	blitz_rest = []
	waves_this_floor = int(P["waves_per_floor"])
	if F <= Formulas.blitz_last_floor(B, int(StatSystem.add("blitz_level")), Profile.has_rb("rb_swift_return")):
		zone = Zone.BLITZ
		run.blitz_floors += 1
		_start_blitz()
		return
	if F <= B:
		zone = Zone.CRUISE
		waves_this_floor = Formulas.trail_waves(StatSystem.add("trail_thin"))
		coin_scale = Formulas.trail_coin_scale(density, F, waves_this_floor)
	else:
		zone = Zone.NEW_GROUND
	_start_wave(0)


## Blitz: the floor's waves come together, fast and harmless; overrun if the army melts it at once.
func _start_blitz() -> void:
	var P := GameData.P
	combat.clear()
	var spd := StatSystem.mult("enemy_speed_pct") * float(P["blitz_enemy_speed_mult"]) \
		* (float(P["swift_return_speed_mult"]) if Profile.has_rb("rb_swift_return") else 1.0)
	for w in waves_this_floor:
		combat.add_wave(run.floor_num, w, int(StatSystem.add("wave_density")), spd, w * float(P["blitz_wave_stagger_s"]), true,
			Profile.asc)
	blitz_overrun = army_dps() * float(P["blitz_overrun_s"]) >= combat.total_hp()
	wave = 0
	_enter(State.BLITZ)


## Expected total damage per second of Mouse and army (sim.army_total_dps), used for Blitz overrun.
func army_dps() -> float:
	var pw := Army.expected(run, run.floor_num, false, force_auto_strike)
	return float(pw["mouse_st"]) + float(pw["maj_st"]) + float(pw["mouse_aoe_sum"]) + float(pw["maj_aoe_sum"])


## Blitz guard fired: group the leftovers by wave and fight them as normal waves.
func _blitz_guard() -> void:
	var groups := {}
	for e in combat.enemies:
		var w := int(e["wave"])
		if not groups.has(w):
			groups[w] = []
		(groups[w] as Array).append(e)
	var keys := groups.keys()
	keys.sort()
	blitz_rest = []
	for k: int in keys:
		blitz_rest.append(groups[k])
	EventBus.blitz_ended.emit(run.floor_num)
	_next_rest_group()


## Sends the next leftover Blitz group as a normal, harmful wave.
func _next_rest_group() -> void:
	var P := GameData.P
	var g: Array = blitz_rest.pop_front()
	combat.clear()
	for j in g.size():
		var e: Dictionary = g[j]
		var r: Dictionary = GameData.roles[str(e["role"])]
		e["dist"] = float(P["spawn_distance_px"])
		e["spawn"] = j * float(P["slot_stagger_s"])
		e["speed"] = float(r["speed"]) * StatSystem.mult("enemy_speed_pct")
		e["harmless"] = false
		e["atk"] = RNG.combat_rng.randf() * float(r["interval"])
		combat.enemies.append(e)
	wave = int(g[0]["wave"])
	_enter(State.WAVE)


## Spawns wave w of the current floor.
func _start_wave(w: int) -> void:
	wave = w
	combat.clear()
	combat.add_wave(run.floor_num, w, int(StatSystem.add("wave_density")), StatSystem.mult("enemy_speed_pct"), 0.0, false,
		Profile.asc)
	_enter(State.WAVE)


## Called when every enemy of the current segment is dead.
func _on_segment_cleared() -> void:
	EventBus.wave_cleared.emit(run.floor_num, wave)
	var more := not blitz_rest.is_empty() if zone == Zone.BLITZ else wave + 1 < waves_this_floor
	if state == State.WAVE and more:
		_enter(State.WAVE_GAP)
		return
	if Formulas.is_boss_floor(run.floor_num):
		if Profile.boss_killed_cycle.has(run.floor_num):
			_boss_pass()
			return
		combat.clear()
		combat.add_boss(run.floor_num, StatSystem.mult("enemy_speed_pct"), Profile.asc)
		_enter(State.BOSS)
		return
	_floor_done()


## Developer: jump straight to the boss of floor F (manual tests and screenshots).
func dev_boss(F: int) -> void:
	run.floor_num = F
	_begin_floor()
	combat.clear()
	combat.add_boss(F, StatSystem.mult("enemy_speed_pct"), Profile.asc)
	_enter(State.BOSS)


## Boss Pass: a boss already killed this cycle steps aside; coins, full heal, full Stamina and the Endless Ascension charge, no
## MutateCoin or RC (GDD 2.4, 8.3).
func _boss_pass() -> void:
	var F := run.floor_num
	_pay(Formulas.boss_coin_mult(F))
	run.asc_charges += Formulas.asc_charge(F, run.record_at_start)
	run.hero_hp = maxf(run.hero_hp, Formulas.round_stat(run.max_hp * float(GameData.P["boss_kill_heal_pct"])))
	_refill_stamina()
	run.bosses_passed += 1
	SaveManager.request_save()
	EventBus.boss_passed.emit(F)
	Spending.auto_spend(run)
	_floor_done()


## Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and
## Ascension charge -> full heal -> record boss. The gate boss ends the run for Rebirth; the F200 boss drops the Relic
## and ends it with the Crown; the F999 Final Boss completes Eternity (GDD 8.1).
func _on_boss_killed() -> void:
	var F := run.floor_num
	var first := not Profile.boss_killed_cycle.has(F)
	if first:
		Profile.boss_killed_cycle.append(F)
		var mc := Formulas.boss_mutatecoin(Profile.mutate_tier())
		Profile.add_mutatecoin(mc)
		run.mc_earned += mc
	if not Profile.boss_killed_ever.has(F):
		Profile.boss_killed_ever.append(F)
	run.asc_charges += Formulas.asc_charge(F, run.record_at_start)
	if F > int(GameData.P["act2_last_floor"]) and F > Profile.endless_rewarded:   # F999 pays none but is recorded
		var rc := Formulas.endless_rc_gain(F, Profile.endless_rewarded)
		Profile.endless_rewarded = F
		Profile.rebirthcoin += rc
		Profile.rc_earned += rc
		run.rc_earned += rc
		EventBus.currency_changed.emit(&"rebirthcoin", float(Profile.rebirthcoin))
	var secs := float(Profile.stats["best_boss_kill_seconds"])
	if state == State.BOSS and (secs <= 0.0 or state_t < secs):
		Profile.stats["best_boss_kill_seconds"] = state_t
	SaveManager.request_save()
	run.hero_hp = maxf(run.hero_hp, Formulas.round_stat(run.max_hp * float(GameData.P["boss_kill_heal_pct"])))
	refresh_max_stamina()   # a new Record Boss may add a Max Stamina step
	_refill_stamina()
	EventBus.boss_killed.emit(F, first)
	if F == int(GameData.P["act2_last_floor"]) and not Profile.crown:   # end of Act 2: rights still waiting are applied, no reset
		Profile.grant_rebirth_steps(Profile.rebirth_rights())
		Profile.take_relic()
		_end(&"crown")
		return
	if Profile.rebirths == 0 and F >= Formulas.gate_floor(0) and not Profile.crown:   # end of Act 1: the run ends, Rebirth waits
		_end(&"gate")
		return
	if first and not Profile.crown and F >= Formulas.gate_floor(Profile.rebirths) and F < int(GameData.P["act2_last_floor"]):
		EventBus.rebirth_right_earned.emit(Profile.rebirth_rights())   # Act 2 step boss: a right is banked, the run goes on
	if F == int(GameData.P["endless_last_floor"]):
		Profile.eternity_complete = true
		_end(&"f999")
		return
	_floor_done()


## Floor finished: card right every card_every_floors floors, then the floor transition.
func _floor_done() -> void:
	EventBus.floor_cleared.emit(run.floor_num)
	if run.floor_num % int(GameData.P["card_every_floors"]) == 0 and run.floor_num > run.last_card_floor:
		run.card_floors.append(run.floor_num)
		run.last_card_floor = run.floor_num   # a floor replayed after a quit grants no second right
		EventBus.card_earned.emit(run.pending_cards())
		auto_pick_cards()
		SaveManager.request_save()
	if run.floor_num >= Formulas.max_floor(Profile.rebirths, Profile.crown):
		_end(&"cap")
		return
	combat.clear()
	_enter(State.FLOOR_TRANSITION)


## Ends the run and updates the profile. The very first run always leaves at least the Root price (GDD 6.2).
func _end(reason: StringName) -> void:
	run.death_reason = reason
	run.death_floor = run.floor_num
	run.cards_unpicked = run.pending_cards()
	card_open = false
	intro_left = 0.0
	if Profile.runs == 0 and Profile.node_level("awakening") == 0:
		var root_cost := float(GameData.node_by_id["awakening"]["costs"][0])
		if Profile.nodecoin < root_cost:
			run.nc_earned += root_cost - Profile.nodecoin
			Profile.add_nodecoin(root_cost - Profile.nodecoin)
	Profile.runs += 1
	Profile.best_floor = maxi(Profile.best_floor, run.floor_num)
	if Profile.crown and reason != &"crown":   # Endless progress (GDD 8.2)
		Profile.asc += run.asc_charges
		Profile.endless_record = maxi(Profile.endless_record, run.floor_num)
	Profile.stats["best_run_blitz_floors"] = maxi(int(Profile.stats["best_run_blitz_floors"]), run.blitz_floors)
	if Profile.has_rb("rb_auto_node"):   # Auto-Node Architect (GDD 7.3)
		Profile.fill_template(Profile.node_template)
	_enter(State.END)
	SaveManager.request_save()
	EventBus.run_ended.emit(reason, run.floor_num)


## Auto-Pick Cards is bought and its Auto strip switch is on.
func auto_pick_on() -> bool:
	return StatSystem.flag("auto_pick_cards") and bool(Profile.automation["cards"])


## The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1).
## Empty when no right waits or no card can be offered.
func card_offer() -> Array[String]:
	if run == null or run.pending_cards() == 0:
		return []
	if run.offer.is_empty():
		run.offer = CardOffer.generate(run, CardOffer.choices())
		run.rerolls_left = int(StatSystem.add("card_rerolls"))
		run.double_left = false
		EventBus.card_offered.emit(run.offer, run.rerolls_left)
		SaveManager.request_save()
	return run.offer


## Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more
## pick; otherwise the right is used up.
func pick_card(id: String, auto := false) -> void:
	if run == null or not run.offer.has(id):
		return
	run.cards[id] = int(run.cards.get(id, 0)) + 1
	mark_dirty()
	Profile.bump("cards_picked")
	if str(GameData.card_by_id[id]["rarity"]) == "mythic":
		Profile.bump("mythic_cards")
	SaveManager.request_save()
	EventBus.card_picked.emit(id, auto)
	if not run.double_left and StatSystem.flag("double_card") \
			and RNG.card_rng.randf() < float(GameData.P["double_card_chance"]):
		var rest: Array[String] = []
		for c in run.offer:
			if c != id and CardOffer.eligible(GameData.card_by_id[c], run):
				rest.append(c)
		if not rest.is_empty():
			run.offer = rest
			run.double_left = true
			return
	run.card_floors.pop_front()
	run.offer = []
	run.double_left = false
	run.rerolls_left = 0


## Card Reroll Node: a fresh offer for the same right (not during a Double Card pick).
func reroll_cards() -> void:
	if run == null or run.rerolls_left <= 0 or run.double_left or run.offer.is_empty():
		return
	run.rerolls_left -= 1
	run.offer = CardOffer.generate(run, CardOffer.choices())
	EventBus.card_offered.emit(run.offer, run.rerolls_left)
	SaveManager.request_save()


## Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included).
func auto_pick_cards() -> void:
	if run == null or state == State.END:
		return
	while auto_pick_on() and run.pending_cards() > 0:
		var offer := card_offer()
		if offer.is_empty():
			return
		pick_card(CardOffer.auto_pick(offer), true)


## The only place that changes state.
func _enter(s: State) -> void:
	state = s
	state_t = 0.0
	EventBus.run_state_changed.emit(s)


## Rebuilds stats when sources changed (once per step at most).
func _refresh_stats() -> void:
	if not _stats_dirty:
		return
	_stats_dirty = false
	StatSystem.rebuild(run)
	for k: String in dev_bonus:
		StatSystem.put("dev", k, float(dev_bonus[k]))
	refresh_hero_max_hp()
	refresh_max_stamina()
	army.rebuild(run, run.floor_num)
	combat.execute = army.execute
	combat.mods = _card_mods()


## Marks stats dirty when the Node tree or the army changes.
func _ready() -> void:
	EventBus.nodes_changed.connect(mark_dirty)
	EventBus.army_changed.connect(mark_dirty)


## Stats, passives and army shooters rebuild before the next combat step.
func mark_dirty() -> void:
	_stats_dirty = true
