## Merchant layer (GDD 5.4.1): opened from the HUD's Merchant button over the Realm; the game waits while it is open.
## Shows the three wares of the open offer; one may be bought (keys 1-3), Later or Esc closes and keeps the offer.
extends Control

## The layer closed (a ware was bought, or Later).
signal closed

const TILE := Vector2(300, 392)
## Ware and Merchant pictures are 64 px pixel art shown at twice their size.
const ART_PX := 128.0

var _buy: Array[Button] = []
var _ids: Array[String] = []


## Builds the layer from the run's open offer.
func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	RunManager.card_open = true   # the same wait as the Card Pick screen
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.045, 0.09, 0.9)
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var col := VBoxContainer.new()
	col.position = Vector2(64, 36)
	col.size = Vector2(1280 - 128, 720 - 72)
	col.add_theme_constant_override("separation", 16)
	add_child(col)
	var head := HBoxContainer.new()   # the Merchant beside the title
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 20)
	col.add_child(head)
	var who := _art(Visuals.texture("ui", "merchant"))
	if who != null:
		head.add_child(who)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 4)
	head.add_child(words)
	words.add_child(UiTheme.label(tr("ui.shop.title"), 34, UiTheme.GOLD, "title"))
	words.add_child(UiTheme.label(tr("ui.shop.subtitle"), 16, UiTheme.TEXT_DIM))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	col.add_child(row)
	var run := RunManager.run
	_ids.assign(run.shop.get("wares", []))
	for i in _ids.size():
		row.add_child(_tile(run, _ids[i], i))
	var later := Button.new()
	later.text = tr("ui.shop.leave")
	later.custom_minimum_size = Vector2(180, 44)
	later.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	later.focus_mode = Control.FOCUS_NONE
	later.pressed.connect(close)
	col.add_child(later)


## One ware: name, what it does, how many the run already holds, and its Buy button with the price.
func _tile(run: RunState, wid: String, index: int) -> Control:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = TILE
	var sb := UiTheme.box(Color("#1C2846"), 20, Color(UiTheme.GOLD, 0.55), 2)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 22
	sb.content_margin_bottom = 20
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	var pic := _art(Visuals.texture("wares", wid))
	if pic != null:
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(pic)
	var name := UiTheme.label(tr("ware.%s.name" % wid), 24, UiTheme.TEXT, "title")
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name)
	var desc := UiTheme.label(tr("ware.%s.desc" % wid), 16, UiTheme.TEXT)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(TILE.x - 40, 48)
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(desc)
	var have := int(run.wares.get(wid, 0))
	var owned := UiTheme.label(tr("ui.shop.owned").format({"count": have}) if have > 0 else "", 14, UiTheme.TEXT_DIM)
	owned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(owned)
	var cost := Spending.ware_price(run, wid)
	var b := Button.new()
	b.text = tr("ui.shop.buy").format({"cost": NumberFormat.fmt(cost)})
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not Formulas.can_afford(run.moncoin, cost)
	UiTheme.make_gold(b)
	b.pressed.connect(func() -> void: _pick(index))
	v.add_child(b)
	_buy.append(b)
	return pc


## A pixel-art picture at ART_PX (sharp), or null when the art does not exist.
func _art(tex: Texture2D) -> TextureRect:
	if tex == null:
		return null
	var t := TextureRect.new()
	t.texture = tex
	t.custom_minimum_size = Vector2(ART_PX, ART_PX)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Buys ware `index` when it is affordable; the offer is used up and the layer closes.
func _pick(index: int) -> void:
	if index < _ids.size() and Spending.buy_ware(RunManager.run, _ids[index]):
		close()


## Closes the layer; an offer that was not used waits for the next visit.
func close() -> void:
	RunManager.card_open = false
	closed.emit()
	queue_free()


## Keys 1-3 buy, Esc is Later.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode >= KEY_1 and k.keycode <= KEY_3:
		_pick(int(k.keycode - KEY_1))
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
