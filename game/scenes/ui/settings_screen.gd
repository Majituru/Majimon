## Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at
## once (no Save button). Only options that do not change the game live here.
extends Control

## Player left the screen (Back button; Esc is handled by main.gd).
signal closed

## Display segments: settings key, label key, [value, text key] choices.
const DISPLAY := [
	["window_mode", "ui.settings.window_mode", [["fullscreen", "ui.opt.fullscreen"], ["windowed", "ui.opt.windowed"]]],
	["dmg_numbers", "ui.settings.dmg_numbers", [["all", "ui.opt.all"], ["crits", "ui.opt.crits_only"], ["off", "ui.opt.off"]]],
	["vfx", "ui.settings.vfx", [["full", "ui.opt.full"], ["balanced", "ui.opt.balanced"], ["minimal", "ui.opt.minimal"]]],
	["numbers", "ui.settings.numbers", [["short", "ui.opt.short"], ["scientific", "ui.opt.scientific"]]],
]
## Audio sliders: settings.audio key and label key.
const AUDIO := [["master", "ui.settings.audio_master"], ["music", "ui.settings.audio_music"], ["sfx", "ui.settings.audio_sfx"]]
## Column x positions and widths (1.05 : 0.9 : 1.05 as in the reference).
const COLS := [[56.0, 395.0], [471.0, 338.0], [829.0, 395.0]]
## Muted caption colour of the reference.
const CAPTION := Color("#8D9ABA")

var _capture := ""            # action waiting for a key ("" = none)
var _body: Control


## Full-screen layer with the backdrop; the columns are built from the current settings.
func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiTheme.backdrop(Vector2(0.5, 0.0)))
	_build()


## Builds the header and the three columns.
func _build() -> void:
	_body = Control.new()
	_body.size = size
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	var back := Button.new()
	back.position = Vector2(56, 36)
	back.size = Vector2(52, 52)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.TILE, 16, Color(1, 1, 1, 0.12), 1))
	back.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.TILE.lightened(0.1), 16, Color(1, 1, 1, 0.2), 1))
	back.add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.TILE_DARK, 16, Color(1, 1, 1, 0.12), 1))
	var bi := UiIcon.make("back", UiTheme.TEXT, 22)
	bi.position = Vector2(15, 15)
	back.add_child(bi)
	back.pressed.connect(func() -> void: closed.emit())
	_body.add_child(back)
	var title := UiTheme.title_label(tr("ui.settings.title"), 42)
	title.position = Vector2(124, 38)
	_body.add_child(title)
	var saved := UiTheme.label(tr("ui.settings.saved"), 14, CAPTION, "body_heavy")
	saved.position = Vector2(724, 54)
	saved.size = Vector2(500, 20)
	saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_body.add_child(saved)
	_build_display(_column(0, "ui.settings.display", 14))
	_build_audio(_column(1, "ui.settings.audio", 18))
	_build_controls(_column(2, "ui.settings.controls", 12))


## Rebuilds after a change (deferred: the pressed button is part of the old tree).
func _rebuild() -> void:
	if _body != null:
		remove_child(_body)
		_body.queue_free()
	_build()


## One column card with its heading; returns the content box.
func _column(i: int, key: String, sep: int) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.position = Vector2(float(COLS[i][0]), 110)
	pc.custom_minimum_size = Vector2(float(COLS[i][1]), 0)
	var sb := UiTheme.card(24, UiTheme.TILE)
	sb.set_content_margin_all(22)
	pc.add_theme_stylebox_override("panel", sb)
	_body.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	pc.add_child(v)
	v.add_child(UiTheme.title_label(tr(key), 22))
	return v


## Display: four segmented choices and the Auto-skip Seen Cutscenes switch.
func _build_display(v: VBoxContainer) -> void:
	for d: Array in DISPLAY:
		_segment(v, str(d[0]), str(d[1]), d[2])
	var row := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 14)
	sb.content_margin_left = 14
	sb.content_margin_right = 10
	row.add_theme_stylebox_override("panel", sb)
	row.custom_minimum_size = Vector2(0, 50)
	v.add_child(row)
	var h := HBoxContainer.new()
	row.add_child(h)
	var l := UiTheme.label(tr("ui.settings.skip_seen"), 16, UiTheme.TEXT, "button")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	var sw := CheckButton.new()
	sw.focus_mode = Control.FOCUS_NONE
	sw.button_pressed = bool(Profile.settings["skip_seen_cutscenes"])
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw.toggled.connect(func(on: bool) -> void: _set_value("skip_seen_cutscenes", on, false))
	h.add_child(sw)
	# Guides: pause and show how a new feature works the first time it can be used (GDD 12.4)
	var grow := PanelContainer.new()
	grow.add_theme_stylebox_override("panel", sb)
	grow.custom_minimum_size = Vector2(0, 50)
	grow.tooltip_text = tr("ui.settings.guides_tip")
	v.add_child(grow)
	var gh := HBoxContainer.new()
	grow.add_child(gh)
	var gl := UiTheme.label(tr("ui.settings.guides"), 16, UiTheme.TEXT, "button")
	gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gh.add_child(gl)
	var gsw := CheckButton.new()
	gsw.focus_mode = Control.FOCUS_NONE
	gsw.button_pressed = bool(Profile.settings.get("guides", true))
	gsw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gsw.toggled.connect(func(on: bool) -> void: _set_value("guides", on, false))
	gh.add_child(gsw)
	# guides show once per computer; this brings them all back (MC Round 22)
	var rb := Button.new()
	rb.text = tr("ui.settings.guides_reset")
	rb.tooltip_text = tr("ui.settings.guides_reset_tip")
	rb.focus_mode = Control.FOCUS_NONE
	rb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb.pressed.connect(func() -> void:
		Guide.reset_seen()
		rb.text = tr("ui.settings.guides_reset_done")
		rb.disabled = true)
	gh.add_child(rb)


## Label and a row of choice buttons in an inset; the current value is gold.
func _segment(v: VBoxContainer, key: String, label_key: String, opts: Array) -> void:
	var g := VBoxContainer.new()
	g.add_theme_constant_override("separation", 8)
	v.add_child(g)
	g.add_child(UiTheme.label(tr(label_key), 16, UiTheme.TEXT, "button"))
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 14)
	sb.set_content_margin_all(4)
	pc.add_theme_stylebox_override("panel", sb)
	g.add_child(pc)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	pc.add_child(h)
	for o: Array in opts:
		var b := Button.new()
		b.text = tr(str(o[1]))
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 15)
		if str(Profile.settings[key]) == str(o[0]):
			UiTheme.make_gold(b, 11)
		else:
			b.add_theme_stylebox_override("normal", UiTheme.box(Color(0, 0, 0, 0), 11))
			b.add_theme_stylebox_override("hover", UiTheme.box(Color(1, 1, 1, 0.06), 11))
			b.add_theme_stylebox_override("pressed", UiTheme.box(Color(1, 1, 1, 0.1), 11))
			b.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		var val := str(o[0])
		b.pressed.connect(func() -> void: _set_value(key, val, true))
		h.add_child(b)


## Stores a setting, applies it, saves and (for segments) redraws the choices.
func _set_value(key: String, val: Variant, redraw: bool) -> void:
	Profile.settings[key] = val
	GameSettings.apply(key)
	SaveManager.request_save()
	if redraw:
		_rebuild.call_deferred()


## Audio: Master, Music and Sound Effects sliders (0–100) with their value.
func _build_audio(v: VBoxContainer) -> void:
	var a: Dictionary = Profile.settings["audio"]
	for row: Array in AUDIO:
		var k := str(row[0])
		var g := VBoxContainer.new()
		g.add_theme_constant_override("separation", 9)
		v.add_child(g)
		var h := HBoxContainer.new()
		g.add_child(h)
		var l := UiTheme.label(tr(str(row[1])), 16, UiTheme.TEXT, "button")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var val := UiTheme.label(str(roundi(float(a[k]) * 100.0)), 16, UiTheme.PROGRESS, "button")
		h.add_child(val)
		var s := HSlider.new()
		s.min_value = 0
		s.max_value = 100
		s.step = 1
		s.value = roundi(float(a[k]) * 100.0)
		s.focus_mode = Control.FOCUS_NONE
		var track := UiTheme.box(UiTheme.INSET, 4)
		track.content_margin_top = 4
		track.content_margin_bottom = 4
		s.add_theme_stylebox_override("slider", track)
		s.add_theme_stylebox_override("grabber_area", UiTheme.box(UiTheme.PROGRESS, 4))
		s.add_theme_stylebox_override("grabber_area_highlight", UiTheme.box(UiTheme.PROGRESS.lightened(0.15), 4))
		s.value_changed.connect(func(x: float) -> void:
			(Profile.settings["audio"] as Dictionary)[k] = x / 100.0
			val.text = str(roundi(x))
			GameSettings.apply_audio()
			SaveManager.request_save())
		g.add_child(s)


## Controls: one row per action with its key (click, then press a key), the fixed Esc row, note and Reset to Default.
func _build_controls(v: VBoxContainer) -> void:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	v.add_child(rows)
	for act: String in GameSettings.ACTIONS:
		var waiting := _capture == act
		var pc := _key_row(rows, waiting)
		var h := pc.get_child(0) as HBoxContainer
		var l := UiTheme.label(tr("ui.key." + act), 15, UiTheme.TEXT, "body_heavy")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		var b := Button.new()
		b.text = tr("ui.settings.rebind") if waiting else GameSettings.key_text(act)
		b.custom_minimum_size = Vector2(44, 32)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 13 if waiting else 14)
		if waiting:
			UiTheme.make_gold(b, 9)
		else:
			var kb := UiTheme.box(UiTheme.TILE, 9)
			kb.border_width_bottom = 2
			kb.border_color = Color(0, 0, 0, 0.35)
			kb.content_margin_left = 10
			kb.content_margin_right = 10
			b.add_theme_stylebox_override("normal", kb)
			b.add_theme_stylebox_override("hover", UiTheme.box(UiTheme.TILE.lightened(0.12), 9))
			b.add_theme_stylebox_override("pressed", UiTheme.box(UiTheme.TILE_DARK, 9))
		b.pressed.connect(func() -> void:
			_capture = act
			_rebuild.call_deferred())
		h.add_child(b)
	var esc := _key_row(rows, false)
	var eh := esc.get_child(0) as HBoxContainer
	var el := UiTheme.label(tr("ui.key.settings"), 15, UiTheme.TEXT_DIM, "body_heavy")
	el.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	el.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eh.add_child(el)
	var lock := PanelContainer.new()
	var lb := UiTheme.box(Color("#1A2440"), 9)
	lb.content_margin_left = 10
	lb.content_margin_right = 10
	lock.add_theme_stylebox_override("panel", lb)
	lock.custom_minimum_size = Vector2(44, 32)
	lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eh.add_child(lock)
	var lh := HBoxContainer.new()
	lh.add_theme_constant_override("separation", 6)
	lock.add_child(lh)
	var li := UiIcon.make("lock", Color("#7F8BAA"), 12)
	li.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lh.add_child(li)
	var lt := UiTheme.label(OS.get_keycode_string(KEY_ESCAPE), 14, UiTheme.TEXT_DIM, "button")
	lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lh.add_child(lt)
	v.add_child(UiTheme.label(tr("ui.settings.key_fixed"), 13, CAPTION, "body_heavy"))
	var reset := Button.new()
	reset.text = tr("ui.settings.reset_keys")
	reset.custom_minimum_size = Vector2(0, 44)
	reset.focus_mode = Control.FOCUS_NONE
	reset.add_theme_font_size_override("font_size", 16)
	reset.pressed.connect(func() -> void:
		_capture = ""
		GameSettings.reset_keys()
		_rebuild.call_deferred())
	v.add_child(reset)


## Inset row for one key binding (gold-tinted while it waits for a key); returns the row with its HBox.
func _key_row(parent: Node, waiting: bool) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(Color(UiTheme.GOLD, 0.10), 12, Color(UiTheme.GOLD, 0.55), 1) if waiting \
		else UiTheme.box(UiTheme.INSET, 12)
	sb.content_margin_left = 12
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(0, 40)
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	return pc


## While a row waits, the next key press is bound to it (Esc cancels); nothing else sees that press.
func _input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if _capture == "" or k == null or not k.pressed or k.echo:
		return
	get_viewport().set_input_as_handled()
	if GameSettings.MODIFIERS.has(k.keycode):
		return
	if k.keycode != KEY_ESCAPE:
		GameSettings.rebind(_capture, k.keycode)
	_capture = ""
	_rebuild.call_deferred()
