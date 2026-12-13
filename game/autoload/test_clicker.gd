## TEST-ONLY human click simulator (balance testing, debug builds only; user request 12 Dec 2026): F10 turns it on / off,
## [ / ] lower / raise the rate (4 / 6 / 8 clicks a second), F11 steps through them. While on it left-clicks the monster nearest the hero through the world view's own
## click handler, exactly like a real click, and the Boss weak point while a charge is up (MC request 13 Dec 2026);
## it never touches a menu, a node, a card or Revive, and changes no rule.
extends Node

## Click rates F11 steps through (clicks per second).
const RATES: Array[int] = [4, 6, 8]
## Rate when the game starts.
const DEFAULT_CPS := 4
## A human's clicks are not evenly spaced: every pause is the mean pause times 1 ± JITTER.
const JITTER := 0.1
## Screen spot of the "TEST CLICKER" label: bottom middle, just above the Stamina / HP card (y 584) and between the two
## hint bubbles (x 16-356 and 624-884); it also hides while a guide, the Card Pick or a pause is open (MC request 13 Dec 2026).
const LABEL_POS := Vector2(380, 540)
## Seconds the clicker waits after a Boss charge starts before it clicks the weak point (a random pick in this range).
const WEAK_DELAY := Vector2(0.3, 0.8)

var available := true            # debug builds only (release builds ignore F10 / F11)
var on := false                  # off when the game starts; never saved
var cps := DEFAULT_CPS           # clicks per second while on
var clicks := 0                  # clicks sent this session (tests read it)
var _wait := 0.0                 # seconds until the next click is due (below 0: late, caught up on the next pauses)
var _weak_wait := -1.0           # seconds until the weak point click of the current charge (-1: none planned, INF: sent)
var _rng := RandomNumberGenerator.new()   # its own stream: the game's random streams are untouched
var _layer: CanvasLayer
var _label: Label


## Keys work in pause menus too; the clicker itself waits while the game is paused.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	available = OS.is_debug_build()
	_rng.randomize()


## F10: on / off. [ / ]: slower / faster (macOS takes F11). F11: next click rate.
func _input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not available or k == null or not k.pressed or k.echo:
		return
	if k.keycode == KEY_F10:
		set_on(not on)
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_F11:
		next_rate()
		get_viewport().set_input_as_handled()
	elif _is_key(k, KEY_BRACKETLEFT, "["):
		step_rate(-1)
		get_viewport().set_input_as_handled()
	elif _is_key(k, KEY_BRACKETRIGHT, "]"):
		step_rate(1)
		get_viewport().set_input_as_handled()


## True for the key that types `ch` (a Turkish Mac layout types [ ] with Option + 8 / 9) or the key at its place on a
## US keyboard.
func _is_key(k: InputEventKey, key: Key, ch: String) -> bool:
	return k.keycode == key or k.physical_keycode == key or (k.unicode != 0 and char(k.unicode) == ch)


## Turns the clicker on or off; the balance log writes test_clicker_on / test_clicker_off with the rate.
func set_on(value: bool) -> void:
	if value == on:
		return
	on = value
	_wait = 0.0
	_weak_wait = -1.0
	_show()
	EventBus.test_clicker_toggled.emit(on, cps)


## Steps to the next rate of RATES, after the fastest back to the slowest (F11).
func next_rate() -> void:
	_set_rate(RATES[(RATES.find(cps) + 1) % RATES.size()])


## One rate slower (dir = -1, [) or faster (dir = +1, ]); stops at the slowest and the fastest.
func step_rate(dir: int) -> void:
	_set_rate(RATES[clampi(RATES.find(cps) + dir, 0, RATES.size() - 1)])


## Sets the rate; when it changes while on, the balance log writes test_clicker_on with the new rate.
func _set_rate(value: int) -> void:
	if value == cps:
		return
	cps = value
	_show()
	if on:
		EventBus.test_clicker_toggled.emit(true, cps)


## Clicks in real time (the player's hand does not follow the x2 / x4 game speed).
func _process(delta: float) -> void:
	if on:
		tick(delta)
	if _layer != null:
		_layer.visible = on and not _overlay_open()


## True while a guide, the Card Pick screen or a pause is up, or no Realm is on screen (the main menu's Quit button,
## MC Round 3): the label hides so it covers no popup.
func _overlay_open() -> bool:
	return RunManager.guide_open or RunManager.card_open or RunManager.paused or get_tree().paused or world_view() == null


## Advances the clicker by dt real seconds: one left click when its pause is over and a monster is there. It waits out
## the game's click cap (RunManager.click_cd) so every click it sends reaches the game; a late click is caught up on
## the next pauses, so the rate stays the chosen one.
func tick(dt: float) -> void:
	_weak_tick(dt)
	_wait -= dt
	if _wait > 0.0 or RunManager.click_cd > 1.0e-6:
		return
	var world := world_view()
	var at := target()
	if world == null or not at.is_finite():
		_wait = maxf(_wait, 0.0)   # waits for a monster without saving clicks up
		return
	_send(world, at)
	clicks += 1
	_wait = maxf(_wait + (1.0 / float(cps)) * (1.0 + _rng.randf_range(-JITTER, JITTER)), -0.5 / float(cps))


## The Boss weak point: a charge that starts gets one click on its weak point after WEAK_DELAY seconds (real time).
func _weak_tick(dt: float) -> void:
	if RunManager.charge_left <= 0.0 or RunManager.run == null:
		_weak_wait = -1.0
		return
	if _weak_wait < 0.0:
		_weak_wait = _rng.randf_range(WEAK_DELAY.x, WEAK_DELAY.y)
		return
	if _weak_wait == INF or _overlay_open():
		return   # waits: a click under a guide, the Card Pick or a pause would be dropped
	_weak_wait -= dt
	var world := world_view()
	if _weak_wait > 0.0 or world == null:
		return
	_weak_wait = INF
	_send(world, RunManager.weak_at)
	clicks += 1


## The world point to click: the standing member nearest the hero of the live monster nearest the hero; INF when the
## clicker must not click (no run in play, a pause, the Card Pick screen, a guide, or nothing on the field).
func target() -> Vector2:
	if RunManager.run == null or RunManager.combat == null or RunManager.paused or RunManager.card_open \
			or RunManager.guide_open or get_tree().paused:
		return Vector2.INF
	var s := RunManager.state
	if s == RunManager.State.IDLE or s == RunManager.State.PREP or s == RunManager.State.END:
		return Vector2.INF
	var best := Vector2.INF
	var best_d := INF
	for e: Dictionary in RunManager.combat.active():
		if float(e["hp"]) <= 0.0:
			continue
		for p: Vector2 in CombatSim.member_points(e):
			var d := p.distance_to(CombatSim.HERO_POS)
			if d < best_d:
				best_d = d
				best = p
	return best


## The world view that takes the clicks (null when no Realm is on screen).
func world_view() -> Node2D:
	var wv := get_tree().get_first_node_in_group(&"world_view") as Node2D
	return wv if wv != null and wv.is_inside_tree() and wv.is_visible_in_tree() else null


## One left click at a world point, pressed and released, given to the world view's input handler in its viewport's
## coordinates, the same event a real click becomes there (so the same hit test, damage and click cap apply).
func _send(world: Node2D, at: Vector2) -> void:
	var to_view := world.get_canvas_transform() * world.get_global_transform()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = to_view * (at + Visuals.world_origin())
		ev.global_position = ev.position
		world.call("_unhandled_input", ev)


## Shows "TEST CLICKER: N CPS" while on, hides it while off.
func _show() -> void:
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = 119
		add_child(_layer)
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 10))
		pc.position = LABEL_POS
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(pc)
		_label = UiTheme.label("", 13, UiTheme.BLITZ)
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(_label)
	_label.text = tr("ui.test_clicker.label").format({"cps": cps})
	_layer.visible = on and not _overlay_open()
