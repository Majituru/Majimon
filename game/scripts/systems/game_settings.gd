## Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format;
## damage numbers, VFX intensity and cutscene skipping are read where they are used.
class_name GameSettings
extends RefCounted

## Rebindable actions, in the order of the Controls column (labels: ui.key.<action>). Esc is fixed (Settings).
const ACTIONS := ["tab_upgrade", "tab_majimon", "tab_fusion", "pause", "continuous_wave", "revive", "select_card",
	"skill_nova", "skill_rally", "skill_guard"]
## Audio buses and their settings.audio keys.
const BUSES := [["Master", "master"], ["Music", "music"], ["SFX", "sfx"]]
## Keys that cannot be bound alone.
const MODIFIERS := [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK]

## Off for developer runs and tests: the window keeps the command-line size.
static var window_enabled := true


## Applies every setting that has an engine side.
static func apply_all() -> void:
	apply_window()
	apply_audio()
	apply_keys()
	NumberFormat.scientific = str(Profile.settings["numbers"]) == "scientific"


## Applies one Display setting after a change.
static func apply(key: String) -> void:
	match key:
		"window_mode":
			apply_window()
		"numbers":
			NumberFormat.scientific = str(Profile.settings["numbers"]) == "scientific"


## Fullscreen or windowed (never on a headless display or in developer runs).
static func apply_window() -> void:
	if not window_enabled or DisplayServer.get_name() == "headless":
		return
	var full := str(Profile.settings["window_mode"]) == "fullscreen"
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)


## Bus volumes from settings.audio (0..1, linear); the Music and SFX buses are created when missing.
static func apply_audio() -> void:
	var a: Dictionary = Profile.settings["audio"]
	for b: Array in BUSES:
		var i := _bus(str(b[0]))
		var v := clampf(float(a.get(b[1], 1.0)), 0.0, 1.0)
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


## Makes the Music and SFX buses and the mix effects once (GDD 13.3): a gentle compressor on SFX keeps a crowd of
## hits one layer, a limiter on Master keeps peaks below clipping.
static func ensure_buses() -> void:
	var sfx := _bus("SFX")
	_bus("Music")
	if AudioServer.get_bus_effect_count(sfx) == 0:
		var c := AudioEffectCompressor.new()
		c.threshold = -16.0
		c.ratio = 3.0
		c.attack_us = 2000.0
		c.release_ms = 180.0
		AudioServer.add_bus_effect(sfx, c)
	if AudioServer.get_bus_effect_count(0) == 0:
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, lim)


## Index of a bus, adding it (sent to Master) when it does not exist yet.
static func _bus(bus_name: String) -> int:
	var i := AudioServer.get_bus_index(bus_name)
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus_name)
		AudioServer.set_bus_send(i, "Master")
	return i


## Rebuilds the InputMap actions from settings.keys (an empty key leaves the action unbound).
static func apply_keys() -> void:
	for act: String in ACTIONS:
		if not InputMap.has_action(act):
			InputMap.add_action(act)
		InputMap.action_erase_events(act)
		var kc := key_code(act)
		if kc != KEY_NONE:
			var ev := InputEventKey.new()
			ev.keycode = kc
			InputMap.action_add_event(act, ev)


## Keycode bound to an action (KEY_NONE when unbound).
static func key_code(act: String) -> Key:
	var s := str((Profile.settings["keys"] as Dictionary).get(act, ""))
	return OS.find_keycode_from_string(s) if s != "" else KEY_NONE


## Key name shown for an action ("—" when unbound).
static func key_text(act: String) -> String:
	var s := str((Profile.settings["keys"] as Dictionary).get(act, ""))
	return s if s != "" else "—"


## Binds a key to an action; the same key is taken off any other action (GDD 12.3). Returns false for Esc/modifiers.
static func rebind(act: String, kc: Key) -> bool:
	if kc == KEY_ESCAPE or kc == KEY_NONE or MODIFIERS.has(kc):
		return false
	var keys: Dictionary = Profile.settings["keys"]
	var key_name := OS.get_keycode_string(kc)
	for other: String in ACTIONS:
		if other != act and str(keys.get(other, "")) == key_name:
			keys[other] = ""
	keys[act] = key_name
	apply_keys()
	SaveManager.request_save()
	return true


## Restores the default keys.
static func reset_keys() -> void:
	Profile.settings["keys"] = (Profile.DEFAULT_SETTINGS["keys"] as Dictionary).duplicate()
	apply_keys()
	SaveManager.request_save()


## True when the event presses the action (no echo; the action may be missing in tests).
static func pressed(event: InputEvent, act: String) -> bool:
	return InputMap.has_action(act) and event.is_action_pressed(act, false, true)


## VFX intensity: 2 = Full, 1 = Balanced, 0 = Minimal.
static func vfx_level() -> int:
	match str(Profile.settings["vfx"]):
		"minimal":
			return 0
		"balanced":
			return 1
	return 2


## Damage number mode: "all", "crits" or "off".
static func dmg_numbers() -> String:
	return str(Profile.settings["dmg_numbers"])


## A cutscene plays unless Auto-skip Seen Cutscenes is on and it was seen before; marks it seen.
static func should_play_cutscene(id: String) -> bool:
	var seen := Profile.hints_seen.has("cutscene." + id)
	Profile.hints_seen["cutscene." + id] = true
	return not (seen and bool(Profile.settings["skip_seen_cutscenes"]))
