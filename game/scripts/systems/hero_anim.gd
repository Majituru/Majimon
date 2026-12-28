## Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short
## one-shot clips over it (cast, hurt, the Revive intro) and a held clip when the run ends.
class_name HeroAnim
extends RefCounted

## Walking pace (world px per second) above which the base clip is "walk", then "run".
const WALK_PACE := 8.0
const RUN_PACE := 60.0
## Seconds before a second "hurt" clip may play (the hit flash still shows every hit).
const HURT_GAP := 1.4
## Seconds the hurt clip holds against new casts, so a player who keeps clicking still sees the hit (Round 56 A).
const HURT_HOLD := 0.3
## First frame played of a clip that opens on the standing pose: the cast skips its wind-up because the spell has
## already left the hand; the hurt clip skips its reference frame.
const CAST_FROM := 3
const HURT_FROM := 1

var base := "idle"   # looping clip under the one-shots
var base_t := 0.0
var shot := ""       # one-shot clip being played ("" = none)
var shot_t := 0.0
var held := false    # the one-shot is a run-end clip: it stays (on its last frame or its loop) until the screen goes
var intro := false   # the one-shot is the Revive intro: nothing interrupts it
var hurt_cd := 0.0


## Advances the clips and picks the base clip from the walking pace.
func tick(delta: float, pace: float) -> void:
	var want := "run" if pace >= RUN_PACE else ("walk" if pace >= WALK_PACE else "idle")
	if want != base:
		base = want
		base_t = 0.0
	base_t += delta
	hurt_cd = maxf(0.0, hurt_cd - delta)
	if shot == "":
		return
	shot_t += delta
	if not held and shot_t >= Visuals.hero_clip_length(shot):
		shot = ""
		intro = false


## A Mouse spell left the hand.
func cast() -> void:
	if held or intro or (shot == "hurt" and shot_t < HURT_FROM / Visuals.hero_clip_fps("hurt") + HURT_HOLD):
		return
	_play("cast", CAST_FROM)


## The hero took a hit; returns true when the hurt clip started (it interrupts a cast; the cooldown keeps it away).
func hurt() -> bool:
	if held or intro or hurt_cd > 0.0:
		return false
	hurt_cd = HURT_GAP
	_play("hurt", HURT_FROM)
	return true


## Revive: plays the intro clip ("revive" or "get_up") once before the first wave.
func play_intro(kind: StringName) -> void:
	held = false
	_play(str(kind), 0)
	intro = true


## The run ended: plays the clip of that ending and keeps it.
func end(reason: StringName) -> void:
	_play(end_clip(reason), 0)
	held = true
	intro = false


## Clip shown right now.
func clip() -> String:
	return base if shot == "" else shot


## Seconds into the clip shown right now.
func time() -> float:
	return base_t if shot == "" else shot_t


## Clip of a run ending: death, exhausted (one knee), retreat (magic exit); cap, gate, crown and f999 are victories.
static func end_clip(reason: StringName) -> String:
	match reason:
		&"death":
			return "death"
		&"exhausted":
			return "exhausted"
		&"retreat":
			return "retreat"
	return "victory"


## Starts a one-shot clip at a frame.
func _play(name: String, from: int) -> void:
	shot = name
	shot_t = float(from) / Visuals.hero_clip_fps(name)
