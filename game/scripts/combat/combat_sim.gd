## Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing).
class_name CombatSim
extends RefCounted

## Hero position in world pixels (GDD 13.1 scene layout; visual constant).
const HERO_POS := Vector2(160, 190)
## Seconds a Back-row monster's shot flies before it hits the hero (Round 56 A: the HP drops when the bolt arrives).
const SHOT_S := 0.18
## Vertical spread of enemy lanes around the hero line (world px).
const LANE_SPREAD := 34.0
## Lanes on each side of the hero line that fit the view without pulling the camera back (GDD 13.1).
const LANE_BASE_SIDE := 3
## Most lanes on each side of the hero line; a larger crowd shares lanes.
const LANE_MAX_SIDE := 5
## Summoned adds stand this much apart (world px, display only: their stop distance is the role's, as in sim.fight).
const SWARM_OFFSET := 10.0
## Slack around a body for the single-target Mouse pick, as a share of its hit radius.
const PICK_SLACK := 1.15
## Single-target pick: how much a body's size counts against it (share of its hit radius added to the distance).
const PICK_SIZE_BIAS := 0.2
## Share of a body's hit radius that an area strike may reach beyond its own circle.
const AREA_BODY := 0.35
## Outer lanes stand this much further from the hero per lane (world px, display only), so a crowd closes in as an
## arc instead of a column.
const LANE_ARC := 8.0
## A body that shares a lane with earlier ones stands this much further back per rank, up to RANK_MAX ranks (display
## only: it stops and is targeted as if it stood in the first rank, as in sim.fight).
const RANK_GAP := 24.0
const RANK_MAX := 3
## Ranks past RANK_MAX stand RANK_TIGHT x RANK_GAP apart, up to RANK_LIMIT ranks (user bug list #1: no stacked bodies).
const RANK_TIGHT := 0.6
## Body height RANK_GAP is made for; taller bodies get a wider gap (x (h / RANK_BODY_H)^1.5).
const RANK_BODY_H := 48.0
const RANK_LIMIT := 12
## Per-body display jitter: across the lane (share of LANE_SPREAD, centred) and along it (share of RANK_GAP).
const JITTER_Y := 0.35
const JITTER_X := 0.5
## Horde packs (GDD 2.3): world px between members along the walk and across it, and rows of a pack at most.
const MEMBER_DX := 40.0
const MEMBER_DY := 28.0
const MEMBER_ROWS := 3
## Display stretch of the approach: a distance d to the hero is drawn as d * (1 + far_stretch * d), so it is true to
## scale next to the hero and longer far away. The camera sets it when it pulls back, so enemies still enter at the
## right edge of a wider view; distances and timing in the simulation do not change (GDD 13.1).
static var far_stretch := 0.0
## Status fields every enemy record carries (GDD 3.8); timers count down in seconds.
## "dots": form key -> [damage per second per stack, stacks, seconds left] (Burn = 1 stack, Poison up to poison_max_stacks).
## "struck": it has landed a hit (display only). "back": world px it is drawn behind its true distance (lane rank,
## Swarm spacing; display only).
const STATUS := {
	"dots": {}, "thorn_dps": 0.0, "mark": 0.0, "mark_t": 0.0, "shred": 0.0, "shred_t": 0.0, "slow": 0.0, "atk_slow": 0.0, "slow_t": 0.0,
	"root_t": 0.0, "stun_t": 0.0, "cc_immune_t": 0.0, "engaged": false, "crit_hit": false, "frozen": false,
	"dot_acc": 0.0, "struck": false, "back": 0.0,
}
## Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers).
const WHOLE_LIMIT := 1.0e6

var enemies: Array[Dictionary] = []
## Back-row shots flying to the hero: {"from": Vector2, "left": seconds, "dmg": whole damage, "ranged": true, "boss": false}.
var shots: Array[Dictionary] = []
## Seconds the crowd pause has held waiting groups this floor (Floor Rage does not count them, MC Round 10).
var paused_t := 0.0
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
## Damage meter of the run (null in bare simulations): every point of damage is credited to its source.
var meter: DamageMeter = null


## Damage multiplier of every enemy made from now on (Rebirth scaling, GDD 7.1); RunManager sets it per run.
var dmg_mult := 1.0
## Map capacity of the current floor (GDD 2.3): at most this many bodies on the field, the rest wait at the gate
## (0 = no limit, boss fights).
var cap := 0
## Lanes of the current map (GDD 13.1): lanes_for(F), at most 2 * LANE_MAX_SIDE + 1; kept when cap is lifted.
var lanes := 1
## Spawn distance of the current map (GDD 2.3); knockback never pushes past it.
var spawn_dist := 440.0
## Creation order of enemy records (ties of the capacity queue keep it).
var _seq := 0


## Removes every enemy and resets the segment clock.
func clear() -> void:
	enemies.clear()
	shots.clear()
	paused_t = 0.0
	t = 0.0
	boss_ai = null
	cap = 0


## Adds the stream of floor F (GDD 2.3; no waves, crowd groups): slot i spawns at t + Formulas.slot_spawn_s from the
## map's spawn distance, speed x Formulas.map_speed_mult. count: Trail Memory's thinned slot count (-1 = every slot).
## Roles come in a random order (the floor's role mix stays). A body takes its lane when it enters the field. Attack timers start at a random phase (combat_rng), so on average
## they match sim.py's continuous damage. ramp: Formulas.start_ramp on enemy HP and damage (region-start ramp).
func add_floor(F: int, density: int, speed_mult: float, harmless: bool, asc: int = 0, count: int = -1,
		ramp: float = 1.0) -> void:
	var P := GameData.P
	var slots := Formulas.floor_slots(density) if count < 0 else count
	spawn_dist = Formulas.map_spawn_distance(F)
	cap = Formulas.map_cap(F)
	lanes = lanes_for(F)
	var vm := speed_mult * Formulas.map_speed_mult(F)
	var spacing := Formulas.slot_spacing_s(F, slots)
	var jit := float(P["spawn_jitter"])
	# the floor's roles in a random order (AG R47-1: the user asked for every creature to be random): the same
	# roles as Formulas.slot_role gives (floor HP, coins and the Overrun check stay the same), shuffled with combat_rng
	var roles: Array[String] = []
	for i in slots:
		roles.append(Formulas.slot_role(i, F))
	for i in range(slots - 1, 0, -1):
		var j := RNG.combat_rng.randi_range(0, i)
		var tmp := roles[i]
		roles[i] = roles[j]
		roles[j] = tmp
	for i in slots:
		var role := roles[i]
		var r: Dictionary = GameData.roles[role]
		var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
		var h := Formulas.horde_size(F, i)   # pack size of this slot (grows a little every floor)
		for k in cnt:
			var hp := Formulas.round_stat(Formulas.enemy_hp(F, asc, float(r["hp"]) * Formulas.pack_hp_mult(F)) * ramp)   # integer rule (AG)
			var e := {
				"role": role, "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(r["dmg"]) * dmg_mult * ramp * Formulas.threat_dmg(F),
				"interval": float(r["interval"]), "speed": float(r["speed"]) * vm,
				"stop": float(r["stop"]), "resist": float(r["resist"]),
				"coin": float(r["coin"]), "ranged": bool(r["ranged"]),
				"dist": spawn_dist, "y": HERO_POS.y, "lane": -1, "seq": _seq,
				# Round 47: every body its own random time around its slot's mean (a Swarm slot's bodies share the
				# slot's spacing), so nothing arrives in pairs or groups
				"spawn": t + maxf(0.0, Formulas.slot_spawn_s(i, F, slots)
					+ ((float(k) + 0.5) / cnt - 0.5 + (RNG.combat_rng.randf() - 0.5) * jit / cnt) * spacing),
				"atk": RNG.combat_rng.randf() * float(r["interval"]),
				"harmless": harmless, "boss": false, "flash": 0.0,
				"count": h, "member_hp": hp / h, "shown": h,
			}
			_seq += 1
			e.merge(STATUS.duplicate(true))
			enemies.append(e)


## Total HP of the first `count` slots of floor F (Overrun check, GDD 2.4; -1 = every slot) x ramp (region-start
## ramp); no enemy is made, no RNG.
static func floor_hp(F: int, density: int, asc: int = 0, count: int = -1, ramp: float = 1.0) -> float:
	var P := GameData.P
	var slots := Formulas.floor_slots(density) if count < 0 else count
	var total := 0.0
	for i in slots:
		var role := Formulas.slot_role(i, F)
		var cnt: int = int(P["swarm_group_size"]) if role == "swarm" else 1
		total += cnt * Formulas.enemy_hp(F, asc, float(GameData.roles[role]["hp"]) * Formulas.pack_hp_mult(F))
	return total * ramp


## Creatures of the first `count` slots of floor F (-1 = every slot): each slot's bodies (a Swarm slot is
## swarm_group_size of them) times its pack size; the HUD counts them down.
static func floor_members(F: int, density: int, count: int = -1) -> int:
	var slots := Formulas.floor_slots(density) if count < 0 else count
	var total := 0
	for i in slots:
		var bodies: int = int(GameData.P["swarm_group_size"]) if Formulas.slot_role(i, F) == "swarm" else 1
		total += bodies * Formulas.horde_size(F, i)
	return total


## Adds the floor boss and its region kit (BossAI).
func add_boss(F: int, speed_mult: float, asc: int = 0) -> void:
	var P := GameData.P
	var r: Dictionary = GameData.roles["boss"]
	var hp := Formulas.boss_hp(F, asc)
	var e := {
		"role": "boss", "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(P["boss_dmg_mult"]) * dmg_mult
			* float(GameData.region_for_floor(F).get("boss_dmg", 1.0)),   # region boss damage factor (MC Round 4)
		"interval": float(r["interval"]), "speed": float(r["speed"]) * speed_mult, "stop": float(r["stop"]),
		"resist": float(r["resist"]), "coin": 0.0, "ranged": false, "dist": Formulas.map_spawn_distance(F),
		"y": HERO_POS.y, "lane": 0, "seq": _seq, "spawn": t, "atk": RNG.combat_rng.randf() * float(r["interval"]),
		"harmless": false, "boss": true, "flash": 0.0,
	}
	_seq += 1
	spawn_dist = Formulas.map_spawn_distance(F)
	cap = 0   # a boss fight has no map capacity
	e.merge(STATUS.duplicate(true))
	enemies.append(e)
	boss_ai = BossAI.new(e, F, asc)


## Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4).
func add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int) -> void:
	var r: Dictionary = GameData.roles[role]
	hp = Formulas.round_stat(hp)
	for k in count:
		var e := {
			"role": role, "hp": hp, "max_hp": hp, "dmg": Formulas.dmg(F, asc) * float(r["dmg"]) * dmg_mult,
			"interval": float(r["interval"]), "speed": float(r["speed"]), "stop": float(r["stop"]),
			"resist": float(r["resist"]), "coin": 0.0, "ranged": bool(r["ranged"]), "dist": float(boss["dist"]) + 12.0,
			"y": HERO_POS.y + (k - (count - 1) * 0.5) * LANE_SPREAD, "lane": 0, "seq": _seq, "spawn": t,
			"atk": RNG.combat_rng.randf() * float(r["interval"]), "harmless": false, "boss": false,
			"add": true, "flash": 0.0,
		}
		_seq += 1
		e.merge(STATUS.duplicate(true))
		e["back"] = k * SWARM_OFFSET
		enemies.append(e)


## Removes summoned adds (the boss fell) without coins.
func dismiss_adds() -> void:
	enemies = enemies.filter(func(e: Dictionary) -> bool: return not bool(e.get("add", false)))


## World position of an enemy record (the approach is stretched by far_stretch, outer lanes stand back by LANE_ARC,
## a body further back in its lane by its display offset "back").
static func pos_of(e: Dictionary) -> Vector2:
	var d := float(e["dist"]) + float(e.get("back", 0.0))
	d *= 1.0 + far_stretch * d
	var y := float(e["y"])
	return Vector2(HERO_POS.x + d + absf(y - HERO_POS.y) / LANE_SPREAD * LANE_ARC, y)


## Skill area scale of this map (GDD 4.1): areas grow with the map (spawn distance / map_spawn_base_px, at least 1),
## so an area covers the same share of the field (and of the screen: the camera pulls back with the map) in every region.
func area_scale() -> float:
	return maxf(1.0, spawn_dist / float(GameData.P["map_spawn_base_px"]))


## Field position of an enemy record: pos_of without the camera's far stretch (skill areas, GDD 4.1: what the
## simulation sees, whatever the zoom).
static func field_pos(e: Dictionary) -> Vector2:
	var d := float(e["dist"]) + float(e.get("back", 0.0))
	var y := float(e["y"])
	return Vector2(HERO_POS.x + d + absf(y - HERO_POS.y) / LANE_SPREAD * LANE_ARC, y)


## Mouse hit radius of an enemy in world px: half its sprite height, fixed per role (it does not depend on the art file).
static func hit_radius(e: Dictionary) -> float:
	return float(Visuals.SPRITE_H["boss" if bool(e["boss"]) else str(e["role"])]) * 0.5


## Members of a pack still standing (GDD 2.3): ceil(HP / member HP), 0 once it falls; 1 for a single monster.
static func alive_members(e: Dictionary) -> int:
	if float(e["hp"]) <= 0.0:
		return 0
	var n := int(e.get("count", 1))
	if n <= 1:
		return 1
	return clampi(ceili(float(e["hp"]) / float(e["member_hp"]) - 1.0e-9), 1, n)


## World offset of pack member i (0 = front, nearest the hero) from the pack's position: rows across the lane,
## columns behind, every other row half a step back, a body apart (Round 47: no stacked sprites); display and Mouse
## hits only.
static func member_offset(i: int, count: int) -> Vector2:
	var rows := clampi(ceili(sqrt(float(count) * 0.5)), 1, MEMBER_ROWS)
	@warning_ignore("integer_division")
	var col := i / rows
	var row := i % rows
	var jitter := Vector2(float((i * 37) % 7) - 3.0, float((i * 53) % 5) - 2.0) * 0.6
	return Vector2(col * MEMBER_DX + (row % 2) * MEMBER_DX * 0.5, (row - (rows - 1) * 0.5) * MEMBER_DY) + jitter


## Farthest a pack member stands from the pack's position (0 for a single monster); a cheap bound before member checks.
static func pack_reach(e: Dictionary) -> float:
	var n := int(e.get("count", 1))
	if n <= 1:
		return 0.0
	var rows := clampi(ceili(sqrt(float(n) * 0.5)), 1, MEMBER_ROWS)
	return ceili(float(n) / rows) * MEMBER_DX + MEMBER_DX * 0.5 + rows * MEMBER_DY * 0.5 + 4.0


## World positions of the standing members of an enemy (a single monster: its own position). The front falls first,
## so the members left keep their places.
static func member_points(e: Dictionary) -> Array[Vector2]:
	var p := pos_of(e)
	var out: Array[Vector2] = []
	var n := int(e.get("count", 1))
	var alive := alive_members(e)
	if n <= 1 or alive == 0:
		out.append(p)
		return out
	for i in range(n - alive, n):
		out.append(p + member_offset(i, n))
	return out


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
		if pos_of(e).distance_to(point) > r * PICK_SLACK + pack_reach(e):
			continue   # far from the whole pack: skip its members
		var d := INF
		for mp in member_points(e):   # a pack is hit through any of its members
			d = minf(d, mp.distance_to(point))
		if d <= r * PICK_SLACK and d + r * PICK_SIZE_BIAS < best_score:
			best = e
			best_score = d + r * PICK_SIZE_BIAS
	return best


## Advances time: fast-spawn rule (an empty field pulls the whole waiting stream forward, so the next group comes at
## once), map capacity (the newest bodies over it wait at the gate), lanes for bodies that enter the field, then
## movement toward the stop distance (slow, root and stun apply). Same order as sim.fight.
func advance(dt: float) -> void:
	t += dt
	var on := active()
	if not enemies.is_empty() and on.is_empty():
		var nxt := INF
		for e in enemies:
			nxt = minf(nxt, float(e["spawn"]))
		for e in enemies:
			e["spawn"] = t + (float(e["spawn"]) - nxt)
		on = active()
	if cap > 0 and on.size() > cap:
		var by_age := on.duplicate()
		by_age.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["spawn"]) < float(b["spawn"]) or (float(a["spawn"]) == float(b["spawn"]) and int(a["seq"]) < int(b["seq"])))
		for e: Dictionary in by_age.slice(cap):
			e["spawn"] = t + dt
		on = active()
	if cap > 0 and on.size() >= int(GameData.P["crowd_pause_at"]):
		var held := false
		for e in enemies:   # crowd pause (MC Round 6b): the clock of waiting groups stops while the field is full
			if float(e["spawn"]) > t:
				e["spawn"] = float(e["spawn"]) + dt
				held = true
		if held:
			paused_t += dt
	for e in on:
		if int(e.get("lane", 0)) < 0:
			_place(e, on)
		if float(e["dist"]) > float(e["stop"]) and float(e["root_t"]) <= 0.0 and float(e["stun_t"]) <= 0.0:
			var slow := float(e["slow"]) if float(e["slow_t"]) > 0.0 else 0.0
			if float(e["dist"]) <= float(mods["chill_radius"]):
				slow = maxf(slow, float(mods["chill"]))   # Chilling Field
			var sp := float(e["speed"]) * (1.0 - slow)
			e["dist"] = maxf(float(e["stop"]), float(e["dist"]) - sp * dt)
		e["flash"] = maxf(0.0, float(e["flash"]) - dt)


## Lanes of the current map (GDD 13.1): lanes_for(F), at most 2 * LANE_MAX_SIDE + 1; fixed per floor.
func map_lanes() -> int:
	return lanes


## Gives a body entering the field the lane with the fewest bodies (nearest the hero line on a tie); when every lane
## is taken it is drawn one rank further back (display only, at most RANK_MAX ranks; it stops and is targeted as in
## sim.fight).
func _place(e: Dictionary, on: Array[Dictionary]) -> void:
	var lanes := map_lanes()
	var used := []
	used.resize(lanes)
	used.fill(0)
	for o in on:
		var l := int(o.get("lane", 0))
		if l >= 0 and l < lanes and not is_same(o, e):
			used[l] += 1
	var low := INF   # Round 47: a random lane among the emptiest ones
	var pick: Array[int] = []
	for j in lanes:
		if float(used[j]) < low:
			low = float(used[j])
			pick.clear()
		if float(used[j]) == low:
			pick.append(j)
	var best: int = pick[RNG.combat_rng.randi() % pick.size()]
	e["lane"] = best
	# display spread (user bug list #1, MC Round 21): full ranks first, tighter ones after (no two bodies on one spot),
	# plus a small fixed jitter per body so a crowd never lines up exactly
	var rank := mini(int(used[best]), RANK_LIMIT)
	# big bodies (Tank rams, 68 px) stand further apart than the 48 px ones (MC Round 24: rams overlapped ~50%)
	var gap := RANK_GAP * pow(maxf(1.0, hit_radius(e) * 2.0 / RANK_BODY_H), 1.5)
	var rank_px := float(mini(rank, RANK_MAX)) * gap + float(maxi(0, rank - RANK_MAX)) * gap * RANK_TIGHT
	var seq := int(e.get("seq", 0))
	e["y"] = lane_y(best, lanes) + (jitter(seq, 1) - 0.5) * LANE_SPREAD * JITTER_Y
	e["back"] = float(e.get("back", 0.0)) + rank_px + jitter(seq, 2) * RANK_GAP * JITTER_X


## A fixed pseudo-random number in [0, 1) for body seq (display spread and animation phase; uses no RNG stream, so
## the fight stays the same for a seed).
static func jitter(seq: int, salt: int) -> float:
	var v := sin(float(seq) * 12.9898 + float(salt) * 78.233) * 43758.5453
	return v - floorf(v)


## Spawned enemies sorted by distance to the hero (primary target first); bodies at the same distance keep their
## stream order (seq), as sim.fight's stable sort does.
func active() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in enemies:
		if float(e["spawn"]) <= t:
			out.append(e)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["dist"]) < float(b["dist"]) or (float(a["dist"]) == float(b["dist"]) and int(a["seq"]) < int(b["seq"])))
	return out


## Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional
## card multipliers; returns damage done. primary = false applies half Mark (extra targets); majimon: Nature's Ward;
## crit is remembered for Golden Crit. src: damage meter source (overkill is not counted).
func hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false, src := "") -> float:
	var d := raw * (1.0 - effective_resist(e)) * cond_mult(e, majimon)
	if float(e["mark_t"]) > 0.0:
		d *= 1.0 + float(e["mark"]) * (1.0 + float(mods["mark_bonus"])) * (1.0 if primary else 0.5)
	d = whole(d)
	if meter != null:
		meter.add(src, minf(d, maxf(0.0, float(e["hp"]))))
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


## Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator. shares: damage meter
## sources of this damage -> weight.
func _dot_damage(e: Dictionary, d: float, shares: Dictionary = {}) -> void:
	var acc := float(e["dot_acc"]) + d
	var pts := floorf(acc)
	e["dot_acc"] = acc - pts
	if pts > 0.0:
		if meter != null and not shares.is_empty():
			var done := minf(pts, maxf(0.0, float(e["hp"])))
			var weight := 0.0
			for k: String in shares:
				weight += float(shares[k])
			for k: String in shares:
				meter.add(k, done * float(shares[k]) / weight)
		e["hp"] = float(e["hp"]) - pts
		dot_done += pts


## Resistance after Armor Shred (never below 0).
static func effective_resist(e: Dictionary) -> float:
	var shred := float(e["shred"]) if float(e["shred_t"]) > 0.0 else 0.0
	return maxf(0.0, float(e["resist"]) - shred)


## Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal.
func cond_mult(e: Dictionary, majimon: bool) -> float:
	var m := float(mods["all"])
	if float(e.get("stagger_t", 0.0)) > 0.0:
		m *= 1.0 + float(GameData.P["boss_stagger_bonus"])   # a Boss whose charge was broken takes more damage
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
		var reach := radius + hit_radius(e) * AREA_BODY
		if pos_of(e).distance_to(center) > reach + pack_reach(e):
			continue   # far from the whole pack: skip its members
		for mp in member_points(e):
			if mp.distance_to(center) <= reach:
				out.append(e)
				break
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
			e["dist"] = minf(spawn_dist, float(e["dist"]) + amount)
		"pull":
			e["dist"] = maxf(float(e["stop"]), amount)


## DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy.
## Card combos: Permafrost Mire (Soak + Poison freezes, Poison +100%), Magma Tempest (Burn + Stun: % Max HP per second,
## Boss /boss_pct_hp_div), Tremor Echo (a stun ending spreads that enemy's Poison around it).
func status_tick(dt: float) -> void:
	var P := GameData.P
	for e in active():
		var dot := 0.0
		var by_src: Dictionary = {}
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
			if per > 0.0:
				var src := DamageMeter.dot_source(k)
				by_src[src] = float(by_src.get(src, 0.0)) + per
			d[2] = float(d[2]) - dt
			if float(d[2]) <= 0.0:
				dots.erase(k)
		if float(e["root_t"]) > 0.0 and float(e["thorn_dps"]) > 0.0:
			dot += float(e["thorn_dps"])
			by_src["life+"] = float(by_src.get("life+", 0.0)) + float(e["thorn_dps"])
		if dot > 0.0:
			e["crit_hit"] = false   # a DoT kill is not a crit kill (Golden Crit)
			var d := dot * dt * (1.0 - effective_resist(e)) * cond_mult(e, true)
			if float(e["mark_t"]) > 0.0:
				d *= 1.0 + float(e["mark"]) * (1.0 + float(mods["mark_bonus"]))
			_dot_damage(e, d, by_src)
		if float(mods["magma"]) > 0.0 and burning and float(e["stun_t"]) > 0.0:
			var share := float(mods["magma"]) / (float(P["boss_pct_hp_div"]) if bool(e["boss"]) else 1.0)
			var md := share * float(e["max_hp"]) * dt
			_dot_damage(e, md, {DamageMeter.CARDS: 1.0})
		if bool(mods["permafrost"]) and soaked and poisoned and not bool(e["frozen"]):
			e["frozen"] = true
			control(e, "stun", float(P["permafrost_freeze_s"]))
			EventBus.card_effect.emit(&"freeze", pos_of(e), 0.0)
		if bool(mods["poison_wave"]) and float(e["stun_t"]) > 0.0 and float(e["stun_t"]) <= dt and poisoned:
			_poison_wave(e)
		for k: String in ["mark_t", "shred_t", "slow_t", "root_t", "stun_t", "cc_immune_t"]:
			e[k] = maxf(0.0, float(e[k]) - dt)
		if execute > 0.0 and not bool(e["boss"]) and float(e["hp"]) > 0.0 and float(e["hp"]) < float(e["max_hp"]) * execute:
			if meter != null:
				meter.add(DamageMeter.EXECUTE, float(e["hp"]))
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
## An enemy starts winding up once it first reaches its stop distance (engaged). dr = share of each hit the hero does not
## take (RunManager.taken_reduction: armor). A Boss playing a damaging ability does not wind up its normal swing.
## A Back-row shot is launched here and lands SHOT_S later; enemy_struck is emitted in the step the HP drops.
func enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float) -> float:
	var P := GameData.P
	var total := _land_shots(dt)
	var hitters := 0   # attacker cap (MC Round 18): bodies in reach that can hit right now
	for e in active():
		if float(e["dist"]) <= float(e["stop"]) + 0.01 and not bool(e["harmless"]):
			hitters += 1
	var crowd := Formulas.crowd_hit_mult(hitters)
	for e in active():
		var in_range := float(e["dist"]) <= float(e["stop"]) + 0.01
		if in_range:
			e["engaged"] = true
		if bool(e["harmless"]) or not bool(e["engaged"]) or float(e["stun_t"]) > 0.0 or float(e.get("stagger_t", 0.0)) > 0.0:
			continue
		var aslow := float(e["atk_slow"]) if float(e["slow_t"]) > 0.0 else 0.0
		e["atk"] = float(e["atk"]) + dt * (1.0 - aslow)
		if boss_ai != null and is_same(e, boss_ai.boss) and boss_ai.busy():
			# a Boss playing a damaging ability pays its budget back first (BossAI._use pushed the timer back), but its
			# normal swing never winds up past the start: it begins a full wind-up when the ability ends, so no normal
			# hit lands during or right after one (one strike clip = one HP drop; AG R47-1, R47-3)
			e["atk"] = minf(float(e["atk"]), 0.0)
			continue
		if not in_range:
			# pushed or pulled away after engaging: the wind-up goes on and the hit lands on return
			e["atk"] = minf(float(e["atk"]), float(e["interval"]))
			continue
		if float(e["atk"]) < float(e["interval"]):
			continue
		e["atk"] = float(e["atk"]) - float(e["interval"])
		e["struck"] = true   # display: the follow-through of its attack clip may play
		var per := float(e["dmg"]) * (1.0 - dr) * rage * crowd   # a pack strikes as one monster until its last member falls
		if bool(e["ranged"]):
			# a Back-row shot flies first: the HP drops when the bolt arrives, also when its monster dies meanwhile (Round 56 A)
			shots.append({"from": pos_of(e), "left": SHOT_S, "dmg": whole(maxf(float(P["min_damage_per_hit"]), per * ranged_mult)),
				"ranged": true, "boss": false})
			continue
		EventBus.enemy_struck.emit(e)
		total += whole(maxf(float(P["min_damage_per_hit"]), per))
	return total


## Advances the Back-row shots in flight; returns the damage of those that reach the hero in this step.
func _land_shots(dt: float) -> float:
	var total := 0.0
	var keep: Array[Dictionary] = []
	for s in shots:
		s["left"] = float(s["left"]) - dt
		if float(s["left"]) > 0.0:
			keep.append(s)
			continue
		total += float(s["dmg"])
		EventBus.enemy_struck.emit(s)
	shots = keep
	return total


## Sum of current HP of every enemy.
func total_hp() -> float:
	var s := 0.0
	for e in enemies:
		s += maxf(0.0, float(e["hp"]))
	return s


## Lanes in use for n bodies on the field: one each, up to LANE_MAX_SIDE on both sides of the hero line.
static func lane_count(n: int) -> int:
	return clampi(n, 1, 2 * LANE_MAX_SIDE + 1)


## Lanes of floor F's map (GDD 13.1, display only): max(map_lanes_min, region), so maps widen as regions grow.
static func lanes_for(F: int) -> int:
	return lane_count(maxi(int(GameData.P["map_lanes_min"]), Formulas.region_number(F)))


## Lane y of body j when `lanes` lanes are in use: the hero line first, then alternating up and down (0, -1, 1, -2, ...).
static func lane_y(j: int, lanes: int) -> float:
	var q := j % maxi(1, lanes)
	var side := (q + 1) / 2
	return HERO_POS.y + float(-side if q % 2 == 1 else side) * LANE_SPREAD
