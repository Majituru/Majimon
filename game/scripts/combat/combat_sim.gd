## Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing).
class_name CombatSim
extends RefCounted

## Hero position in world pixels (GDD 13.1 scene layout; visual constant).
const HERO_POS := Vector2(160, 190)
## Vertical spread of enemy lanes around the hero line (world px).
const LANE_SPREAD := 34.0
## Swarm members are offset by this much inside their group (world px).
const SWARM_OFFSET := 10.0
## Status fields every enemy record carries (GDD 3.8); timers count down in seconds.
## "dots": form key -> [damage per second per stack, stacks, seconds left] (Burn = 1 stack, Poison up to poison_max_stacks).
const STATUS := {
	"dots": {}, "thorn_dps": 0.0, "mark": 0.0, "mark_t": 0.0, "shred": 0.0, "shred_t": 0.0, "slow": 0.0, "atk_slow": 0.0, "slow_t": 0.0,
	"root_t": 0.0, "stun_t": 0.0, "cc_immune_t": 0.0, "engaged": false, "crit_hit": false, "frozen": false,
}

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
	for i in slots:
		var role := Formulas.wave_role(w, i, F)
		var r: Dictionary = GameData.roles[role]
		var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
		for k in cnt:
			var hp := Formulas.hp(F, asc) * float(r["hp"])
			var lane := _lane_y(i, slots) + (k - (cnt - 1) * 0.5) * SWARM_OFFSET
			var e := {
				"role": role, "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(r["dmg"]),
				"interval": float(r["interval"]), "speed": float(r["speed"]) * speed_mult,
				"stop": float(r["stop"]) + k * SWARM_OFFSET * 0.5, "resist": float(r["resist"]),
				"coin": float(r["coin"]), "ranged": bool(r["ranged"]),
				"dist": float(P["spawn_distance_px"]), "y": lane,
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


## World position of an enemy record.
static func pos_of(e: Dictionary) -> Vector2:
	return Vector2(HERO_POS.x + float(e["dist"]), float(e["y"]))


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
	e["hp"] = float(e["hp"]) - d
	e["flash"] = 0.12
	e["crit_hit"] = crit
	return d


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


## Active enemies whose body is inside a circle (mouse strike).
func in_radius(center: Vector2, radius: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in active():
		if pos_of(e).distance_to(center) <= radius + Visuals.body_radius(str(e["role"])):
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
			e["hp"] = float(e["hp"]) - d
			dot_done += d
		if float(mods["magma"]) > 0.0 and burning and float(e["stun_t"]) > 0.0:
			var share := float(mods["magma"]) / (float(P["boss_pct_hp_div"]) if bool(e["boss"]) else 1.0)
			var md := share * float(e["max_hp"]) * dt
			e["hp"] = float(e["hp"]) - md
			dot_done += md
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
		var per := float(e["dmg"]) * (1.0 - dr) * rage
		if bool(e["ranged"]):
			per *= ranged_mult
		total += maxf(float(P["min_damage_per_hit"]), per)
	return total


## Sum of current HP of every enemy (Blitz overrun check).
func total_hp() -> float:
	var s := 0.0
	for e in enemies:
		s += maxf(0.0, float(e["hp"]))
	return s


## Lane y for slot i of n, centred on the hero line.
func _lane_y(i: int, n: int) -> float:
	if n <= 1:
		return HERO_POS.y
	var order := [0, -1, 1, -2, 2, -3, 3]
	return HERO_POS.y + float(order[i % order.size()]) * LANE_SPREAD
