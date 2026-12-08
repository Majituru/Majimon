## Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open.
## Shows the oldest waiting right's offer, Reroll and Later; keys 1-4 pick, K or Esc is Later.
extends Control

## The layer closed (Later, or no right left).
signal closed

const CARD_GAP := 28.0
const ART_H := 168.0

var _cards: HBoxContainer
var _sub: Label
var _title: Label
var _waiting: HBoxContainer
var _reroll: Button
var _offer: Array[String] = []


## Builds the layer and shows the current offer.
func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.045, 0.09, 0.9)
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var col := VBoxContainer.new()
	col.position = Vector2(64, 36)
	col.size = Vector2(1280 - 128, 720 - 68)
	col.alignment = BoxContainer.ALIGNMENT_BEGIN
	col.add_theme_constant_override("separation", 26)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	_sub = _centered(UiTheme.label("", 15, UiTheme.TEXT_DIM, "body_heavy"))
	head.add_child(_sub)
	_title = _centered(UiTheme.label(tr("ui.card.title"), 46, UiTheme.TEXT, "title"))
	head.add_child(_title)
	_waiting = HBoxContainer.new()
	_waiting.alignment = BoxContainer.ALIGNMENT_CENTER
	_waiting.add_theme_constant_override("separation", 8)
	_waiting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(_waiting)
	_cards = HBoxContainer.new()
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards.add_theme_constant_override("separation", int(CARD_GAP))
	_cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards.custom_minimum_size = Vector2(0, 380)
	col.add_child(_cards)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sp)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 14)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_reroll = _foot_button("")
	_reroll.pressed.connect(func() -> void:
		RunManager.reroll_cards()
		_show())
	foot.add_child(_reroll)
	var later := _foot_button(tr("ui.card.later"))
	later.pressed.connect(close)
	foot.add_child(later)
	var hint := UiTheme.label(tr("ui.card.later_hint"), 14, Color("#8D9ABA"), "body_heavy")
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(hint)
	RunManager.card_open = true
	_show()


## Centers a label's text.
func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Dark footer button (Reroll, Later).
func _foot_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", UiTheme.font("button"))
	b.add_theme_font_size_override("font_size", 17)
	var sb := UiTheme.box(UiTheme.TILE, 14, Color(1, 1, 1, 0.14), 1)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	b.add_theme_stylebox_override("normal", sb)
	var hv := sb.duplicate() as StyleBoxFlat
	hv.bg_color = UiTheme.TILE.lightened(0.1)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	b.add_theme_stylebox_override("disabled", UiTheme.box(Color(UiTheme.TILE, 0.5), 14, Color(1, 1, 1, 0.06), 1))
	return b


## Fills header, cards and footer from the current offer; closes when no right waits.
func _show() -> void:
	var run := RunManager.run
	if run == null or run.pending_cards() == 0:
		close()
		return
	_offer = RunManager.card_offer()
	var fl := run.card_floors[0]
	_sub.text = tr("ui.card.milestone").format({"floor": fl}) + " · " + tr("ui.card.paused")
	_title.text = tr("ui.card.double") if run.double_left else tr("ui.card.title")
	for c in _waiting.get_children():
		c.queue_free()
	var names: Array[String] = []
	for i in run.card_floors.size():
		var chip := Panel.new()
		chip.custom_minimum_size = Vector2(16, 22)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.GOLD if i == 0 else Color("#3A4B73"), 4))
		_waiting.add_child(chip)
		names.append(tr("ui.card.floor").format({"floor": run.card_floors[i]}))
	_waiting.add_child(UiTheme.label(tr("ui.card.waiting_list").format(
		{"count": run.pending_cards(), "floors": ", ".join(names)}), 14, Color("#F5E3A8"), "body_heavy"))
	for c in _cards.get_children():
		c.queue_free()
	if _offer.is_empty():
		_cards.add_child(UiTheme.label(tr("ui.card.empty"), 20, UiTheme.TEXT_DIM, "body_heavy"))
	var w := 314.0 if _offer.size() <= 3 else 266.0
	for i in _offer.size():
		_cards.add_child(_card(_offer[i], i, w))
	var rr := int(StatSystem.add("card_rerolls"))
	_reroll.visible = rr > 0
	_reroll.text = tr("ui.card.reroll").format({"count": run.rerolls_left})
	_reroll.disabled = run.rerolls_left <= 0 or run.double_left


## One card button: rarity art with pill, name, description, stack text, key hint and stack bar.
func _card(id: String, idx: int, w: float) -> Button:
	var run := RunManager.run
	var c: Dictionary = GameData.card_by_id[id]
	var rar := str(c["rarity"])
	var rc := Color(str(GameData.cards["rarity_colors"][rar]))
	var b := Button.new()
	b.custom_minimum_size = Vector2(w, 372)
	b.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	b.focus_mode = Control.FOCUS_NONE
	var normal := UiTheme.box(Color("#22304F"), 26, Color(1, 1, 1, 0.10), 1)
	var hover := UiTheme.box(Color("#2C2A58"), 26, UiTheme.GOLD, 3)
	hover.shadow_color = Color(UiTheme.GOLD, 0.16)
	hover.shadow_size = 6
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.pressed.connect(func() -> void: _pick(id))
	var art := Control.new()
	art.position = Vector2(10, 10)
	art.size = Vector2(w - 20, ART_H)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.draw.connect(func() -> void: _draw_art(art, c, rc))
	b.add_child(art)
	var tag := tr("rarity.%s.name" % rar)
	var classes := _req_classes(c)
	if not classes.is_empty():
		var cn: Array[String] = []
		for cid in classes:
			cn.append(tr("class.%s.base" % cid))
		tag += " · " + " + ".join(cn)
	var pill := UiTheme.pill(tag, rc, 13, true)
	pill.position = Vector2(22, 22)
	b.add_child(pill)
	var v := VBoxContainer.new()
	v.position = Vector2(18, ART_H + 26)
	v.size = Vector2(w - 36, 372 - ART_H - 44)
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var name_l := UiTheme.label(tr("card.%s.name" % id), 23, UiTheme.TEXT, "title")
	name_l.clip_text = true
	v.add_child(name_l)
	var desc := UiTheme.label(tr("card.%s.desc" % id), 15, Color("#C9D4F0"), "body_heavy")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(w - 36, 63)
	v.add_child(desc)
	var have := int(run.cards.get(id, 0))
	var mx := int(c["max_stack"])
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	var st := UiTheme.label(tr("ui.card.max_stack").format({"stack": have, "max": mx}), 13, UiTheme.TEXT_DIM, "body_heavy")
	st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(st)
	row.add_child(UiTheme.label(tr("ui.card.key").format({"n": idx + 1}), 13, UiTheme.TEXT_DIM, "body_heavy"))
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bar)
	for i in mx:
		var seg := Panel.new()
		seg.custom_minimum_size = Vector2(0, 8)
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seg.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PROGRESS if i < have else UiTheme.INSET, 4))
		bar.add_child(seg)
	return b


## Classes named by a card's requirement (class:x, classes:a+b).
static func _req_classes(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if c["req"] == null:
		return out
	var req := str(c["req"])
	if req.begins_with("class:"):
		out.append(req.substr(6))
	elif req.begins_with("classes:"):
		for cid in req.substr(8).split("+"):
			out.append(cid)
	return out


## Placeholder art (no card pictures yet): rarity-tinted panel with element orbs or a rarity gem.
func _draw_art(a: Control, c: Dictionary, rc: Color) -> void:
	a.draw_style_box(UiTheme.box(rc.darkened(0.62), 18), Rect2(Vector2.ZERO, a.size))
	var mid := a.size * 0.5 + Vector2(0, 6)
	a.draw_circle(mid, 58, Color(rc, 0.18))
	var classes := _req_classes(c)
	if classes.is_empty():
		var r := 34.0
		a.draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -r), mid + Vector2(r * 0.8, 0), mid + Vector2(0, r),
			mid + Vector2(-r * 0.8, 0)]), rc)
		a.draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -r * 0.55), mid + Vector2(r * 0.38, 0),
			mid + Vector2(0, r * 0.55), mid + Vector2(-r * 0.38, 0)]), rc.lightened(0.45))
		return
	for i in classes.size():
		var off := Vector2((i - (classes.size() - 1) * 0.5) * 44.0, 0)
		var el := str(GameData.class_by_id[classes[i]]["element"])
		a.draw_circle(mid + off, 28, Visuals.element_color(el))
		a.draw_circle(mid + off + Vector2(-8, -8), 8, Color(1, 1, 1, 0.35))


## Picks a card; shows the next right (or the Double Card pick), closes when none is left.
func _pick(id: String) -> void:
	RunManager.pick_card(id)
	_show()


## Later: closes the layer; waiting rights stay in Select Card.
func close() -> void:
	RunManager.card_open = false
	closed.emit()
	queue_free()


## Keys 1-4 pick a card; the Select Card key or Esc closes (Later).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode >= KEY_1 and k.keycode <= KEY_4:
		var i := int(k.keycode - KEY_1)
		if i < _offer.size():
			_pick(_offer[i])
		get_viewport().set_input_as_handled()
	elif GameSettings.pressed(event, "select_card") or k.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
