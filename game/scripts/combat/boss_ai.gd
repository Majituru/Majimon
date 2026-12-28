## Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen.
## Damaging abilities make the Boss skip as many normal hits as their total multiplier, so its average DPS is unchanged.
class_name BossAI
extends RefCounted

## The boss record inside CombatSim.enemies.
var boss: Dictionary
## Ability ids of the region kit (boss_abilities.json keys).
var kit: Array[String] = []
## Floor and Ascension used for summoned adds.
var floor_num := 1
var asc := 0
## Seconds since each timed ability was last used.
var timers := {}
## Cooldown multiplier (Milestone Phase 2 shortens it).
var cd_mult := 1.0
var phase2 := false
## Seconds left of Armor Stance.
var stance_left := 0.0
## True while the Boss charges its attack (RunManager sets it): no damaging ability starts then (MC Round 2b, 13 Dec 2026).
var hold := false
## Seconds before another damaging ability may start once the last one has fully landed (AG Review 16, 13 Dec 2026).
var gap_left := 0.0
## Pending hits in normal-damage multiples: {"t": delay, "mult": m, "id": ability, "k": index in its ability, "fly":
## seconds the hit travels after the strike clip's impact (Wave Blast: WAVE_S, else 0), "total": its first delay}.
var queue: Array[Dictionary] = []
## Heavy Strike wind-up: seconds left (<= 0: none) and its length (for the warning ring).
var warn_left := 0.0
var warn_total := 1.0
var warn_mult := 0.0
## Flame Breath: seconds left, pulse timer and damage per pulse.
var breath_left := 0.0
var breath_pulse := 0.0
var breath_mult := 0.0
## Projectiles in flight: {"pos": Vector2, "hp": float, "max_hp": float, "mult": float}.
var projectiles: Array[Dictionary] = []
## Spawn delays of projectiles not yet fired (seconds).
var volley_spawns: Array[float] = []
var volley_mult := 0.0
## Seconds left of the calm opening (Formulas.boss_calm_s): until it ends the Boss only swings, no kit timer runs and
## RunManager starts no charge; when it ends the Boss enters Rage (EventBus.boss_rage). Round 56 B.
var calm_left := 0.0
## Seconds since an ability strike last landed or let a projectile go (display: the attack clip's follow-through).
var since_strike := 99.0

## Wind-up before an ability hit that has no warning ring, so the attack clip reaches its impact frame first (Round 47).
const STRIKE_LEAD := 0.3
## Seconds Wave Blast rolls from the Boss to the hero; the damage lands when it arrives (Round 56 A).
const WAVE_S := 0.5


## Sets up the kit of the boss on floor F.
func _init(e: Dictionary, F: int, ascension: int) -> void:
	boss = e
	floor_num = F
	asc = ascension
	calm_left = Formulas.boss_calm_s(F)
	for id in GameData.region_for_floor(F)["boss_kit"]:
		kit.append(str(id))
		timers[str(id)] = 0.0
	boss["base_resist"] = float(boss["resist"])


## Ability data row.
static func ab(id: String) -> Dictionary:
	return GameData.boss_abilities[id]


## True while a damaging ability is still playing out (no overlap).
func busy() -> bool:
	return warn_left > 0.0 or breath_left > 0.0 or not queue.is_empty() or not volley_spawns.is_empty()


## True while any ability damage is still on its way (a wind-up, queued hits, a breath or a flying projectile): a
## charge waits for it, so nothing lands on top of a missed charge.
func pending() -> bool:
	return busy() or not projectiles.is_empty()


## One step. Returns {"hits": Array of normal-damage multiples landing on the hero, "ids": the ability id of each hit,
## "skill_delay": seconds}.
func tick(dt: float, cs: CombatSim) -> Dictionary:
	var out := {"hits": [], "ids": [], "skill_delay": 0.0}
	if float(boss["hp"]) <= 0.0:
		return out
	_phase_check()
	_regen(dt)
	stance_left = maxf(0.0, stance_left - dt)
	_play(dt, out)
	_move_projectiles(dt, out)
	gap_left = float(GameData.P["boss_ability_gap_s"]) if pending() else maxf(0.0, gap_left - dt)
	var stunned := float(boss["stun_t"]) > 0.0
	if calm_left > 0.0:   # the calm opening: plain swings only (Round 56 B)
		calm_left -= dt
		if calm_left > 0.0:
			return out
		calm_left = 0.0
		EventBus.boss_rage.emit()
	for id: String in kit:
		var cd := float(ab(id)["cd"])
		if cd <= 0.0:
			continue   # passive kit parts (regen, milestone_phase)
		timers[id] = float(timers[id]) + (0.0 if stunned else dt)
		if float(timers[id]) < cd * cd_mult:
			continue
		if _damaging(id) and (busy() or hold or gap_left > 0.0 or not bool(boss["engaged"]) or stunned):
			timers[id] = cd * cd_mult   # ready, waits for its moment
			continue
		timers[id] = 0.0
		_use(id, cs, out)
	boss["resist"] = float(boss["base_resist"]) + (float(ab("armor_stance")["resist_add"]) if stance_left > 0.0 else 0.0)
	return out


## Abilities that hit the hero (the damage budget applies to them).
static func _damaging(id: String) -> bool:
	return id in ["heavy_strike", "multi_strike", "projectile_volley", "breath_cone", "wave_blast", "laser_rain"]


## Total damage of an ability in normal-hit multiples (its budget).
static func budget(id: String) -> float:
	var a := ab(id)
	match id:
		"breath_cone":
			return float(a["dmg_mult"]) * float(a["duration"])
		"multi_strike", "projectile_volley", "laser_rain":
			return float(a["dmg_mult"]) * float(a["hits"])
	return float(a.get("dmg_mult", 0.0))


## Starts an ability; damaging ones push the next normal hits back by their budget.
func _use(id: String, cs: CombatSim, out: Dictionary) -> void:
	var a := ab(id)
	if _damaging(id):
		boss["atk"] = float(boss["atk"]) - budget(id) * float(boss["interval"])
		gap_left = float(GameData.P["boss_ability_gap_s"])   # instant ones (Wave Blast) arm the gap too (AG Review 17)
	match id:
		"heavy_strike":
			warn_total = float(a["warn_s"])
			warn_left = warn_total
			warn_mult = float(a["dmg_mult"])
		"multi_strike", "laser_rain":
			var lead := float(a.get("warn_s", 0.0))   # Multi-Strike shows the warning ring first (MC Round 4)
			if lead > 0.0:
				warn_total = lead
				warn_left = lead
				warn_mult = 0.0
			for i in int(a["hits"]):
				var at := maxf(lead, STRIKE_LEAD) + i * float(a["gap_s"])
				queue.append({"t": at, "total": at, "mult": float(a["dmg_mult"]), "id": id, "k": i, "fly": 0.0})
		"projectile_volley":
			volley_mult = float(a["dmg_mult"])
			var lead := float(a.get("warn_s", 0.0))   # the warning ring first (MC Round 7)
			if lead > 0.0:
				warn_total = lead
				warn_left = lead
				warn_mult = 0.0
			for i in int(a["hits"]):
				volley_spawns.append(lead + i * float(a["gap_s"]))
		"breath_cone":
			breath_left = float(a["duration"])
			breath_pulse = 0.0
			breath_mult = float(a["dmg_mult"]) * float(a["tick_s"])
		"wave_blast":   # the clip strikes after STRIKE_LEAD, then the wave rolls WAVE_S to the hero and hits
			queue.append({"t": STRIKE_LEAD + WAVE_S, "total": STRIKE_LEAD + WAVE_S, "mult": float(a["dmg_mult"]), "id": id, "k": 0,
				"fly": WAVE_S})
		"armor_stance":
			stance_left = float(a["duration"])
		"summon_adds":
			cs.add_summons(boss, int(a["adds"]), float(a["add_hp_pct"]) * float(boss["max_hp"]), str(a["add_role"]),
				floor_num, asc)
	EventBus.boss_ability.emit(id)


## Advances wind-ups, queued hits, breath pulses and projectile spawns.
func _play(dt: float, out: Dictionary) -> void:
	since_strike += dt
	if warn_left > 0.0:
		warn_left -= dt
		if warn_left <= 0.0 and warn_mult > 0.0:
			_hit(out, warn_mult, "heavy_strike")
			since_strike = 0.0
	for q in queue:
		var before := float(q["t"])
		q["t"] = before - dt
		if float(q["fly"]) > 0.0 and before > float(q["fly"]) and float(q["t"]) <= float(q["fly"]):
			since_strike = 0.0   # the clip's impact: the wave leaves the Boss now
	while not queue.is_empty() and float(queue[0]["t"]) <= 0.0:
		var q: Dictionary = queue.pop_front()
		_hit(out, float(q["mult"]), str(q["id"]))
		if str(q["id"]) == "wave_blast":
			out["skill_delay"] = float(ab("wave_blast")["skill_delay_s"])
		elif float(q["fly"]) <= 0.0:
			since_strike = 0.0
	if breath_left > 0.0:
		breath_left -= dt
		breath_pulse += dt
		var step := float(ab("breath_cone")["tick_s"])
		while breath_pulse >= step:
			breath_pulse -= step
			_hit(out, breath_mult, "breath_cone")
			since_strike = 0.0
	for i in volley_spawns.size():
		volley_spawns[i] -= dt
	while not volley_spawns.is_empty() and volley_spawns[0] <= 0.0:
		volley_spawns.pop_front()
		since_strike = 0.0
		var hp := float(ab("projectile_volley")["proj_hp_pct"]) * float(boss["max_hp"])
		projectiles.append({"pos": CombatSim.pos_of(boss), "hp": hp, "max_hp": hp, "mult": volley_mult})


## Records one ability hit on the hero for this step.
func _hit(out: Dictionary, mult: float, id: String) -> void:
	out["hits"].append(mult)
	(out["ids"] as Array).append(id)


## Seconds until the next ability strike lands or lets a projectile go (INF: none; 0 while a breath pours out).
func next_strike() -> float:
	if breath_left > 0.0:   # the next breath pulse (the pose pulses with it instead of freezing on the impact frame)
		return maxf(0.0, float(ab("breath_cone")["tick_s"]) - breath_pulse)
	var t := INF
	if warn_left > 0.0 and warn_mult > 0.0:
		t = warn_left
	for q in queue:   # a rolling wave has already left the Boss: its clip is past the impact
		if float(q["t"]) > float(q["fly"]):
			t = minf(t, float(q["t"]) - float(q["fly"]))
			break
	if not volley_spawns.is_empty():
		t = minf(t, volley_spawns[0])
	return t


## Projectiles fly to the hero and hit on arrival.
func _move_projectiles(dt: float, out: Dictionary) -> void:
	var speed := float(ab("projectile_volley")["proj_speed_px"])
	var keep: Array[Dictionary] = []
	for p in projectiles:
		var pos: Vector2 = p["pos"]
		var to := CombatSim.HERO_POS - pos
		if to.length() <= speed * dt:
			_hit(out, float(p["mult"]), "projectile_volley")
			continue
		p["pos"] = pos + to.normalized() * speed * dt
		keep.append(p)
	projectiles = keep


## True when a projectile is inside a circle (a single-target Mouse strike aims at it instead of the body behind it).
func projectile_near(center: Vector2, radius: float) -> bool:
	for p in projectiles:
		if (p["pos"] as Vector2).distance_to(center) <= radius + PROJECTILE_RADIUS:
			return true
	return false


## A Mouse strike shoots down projectiles inside its circle (GDD 3.4); returns the positions of those destroyed.
func mouse_hit(center: Vector2, radius: float, dmg: float) -> Array[Vector2]:
	var gone: Array[Vector2] = []
	var keep: Array[Dictionary] = []
	for p in projectiles:
		if (p["pos"] as Vector2).distance_to(center) <= radius + PROJECTILE_RADIUS:
			p["hp"] = float(p["hp"]) - dmg
			if float(p["hp"]) <= 0.0:
				gone.append(p["pos"])
				continue
		keep.append(p)
	projectiles = keep
	return gone


## Projectile body radius for Mouse hits and drawing.
const PROJECTILE_RADIUS := 5.0


## Milestone Phase 2 at phase_hp: faster attacks and shorter cooldowns (GDD 3.4).
func _phase_check() -> void:
	if phase2 or not kit.has("milestone_phase"):
		return
	var a := ab("milestone_phase")
	if float(boss["hp"]) > float(a["phase_hp"]) * float(boss["max_hp"]):
		return
	phase2 = true
	cd_mult = 1.0 - float(a["cd_cut"])
	boss["interval"] = float(boss["interval"]) / (1.0 + float(a["speed_add"]))
	EventBus.boss_phase.emit()


## Regeneration kit: heals regen_pct of Max HP per second unless Marked or Poisoned (GDD 3.4).
func _regen(dt: float) -> void:
	if not kit.has("regen"):
		return
	if float(boss["mark_t"]) > 0.0 or poisoned(boss):
		return
	var acc := float(boss.get("regen_acc", 0.0)) + float(ab("regen")["regen_pct"]) * float(boss["max_hp"]) * dt
	var pts := floorf(acc)   # whole points only (integer rule); the fraction waits
	boss["regen_acc"] = acc - pts
	boss["hp"] = minf(float(boss["max_hp"]), float(boss["hp"]) + pts)


## True when an Earth form's Poison is on the enemy (an Earth Fusion's Poison is keyed "<fusion>~earth").
static func poisoned(e: Dictionary) -> bool:
	for k: String in (e["dots"] as Dictionary):
		if k.begins_with("earth") or k.ends_with("~earth"):
			return true
	return false
