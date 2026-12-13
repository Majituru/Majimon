## Guide overlay (GDD 12.4): dims the screen except the place the guide points at, shows a bubble with what to do and
## holds the game (RunManager.guide_open) until the player does it, presses "Got it" or skips.
extends Control

## The guide closed (done, acknowledged or skipped).
signal finished

## Padding of the lit hole around its target and the bubble's width.
const PAD := 8.0
const BUBBLE_W := 340.0

## Guide id; set before the node enters the tree.
var id := ""
## Returns the target's rectangle on screen right now (Rect2; empty while it cannot be seen).
var target: Callable

var _dims: Array[ColorRect] = []
var _frame: Control
var _bubble: PanelContainer
var _hole := Rect2()
var _clock := 0.0
var _lost := 0.0


## Builds the four dim panels around the hole, the pulsing frame and the bubble; holds the game.
func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 4:
		var d := ColorRect.new()
		d.color = Color(0.02, 0.03, 0.08, 0.72)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE   # clicks pass through (the game is held; MC Round 3: the dim blocked the shop)
		add_child(d)
		_dims.append(d)
	_frame = Control.new()
	_frame.size = size
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.draw.connect(_draw_frame)
	add_child(_frame)
	_bubble = PanelContainer.new()
	var sb := UiTheme.card(18, Color("#2F2A22"))
	sb.border_color = UiTheme.GOLD
	sb.set_border_width_all(2)
	sb.set_content_margin_all(16)
	_bubble.add_theme_stylebox_override("panel", sb)
	_bubble.custom_minimum_size = Vector2(BUBBLE_W, 0)
	add_child(_bubble)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_bubble.add_child(v)
	v.add_child(UiTheme.label(tr("ui.guide.%s.title" % id), 20, UiTheme.GOLD, "button"))
	var body := UiTheme.label(text(id), 15, UiTheme.TEXT, "body_heavy")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(BUBBLE_W - 32, 0)
	v.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var info := id in Guide.INFO
	var b := Button.new()
	b.text = tr("ui.guide.ok" if info else "ui.guide.skip")
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(96, 34)
	b.add_theme_font_size_override("font_size", 15 if info else 13)
	if info:
		UiTheme.make_gold(b, 12)
	else:
		b.flat = true
		b.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	b.pressed.connect(close)
	row.add_child(b)
	RunManager.guide_open = true
	Audio.play(&"notify")   # a soft chime: the game waits for the player (GDD 13.3)
	Guide.begin(id, RunManager.run)
	_layout()


## The guide's text; the skill guide names the key of the skill that is ready.
static func text(guide_id: String) -> String:
	var t := str(TranslationServer.translate("ui.guide." + guide_id))
	if guide_id == "skill":
		var sk := Guide.ready_skill()
		var key := ""
		for ev in InputMap.action_get_events("skill_" + (sk if sk != "" else "nova")):
			if ev is InputEventKey:
				key = OS.get_keycode_string((ev as InputEventKey).physical_keycode if (ev as InputEventKey).keycode == 0 else (ev as InputEventKey).keycode)
				break
		t = t.format({"key": key})
	elif guide_id.begins_with("new_skill_"):   # a later skill: its name and key
		var sid := guide_id.trim_prefix("new_skill_")
		t = t.format({"name": str(TranslationServer.translate("ui.skill.%s.name" % sid)), "key": GameSettings.key_text("skill_" + sid)})
	return t


## Marks the guide as seen, lets the game go on and closes.
func close() -> void:
	if is_queued_for_deletion():
		return
	Guide.mark(id)
	RunManager.guide_open = false
	finished.emit()
	queue_free()


## Follows the target; closes when the player has done it, or when the target stays out of sight.
func _process(delta: float) -> void:
	_clock += delta
	if Guide.done(id, RunManager.run):
		close()
		return
	_layout()
	_lost = _lost + delta if _hole.size == Vector2.ZERO else 0.0
	if _lost > 1.5:   # nothing to point at (the layout changed): never hold the game for nothing
		close()
	_frame.queue_redraw()


## Places the dim panels around the hole and the bubble beside it.
func _layout() -> void:
	var r: Rect2 = target.call() if target.is_valid() else Rect2()
	_hole = r.grow(PAD) if r.size != Vector2.ZERO else Rect2()
	var h := _hole
	_dims[0].position = Vector2.ZERO
	_dims[0].size = Vector2(size.x, maxf(0.0, h.position.y)) if h.size != Vector2.ZERO else size
	_dims[1].position = Vector2(0, h.end.y)
	_dims[1].size = Vector2(size.x, maxf(0.0, size.y - h.end.y)) if h.size != Vector2.ZERO else Vector2.ZERO
	_dims[2].position = Vector2(0, h.position.y)
	_dims[2].size = Vector2(maxf(0.0, h.position.x), h.size.y)
	_dims[3].position = Vector2(h.end.x, h.position.y)
	_dims[3].size = Vector2(maxf(0.0, size.x - h.end.x), h.size.y)
	var bs := _bubble.get_combined_minimum_size()
	_bubble.size = bs
	var pos := Vector2((size.x - bs.x) * 0.5, (size.y - bs.y) * 0.5)
	if h.size != Vector2.ZERO:
		# beside the hole, on the side with more room; never over it
		if h.position.x > size.x - h.end.x:
			pos.x = h.position.x - bs.x - 22.0
		else:
			pos.x = h.end.x + 22.0
		pos.y = h.get_center().y - bs.y * 0.5
		if pos.x < 8.0 or pos.x + bs.x > size.x - 8.0:   # no room beside it: above or below
			pos.x = h.get_center().x - bs.x * 0.5
			pos.y = h.position.y - bs.y - 22.0 if h.position.y > size.y - h.end.y else h.end.y + 22.0
	_bubble.position = Vector2(clampf(pos.x, 8.0, size.x - bs.x - 8.0), clampf(pos.y, 8.0, size.y - bs.y - 8.0))


## Pulsing gold frame around the hole and an arrow from the bubble to it.
func _draw_frame() -> void:
	if _hole.size == Vector2.ZERO:
		return
	var pulse := 0.5 + 0.5 * sin(_clock * 5.0)
	var sb := UiTheme.box(Color(0, 0, 0, 0), 12, Color(UiTheme.GOLD, 0.75 + 0.25 * pulse), 3)
	_frame.draw_style_box(sb, _hole.grow(2.0 + 3.0 * pulse))
	var from := _bubble.get_rect().get_center()
	var to := _hole.get_center()
	var dir := (to - from).normalized()
	if dir == Vector2.ZERO:
		return
	# the arrow starts at the bubble's edge and ends at the hole's edge
	var tip := to - dir * (minf(_hole.size.x, _hole.size.y) * 0.5 + 6.0 + 4.0 * pulse)
	var side := dir.orthogonal() * 9.0
	if _bubble.get_rect().grow(4.0).has_point(tip):
		return
	_frame.draw_colored_polygon(PackedVector2Array([tip + dir * 14.0, tip + side, tip - side]), UiTheme.GOLD)
