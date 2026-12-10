## Hero skills of a run (GDD 3.10): Nova, Rally and Guard. The player triggers them by hand; nothing uses them
## automatically. This class keeps the cooldowns and the timed effects; RunManager applies what they do.
class_name HeroSkills
extends RefCounted

## Skill ids in bar order (also the order of P.skill_unlock_boss).
const IDS: Array[String] = ["nova", "rally", "guard"]
## Icon glyph (UiIcon) and bar colour of each skill.
const LOOK := {"nova": ["star", Color("#8FD3FF")], "rally": ["chevrons", Color("#FF9F43")], "guard": ["shield", Color("#5EE08A")]}

## Seconds left on each cooldown.
var cd := {"nova": 0.0, "rally": 0.0, "guard": 0.0}
## Seconds left of the timed effects (Rally, Guard).
var left := {"rally": 0.0, "guard": 0.0}


## A skill is unlocked for good once the boss of its floor fell (0 = with the Root Node).
static func unlocked(id: String) -> bool:
	var need := int(GameData.P["skill_unlock_boss"][IDS.find(id)])
	if need == 0:
		return Profile.node_level("awakening") > 0
	return Profile.boss_killed_ever.has(need)


## Floor whose boss unlocks the skill (0 = Root Node).
static func unlock_floor(id: String) -> int:
	return int(GameData.P["skill_unlock_boss"][IDS.find(id)])


## Cooldown length of a skill in seconds.
static func cooldown(id: String) -> float:
	return float(GameData.P["skill_%s_cd" % id])


## True when the skill is unlocked and off cooldown.
func ready(id: String) -> bool:
	return unlocked(id) and float(cd[id]) <= 0.0


## Starts the cooldown (and the timed effect) of a skill that was just used.
func start(id: String) -> void:
	cd[id] = cooldown(id)
	if left.has(id):
		left[id] = float(GameData.P["skill_%s_s" % id])


## Advances cooldowns and timed effects.
func tick(dt: float) -> void:
	for id: String in cd:
		cd[id] = maxf(0.0, float(cd[id]) - dt)
	for id: String in left:
		left[id] = maxf(0.0, float(left[id]) - dt)


## Majimon damage multiplier while Rally lasts.
func rally_mult() -> float:
	return 1.0 + float(GameData.P["skill_rally_bonus"]) if float(left["rally"]) > 0.0 else 1.0


## Share of incoming damage Guard removes right now (0 when it is not up).
func guard_dr() -> float:
	return float(GameData.P["skill_guard_dr"]) if float(left["guard"]) > 0.0 else 0.0
