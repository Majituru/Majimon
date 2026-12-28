## Achievement toast (GDD 14.6): a card slides in on any screen when an achievement unlocks, at the lowest free spot
## that covers no button, card or text (MC Round 53); several unlocks queue up and show one after another.
extends CanvasLayer

## Seconds each toast stays fully visible.
const SHOW_S := 3.2
## Slide / fade time.
const FADE_S := 0.25
## The design screen the card is placed on.
const SCREEN := Vector2(1280, 720)
## Free space kept between the card and the screen edge / the things it must not cover.
const GAP := 8.0
## Scan step of the placement search (px).
const STEP := Vector2(20, 12)
## Least width of the full card (the short one is as wide as its name).
const FULL_W := 380.0

var _queue: Array[String] = []
var _card: PanelContainer
var _box: StyleBoxFlat
var _name: Label
var _desc: Label
var _busy := false
var _tween: Tween


## Builds the hidden card and listens for unlocks.
func _ready() -> void:
	layer = 8
	_card = PanelContainer.new()
	_box = UiTheme.card(18, Color("#2F2A22"))
	_box.border_color = UiTheme.GOLD
	_box.set_border_width_all(2)
	_card.add_theme_stylebox_override("panel", _box)
	_card.custom_minimum_size = Vector2(FULL_W, 0)
	_card.visible = false
	add_child(_card)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	_card.add_child(h)
	var box := Panel.new()
	box.custom_minimum_size = Vector2(44, 44)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_stylebox_override("panel", UiTheme.box(Color("#FFE58A"), 14))
	h.add_child(box)
	var ic := UiIcon.make("trophy", Color("#3B2A06"), 26)
	ic.position = Vector2(9, 9)
	box.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UiTheme.label(tr("ui.achievement.unlocked"), 13, Color("#E8D6A6"), "body_heavy"))
	_name = UiTheme.label("", 19, UiTheme.TEXT, "button")
	v.add_child(_name)
	_desc = UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(300, 0)
	v.add_child(_desc)
	UiTheme.click_to_close(_card, _dismiss)
	EventBus.achievement_unlocked.connect(_on_unlocked)


## Queues an unlock and starts showing if idle.
func _on_unlocked(id: String) -> void:
	_queue.append(id)
	if not _busy:
		_next()


## Shows the next queued achievement: slide up into its spot, wait, fade out.
func _next() -> void:
	if _queue.is_empty():
		_busy = false
		_card.visible = false
		return
	_busy = true
	var id: String = _queue.pop_front()
	_name.text = tr("ach.%s.name" % id)
	_desc.text = tr("ach.%s.desc" % id)
	var at := fit(taken())
	_card.position = at + Vector2(0, 36)
	_card.modulate.a = 1.0
	_card.visible = true
	_tween = create_tween()
	_tween.tween_property(_card, "position:y", at.y, FADE_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(SHOW_S if _queue.size() < 3 else SHOW_S * 0.35)   # a burst (old save) moves faster
	_tween.tween_property(_card, "modulate:a", 0.0, FADE_S)
	_tween.tween_callback(_next)


## A click on the card closes it at once; the next queued achievement follows.
func _dismiss() -> void:
	if _tween != null:
		_tween.kill()
	_next()


## Sizes the card and returns its place among the busy rectangles: the full card where it covers nothing, otherwise
## the short one (no description, thin margins), which fits a free strip such as the Node Tree's top bar.
func fit(busy: Array[Rect2]) -> Vector2:
	var at := Vector2.ZERO
	for short: bool in [false, true]:
		_desc.visible = not short
		_box.content_margin_top = 6.0 if short else 12.0
		_box.content_margin_bottom = _box.content_margin_top
		_card.custom_minimum_size.x = 0.0 if short else FULL_W
		_card.reset_size()
		at = spot(_card.size, busy)
		if cover(Rect2(at, _card.size), busy) <= 0.0:
			break
	return at


## Area of the busy rectangles under a rectangle.
func cover(mine: Rect2, busy: Array[Rect2]) -> float:
	var sum := 0.0
	for t: Rect2 in busy:
		if t.intersects(mine):
			sum += t.intersection(mine).get_area()
	return sum


## Top-left corner for a card of this size: rows are tried from the bottom up and, in a row, from the centre outward;
## the first spot that touches none of the busy rectangles wins, otherwise the one that covers the least.
func spot(card: Vector2, busy: Array[Rect2]) -> Vector2:
	var best := Vector2((SCREEN.x - card.x) * 0.5, SCREEN.y - card.y - GAP)
	var least := INF
	var mid := (SCREEN.x - card.x) * 0.5
	var y := SCREEN.y - card.y - GAP
	while y >= GAP:
		var dx := 0.0
		while dx <= mid - GAP:
			for x: float in ([mid] if dx == 0.0 else [mid - dx, mid + dx]):
				var under := cover(Rect2(Vector2(x, y), card), busy)
				if under <= 0.0:
					return Vector2(x, y)
				if under < least:
					least = under
					best = Vector2(x, y)
			dx += STEP.x
		y -= STEP.y
	return best


## Screen rectangles the card must not cover: every visible button, card and text of the screens below it, grown by
## GAP (full-screen click catchers and the card itself are left out).
func taken() -> Array[Rect2]:
	var out: Array[Rect2] = []
	collect(get_tree().root, out, Rect2(Vector2.ZERO, SCREEN))
	return out


## Adds the rectangles of n and everything under it to out (see taken()); only the part inside clip counts, so rows
## scrolled out of a list and Node tiles panned out of the tree view are not in the way.
func collect(n: Node, out: Array[Rect2], clip: Rect2) -> void:
	if n == _card:
		return
	if n is Control:
		var c := n as Control
		if not c.visible:
			return
		var solid := c is BaseButton or c is PanelContainer or c is Range or (c is Label and (c as Label).text != "")
		if solid:
			var r := c.get_global_rect().intersection(clip)
			if r.get_area() > 0.0 and r.get_area() < SCREEN.x * SCREEN.y * 0.5:
				out.append(r.grow(GAP))
		if c.clip_contents:
			clip = clip.intersection(c.get_global_rect())
			if clip.get_area() <= 0.0:
				return
	elif (n is CanvasItem and not (n as CanvasItem).visible) or (n is CanvasLayer and not (n as CanvasLayer).visible):
		return
	for ch in n.get_children():
		collect(ch, out, clip)
