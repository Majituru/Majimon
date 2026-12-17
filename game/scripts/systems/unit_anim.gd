## Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a
## looping base clip picked by the hero's pace and a one-shot attack / skill clip over it. A monster keeps none: its
## pose is read from its combat record (walk frames from the distance walked, attack frames from its hit timer).
class_name UnitAnim
extends RefCounted

## First frame of a one-shot clip (frame 0 is the standing pose, and the shot has already left).
const SHOT_FROM := 1
## Share of an attack clip that must have played before the next attack may restart it (fast attackers do not stutter).
const RESTART_AFTER := 0.6
## Share of a monster's attack clip at which its hit lands.
const HIT_AT := 0.5
## A monster's attack clip takes at most this share of its attack interval (fast attackers play it faster).
const ATTACK_SHARE := 0.9

var kind: String
var id: String
var base := "idle"   # looping clip under the one-shot
var base_t := 0.0
var shot := ""       # one-shot clip being played ("" = none)
var shot_t := 0.0
var phase := 0.0     # idle offset in seconds, so the army does not breathe in step


## An animation state for the unit res://art/<kind>/<id>.png.
func _init(unit_kind: String, unit_id: String) -> void:
	kind = unit_kind
	id = unit_id
	phase = float(absi(hash(unit_id)) % 97) / 97.0 * float(Visuals.UNIT_CLIP_S["idle"])


## Advances the clips and picks the base clip from the hero's walking pace (the army walks and runs with the hero).
func tick(delta: float, pace: float) -> void:
	var want := "run" if pace >= HeroAnim.RUN_PACE else ("walk" if pace >= HeroAnim.WALK_PACE else "idle")
	if want != base:
		base = want
		base_t = 0.0
	base_t += delta
	if shot == "":
		return
	shot_t += delta
	if shot_t >= float(Visuals.UNIT_CLIP_S[shot]):
		shot = ""


## Starts a one-shot clip ("attack" or "skill"); returns true when it started. A skill plays out before an attack
## may replace it, and a clip is not restarted while its first part still plays.
func play(clip: String) -> bool:
	if Visuals.unit_frames(kind, id, clip) == 0:
		return false
	if shot == "skill" and clip != "skill":
		return false
	if shot == clip and shot_t < RESTART_AFTER * float(Visuals.UNIT_CLIP_S[clip]):
		return false
	shot = clip
	shot_t = float(SHOT_FROM) / float(Visuals.unit_frames(kind, id, clip)) * float(Visuals.UNIT_CLIP_S[clip])
	return true


## Clip shown right now.
func clip() -> String:
	return base if shot == "" else shot


## Frame of the clip shown right now.
func frame() -> int:
	var c := clip()
	var n := Visuals.unit_frames(kind, id, c)
	if n == 0:
		return 0
	if shot != "":
		return Visuals.unit_frame(c, shot_t, n, false)
	return Visuals.unit_frame(c, base_t + (phase if c == "idle" else 0.0), n, true)


## Pose of a monster from its combat record: [clip, frame], or ["", 0] when it has no sheet (the still sprite is
## drawn). Walking: the frame follows the distance walked, so the feet match the ground and a rooted or stunned body
## stands still. In reach: the attack clip is timed so that its middle is the moment the hit lands. Between attacks a
## boss plays its idle clip, the others hold their standing pose. `skill_t` >= 0 is a boss's skill clip being played.
## phase (0..1): a pack member's own step and swing, so a horde does not move in lockstep (0 = the enemy itself).
## strike_next / strike_since: a boss's next ability strike and the time since its last one (BossAI): the attack
## clip is timed so its impact frame is the moment the ability hit lands (Round 47: one hit, one drop, one effect).
static func enemy_pose(e: Dictionary, enemy_id: String, clock: float, skill_t := -1.0, phase := 0.0,
		strike_next := INF, strike_since := INF) -> Array:
	if enemy_id == "":
		return ["", 0]
	if skill_t >= 0.0:
		var ns := Visuals.unit_frames("enemy", enemy_id, "skill")
		if ns > 0:
			return ["skill", Visuals.unit_frame("skill", skill_t, ns, false)]
	var nw := Visuals.unit_frames("enemy", enemy_id, "walk")
	if float(e["dist"]) > float(e["stop"]) + 0.01:
		if nw == 0:
			return ["", 0]
		var stride := float(GameData.roles[str(e["role"])]["speed"]) * float(Visuals.UNIT_CLIP_S["walk"])
		# each body its own step phase (user bug list #1: a crowd that walks in step looks like one stacked sprite)
		var own := CombatSim.jitter(int(e.get("seq", 0)), 3)
		return ["walk", int(fposmod(-float(e["dist"]) / stride + phase + own, 1.0) * nw) % nw]
	var na := Visuals.unit_frames("enemy", enemy_id, "attack")
	if na > 0 and (strike_next < INF or strike_since < float(Visuals.UNIT_CLIP_S["attack"])):
		var sl := float(Visuals.UNIT_CLIP_S["attack"])
		var sb := HIT_AT * sl
		if strike_next <= sb:
			return ["attack", mini(int((sb - strike_next) / sl * na), na - 1)]   # winding up: lands at the impact frame
		if strike_since < sl - sb:
			return ["attack", mini(int((sb + strike_since) / sl * na), na - 1)]   # following through
	if na > 0 and bool(e["engaged"]) and not bool(e["harmless"]):
		var interval := float(e["interval"])
		var atk := float(e["atk"]) if phase == 0.0 else fposmod(float(e["atk"]) + phase * interval, interval)
		var length := minf(float(Visuals.UNIT_CLIP_S["attack"]), interval * ATTACK_SHARE)
		var before := HIT_AT * length
		var u := -1.0
		if interval - atk <= before:
			u = before - (interval - atk)       # winding up: the hit lands when the timer fills
		elif (bool(e.get("struck", false)) or phase != 0.0) and atk >= 0.0 and atk < length - before:
			u = before + atk                    # following through after the hit
		if u >= 0.0:
			return ["attack", mini(int(u / length * na), na - 1)]
	if bool(e["boss"]):
		var ni := Visuals.unit_frames("enemy", enemy_id, "idle")
		if ni > 0:
			return ["idle", Visuals.unit_frame("idle", clock, ni, true)]
	return ["walk", int(CombatSim.jitter(int(e.get("seq", 0)), 3) * nw) % nw] if nw > 0 else ["", 0]
