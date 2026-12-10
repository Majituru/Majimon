## Achievements screen (main menu; GDD 12.1, 21.6): every achievement of the game with its icon, text and progress.
## Steam achievements carry a tag; the in-game ones are more and smaller. Spoilers stay hidden as "???".
extends Control

## Back was pressed (returns to the main menu).
signal back_pressed

## Filters: label key and what they keep.
const FILTERS := [["ui.ach.filter_all", "all"], ["ui.ach.filter_done", "done"], ["ui.ach.filter_todo", "todo"]]
## Row size and columns of the list.
const ROW := Vector2(560, 84)
const COLUMNS := 2

var _filter := "all"
var _grid: GridContainer
var _count: Label
var _filter_buttons: Dictionary = {}


## Builds the header, the filters and the scrolling list.
func _ready() -> void:
	size = Vector2(1280, 720)
	var bg := ColorRect.new()
	bg.color = UiTheme.BG
	bg.size = size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var back := Button.new()
	back.text = PauseMenuText.back("main_menu")
	back.position = Vector2(40, 28)
	back.custom_minimum_size = Vector2(0, 46)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_size_override("font_size", 18)
	back.pressed.connect(func() -> void: back_pressed.emit())
	add_child(back)
	var title := UiTheme.title_label(tr("ui.ach.title"), 40)
	title.position = Vector2(0, 22)
	title.size = Vector2(1280, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)
	_count = UiTheme.label("", 16, UiTheme.GOLD, "body_heavy")
	_count.position = Vector2(0, 76)
	_count.size = Vector2(1280, 22)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_count)
	var bar := HBoxContainer.new()
	bar.position = Vector2(1280 - 40 - 330, 34)
	bar.add_theme_constant_override("separation", 6)
	add_child(bar)
	for f: Array in FILTERS:
		var b := Button.new()
		b.text = tr(str(f[0]))
		b.custom_minimum_size = Vector2(106, 36)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 14)
		var what := str(f[1])
		b.pressed.connect(func() -> void:
			_filter = what
			_fill())
		bar.add_child(b)
		_filter_buttons[what] = b
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(64, 116)
	scroll.size = Vector2(1280 - 128 + 16, 580)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(_grid)
	_fill()
	EventBus.achievement_unlocked.connect(_on_unlocked)
	tree_exiting.connect(func() -> void: EventBus.achievement_unlocked.disconnect(_on_unlocked))


## An unlock while the screen is open refreshes the list.
func _on_unlocked(_id: String) -> void:
	_fill()


## Achievements the current filter keeps, unlocked ones first within the data order.
func shown() -> Array:
	var out: Array = []
	for a: Dictionary in GameData.achievements:
		var done := Profile.achievements.has(str(a["id"]))
		if _filter == "all" or (_filter == "done") == done:
			out.append(a)
	return out


## Rebuilds the list and the counter.
func _fill() -> void:
	for c in _grid.get_children():
		c.queue_free()
	_count.text = tr("ui.ach.count").format({"done": Profile.achievements.size(), "total": GameData.achievements.size()})
	for what: String in _filter_buttons:
		var b: Button = _filter_buttons[what]
		var on := what == _filter
		b.add_theme_stylebox_override("normal", UiTheme.box(UiTheme.TILE_ACTIVE if on else UiTheme.TILE, 12,
			UiTheme.GOLD if on else Color(1, 1, 1, 0.12), 2 if on else 1))
		b.add_theme_color_override("font_color", UiTheme.GOLD if on else UiTheme.TEXT_DIM)
	for a: Dictionary in shown():
		_grid.add_child(_row(a))


## One achievement card: icon tile, name, description, progress bar or state, Steam tag.
func _row(a: Dictionary) -> Control:
	var id := str(a["id"])
	var done := Profile.achievements.has(id)
	var open := AchievementSystem.revealed(a)
	var card := Panel.new()
	card.custom_minimum_size = ROW
	card.add_theme_stylebox_override("panel", UiTheme.box(Color("#2F2A22") if done else UiTheme.TILE, 16,
		UiTheme.GOLD if done else Color(1, 1, 1, 0.10), 2 if done else 1))
	var tile := Panel.new()
	tile.position = Vector2(12, 12)
	tile.size = Vector2(60, 60)
	tile.add_theme_stylebox_override("panel", UiTheme.box(Color("#FFE58A") if done else UiTheme.INSET, 14))
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(tile)
	var ic := UiIcon.make("trophy" if open else "lock", Color("#3B2A06") if done else UiTheme.TEXT_DIM, 56)
	ic.glyph_size = 28.0
	ic.position = Vector2(2, 2)
	if open:
		ic.texture = Visuals.icon(str(a.get("icon", "")))
		ic.self_modulate = Color.WHITE if done else Color(0.62, 0.66, 0.78, 0.85)
	tile.add_child(ic)
	var name_l := UiTheme.label(tr("ach.%s.name" % id) if open else tr("ui.ach.hidden_name"), 18,
		UiTheme.TEXT if done else UiTheme.TEXT_DIM.lightened(0.25), "button")
	name_l.position = Vector2(84, 9)
	name_l.size = Vector2(ROW.x - 84 - 84, 24)
	name_l.clip_text = true
	card.add_child(name_l)
	var desc := UiTheme.label(tr("ach.%s.desc" % id) if open else tr("ui.ach.hidden_desc"), 13, UiTheme.TEXT_DIM, "body_heavy")
	desc.position = Vector2(84, 33)
	desc.size = Vector2(ROW.x - 84 - 14, 20)
	desc.clip_text = true
	desc.tooltip_text = desc.text
	desc.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_child(desc)
	if str(a.get("steam_api_name", "")) != "":
		var tag := UiTheme.label(tr("ui.ach.steam"), 11, Color("#9FC6FF"), "body_heavy")
		tag.position = Vector2(ROW.x - 70, 12)
		tag.size = Vector2(56, 18)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.add_theme_stylebox_override("normal", UiTheme.box(Color("#1F3355"), 8, Color("#4E7FC7"), 1))
		card.add_child(tag)
	var prog: Array = AchievementSystem.progress(str(a["condition"])) if open else []
	if done:
		var ok := UiTheme.label(tr("ui.ach.done"), 12, UiTheme.GOLD, "body_heavy")
		ok.position = Vector2(84, 57)
		card.add_child(ok)
	elif not prog.is_empty():
		var track := Panel.new()
		track.position = Vector2(84, 61)
		track.size = Vector2(ROW.x - 84 - 130, 10)
		track.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 5))
		track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(track)
		var fill := Panel.new()
		fill.size = Vector2(maxf(0.0, track.size.x * clampf(float(prog[0]) / maxf(1.0, float(prog[1])), 0.0, 1.0)), 10)
		fill.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PROGRESS, 5))
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.add_child(fill)
		var num := UiTheme.label(tr("ui.ach.progress").format({"have": NumberFormat.fmt(float(prog[0])), "need": NumberFormat.fmt(float(prog[1]))}),
			12, UiTheme.TEXT_DIM, "body_heavy")
		num.position = Vector2(ROW.x - 122, 56)
		num.size = Vector2(108, 18)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		card.add_child(num)
	return card


## Esc returns to the main menu.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		back_pressed.emit()
		get_viewport().set_input_as_handled()
