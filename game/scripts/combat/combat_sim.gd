## Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing).
class_name CombatSim
extends RefCounted

## Hero position in world pixels (GDD 13.1 scene layout; visual constant).
const HERO_POS := Vector2(160, 190)
## Vertical spread of enemy lanes around the hero line (world px).
const LANE_SPREAD := 34.0
## Lanes on each side of the hero line that fit the view without pulling the camera back (GDD 13.1).
const LANE_BASE_SIDE := 3
## Most lanes on each side of the hero line; a larger crowd shares lanes.
const LANE_MAX_SIDE := 5
## Swarm members stop this much apart inside their group (world px).
const SWARM_OFFSET := 10.0
## Members of one Swarm slot start this far apart along the approach (world px); each also takes its own lane, so
## one strike never catches the whole group (GDD 2.3).
const SWARM_GAP := 34.0
## Slack around a body for the single-target Mouse pick, as a share of its hit radius.
const PICK_SLACK := 1.15
## Single-target pick: how much a body's size counts against it (share of its hit radius added to the distance).
const PICK_SIZE_BIAS := 0.2
## Share of a body's hit radius that an area strike may reach beyond its own circle.
const AREA_BODY := 0.35
## Outer lanes stand this much further from the hero per lane (world px, display only), so a crowd closes in as an
## arc instead of a column.
const LANE_ARC := 8.0
## A body that shares a lane with earlier ones stops this much further back per rank, up to RANK_MAX ranks.
const RANK_GAP := 24.0
const RANK_MAX := 3
## Display stretch of the approach: a distance d to the hero is drawn as d * (1 + far_stretch * d), so it is true to
## scale next to the hero and longer far away. The camera sets it when it pulls back, so enemies still enter at the
## right edge of a wider view; distances and timing in the simulation do not change (GDD 13.1).
static var far_stretch := 0.0
## Status fields every enemy record carries (GDD 3.8); timers count down in seconds.
## "dots": form key -> [damage per second per stack, stacks, seconds left] (Burn = 1 stack, Poison up to poison_max_stacks).
## "struck": it has landed a hit (display only).
const STATUS := {
	"dots": {}, "thorn_dps": 0.0, "mark": 0.0, "mark_t": 0.0, "shred": 0.0, "shred_t": 0.0, "slow": 0.0, "atk_slow": 0.0, "slow_t": 0.0,
	"root_t": 0.0, "stun_t": 0.0, "cc_immune_t": 0.0, "engaged": false, "crit_hit": false, "frozen": false,
	"dot_acc": 0.0, "struck": false,
}
## Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers).
const WHOLE_LIMIT := 1.0e6

var enemies: Array[Dictionary] = []
var t := 0.0
## Execute threshold of the army (share of max HP); normal enemies below it die (GDD 3.8).
var execute := 0.0
## Remaining DoT damage dealt this tick (for floating numbers; reset by the caller).
var dot_done := 0.0
## Kit of the current Region Boss (null outside a boss fight).
var boss_ai: BossAI = null
## Card modifiers read on every hit and status tick (RunManager.refresh_card_mods fills it; GDD 9.5).
var mods := {
	"mark_bonus": 0.0, "low_hp": 1.0, "slowed": 1.0, "zero_res": 1.0, "rooted": 1.0, "all": 1.0,
	"chill": 0.0, "chill_radius": 0.0, "permafrost": false, "magma": 0.0, "poison_wave": false,
}
## Executes this tick (Soul Siphon, Circle of Rebirth); reset by the caller.
var executed := 0


## Removes every enemy and resets the segment clock.
func clear() -> void:
	enemies.clear()
	t = 0.0
	boss_ai = null


## Adds wave w of floor F (slot i spawns at spawn_at + i * slot_stagger_s).
## Attack timers start at a random phase (combat_rng), so on average they match sim.py's continuous damage.
func add_wave(F: int, w: int, density: int, speed_mult: float, spawn_at: float, harmless: bool, asc: int = 0) -> void:
	var P := GameData.P
	var slots: int = int(P["wave_base_slots"]) + density
	var bodies := 0
	for i in slots:
		bodies += int(P["swarm_group_size"]) if Formulas.wave_role(w, i, F) == "swarm" else 1
	var first := enemies.size()   # enemies still on the field keep their lanes; this wave takes the next ones
	var lanes := lane_count(first + bodies)
	var body := 0
	for i in slots:
		var role := Formulas.wave_role(w, i, F)
		var r: Dictionary = GameData.roles[role]
		var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
		for k in cnt:
			var hp := Formulas.enemy_hp(F, asc, float(r["hp"]))
			var lane := lane_y(first + body, lanes)
			var rank := mini((first + body) / lanes, RANK_MAX)   # the lane is taken: queue behind
			body += 1
			var e := {
				"role": role, "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(r["dmg"]),
				"interval": float(r["interval"]), "speed": float(r["speed"]) * speed_mult,
				"stop": float(r["stop"]) + k * SWARM_OFFSET * 0.5 + rank * RANK_GAP, "resist": float(r["resist"]),
				"coin": float(r["coin"]), "ranged": bool(r["ranged"]),
				"dist": float(P["spawn_distance_px"]) + k * SWARM_GAP, "y": lane,
				"spawn": spawn_at + i * float(P["slot_stagger_s"]), "atk": RNG.combat_rng.randf() * float(r["interval"]),
				"wave": w, "harmless": harmless, "boss": false, "flash": 0.0,
			}
			e.merge(STATUS.duplicate(true))
			enemies.append(e)


## Adds the floor boss and its region kit (BossAI).
func add_boss(F: int, speed_mult: float, asc: int = 0) -> void:
	var P := GameData.P
	var r: Dictionary = GameData.roles["boss"]
	var hp := Formulas.boss_hp(F, asc)
	var e := {
		"role": "boss", "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(P["boss_dmg_mult"]),
		"interval": float(r["interval"]), "speed": float(r["speed"]) * speed_mult, "stop": float(r["stop"]),
		"resist": float(r["resist"]), "coin": 0.0, "ranged": false, "dist": float(P["spawn_distance_px"]),
		"y": HERO_POS.y, "spawn": t, "atk": RNG.combat_rng.randf() * float(r["interval"]), "wave": 0, "harmless": false, "boss": true, "flash": 0.0,
	}
	e.merge(STATUS.duplicate(true))
	enemies.append(e)
	boss_ai = BossAI.new(e, F, asc)


## Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4).
func add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int) -> void:
	var r: Dictionary = GameData.roles[role]
	hp = Formulas.round_stat(hp)
	for k in count:
		var e := {
			"role": role, "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(r["dmg"]),
			"interval": float(r["interval"]), "speed": float(r["speed"]), "stop": float(r["stop"]) + k * SWARM_OFFSET,
			"resist": float(r["resist"]), "coin": 0.0, "ranged": bool(r["ranged"]), "dist": float(boss["dist"]) + 12.0,
			"y": HERO_POS.y + (k - (count - 1) * 0.5) * LANE_SPREAD, "spawn": t,
			"atk": RNG.combat_rng.randf() * float(r["interval"]), "wave": 0, "harmless": false, "boss": false,
			"add": true, "flash": 0.0,
		}
		e.merge(STATUS.duplicate(true))
		enemies.append(e)


## Removes summoned adds (the boss fell) without coins.
func dismiss_adds() -> void:
	enemies = enemies.filter(func(e: Dictionary) -> bool: return not bool(e.get("add", false)))


## World position of an enemy record (the approach is stretched by far_stretch, outer lanes stand back by LANE_ARC).
static func pos_of(e: Dictionary) -> Vector2:
	var d := float(e["dist"])
	d *= 1.0 + far_stretch * d
	var y := float(e["y"])
	return Vector2(HERO_POS.x + d + absf(y - HERO_POS.y) / LANE_SPREAD * LANE_ARC, y)


## Mouse hit radius of an enemy in world px: half its sprite height, fixed per role (it does not depend on the art file).
static func hit_radius(e: Dictionary) -> float:
	return float(Visuals.SPRITE_H["boss" if bool(e["boss"]) else str(e["role"])]) * 0.5


## True while this enemy record is still on the field.
func holds(e: Dictionary) -> bool:
	for x in enemies:
		if is_same(x, e):
			return true
	return false


## The enemy under a point (single-target Mouse strike, GDD 3.7): among the bodies that contain the point, the one
## whose centre is nearest; a smaller body wins against a larger one behind it. Empty when nothing is there.
func pick(point: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_score := INF
	for e in active():
		if float(e["hp"]) <= 0.0:
			continue
		var r := hit_radius(e)
		var d := pos_of(e).distance_to(point)
		if d <= r * PICK_SLACK and d + r * PICK_SIZE_BIAS < best_score:
			best = e
			best_score = d + r * PICK_SIZE_BIAS
	return best


## Largest lane offset (in lanes) of the enemies on the field or waiting to spawn; the camera frames this (GDD 13.1).
func lane_extent() -> float:
	var m := 0.0
	for e in enemies:
		m = maxf(m, absf(float(e["y"]) - HERO_POS.y) / LANE_SPREAD)
	return m


## Advances time: fast-spawn rule, then movement toward the stop distance (slow, root and stun apply).
func advance(dt: float) -> void:
	t += dt
	if not enemies.is_empty() and active().is_empty():
		var nxt := INF
		for e in enemies:
			nxt = minf(nxt, float(e["spawn"]))
		for e in enemies:
			if is_equal_approx(float(e["spawn"]), nxt):
				e["spawn"] = t
	for e in active():
		if float(e["dist"]) > float(e["stop"]) and float(e["root_t"]) <= 0.0 and float(e["stun_t"]) <= 0.0:
			var slow := float(e["slow"]) if float(e["slow_t"]) > 0.0 else 0.0
			if float(e["dist"]) <= float(mods["chill_radius"]):
				slow = maxf(slow, float(mods["chill"]))   # Chilling Field
			var sp := float(e["speed"]) * (1.0 - slow)
			e["dist"] = maxf(float(e["stop"]), float(e["dist"]) - sp * dt)
		e["flash"] = maxf(0.0, float(e["flash"]) - dt)


## Spawned enemies sorted by distance to the hero (primary target first).
func active() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in enemies:
		if float(e["spawn"]) <= t:
			out.append(e)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	return out


## Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional
## card multipliers; returns damage done. primary = false applies half Mark (extra targets); majimon: Nature's Ward;
## crit is remembered for Golden Crit.
func hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false) -> float:
	var d := raw * (1.0 - effective_resist(e)) * cond_mult(e, majimon)
	if float(e["mark_t"]) > 0.0:
		d *= 1.0 + float(e["mark"]) * (1.0 + float(mods["mark_bonus"])) * (1.0 if primary else 0.5)
	d = whole(d)
	e["hp"] = float(e["hp"]) - d
	e["flash"] = 0.12
	e["crit_hit"] = crit
	return d


## Whole-number hit or coin drop (integer rule, GDD 3.9): weighted rounding keeps the expected value, so 5.4 is
## 5 or 6 and no percent bonus is lost; any hit above zero is at least 1.
static func whole(x: float) -> float:
	if x >= WHOLE_LIMIT:
		return x
	return float(Formulas.roll_int(x, RNG.combat_rng.randf()))


## Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator.
func _dot_damage(e: Dictionary, d: float) -> void:
	var acc := float(e["dot_acc"]) + d
	var pts := floorf(acc)
	e["dot_acc"] = acc - pts
	if pts > 0.0:
		e["hp"] = float(e["hp"]) - pts
		dot_done += pts


## Resistance after Armor Shred (never below 0).
static func effective_resist(e: Dictionary) -> float:
	var shred := float(e["shred"]) if float(e["shred_t"]) > 0.0 else 0.0
	return maxf(0.0, float(e["resist"]) - shred)


## Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal.
func cond_mult(e: Dictionary, majimon: bool) -> float:
	var m := float(mods["all"])
	if float(e["hp"]) < float(e["max_hp"]) * float(GameData.P["low_hp_threshold"]):
		m *= float(mods["low_hp"])
	if float(e["slow_t"]) > 0.0 and float(e["slow"]) > 0.0:
		m *= float(mods["slowed"])
	if float(e["resist"]) > 0.0 and effective_resist(e) <= 0.0:
		m *= float(mods["zero_res"])
	if majimon and float(e["root_t"]) > 0.0:
		m *= float(mods["rooted"])
	return m


## Active enemies whose body reaches into a circle (area Mouse strike).
func in_radius(center: Vector2, radius: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in active():
		if pos_of(e).distance_to(center) <= radius + hit_radius(e) * AREA_BODY:
			out.append(e)
	return out


## Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4).
## kind: "stun", "root", "knockback" (amount = px) or "pull" (amount = target dist).
func control(e: Dictionary, kind: String, amount: float) -> void:
	var P := GameData.P
	if bool(e["boss"]):
		if float(e["cc_immune_t"]) > 0.0:
			return
		if kind == "stun" or kind == "root":
			e[kind + "_t"] = maxf(float(e[kind + "_t"]), amount * float(P["boss_cc_duration_mult"]))
			e["cc_immune_t"] = float(e[kind + "_t"]) + float(P["boss_cc_immunity_s"])
		return  # no displacement on bosses
	match kind:
		"stun", "root":
			e[kind + "_t"] = maxf(float(e[kind + "_t"]), amount)
		"knockback":
			e["dist"] = minf(float(P["spawn_distance_px"]), float(e["dist"]) + amount)
		"pull":
			e["dist"] = maxf(float(e["stop"]), amount)


## DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy.
## Card combos: Permafrost Mire (Soak + Poison freezes, Poison +100%), Magma Tempest (Burn + Stun: % Max HP per second,
## Boss /boss_pct_hp_div), Tremor Echo (a stun ending spreads that enemy's Poison around it).
func status_tick(dt: float) -> void:
	var P := GameData.P
	for e in active():
		var dot := 0.0
		var dots: Dictionary = e["dots"]
		var soaked := float(e["slow_t"]) > 0.0 and float(e["slow"]) > 0.0
		var poisoned := BossAI.poisoned(e)
		var burning := false
		for k: String in dots.keys():
			var d: Array = dots[k]
			var per := float(d[0]) * int(d[1])
			if k.begins_with("earth") and soaked and bool(mods["permafrost"]):
				per *= 1.0 + float(P["permafrost_poison_bonus"])
			if k.begins_with("fire"):
				burning = true
			dot += per
			d[2] = float(d[2]) - dt
			if float(d[2]) <= 0.0:
				dots.erase(k)
		if float(e["root_t"]) > 0.0:
			dot += float(e["thorn_dps"])
		if dot > 0.0:
			e["crit_hit"] = false   # a DoT kill is not a crit kill (Golden Crit)
			var d := dot * dt * (1.0 - effective_resist(e)) * cond_mult(e, true)
			if float(e["mark_t"]) > 0.0:
				d *= 1.0 + float(e["mark"]) * (1.0 + float(mods["mark_bonus"]))
			_dot_damage(e, d)
		if float(mods["magma"]) > 0.0 and burning and float(e["stun_t"]) > 0.0:
			var share := float(mods["magma"]) / (float(P["boss_pct_hp_div"]) if bool(e["boss"]) else 1.0)
			var md := share * float(e["max_hp"]) * dt
			_dot_damage(e, md)
		if bool(mods["permafrost"]) and soaked and poisoned and not bool(e["frozen"]):
			e["frozen"] = true
			control(e, "stun", float(P["permafrost_freeze_s"]))
			EventBus.card_effect.emit(&"freeze", pos_of(e), 0.0)
		if bool(mods["poison_wave"]) and float(e["stun_t"]) > 0.0 and float(e["stun_t"]) <= dt and poisoned:
			_poison_wave(e)
		for k: String in ["mark_t", "shred_t", "slow_t", "root_t", "stun_t", "cc_immune_t"]:
			e[k] = maxf(0.0, float(e[k]) - dt)
		if execute > 0.0 and not bool(e["boss"]) and float(e["hp"]) > 0.0 and float(e["hp"]) < float(e["max_hp"]) * execute:
			e["hp"] = 0.0
			executed += 1


## Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px.
func _poison_wave(src: Dictionary) -> void:
	var r := float(GameData.P["poison_wave_radius_px"])
	var p0 := pos_of(src)
	EventBus.card_effect.emit(&"poison_wave", p0, r)
	for e in active():
		if is_same(e, src) or pos_of(e).distance_to(p0) > r:
			continue
		for k: String in (src["dots"] as Dictionary):
			if k.begins_with("earth"):
				var d: Array = src["dots"][k]
				var cur: Array = (e["dots"] as Dictionary).get(k, [0.0, 0, 0.0])
				e["dots"][k] = [float(d[0]), maxi(int(cur[1]), int(d[1])), float(GameData.P["poison_duration_s"])]


## Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies.
func spread_burn(dead: Dictionary, n: int) -> void:
	if n <= 0:
		return
	var burns := {}
	for k: String in (dead["dots"] as Dictionary):
		if k.begins_with("fire"):
			burns[k] = dead["dots"][k]
	if burns.is_empty():
		return
	var p0 := pos_of(dead)
	var near := active().filter(func(e: Dictionary) -> bool: return float(e["hp"]) > 0.0)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return pos_of(a).distance_squared_to(p0) < pos_of(b).distance_squared_to(p0))
	for e: Dictionary in near.slice(0, n):
		for k: String in burns:
			var d: Array = burns[k]
			e["dots"][k] = [float(d[0]), 1, float(GameData.P["burn_duration_s"])]


## Removes and returns dead enemies.
func take_dead() -> Array[Dictionary]:
	var dead: Array[Dictionary] = []
	var alive: Array[Dictionary] = []
	for e in enemies:
		if float(e["hp"]) <= 0.0:
			dead.append(e)
		else:
			alive.append(e)
	enemies = alive
	return dead


## Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them).
## An enemy starts winding up once it first reaches its stop distance (engaged).
func enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float) -> float:
	var P := GameData.P
	var total := 0.0
	for e in active():
		var in_range := float(e["dist"]) <= float(e["stop"]) + 0.01
		if in_range:
			e["engaged"] = true
		if bool(e["harmless"]) or not bool(e["engaged"]) or float(e["stun_t"]) > 0.0:
			continue
		var aslow := float(e["atk_slow"]) if float(e["slow_t"]) > 0.0 else 0.0
		e["atk"] = float(e["atk"]) + dt * (1.0 - aslow)
		if not in_range:
			# pushed or pulled away after engaging: the wind-up goes on and the hit lands on return
			e["atk"] = minf(float(e["atk"]), float(e["interval"]))
			continue
		if float(e["atk"]) < float(e["interval"]):
			continue
		e["atk"] = float(e["atk"]) - float(e["interval"])
		e["struck"] = true   # display: the follow-through of its attack clip may play
		var per := float(e["dmg"]) * (1.0 - dr) * rage
		if bool(e["ranged"]):
			per *= ranged_mult
		total += whole(maxf(float(P["min_damage_per_hit"]), per))
	return total


## Sum of current HP of every enemy (Blitz overrun check).
func total_hp() -> float:
	var s := 0.0
	for e in enemies:
		s += maxf(0.0, float(e["hp"]))
	return s


## Lanes in use for n bodies on the field: one each, up to LANE_MAX_SIDE on both sides of the hero line.
static func lane_count(n: int) -> int:
	return clampi(n, 1, 2 * LANE_MAX_SIDE + 1)


## Lane y of body j when `lanes` lanes are in use: the hero line first, then alternating up and down (0, -1, 1, -2, ...).
static func lane_y(j: int, lanes: int) -> float:
	var q := j % maxi(1, lanes)
	var side := (q + 1) / 2
	return HERO_POS.y + float(-side if q % 2 == 1 else side) * LANE_SPREAD
