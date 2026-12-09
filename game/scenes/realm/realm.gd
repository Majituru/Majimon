## Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px).
extends Control

## Settings was asked for from the Pause overlay.
signal settings_requested
## Quit to the main menu was asked for from the Pause overlay.
signal quit_requested

var world_container: SubViewportContainer
var hud: Control
var panel: Control
var _picker: Control = null
var _pause: Control = null


## Builds the screen tree in code.
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.get_theme()
	var bg := ColorRect.new()
	bg.color = Color("#0D1322")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var view := Visuals.world_view_size()
	var rs := Visuals.RENDER_SCALE   # the world is rendered at RENDER_SCALE px per world px and shown scaled down
	world_container = SubViewportContainer.new()
	world_container.stretch = false
	world_container.size = Vector2(view) * rs
	world_container.scale = Vector2.ONE * (Visuals.WORLD_SCALE / rs)
	world_container.position = ((Visuals.FIELD_SIZE - Vector2(view) * Visuals.WORLD_SCALE) * 0.5).floor()
	world_container.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	world_container.clip_contents = true
	add_child(world_container)
	var vp := SubViewport.new()
	vp.size = Vector2i(Vector2(view) * rs)
	vp.handle_input_locally = true
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	world_container.add_child(vp)
	vp.canvas_transform = Transform2D.IDENTITY.scaled(Vector2(rs, rs))   # world_view.gd updates it with the camera zoom
	var wv := Node2D.new()
	wv.set_script(load("res://scenes/realm/world_view.gd"))
	vp.add_child(wv)
	hud = load("res://scenes/ui/hud.gd").new()
	hud.position = Vector2.ZERO
	hud.size = Visuals.FIELD_SIZE
	add_child(hud)
	panel = load("res://scenes/ui/right_panel.gd").new()
	panel.position = Vector2(Visuals.FIELD_SIZE.x, 0)
	panel.size = Vector2(1280.0 - Visuals.FIELD_SIZE.x, 720)
	add_child(panel)
	hud.cards_requested.connect(open_cards)


## Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key).
func open_cards() -> void:
	var run := RunManager.run
	if _picker != null or run == null or run.pending_cards() == 0 or RunManager.state == RunManager.State.END \
			or RunManager.paused:
		return
	var layer := CanvasLayer.new()
	layer.layer = 5   # over the HUD and the right panel
	add_child(layer)
	_picker = load("res://scenes/ui/card_picker.gd").new()
	_picker.theme = theme
	_picker.closed.connect(func() -> void:
		_picker = null
		layer.queue_free())
	layer.add_child(_picker)


## The run ended: shows the run end banner over the whole screen and returns it (main.gd goes on at its "finished").
func show_run_end(reason: StringName, floor_num: int) -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 7   # over the HUD, the right panel and every overlay
	add_child(layer)
	var banner: Control = load("res://scenes/ui/run_end_banner.gd").new()
	banner.theme = theme
	banner.set("reason", reason)
	banner.set("floor_num", floor_num)
	layer.add_child(banner)
	return banner


## The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends.
func _process(_delta: float) -> void:
	var st := RunManager.state
	var want := RunManager.paused and st != RunManager.State.END and st != RunManager.State.IDLE
	if want and _pause == null:
		var layer := CanvasLayer.new()
		layer.layer = 6   # over the Card Pick layer
		add_child(layer)
		_pause = load("res://scenes/ui/pause_menu.gd").new()
		_pause.theme = theme
		_pause.connect("settings_requested", func() -> void: settings_requested.emit())
		_pause.connect("quit_requested", func() -> void: quit_requested.emit())
		layer.add_child(_pause)
	elif not want and _pause != null:
		_pause.get_parent().queue_free()
		_pause = null


## Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Continuous Wave, Select Card; F5 cycles game speed
## (developer only). Esc (the game menu = this Pause overlay) is handled by main.gd.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if GameSettings.pressed(event, "pause"):
		RunManager.paused = not RunManager.paused
	elif GameSettings.pressed(event, "continuous_wave"):
		RunManager.continuous_wave = not RunManager.continuous_wave
	elif GameSettings.pressed(event, "select_card"):
		open_cards()
	elif k.keycode == KEY_F5:
		RunManager.speed = 1 if RunManager.speed >= 4 else RunManager.speed * 2
