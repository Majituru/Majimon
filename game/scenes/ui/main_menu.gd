## Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3),
## profile slots, Settings (later), Quit, profile card.
extends Control

## Player pressed Revive (or Continue).
signal revive_pressed
## Continue was pressed on a played profile with no waiting run: the Node Tree opens (the next run starts there).
signal nodes_pressed
## Achievements was pressed.
signal achievements_pressed
## Player chose another profile slot.
signal profile_selected(slot: int)
## Player deleted a profile slot (second click of its Delete button).
signal profile_deleted(slot: int)
## Player opened Settings.
signal settings_requested

var saved_floor := 0       # floor of the saved run in progress (0 = none): the gold button reads Continue
var notice := ""           # one line shown in the profile picker when the menu opens (e.g. a profile was deleted)
var _stage: Control
var _delete_slot := -1     # slot whose Delete button is armed (-1 = none)
var _delete_left := 0.0    # seconds the armed Delete button waits for its second click
var _delete_buttons := {}  # slot -> its Delete button
var _delete_note: Label
var _slots: PanelContainer
var _name: Label

## Seconds a profile's Delete button stays armed after its first click (a second click deletes, as Retreat).
const DELETE_ARM_S := 5.0


## Builds the menu.
func _ready() -> void:
	add_child(UiTheme.backdrop(Vector2(0.5, 0.35)))
	var logo := UiTheme.title_label(tr("ui.menu.title"), 88, UiTheme.BUTTON_GOLD_LIGHT, UiTheme.BUTTON_SHADOW)
	logo.position = Vector2(70, 60)
	add_child(logo)
	var sub := UiTheme.label(tr("ui.menu.subtitle"), 18, UiTheme.TEXT_DIM, "body_heavy")
	sub.position = Vector2(74, 156)
	add_child(sub)
	var v := VBoxContainer.new()
	v.position = Vector2(72, 216)
	v.size = Vector2(380, 0)
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	# a played profile continues where it stopped: its waiting run, or the Node Tree between runs (no separate button)
	var between := saved_floor == 0 and Profile.runs > 0
	var revive := _menu_button(v, "ui.menu.continue" if saved_floor > 0 or between else "ui.menu.revive", "play", 72, true)
	revive.pressed.connect(func() -> void:
		if between:
			nodes_pressed.emit()
		else:
			revive_pressed.emit())
	if saved_floor > 0:
		v.add_child(UiTheme.label(tr("ui.menu.continue_floor").format({"floor": saved_floor}), 15, UiTheme.TEXT_DIM))
	elif between:
		v.add_child(UiTheme.label(tr("ui.menu.continue_nodes"), 15, UiTheme.TEXT_DIM))
	var ach_b := _menu_button(v, "ui.menu.achievements", "trophy", 56, false)
	ach_b.pressed.connect(func() -> void: achievements_pressed.emit())
	var prof := _menu_button(v, "ui.menu.profile", "person", 56, false)
	prof.pressed.connect(func() -> void: _slots.visible = not _slots.visible)
	var settings := _menu_button(v, "ui.menu.settings", "sliders", 56, false)
	settings.pressed.connect(func() -> void: settings_requested.emit())
	var quit := _menu_button(v, "ui.menu.quit", "exit", 56, false)
	quit.pressed.connect(func() -> void:
		SaveManager.save_now()
		get_tree().quit())
	var hint := UiTheme.label(tr("ui.menu.hint_continue" if saved_floor > 0 or between else "ui.menu.hint"), 13, UiTheme.TEXT_DIM)
	hint.position = Vector2(72, 670)
	add_child(hint)
	_stage = Control.new()
	_stage.position = Vector2(700, 430)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_stage)
	add_child(_stage)
	_build_profile_card()
	_build_slots()
	revive.grab_focus.call_deferred()


## One menu button with an icon on the left.
func _menu_button(parent: Node, key: String, icon: String, h: float, gold: bool) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(380, h)
	b.add_theme_font_size_override("font_size", 28 if gold else 21)
	if gold:
		UiTheme.make_gold(b, 18)
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var sb := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.content_margin_left = 60
		sb.set_corner_radius_all(18 if gold else 14)
		b.add_theme_stylebox_override(st, sb)
	var ic := UiIcon.make(icon, UiTheme.TEXT_ON_GOLD if gold else UiTheme.TEXT_DIM, 20)
	ic.position = Vector2(24, (h - 20) * 0.5)
	b.add_child(ic)
	parent.add_child(b)
	return b


## Profile card: best floor, record boss, rebirths, NodeCoin.
func _build_profile_card() -> void:
	var pc := PanelContainer.new()
	pc.position = Vector2(908, 97)
	pc.custom_minimum_size = Vector2(300, 0)
	pc.add_theme_stylebox_override("panel", UiTheme.card(24))
	add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	v.add_child(head)
	var av := Panel.new()
	av.custom_minimum_size = Vector2(60, 60)
	av.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_ACTIVE, 16, UiTheme.GOLD, 3))
	var hero := UiIcon.make("person", UiTheme.TEXT, 30)
	hero.position = Vector2(15, 15)
	av.add_child(hero)
	head.add_child(av)
	_name = UiTheme.label(_display_name(), 22, UiTheme.TEXT, "title")
	_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_name)
	_stat_row(v, "ui.menu.best_floor", str(Profile.best_floor), UiTheme.TEXT, "")
	var rb := Profile.record_boss()
	_stat_row(v, "ui.menu.record_boss", tr("ui.hud.floor").format({"floor": rb}) if rb > 0 else "-", UiTheme.TEXT, "")
	_stat_row(v, "ui.menu.rebirth", str(Profile.rebirths), UiTheme.TEXT, "")
	var ach := _stat_row(v, "ui.menu.achievements", "", UiTheme.GOLD, "trophy")
	var count_ach := func(_id: String = "") -> void:
		ach.text = "%d/%d" % [Profile.achievements.size(), GameData.achievements.size()]
	count_ach.call()
	EventBus.achievement_unlocked.connect(count_ach)   # unlocks found after the menu was built (profile load)
	tree_exiting.connect(func() -> void: EventBus.achievement_unlocked.disconnect(count_ach))
	_stat_row(v, "ui.currency.nodecoin", NumberFormat.fmt(Profile.nodecoin), UiTheme.NODECOIN, "nodecoin")


## Opens the profile slot picker.
func show_slots() -> void:
	_slots.visible = true


## Hero name, or "Profile N" while unnamed.
func _display_name() -> String:
	return Profile.hero_name if Profile.hero_name != "" else tr("ui.menu.slot").format({"n": SaveManager.slot + 1})


## Profile slot picker (hidden until Profile is pressed): three save slots and the active hero's name.
func _build_slots() -> void:
	_slots = PanelContainer.new()
	_slots.position = Vector2(470, 216)
	_slots.custom_minimum_size = Vector2(400, 0)
	_slots.add_theme_stylebox_override("panel", UiTheme.card(24))
	_slots.visible = false
	add_child(_slots)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_slots.add_child(v)
	v.add_child(UiTheme.title_label(tr("ui.menu.choose_profile"), 24))
	for s in SaveManager.SLOTS:
		var info := SaveManager.slot_info(s)
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 64)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 16)
		var head := tr("ui.menu.slot").format({"n": s + 1})
		if str(info.get("name", "")) != "":
			head = str(info["name"])
		var line := tr("ui.menu.slot_empty")
		if not info.is_empty():
			line = tr("ui.menu.slot_info").format({"floor": info["best_floor"], "runs": info["runs"]})
			if bool(info["in_run"]):
				line += " · " + tr("ui.menu.slot_in_run")
		if s == SaveManager.slot:
			head += " · " + tr("ui.menu.slot_active")
			UiTheme.make_gold(b, 14)
		b.text = head + "\n" + line
		b.pressed.connect(func() -> void:
			if s != SaveManager.slot:
				profile_selected.emit(s))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(b)
		if not info.is_empty():
			row.add_child(_delete_button(s))
		v.add_child(row)
	_delete_note = UiTheme.label(notice, 14, Color("#E07A8C") if notice == "" else UiTheme.TEXT_DIM, "body_heavy")
	_delete_note.visible = notice != ""
	v.add_child(_delete_note)
	if notice != "":
		_slots.visible = true
	v.add_child(UiTheme.label(tr("ui.menu.hero_name"), 15, UiTheme.TEXT_DIM, "body_heavy"))
	var ed := LineEdit.new()
	ed.text = Profile.hero_name
	ed.placeholder_text = tr("ui.menu.hero_name")
	ed.max_length = 16
	ed.custom_minimum_size = Vector2(0, 44)
	ed.text_changed.connect(func(t: String) -> void:
		Profile.hero_name = t.strip_edges()
		_name.text = _display_name()
		SaveManager.request_save())
	v.add_child(ed)
	var close := Button.new()
	close.text = tr("ui.common.close")
	close.custom_minimum_size = Vector2(0, 44)
	close.pressed.connect(func() -> void: _slots.visible = false)
	v.add_child(close)


## A slot's Delete button: the first click arms it (red, a notice asks for a second click), a second click within
## DELETE_ARM_S deletes the profile.
func _delete_button(s: int) -> Button:
	var d := Button.new()
	d.custom_minimum_size = Vector2(56, 64)
	d.tooltip_text = tr("ui.menu.delete_save")
	var ic := UiIcon.make("trash", UiTheme.TEXT_DIM, 22)
	ic.position = Vector2(17, 21)
	d.add_child(ic)
	d.pressed.connect(func() -> void:
		if _delete_slot == s and _delete_left > 0.0:
			_disarm_delete()
			profile_deleted.emit(s)
			return
		_disarm_delete()
		_delete_slot = s
		_delete_left = DELETE_ARM_S
		d.tooltip_text = ""   # a tooltip that opens over the armed button swallowed a slow second click (MC Round 22)
		for st: String in ["normal", "hover", "pressed"]:
			d.add_theme_stylebox_override(st, UiTheme.box(UiTheme.RETREAT, 14, Color("#B4475F"), 2))
		(d.get_child(0) as UiIcon).color = Color.WHITE
		(d.get_child(0) as UiIcon).queue_redraw()
		_delete_note.text = tr("ui.menu.delete_confirm")
		_delete_note.add_theme_color_override("font_color", Color("#E07A8C"))
		_delete_note.visible = true)
	_delete_buttons[s] = d
	return d


## Returns the armed Delete button (if any) to its normal look.
func _disarm_delete() -> void:
	if _delete_buttons.has(_delete_slot):
		var d: Button = _delete_buttons[_delete_slot]
		d.tooltip_text = tr("ui.menu.delete_save")
		for st: String in ["normal", "hover", "pressed"]:
			d.remove_theme_stylebox_override(st)
		(d.get_child(0) as UiIcon).color = UiTheme.TEXT_DIM
		(d.get_child(0) as UiIcon).queue_redraw()
	_delete_slot = -1
	_delete_left = 0.0
	if _delete_note != null and _delete_note.text == tr("ui.menu.delete_confirm"):
		_delete_note.visible = false


## Counts down an armed Delete button.
func _process(delta: float) -> void:
	if _delete_slot >= 0:
		_delete_left -= delta
		if _delete_left <= 0.0:
			_disarm_delete()


## One inset "label ... value" row; returns the value label.
func _stat_row(parent: Node, key: String, value: String, col: Color, icon: String) -> Label:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 14)
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	pc.add_child(h)
	var a := UiTheme.label(tr(key), 15, UiTheme.TEXT_DIM)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	if icon != "":
		var ic := UiIcon.make(icon, col, 14)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
	var val := UiTheme.label(value, 19, col, "title")
	h.add_child(val)
	return val


## Centre stage: spotlight with the hero, LunaMon and two Majimon (their sprites, or shapes when the art is missing).
func _draw_stage() -> void:
	var pts := PackedVector2Array()
	for i in 32:
		pts.append(Vector2.from_angle(TAU * i / 32.0) * Vector2(140, 32) + Vector2(0, 76))
	_stage.draw_colored_polygon(pts, Color("#2B3D78", 0.55))
	_stage.draw_set_transform(Vector2.ZERO, 0.0, Vector2(4, 4))
	if not Visuals.draw_art(_stage, "majimon", "water", Vector2(-27, 7), 24.0):
		Visuals.draw_shape(_stage, "front", Vector2(-21, 9), Visuals.element_color("water"))
	if not Visuals.draw_art(_stage, "majimon", "fire", Vector2(27, 7), 24.0):
		Visuals.draw_shape(_stage, "front", Vector2(21, 9), Visuals.element_color("fire"))
	if not Visuals.draw_art(_stage, "hero", "hero", Vector2(0, -4), 46.0):
		Visuals.draw_shape(_stage, "hero", Vector2(0, 0), Visuals.HERO_COLOR)
	if not Visuals.draw_art(_stage, "companion", "lunamon", Vector2(13, 12), 15.0):
		Visuals.draw_shape(_stage, "swarm", Vector2(19, -26), Visuals.element_color("light"))


## Enter starts a run (GDD 12.3 shortcut).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER) \
			and not _slots.visible:
		if saved_floor == 0 and Profile.runs > 0:
			nodes_pressed.emit()
		else:
			revive_pressed.emit()
