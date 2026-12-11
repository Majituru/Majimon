## Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is
## silently off (development, itch build). It also runs the achievement checks after game events and reports unlocks.
extends Node

## EventBus signals after which achievement conditions may have changed (kills are counted per floor).
const CHECK_SIGNALS := ["fight_cleared", "floor_cleared", "boss_killed", "boss_passed", "run_ended", "rebirth_done",
	"nodes_changed", "card_picked", "army_changed", "class_evolved", "fusion_made", "rb_bought", "blitz_finished",
	"profile_loaded"]

var enabled := false          # Steam is running and initialised
var _steam: Object = null     # GodotSteam singleton
var _check_queued := false


## Starts Steam when GodotSteam is present and listens for events that can unlock achievements.
func _ready() -> void:
	if Engine.has_singleton("Steam"):
		_steam = Engine.get_singleton("Steam")
		var res: Variant = _steam.call("steamInitEx", false)   # GodotSteam 4.x: {"status": 0 = OK, "verbal": ...}
		enabled = res is Dictionary and int((res as Dictionary).get("status", 1)) == 0
		if not enabled:
			push_warning("Steam not started: %s" % str(res))
	for s: Dictionary in EventBus.get_signal_list():
		var sig := str(s["name"])
		if sig in CHECK_SIGNALS:
			var argc := (s["args"] as Array).size()
			EventBus.connect(sig, queue_check.unbind(argc) if argc > 0 else queue_check)
	EventBus.achievement_unlocked.connect(_report)
	EventBus.profile_loaded.connect(sync_all)


## Steam callbacks every frame while Steam runs.
func _process(_delta: float) -> void:
	if enabled:
		_steam.call("run_callbacks")


## Checks the achievement conditions once at the end of this frame (several events in one frame check once).
func queue_check() -> void:
	if _check_queued or not GameData.loaded:
		return
	_check_queued = true
	_check.call_deferred()


## Deferred achievement check.
func _check() -> void:
	_check_queued = false
	AchievementSystem.unlock_new()


## Reports one unlocked achievement to Steam.
func _report(id: String) -> void:
	if not enabled:
		return
	var api := AchievementSystem.steam_name(id)
	if api != "":
		_steam.call("setAchievement", api)
		_steam.call("storeStats")


## Re-sends every achievement of the loaded profile (Steam ignores ones already set), then checks for new ones.
func sync_all() -> void:
	if enabled:
		for id in Profile.achievements:
			var api := AchievementSystem.steam_name(id)
			if api != "":
				_steam.call("setAchievement", api)
		_steam.call("storeStats")
	queue_check()
