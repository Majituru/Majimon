## The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens
## between runs (Node Tree, Summary, Rebirth, Ascension) it is the same card without the run rows: Back, Settings,
## Main Menu.
extends Control

## Settings was chosen.
signal settings_requested
## Main Menu was chosen (a run resumes later from the start of its floor).
signal quit_requested
## Back was chosen on the menu between runs.
signal closed

## True = the Pause overlay of a run; false = the menu between runs. Set before the node enters the tree.
var in_run := true
## Script name of the screen under the menu between runs ("node_tree_screen", "summary", ...): the first row names
## it ("Back to Node Tree"), so Back is never mistaken for the way to the main menu.
var screen := "realm"


## Dims the screen and builds the centred card.
func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.09, 0.86)
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.size = size
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 0)
	var sb := UiTheme.card(28, UiTheme.TILE)
	sb.set_content_margin_all(30)
	card.add_theme_stylebox_override("panel", sb)
	center.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(56, 56)
	tile.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tile.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_ACTIVE, 18, Color(1, 1, 1, 0.14), 1))
	var pi := UiIcon.make("pause" if in_run else "menu", UiTheme.TEXT, 24)
	pi.position = Vector2(16, 16)
	tile.add_child(pi)
	v.add_child(tile)
	var title := UiTheme.title_label(tr("ui.hud.paused" if in_run else "ui.menu.menu"), 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var esc := OS.get_keycode_string(KEY_ESCAPE)
	var resume := _row(v, PauseMenuText.back("realm" if in_run else screen), "play" if in_run else "back", esc, "gold")
	resume.pressed.connect(func() -> void:
		if in_run:
			RunManager.paused = false
		else:
			closed.emit())
	var settings := _row(v, tr("ui.menu.settings"), "gear", "", "")
	settings.pressed.connect(func() -> void: settings_requested.emit())
	if in_run:
		var retreat := _row(v, tr("ui.hud.retreat"), "flag", tr("ui.pause.retreat_note"), "red")
		retreat.pressed.connect(func() -> void: RunManager.retreat())
	var quit := _row(v, tr("ui.menu.main_menu"), "exit", "", "")
	quit.pressed.connect(func() -> void: quit_requested.emit())
	var note := UiTheme.label(tr("ui.pause.quit_note" if in_run else "ui.menu.saved_note"), 14, UiTheme.TEXT_DIM, "body_heavy")
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(360, 0)
	v.add_child(note)


## One wide button: icon, text and a dim hint on the right (style "gold", "red" or plain).
func _row(v: VBoxContainer, text: String, icon: String, hint: String, style: String) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	var gold := style == "gold"
	b.custom_minimum_size = Vector2(0, 60 if gold else 54)
	b.add_theme_font_size_override("font_size", 23 if gold else 20)
	var fg := UiTheme.TEXT
	var dim := Color("#8D9ABA")
	if gold:
		UiTheme.make_gold(b, 18)
		fg = UiTheme.TEXT_ON_GOLD
		dim = Color("#7A5310")
	elif style == "red":
		b.add_theme_stylebox_override("normal", UiTheme.box(Color("#4A2633"), 18, Color(UiTheme.HP, 0.45), 1))
		b.add_theme_stylebox_override("hover", UiTheme.box(Color("#5A2E3D"), 18, Color(UiTheme.HP, 0.6), 1))
		b.add_theme_stylebox_override("pressed", UiTheme.box(Color("#331A26"), 18, Color(UiTheme.HP, 0.45), 1))
		fg = Color("#FFD3D8")
		dim = Color("#C98A93")
		b.add_theme_color_override("font_color", fg)
		b.add_theme_color_override("font_hover_color", fg)
	for st: String in ["normal", "hover", "pressed"]:
		var s := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		s.content_margin_left = 52
		b.add_theme_stylebox_override(st, s)
	var ic := UiIcon.make(icon, fg if gold else (Color("#FF8A97") if style == "red" else UiTheme.TEXT_DIM), 20)
	ic.position = Vector2(20, (b.custom_minimum_size.y - 20) * 0.5)
	b.add_child(ic)
	if hint != "":
		var h := UiTheme.label(hint, 14, dim, "button")
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		h.offset_left = -200
		h.offset_right = -20
		h.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(h)
	v.add_child(b)
	return b


## The pause key resumes a run (Esc is handled by main.gd).
func _unhandled_key_input(event: InputEvent) -> void:
	if in_run and GameSettings.pressed(event, "pause"):
		RunManager.paused = false
		get_viewport().set_input_as_handled()
