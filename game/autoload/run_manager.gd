## Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5).
extends Node

## Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). PREP is the Revive stop
## before the start floor (Start Floor); FIGHT is a floor's enemy stream (GDD 2.3: no waves); OVERRUN is a floor the
## army melts at once (GDD 2.4).
enum State { IDLE, PREP, FIGHT, BOSS, FLOOR_TRANSITION, END, OVERRUN }
## Momentum Climb zone of the current floor (GDD 2.4); the skipped floors below the start floor are never played.
enum Zone { NEW_GROUND, CRUISE }

## Fixed simulation step (60 Hz physics).
const DT := 1.0 / 60.0
## Auto-buy looks at the shop at most this often in a fight (seconds; a step-by-step check costs too much with hordes).
const SPEND_EVERY_S := 0.1

var state: State = State.IDLE
var run: RunState = null
var combat := CombatSim.new()
var army := Army.new()
## Damage meter of the current run (DPS meter, GDD 12.2): who dealt how much.
var meter := DamageMeter.new()
## Hero skills of the current run (cooldowns and timed effects; GDD 3.10).
var skills := HeroSkills.new()
var speed := 1                       # x1 / x2 / x4: steps per physics frame
var floor_count := 0                 # enemy slots of the current floor (Trail Memory thins Cruise floors)
var floor_creatures := 0             # creatures of the current floor's stream (pack members; HUD progress)
var state_t := 0.0                   # time spent in the current state
var cursor := Vector2(-9999, -9999)  # mouse position in world pixels
var cursor_inside := false
var dev_cursor := Vector2.INF        # developer: a fixed cursor position in world pixels (screenshots)
var click_at := Vector2.ZERO         # world point of the last manual click that cast a spell
var click_cd := 0.0                  # seconds until the next manual click may cast (mouse_click_cap_cps)
var auto_cd := 0.0                   # seconds until the next Auto-Strike spell
var guide_open := false              # a guide holds the game: nothing moves until the player does what it shows
var _clicks: Array[Vector2] = []     # manual clicks waiting for the next combat step
var bolts: Array[Dictionary] = []    # Mouse spells in flight: {at, e (followed enemy or empty), single, radius, left, total}
var force_auto_strike := false       # tests: strike the primary target as if Auto-Strike were on
var stamina_free := false            # tests/developer: Stamina never drains
var force_spend := false             # developer (--autoplay): every spend buys like the sim player, on every floor
var force_floor_start := false       # tests/developer (--autoplay): the Revive stop ends at once, as with Auto Floor Start
var no_overrun := false              # tests: every floor is fought, even when the army could overrun it
var paused := false
var zone: Zone = Zone.NEW_GROUND
var coin_scale := 1.0                # Trail Memory per-kill coin scale on Cruise floors
var overrun := false                 # the current floor fell to Overrun: no Stamina cost and no floor transition
var blitz_to := 0                    # last floor skipped at Revive (0: the run began on floor 1)
var charge_next := 0.0               # Boss charged attack: state_t at which the next one starts
var charge_left := 0.0               # > 0: the Boss is charging, seconds left to break it
var charge_n := 0                    # charges that landed in this fight (each makes the next one stronger)
var weak_at := Vector2.ZERO          # world point of the weak point while charging
var weak_bounds := Rect2()           # world rect the weak point must fall in (set by the world view: clear of the HUD)
var chests: Array[Dictionary] = []   # chests on the field: {pos, left, floor, units}
var dev_bonus: Dictionary = {}       # tests/developer: extra stat source "dev" {stat: value}
var card_open := false               # Card Pick screen is open (the game waits)
var frenzy_t := 0.0                  # Soul Siphon: damage window after an execute
var overheal := 0.0                  # Circle of Rebirth: overflow heal, fading over overheal_window_s
var chain_n := 0                     # Chain Strike: Mouse strikes counted
var heal_acc := 0.0                  # integer rule: fraction of healing waiting to become a whole point
var floor_spent := 0.0               # Stamina spent in this floor's fight (the floor refund is a share of it)
var floor_mc := 0.0                  # MonCoin earned on this floor (kills and boss; not chests): Profile.floor_coin at its end
var intro_left := 0.0               # Revive intro: real seconds the run still waits before its first step (display only)
var floor_snapshot: Dictionary = {}  # run state at the start of the current floor (save resumes from it; GDD 14.3)
var _spend_t := 0.0                  # seconds since auto-buy last looked at the shop in a fight
var _stats_dirty := true


## Runs combat steps at the fixed rate, speed times per frame.
func _physics_process(_delta: float) -> void:
	if run == null or paused or card_open or guide_open or state == State.IDLE or state == State.END:
		return
	if intro_left > 0.0:   # the hero's Revive clip plays; nothing moves and no Stamina is spent
		intro_left -= _delta
		return
	for i in speed:
		combat_step(DT)
		if state == State.END:
			return


## Starts a new run (Revive, GDD 2.4) with 0 Majimon on the chosen start floor (0 = the highest): the finished regions
## below it are skipped (no coins; their card rights come), Head Start gives the MonCoin, and with something to spend
## the run waits in PREP.
func start_run(start := 0) -> void:
	run = RunState.new()
	run.record_boss = Profile.record_boss()
	run.record_at_start = Profile.endless_record
	run.floor_num = 1
	run.resolve = Profile.resolve
	_reset_run_side()
	_stats_dirty = true
	_refresh_stats()
	var S := clampi(start if start > 0 else 1 << 30, 1, max_start_floor())
	@warning_ignore("integer_division")
	S = (S - 1) / int(GameData.P["boss_every"]) * int(GameData.P["boss_every"]) + 1   # a start is always a region's first floor
	run.start_floor = S
	blitz_to = S - 1
	zone = Zone.CRUISE   # the start region was finished before
	for F in range(1, S):
		_skip_floor(F)
	run.floor_num = S
	_stats_dirty = true   # cards and the region advantage of the start floor
	_refresh_stats()
	var hs := StatSystem.add("head_start") + (float(GameData.P["swift_return_head_start"]) if Profile.has_rb("rb_swift_return")
		else 0.0)
	# start purse (decision 13 Dec 2026 (4)): a share of what the skipped floors paid last time; with no record,
	# start_purse_floors floors of income
	var purse := Formulas.start_purse(S, Profile.floor_coin_pairs())
	if purse < 0.0:
		hs += float(GameData.P["start_purse_floors"])
	var mc := CombatSim.whole(purse) if purse > 0.0 else 0.0
	if hs > 0.0:
		mc += CombatSim.whole(Formulas.head_start_moncoin(S, int(StatSystem.add("wave_density")), hs)
			* StatSystem.mult("moncoin_pct") * pow(float(GameData.P["rebirth_moncoin_mult"]), Profile.rebirths))
	run.moncoin += mc
	run.hero_hp = run.max_hp
	run.stamina = run.max_stamina
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	if S > 1:
		EventBus.blitz_finished.emit(1, S - 1, mc, 0.0)
	if run.moncoin > 0.0 or run.pending_cards() > 0:
		_enter_prep()
	else:
		_begin_floor()


## Enemy hit multiplier until the run's first kill (GDD 3.5, decision 12 Dec 2026 (3)): a slow clicker still gets a first NodeCoin.
func first_kill_soft() -> float:
	return float(GameData.P["first_kill_dmg_mult"]) if run != null and run.packs_killed == 0 else 1.0


## The profile's very first run is forgiving (decision 13 Dec 2026 (5)): monster hits x first_run_dmg_mult all run long.
func first_run_soft() -> float:
	return float(GameData.P["first_run_dmg_mult"]) if Profile.runs == 0 else 1.0


## Most one Boss blow may take (decision 13 Dec 2026 (5)): boss_hit_cap_pct of Max HP, boss_hit_cap_milestone_pct on
## milestone floors; a missed charge or a Heavy Strike hurts but is no one-shot.
func boss_hit_cap() -> float:
	var P := GameData.P
	var pct := float(P["boss_hit_cap_milestone_pct"] if Formulas.is_milestone_floor(run.floor_num) else P["boss_hit_cap_pct"])
	return pct * run.max_hp


## Highest floor a run may start on (GDD 2.4, decision 12 Dec 2026 (3): finished regions are not played again): the first
## floor of the region after the highest boss a run of this cycle beat by play (killed or passed; Remembered Path's
## bosses do not count). No Node is needed: a Revive starts there by itself; Head Start only brings more MonCoin.
func max_start_floor() -> int:
	return clampi(Formulas.top_start_floor(Profile.cycle_cleared), 1,
		Formulas.max_floor(Profile.rebirths, Profile.crown) - int(GameData.P["boss_every"]) + 1)   # F100 beaten: F91 until Rebirth


## Floors the Node Tree offers as the start (GDD 2.4): F1 and the first floor of every region up to the first unfinished one.
func start_floors() -> Array[int]:
	var top := max_start_floor()
	var every := int(GameData.P["boss_every"])
	var out: Array[int] = [1]
	var f := every + 1
	while f <= top:
		out.append(f)
		f += every
	return out


## Revive stop (GDD 2.4): the run waits on its start floor, nothing spawns and no Stamina is spent, until Start Floor
## or Auto Floor Start. Its own snapshot covers it: a quit resumes here and nothing is paid twice.
func _enter_prep(snap: Dictionary = {}) -> void:
	if snap.is_empty():
		snap = {"run": run.pack(RunState.SNAPSHOT_KEYS), "rng": {"combat": str(RNG.combat_rng.state)}, "prep": true}
		run.nc_floor_paid = 0.0
		run.nc_floor_seen = 0.0
		SaveManager.request_save()
	floor_snapshot = snap
	zone = Zone.CRUISE if run.floor_num <= run.record_boss else Zone.NEW_GROUND
	combat.clear()
	floor_count = _floor_count(run.floor_num)
	floor_creatures = CombatSim.floor_members(run.floor_num, int(StatSystem.add("wave_density")), floor_count)
	_enter(State.PREP)
	auto_pick_cards()
	# Auto Floor Start spends like Auto-distribute instead (army first; MC Round 3). Without Auto Majimon the stop does not
	# auto-buy at all: Auto-Upgrade alone would pour the start purse into Mouse and Vitality before the army (AG Review 13)
	if not auto_start_on() and Profile.has_rb("rb_auto_recruit"):
		Spending.auto_spend(run)


## Start Floor (HUD button, Auto Floor Start): the Revive stop ends; the hero enters at full health and Stamina
## (purchases and cards may have raised both) and the start floor begins.
func leave_prep() -> void:
	if run == null or state != State.PREP:
		return
	_stats_dirty = true
	_refresh_stats()
	run.hero_hp = run.max_hp
	run.stamina = run.max_stamina
	EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	SaveManager.request_save()
	_begin_floor()


## Auto Floor Start (Node + Auto strip switch, GDD 6): the Revive stop spends like Auto-distribute and ends by itself;
## it waits while a card is unpicked (MC Round 3: it started floors with an empty army).
func auto_start_on() -> bool:
	return force_floor_start or (StatSystem.flag("auto_wave_start") and bool(Profile.automation.get("wave", false)))


## Revive: holds the fresh run for revive_pause_s while the hero's intro clip plays (real time, display only; the
## simulation and its clocks do not move). kind: revive, or get_up after a death.
func begin_intro(kind: StringName) -> void:
	intro_left = float(GameData.P["revive_pause_s"])
	EventBus.run_intro.emit(kind, intro_left)


## Clears the per-run helpers of RunManager (combat, army, card timers).
func _reset_run_side() -> void:
	combat.clear()
	army = Army.new()
	meter = DamageMeter.new()
	combat.meter = meter
	skills = HeroSkills.new()
	chests.clear()
	charge_left = 0.0
	combat.dmg_mult = Formulas.rebirth_enemy_dmg_mult(Profile.rebirths)   # enemies hit harder after every Rebirth
	overrun = false
	click_cd = 0.0
	auto_cd = 0.0
	_clicks.clear()
	guide_open = false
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
	var rng: Dictionary = snap["rng"]
	RNG.set_states({"combat": str(rng["combat"]).to_int(), "card": str(live["card_rng"]).to_int(),
		"twin": str(live["twin_rng"]).to_int()})
	_stats_dirty = true
	_refresh_stats()
	if not (snap["run"] as Dictionary).has("stamina"):   # a save from before Stamina existed
		run.stamina = run.max_stamina
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	if bool(snap.get("prep", false)):
		_enter_prep(snap)
	else:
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


## Recomputes hero max HP (a whole number, GDD 3.9). When it grows in a run (Vitality, a card, a ware, a class whose
## passive joins the field) the current HP grows by the same amount, like Stamina (MC Round 32: a run began at 6.15K / 9.23K).
func refresh_hero_max_hp() -> void:
	var old := run.max_hp
	run.max_hp = Formulas.hero_max_hp(StatSystem.add("hero_hp_add"), run.level("hero_vitality"), StatSystem.mult("hero_hp_pct"))
	if old > 0.0 and run.max_hp > old and run.hero_hp > 0.0 and state != State.IDLE and state != State.END:
		run.hero_hp = minf(run.max_hp, run.hero_hp + run.max_hp - old)
		EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)


## Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6). When it grows in a
## run (a Merchant's Trail Ration, a card, a new Stamina step) the current Stamina grows by the same amount, so the
## gain shows at once.
func refresh_max_stamina() -> void:
	var old := run.max_stamina
	run.max_stamina = Formulas.max_stamina(StatSystem.add("stamina_add"), StatSystem.mult("stamina_pct"),
		Formulas.stamina_steps(Profile.record_boss()))
	if old > 0.0 and run.max_stamina > old and state != State.IDLE and state != State.END:
		run.stamina = minf(run.max_stamina, run.stamina + run.max_stamina - old)
		EventBus.stamina_changed.emit(run.stamina, run.max_stamina)


## Stamina is draining now: floor fights, Boss fights (decision 12 Dec 2026 (3)) and floor transitions cost Stamina;
## the Revive stop and Overrun floors do not.
func stamina_draining() -> bool:
	if run == null or stamina_free:
		return false
	match state:
		State.FIGHT, State.BOSS:
			return true
		State.FLOOR_TRANSITION:
			return run.floor_num < Formulas.max_floor(Profile.rebirths, Profile.crown)
	return false


## Stamina spent per second on the current floor (region rate x Node multiplier x Run Fatigue x region-start ramp x
## Late Fatigue x boss_stamina_drain_mult in a Region Boss fight); also shown on the HUD.
func stamina_drain_per_s() -> float:
	return Formulas.stamina_drain(run.floor_num) * Formulas.stamina_drain_mult(StatSystem.mult("stamina_drain_pct")) \
		* Formulas.run_fatigue_mult(run.floor_num, run.start_floor) * Formulas.late_fatigue_mult(run.time) \
		* Formulas.start_ramp(run.floor_num, run.start_floor, float(GameData.P["start_ramp_drain_cut"])) \
		* (float(GameData.P["boss_stamina_drain_mult"]) if state == State.BOSS else 1.0)   # half drain in a Region Boss fight


## Region-start ramp of the current floor on enemy HP and damage (Formulas.start_ramp, decision 13 Dec 2026).
func floor_ramp() -> float:
	return Formulas.start_ramp(run.floor_num, run.start_floor, float(GameData.P["start_ramp_cut"]))


## Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended. In a Region Boss fight
## Stamina still drains but stops at 1: a Boss is only lost by death (decision 14 Dec 2026 (3), MC Round 29).
func _stamina_tick(dt: float) -> bool:
	if not stamina_draining():
		return false
	var room := maxf(0.0, run.stamina - 1.0) if state == State.BOSS else run.stamina
	var spent := minf(room, stamina_drain_per_s() * dt)
	run.stamina -= spent
	if state == State.FIGHT:
		floor_spent += spent
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)
	if run.stamina > 0.0:
		return false
	_end(&"exhausted")
	return true


## One fixed combat step in the GDD 15.4 order.
func combat_step(dt: float) -> void:
	_refresh_stats()
	run.time += dt
	state_t += dt
	Profile.stats["play_seconds"] = float(Profile.stats["play_seconds"]) + dt
	skills.tick(dt)
	combat.mods["rally"] = skills.rally_mult()
	_chest_tick(dt)
	if _stamina_tick(dt):
		return
	match state:
		State.PREP:
			run.prep_time += dt
			army.tick(dt, combat, run.max_hp)   # the army stands ready; nothing spawns until Start Floor
			_mouse_tick(dt, false)
			if auto_start_on() and run.pending_cards() == 0 and not card_open:
				Spending.distribute(run)   # army + upgrades cheapest first, like the Auto-distribute button (MC Round 3)
				leave_prep()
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
	meter.tick(dt)
	if state == State.OVERRUN and state_t >= float(GameData.P["overrun_floor_s"]):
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
	var incoming := combat.enemy_attacks(dt, rage_mult() * first_kill_soft() * first_run_soft(), taken_reduction(),
		StatSystem.mult("ranged_dmg_taken_pct"))
	incoming += _boss_kit_tick(dt)
	incoming += _charge_tick(dt, incoming)
	_hero_tick(dt, incoming)
	if state == State.END:
		return
	# 11 floor end: the stream is cleared (a boss kill already moved the state on)
	if (state == State.FIGHT or state == State.OVERRUN) and combat.enemies.is_empty():
		_on_floor_fight_cleared()


## Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits;
## Wave Blast delays the front-row Majimon skills.
func _boss_kit_tick(dt: float) -> float:
	var ai := combat.boss_ai
	if ai == null:
		return 0.0
	ai.hold = charge_left > 0.0   # no ability starts while the Boss charges (MC Round 2b)
	var res := ai.tick(dt, combat)
	if float(res["skill_delay"]) > 0.0:
		army.delay_front_skills(float(res["skill_delay"]))
	var total := 0.0
	for m: float in res["hits"]:
		var per := minf(float(ai.boss["dmg"]) * m * (1.0 - taken_reduction()) * rage_mult(), boss_hit_cap())
		total += CombatSim.whole(maxf(float(GameData.P["min_damage_per_hit"]), per))
		EventBus.boss_blow.emit()   # each ability hit plays its own strike (user bug list #2)
	return total


## A manual click at a world point: one Mouse strike, at once (GDD 3.7). The player strikes as often as they click;
## clicks faster than mouse_click_cap_cps are ignored. It also breaks a charging Boss and opens a chest under it.
## While a guide holds the game only the chest and the weak point answer.
func click(at: Vector2) -> void:
	if run == null or paused or card_open or state == State.IDLE or state == State.END:
		return
	if charge_left > 0.0 and at.distance_to(weak_at) <= float(GameData.P["boss_weak_radius_px"]):
		_break_charge()
	for i in chests.size():
		if at.distance_to(chests[i]["pos"]) <= float(GameData.P["chest_radius_px"]):
			_open_chest(i)
			break
	if guide_open or click_cd > 1.0e-6:
		return
	click_cd = 1.0 / float(GameData.P["mouse_click_cap_cps"])
	click_at = at
	_clicks.append(at)


## Mouse strikes (GDD 3.7): every manual click casts a spell; Auto-Strike adds its own spells under the cursor at
## auto_strike_rate while its switch is on; spells in flight land. fighting = false (between floors): only clicks cast.
func _mouse_tick(dt: float, fighting := true) -> void:
	click_cd = maxf(0.0, click_cd - dt)
	_bolt_tick(dt)
	for at in _clicks:
		_cast(at, true)
	_clicks.clear()
	if not fighting:
		auto_cd = 0.0
		return
	var rate := 0.0
	var target := cursor
	if force_auto_strike:   # tests and the bot: the expected rate of the sim, at the primary target
		var act := combat.active()
		if not act.is_empty():
			target = CombatSim.pos_of(_sim_mouse_target(act))
			rate = Formulas.mouse_rate(int(StatSystem.add("auto_strike")), StatSystem.mult("speed_all_pct"))
	elif auto_strike_on():   # the hero aims by itself, wherever the cursor is (user decision, MC Round 3)
		var act := combat.active()
		if not act.is_empty():
			target = CombatSim.pos_of(_sim_mouse_target(act))
			rate = auto_strike_rate()
	if rate <= 0.0:
		auto_cd = 0.0
		return
	auto_cd = minf(auto_cd, 1.0 / rate) - dt   # a faster rate never waits out the old, longer pause
	if auto_cd <= 1.0e-6:
		auto_cd = maxf(auto_cd + 1.0 / rate, 0.0)
		_cast(target)


## Auto-Strike strikes per second right now (0 without the Node).
func auto_strike_rate() -> float:
	return Formulas.auto_strike_rate(int(StatSystem.add("auto_strike")), StatSystem.mult("speed_all_pct"))


## Auto-Strike is owned and its switch is on (Realm Auto strip; right click in the field toggles it).
func auto_strike_on() -> bool:
	return StatSystem.flag("auto_strike") and bool(Profile.automation.get("strike", true))


## Turns the Auto-Strike switch on or off (right click, Auto strip); false when the Node is not owned.
func toggle_auto_strike() -> bool:
	if not StatSystem.flag("auto_strike") and Profile.node_level("auto_strike") <= 0:
		return false
	Profile.automation["strike"] = not bool(Profile.automation.get("strike", true))
	SaveManager.request_save()
	EventBus.auto_strike_toggled.emit(bool(Profile.automation["strike"]))
	return true


## True while the Mouse strike hits one target only: no Mouse area bonus yet (GDD 3.7).
func mouse_single() -> bool:
	return mouse_area() <= 1.0 + 1.0e-6


## Mouse area multiplier: the mouse_area_pct bonuses x the floor's built-in area (Formulas.mouse_floor_area).
func mouse_area() -> float:
	return StatSystem.mult("mouse_area_pct") * (1.0 + Formulas.mouse_floor_area(1 if run == null else run.floor_num))


## Casts one Mouse strike at a world point: the spell leaves the hero and lands after mouse_bolt_s. A single-target
## spell follows the enemy under the point; a boss projectile under the point is aimed at first. manual = a click.
func _cast(target: Vector2, manual := false) -> void:
	var P := GameData.P
	var single := mouse_single()
	var aimed: Dictionary = {}
	var base := float(P["mouse_base_radius_px"])
	if single and not (combat.boss_ai != null and combat.boss_ai.projectile_near(target, base)):
		aimed = combat.pick(target)
	bolts.append({
		"at": target, "e": aimed, "single": single, "radius": base * mouse_area() * combat.area_scale(),
		"left": float(P["mouse_bolt_s"]), "total": float(P["mouse_bolt_s"]), "manual": manual,
	})
	EventBus.mouse_cast.emit(target, manual)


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
	var any_crit := false
	for e in struck:
		var raw := _mouse_damage(bool(e["boss"]))
		if bool(e["ranged"]):
			raw *= StatSystem.mult("mouse_vs_ranged_pct")   # Backline Hunter
		var crit := RNG.combat_rng.randf() < clampf(float(P["mouse_crit_base"]) + StatSystem.add("crit_chance_add"), 0.0, float(P["crit_chance_cap"]))
		if crit:
			raw *= float(P["crit_damage_base"]) + StatSystem.add("crit_damage_add")
		var d := combat.hit(e, raw, true, false, crit, DamageMeter.MOUSE)
		EventBus.damage_dealt.emit(CombatSim.pos_of(e), d, crit)
		any_crit = any_crit or crit
	EventBus.mouse_landed.emit(at, bool(b.get("manual", false)), any_crit)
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
		var d := combat.hit(e, _mouse_damage(bool(e["boss"])) * v, false, false, false, DamageMeter.MOUSE)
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


## Pays the members of packs that fell this step and removes dead enemies (NodeCoin goes to the profile at once).
## A pack (GDD 2.3) pays each member's share as it falls; Lucky Drop and Golden Crit roll per payment, so the floor pays
## what one monster per slot would. Vampiric Harvest, Wildfire and the Boss count whole enemies.
func _collect_dead() -> void:
	var F := run.floor_num
	for e: Dictionary in combat.enemies:
		if bool(e["boss"]):
			continue
		var left := CombatSim.alive_members(e)
		var fell := int(e.get("shown", 1)) - left
		if fell > 0:
			_pay_members(e, fell, left == 0)
	var vamp := StatSystem.raw("heal_per_10_kills")
	for e in combat.take_dead():
		run.packs_killed += 1
		combat.spread_burn(e, int(StatSystem.raw("burn_spread")))   # Wildfire Spread
		if vamp > 0.0 and run.packs_killed % int(GameData.P["vampiric_kills"]) == 0:
			_heal(vamp * run.max_hp)   # Vampiric Harvest
			EventBus.card_effect.emit(&"vampiric", CombatSim.HERO_POS, 0.0)
		if bool(e["boss"]):
			run.kills += 1
			Profile.stats["kills"] = int(Profile.stats["kills"]) + 1
			var mc := _pay(Formulas.boss_coin_mult(F))
			EventBus.enemy_fell.emit(CombatSim.pos_of(e), StringName(str(e["role"])), true)
			EventBus.enemy_killed.emit(StringName(str(e["role"])), mc, true)
			combat.dismiss_adds()
			combat.boss_ai = null
			_on_boss_killed()
	_spend_t += DT
	if _spend_t >= SPEND_EVERY_S:
		_spend_t = 0.0
		Spending.auto_spend(run)


## n members of enemy e fell: their share of its coin is paid, they count as kills and each leaves a body.
## last = the whole pack is down (the remainder of its coin is paid with the integer rule's at-least-one).
func _pay_members(e: Dictionary, n: int, last: bool) -> void:
	var count := int(e.get("count", 1))
	var shown := int(e.get("shown", 1))
	var lucky := 2.0 if RNG.combat_rng.randf() < StatSystem.add("lucky_drop") else 1.0
	var units := float(e["coin"]) * coin_scale * float(n) / float(count)
	if bool(e.get("crit_hit", false)):
		units *= 1.0 + StatSystem.raw("crit_coin_bonus")   # Golden Crit
	var acc: Dictionary = e.get("coin_acc", {})
	e["coin_acc"] = acc
	var mc := _pay(units * lucky, 0, acc, last)
	var p := CombatSim.pos_of(e)
	var role := StringName(str(e["role"]))
	for i in mini(n, 8):   # bodies of the fallen front members (a few per step are enough to read)
		var at := p if count <= 1 else p + CombatSim.member_offset(count - shown + i, count)
		EventBus.enemy_fell.emit(at, role, false)
	e["shown"] = shown - n
	run.kills += n
	Profile.stats["kills"] = int(Profile.stats["kills"]) + n
	EventBus.enemy_killed.emit(role, mc, false)


## Pays front-equivalent coin units of the current floor (or of floor `of_floor`, for a chest opened later); returns
## the MonCoin paid.
## acc (a pack's purse): shares are collected there and only whole coins are paid until `last`, when the rest is
## paid with the integer rule (so small shares are not each rounded up to 1).
func _pay(units: float, of_floor := 0, acc: Dictionary = {}, last := true) -> float:
	var P := GameData.P
	var F := of_floor if of_floor > 0 else run.floor_num
	var mc := Formulas.moncoin(F) * units * StatSystem.mult("moncoin_pct") \
		* pow(float(P["rebirth_moncoin_mult"]), Profile.rebirths)
	var nc := Formulas.nodecoin(F, Profile.has_rb("rb_node_overflow")) * units * StatSystem.mult("nodecoin_pct") \
		* pow(float(P["rebirth_nodecoin_mult"]), Profile.rebirths)
	if acc.is_empty() and last:
		mc = CombatSim.whole(mc)   # whole coins (weighted rounding, GDD 3.9)
		nc = CombatSim.whole(nc)
	else:
		mc += float(acc.get("mc", 0.0))
		nc += float(acc.get("nc", 0.0))
		var pay_mc := CombatSim.whole(mc) if last else floorf(mc)
		var pay_nc := CombatSim.whole(nc) if last else floorf(nc)
		acc["mc"] = 0.0 if last else mc - pay_mc
		acc["nc"] = 0.0 if last else nc - pay_nc
		mc = pay_mc
		nc = pay_nc
	run.moncoin += mc
	if of_floor <= 0:
		floor_mc += mc   # the floor's own income (a chest opened later is not counted)
	EventBus.moncoin_paid.emit(mc)   # balance log only (Telemetry)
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


## Floor or boss rage multiplier for the current fight (GDD 3.4).
func rage_mult() -> float:
	var P := GameData.P
	if state == State.OVERRUN or state == State.PREP:
		return 1.0
	var pre := "boss" if state == State.BOSS else "floor"
	var start := float(P[pre + "_rage_start_s"])
	var clock := state_t if state == State.BOSS else state_t - combat.paused_t   # crowd-pause seconds do not count (MC Round 10)
	if clock <= start:
		return 1.0
	return pow(float(P[pre + "_rage_mult"]), 1 + int(floor((clock - start) / float(P[pre + "_rage_step_s"]))))


## The floor's typical hit (GDD 3.5): a front-row monster's base damage times the Rebirth enemy multiplier; armor
## is measured against it (sim.floor_hit).
static func floor_hit(F: int) -> float:
	return Formulas.dmg(F, Profile.asc) * Formulas.rebirth_enemy_dmg_mult(Profile.rebirths)


## Share of every hit armor cuts on this floor (GDD 3.5, decision 12 Dec 2026 (3)): A / (A + armor_k x floor hit / Max HP),
## at most armor_cap; the same armor cuts less as the regions hit harder, more as Max HP grows. Shown on the HUD.
func damage_reduction() -> float:
	if run == null:
		return 0.0
	return Formulas.armor_reduction(StatSystem.raw("armor_pts"), run.max_hp, floor_hit(run.floor_num),
		float(GameData.P["armor_cap_endless" if _endless() else "armor_cap"]))


## Share of a normal hit the hero does not take: armor and, on top of it, the Guard skill while it is up.
func taken_reduction() -> float:
	return 1.0 - (1.0 - damage_reduction()) * (1.0 - skills.guard_dr())


## The skill can be used now: unlocked, off cooldown, and the run is in a fight or between its floors (not in the
## Revive stop, the Revive intro, a pause or the card screen).
func skill_usable(id: String) -> bool:
	if run == null or paused or card_open or intro_left > 0.0 or not skills.ready(id):
		return false
	return state == State.FIGHT or state == State.BOSS or state == State.FLOOR_TRANSITION or state == State.OVERRUN


## Uses a hero skill by hand (GDD 3.10). Nova hits every enemy on the field for skill_nova_seconds of the expected
## Mouse DPS; Rally raises Majimon damage for a while; Guard heals and cuts incoming damage for a while.
func use_skill(id: String) -> bool:
	if not skill_usable(id):
		return false
	var P := GameData.P
	skills.start(id)
	match id:
		"nova":
			var secs := float(P["skill_nova_seconds"])
			var dps := float(Army.expected(run, run.floor_num, false, true)["mouse_st"])
			var dps_boss := float(Army.expected(run, run.floor_num, true, true)["mouse_st"])
			for e in combat.active():
				combat.hit(e, (dps_boss if bool(e["boss"]) else dps) * secs, true, false, false, "nova")
		"guard":
			_heal(float(P["skill_guard_heal"]) * run.max_hp)
			EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)
	Profile.bump("skills_used")
	EventBus.hero_skill_used.emit(StringName(id), float(skills.left.get(id, 0.0)))
	return true


## Boss charged attack (GDD 3.4): from boss_charge_first_s on, every boss_charge_every_s the Boss charges for
## boss_charge_s and shows a weak point. A manual click on it breaks the charge (click). Left alone it deals a share
## of the hero's Max HP (armor does not help, Guard does) and the next charge is boss_charge_growth times stronger, up to
## boss_hit_cap. A charge starts only when no ability damage is on its way and none starts during it (MC Round 2b);
## with the step's other hits (`other`) it leaves the hero at least 1 HP. Returns the damage landing this step.
func _charge_tick(dt: float, other := 0.0) -> float:
	var ai := combat.boss_ai
	if state != State.BOSS or ai == null:
		charge_left = 0.0
		return 0.0
	var P := GameData.P
	var boss := ai.boss
	if float(boss.get("stagger_t", 0.0)) > 0.0:
		boss["stagger_t"] = maxf(0.0, float(boss["stagger_t"]) - dt)
		return 0.0
	if charge_left <= 0.0:
		if state_t < charge_next or float(boss["hp"]) <= 0.0 or ai.pending():
			return 0.0
		charge_left = float(P["boss_charge_s"])
		var side := -1.0 if RNG.combat_rng.randf() < 0.5 else 1.0
		weak_at = CombatSim.pos_of(boss) + Vector2(0.45, 0.85 * side) * CombatSim.hit_radius(boss)   # away from the hero
		if weak_bounds.has_area():   # never under a HUD card, where the GUI would take the click (MC Round 34)
			weak_at = weak_at.clamp(weak_bounds.position, weak_bounds.end)
		EventBus.boss_charge.emit(&"start", weak_at, charge_left)
		return 0.0
	charge_left -= dt
	if charge_left > 0.0:
		return 0.0
	charge_left = 0.0
	charge_next = state_t + float(P["boss_charge_every_s"])
	var dmg := CombatSim.whole(minf(float(P["boss_charge_hp_pct"]) * pow(float(P["boss_charge_growth"]), charge_n) * run.max_hp,
		boss_hit_cap()) * (1.0 - skills.guard_dr()))
	dmg = minf(dmg, maxf(0.0, run.hero_hp - other - 1.0))   # a missed charge never kills (decision 13 Dec 2026 (5))
	charge_n += 1
	EventBus.boss_charge.emit(&"hit", weak_at, dmg)
	return dmg


## The player clicked the weak point in time: the charge is broken and the Boss is staggered (it does not attack and
## takes boss_stagger_bonus more damage for boss_stagger_s).
func _break_charge() -> void:
	var P := GameData.P
	charge_left = 0.0
	charge_next = state_t + float(P["boss_charge_every_s"])
	if combat.boss_ai != null:
		combat.boss_ai.boss["stagger_t"] = float(P["boss_stagger_s"])
	Profile.bump("charges_broken")
	EventBus.boss_charge.emit(&"broken", weak_at, float(P["boss_stagger_s"]))


## Developer: drops a chest now, or opens the first waiting one (screenshots of the chest animations).
func dev_chest(open := false) -> void:
	if run == null:
		return
	if open:
		if not chests.is_empty():
			_open_chest(0)
		return
	_drop_chest(true)


## Chest (GDD 3.10): a fought floor may drop one when its last enemy falls; it waits chest_life_s for a manual click.
func _drop_chest(force := false) -> void:
	var P := GameData.P
	if not force and (overrun or RNG.combat_rng.randf() >= float(P["chest_chance"])):
		return
	var pos := CombatSim.HERO_POS + Vector2(RNG.combat_rng.randf_range(130.0, 250.0),
		RNG.combat_rng.randf_range(-1.6, 1.6) * CombatSim.LANE_SPREAD)
	var units := Formulas.floor_coin_units(int(StatSystem.add("wave_density")), run.floor_num) * float(P["chest_floor_share"])
	chests.append({"pos": pos, "left": float(P["chest_life_s"]), "floor": run.floor_num, "units": units})
	EventBus.chest_dropped.emit(pos, float(P["chest_life_s"]))


## Merchant (GDD 5.4.1): at the end of a fought floor F5, F15, ... three wares are offered; one may be bought. The
## offer waits (the HUD button opens it) until it is used or the next Merchant replaces it. Prices are fixed now, from
## this floor's whole MonCoin income with the player's current multipliers.
func _merchant_visit() -> void:
	if overrun or not Formulas.shop_floor(run.floor_num):
		return
	_open_offer()


## Rolls the Merchant's offer for the current floor and announces it.
func _open_offer() -> void:
	var ids: Array[String] = []
	for w: Dictionary in GameData.wares:
		ids.append(str(w["id"]))
	var pick: Array[String] = []
	for i in mini(int(GameData.P["shop_choices"]), ids.size()):
		var j := RNG.card_rng.randi_range(0, ids.size() - 1)
		pick.append(ids[j])
		ids.remove_at(j)
	var F := run.floor_num
	var unit := Formulas.moncoin(F) * Formulas.floor_coin_units(int(StatSystem.add("wave_density")), F) \
		* StatSystem.mult("moncoin_pct") * pow(float(GameData.P["rebirth_moncoin_mult"]), Profile.rebirths) \
		* Formulas.shop_price_scale(F)   # late floors: about one floor's income (decision 13 Dec 2026 (6))
	if run.shops == 0:
		unit *= float(GameData.P["shop_first_mult"])   # the first Merchant of a run sells cheap (decision 12 Dec 2026 (3))
	run.shops += 1
	run.shop = {"floor": F, "wares": pick, "unit": unit}
	EventBus.shop_offered.emit(pick)


## Developer: the Merchant comes now, with enough MonCoin for one ware (screenshots).
func dev_shop() -> void:
	if run == null:
		return
	_open_offer()
	run.moncoin += Spending.ware_price(run, str(run.shop["wares"][0])) * 1.2
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)


## Chests fade when their time is up.
func _chest_tick(dt: float) -> void:
	for i in range(chests.size() - 1, -1, -1):
		chests[i]["left"] = float(chests[i]["left"]) - dt
		if float(chests[i]["left"]) <= 0.0:
			chests.remove_at(i)


## Opens chest i: pays its share of the coins of the floor it dropped on.
func _open_chest(i: int) -> void:
	var c: Dictionary = chests[i]
	chests.remove_at(i)
	var nc := run.nc_earned
	var mc := _pay(float(c["units"]), int(c["floor"]))
	Profile.bump("chests_opened")
	EventBus.chest_opened.emit(c["pos"], mc, run.nc_earned - nc)
	Spending.auto_spend(run)


## The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1).
func _endless() -> bool:
	return run != null and run.floor_num > int(GameData.P["act2_last_floor"])


## Floor transition time by zone (Cruise / normal), shortened by the Swift March node; an Overrun floor has none.
func _transition_time() -> float:
	var P := GameData.P
	var tt := float(P["cruise_floor_transition_s"]) if zone == Zone.CRUISE else float(P["floor_transition_s"])
	if StatSystem.flag("swift_march"):
		tt = minf(tt, float(P["swift_march_transition_s"]))
	return tt


## Creatures of the current stream still standing or waiting at the gate (HUD; the boss and its adds do not count).
func creatures_left() -> int:
	if state == State.PREP:
		return floor_creatures
	var n := 0
	for e in combat.enemies:
		if not bool(e["boss"]) and not bool(e.get("add", false)):
			n += CombatSim.alive_members(e)
	return n


## Enemy slots of floor F: every slot on new ground, Trail Memory's thinned count on a Cruise floor (GDD 2.4).
func _floor_count(F: int) -> int:
	var slots := Formulas.floor_slots(int(StatSystem.add("wave_density")))
	if F <= run.record_boss:
		slots = Formulas.trail_count(slots, StatSystem.add("trail_thin"))
	return Formulas.boss_floor_count(F, slots)   # a boss floor's stream is lighter (MC Round 10)


## Sets up a new floor and picks its Momentum Climb zone (GDD 2.4).
func _begin_floor() -> void:
	var P := GameData.P
	var F := run.floor_num
	var B := run.record_boss
	floor_snapshot = {"run": run.pack(RunState.SNAPSHOT_KEYS), "rng": {"combat": str(RNG.combat_rng.state)}}
	run.nc_floor_paid = 0.0
	run.nc_floor_seen = 0.0
	floor_mc = 0.0
	SaveManager.request_save()
	_stats_dirty = true   # region advantage changes with the floor
	_refresh_stats()
	var density := int(StatSystem.add("wave_density"))
	overrun = false
	floor_count = _floor_count(F)
	floor_creatures = CombatSim.floor_members(F, density, floor_count)
	coin_scale = Formulas.trail_coin_scale(density, F, floor_count)   # a thinned floor (Trail Memory, boss floor) pays in full
	if F <= B:
		zone = Zone.CRUISE
	else:
		zone = Zone.NEW_GROUND
	if _try_overrun():
		return
	_start_fight()


## Skips one floor of a finished region at Revive (GDD 2.4): it pays no coins; a boss floor counts as a Boss Pass
## (Ascension charge) and the floor's card right comes. Nothing is fought.
func _skip_floor(F: int) -> void:
	run.floor_num = F
	if Formulas.is_boss_floor(F):
		run.asc_charges += Formulas.asc_charge(F, run.record_at_start)
		run.bosses_passed += 1
	run.blitz_floors += 1
	EventBus.floor_cleared.emit(F)
	_card_right(F, false)


## Overrun (GDD 2.4): when the army's total DPS melts the floor's whole HP within overrun_s, its stream comes harmless
## and falls after overrun_floor_s. The floor pays in full, costs no Stamina and has no transition; a boss that was
## never killed is still fought.
func _try_overrun() -> bool:
	var P := GameData.P
	var density := int(StatSystem.add("wave_density"))
	if no_overrun:
		return false
	if army_dps() * Formulas.overrun_window(run.floor_num) < CombatSim.floor_hp(run.floor_num, density, Profile.asc, floor_count,
			floor_ramp()):
		return false
	combat.clear()
	combat.add_floor(run.floor_num, density, StatSystem.mult("enemy_speed_pct"), true, Profile.asc, floor_count, floor_ramp())
	overrun = true
	run.overrun_floors += 1
	_enter(State.OVERRUN)
	EventBus.floor_overrun.emit(run.floor_num)
	return true


## Expected total damage per second of Mouse and army (sim.army_total_dps), used for Overrun.
func army_dps() -> float:
	var pw := Army.expected(run, run.floor_num, false, force_auto_strike)
	return float(pw["mouse_st"]) + float(pw["maj_st"]) + float(pw["mouse_aoe_sum"]) + float(pw["maj_aoe_sum"])


## Floor-clear Stamina refund (GDD 2.6, decision 13 Dec 2026): a fought floor gives back a share of the Stamina spent in
## its fight (floor_spent; the share shrinks with each new region of the run, Formulas.floor_refund); a boss kill and an
## Overrun floor give none.
func _refund_stamina() -> void:
	run.stamina = minf(run.max_stamina, run.stamina + Formulas.floor_refund(run.floor_num, run.start_floor) * floor_spent)
	floor_spent = 0.0
	EventBus.stamina_changed.emit(run.stamina, run.max_stamina)


## Starts the current floor's enemy stream (GDD 2.3).
func _start_fight() -> void:
	combat.clear()
	floor_spent = 0.0
	combat.add_floor(run.floor_num, int(StatSystem.add("wave_density")), StatSystem.mult("enemy_speed_pct"), false,
		Profile.asc, floor_count, floor_ramp())
	_enter(State.FIGHT)


## Called when every enemy of the floor's stream is dead (or the Overrun floor fell): chest and Merchant on a fought
## floor, then the boss, a Boss Pass or the next floor.
func _on_floor_fight_cleared() -> void:
	EventBus.fight_cleared.emit(run.floor_num)
	if state == State.FIGHT:
		_refund_stamina()
		_drop_chest()
		_merchant_visit()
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


## Boss kill and Boss Pass heal (decision 13 Dec 2026 (4), no full refill): + boss_kill_heal_pct of Max HP, at most Max HP.
func _boss_heal() -> void:
	run.hero_hp = minf(run.max_hp, run.hero_hp + Formulas.round_stat(run.max_hp * float(GameData.P["boss_kill_heal_pct"])))
	EventBus.hero_hp_changed.emit(run.hero_hp, run.max_hp)


## Records the MonCoin this floor paid (Profile.floor_coin, the start purse of later runs; decision 13 Dec 2026 (4)).
func _record_floor_coin() -> void:
	Profile.floor_coin[run.floor_num] = floor_mc


## Boss Pass: a boss already killed this cycle steps aside; coins, a heal and the Endless Ascension charge, no
## MutateCoin or RC (GDD 2.4, 8.3); Stamina is not refilled (decision 12 Dec 2026 (3)).
func _boss_pass() -> void:
	var F := run.floor_num
	_pay(Formulas.boss_coin_mult(F))
	run.asc_charges += Formulas.asc_charge(F, run.record_at_start)
	_boss_heal()
	run.bosses_passed += 1
	Profile.cycle_cleared = maxi(Profile.cycle_cleared, F)
	SaveManager.request_save()
	EventBus.boss_passed.emit(F)
	Spending.auto_spend(run)
	_floor_done()


## Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and
## Ascension charge -> heal (+boss_kill_heal_pct of Max HP) -> record boss. The gate boss ends the run for Rebirth; the F200 boss drops the Relic
## and ends it with the Crown; the F999 Final Boss completes Eternity (GDD 8.1).
func _on_boss_killed() -> void:
	var F := run.floor_num
	run.kills_at_boss_win = run.kills
	var first := not Profile.boss_killed_cycle.has(F)
	Profile.cycle_cleared = maxi(Profile.cycle_cleared, F)
	if first:
		Profile.boss_killed_cycle.append(F)
		run.new_boss = true   # a new Region Boss clears Resolve when the run ends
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
	_boss_heal()
	_record_floor_coin()   # before the run-ending boss floors too
	SaveManager.request_save()
	refresh_max_stamina()   # a new Record Boss may add a Max Stamina step: the Stamina grows by it (no refill)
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


## Floor finished: card right every card_every_floors floors, then the floor transition (an Overrun floor has none:
## the next floor begins at once).
func _floor_done() -> void:
	_record_floor_coin()
	EventBus.floor_cleared.emit(run.floor_num)
	_card_right(run.floor_num, true)
	if run.floor_num >= Formulas.max_floor(Profile.rebirths, Profile.crown):
		_end(&"cap")
		return
	combat.clear()
	if overrun:
		run.floor_num += 1
		_begin_floor()
		return
	_enter(State.FLOOR_TRANSITION)


## Card Milestone (GDD 9.1): floor F banks a card right every card_every_floors floors; a floor replayed after a quit
## grants no second right. pick_now = Auto-Pick Cards takes it at once (the Blitz scene picks when it ends).
func _card_right(F: int, pick_now: bool) -> void:
	if F % int(GameData.P["card_every_floors"]) != 0 or F <= run.last_card_floor:
		return
	run.card_floors.append(F)
	run.last_card_floor = F
	EventBus.card_earned.emit(run.pending_cards())
	if pick_now:
		auto_pick_cards()
	SaveManager.request_save()


## Ends the run and updates the profile. NodeCoin comes only from kills: a run with no kill pays none (decision
## 12 Dec 2026; the first run's Root guarantee is gone).
func _end(reason: StringName) -> void:
	run.death_reason = reason
	run.death_floor = run.floor_num
	run.cards_unpicked = run.pending_cards()
	card_open = false
	intro_left = 0.0
	Profile.runs += 1
	Profile.resolve = Formulas.resolve_after_run(Profile.resolve, run.new_boss, reason == &"death" or reason == &"exhausted")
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
	if s == State.BOSS:   # a new fight: the first charge comes after boss_charge_first_s
		charge_next = float(GameData.P["boss_charge_first_s"])
		charge_left = 0.0
		charge_n = 0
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
