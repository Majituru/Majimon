## Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip.
extends Control

## The cutscene finished or was skipped.
signal finished

## Story keys, one card each.
var keys: Array = ["story.prologue.proclamation", "story.prologue.wake", "story.prologue.stand"]
## Title key.
var title_key := "story.prologue.title"
## Small label above the title.
var label_key := "ui.cutscene.prologue"

var _i := 0
var _cards: Array[Control] = []
var _dots: Control
## Width one done card takes in the progress row (a long gold bar and its gap).
const DOT_DONE_W := 36.0
## Height of a card's picture; its text starts below it.
const PICTURE_H := 280.0


## Builds the title, cards, progress dots and Skip.
func _ready() -> void:
	add_child(UiTheme.backdrop(Vector2(0.5, 0.0)))
	if not GameSettings.should_play_cutscene(title_key):   # Auto-skip Seen Cutscenes (GDD 12.3)
		finished.emit.call_deferred()
		return
	var small := UiTheme.label(tr(label_key), 15, UiTheme.TEXT_DIM, "body_heavy")
	small.position = Vector2(56, 70)
	add_child(small)
	var t := UiTheme.title_label(tr(title_key), 44)
	t.position = Vector2(54, 88)
	add_child(t)
	var skip := Button.new()
	skip.text = tr("ui.cutscene.skip")
	skip.position = Vector2(1118, 92)
	skip.size = Vector2(106, 46)
	skip.add_theme_font_size_override("font_size", 18)
	skip.focus_mode = Control.FOCUS_NONE
	skip.pressed.connect(func() -> void: finished.emit())
	add_child(skip)
	var w := 376.0
	for i in keys.size():
		_cards.append(_make_card(i, Vector2(56 + i * (w + 20), 167), Vector2(w, 436)))
	_dots = Control.new()
	_dots.position = Vector2(56, 634)
	_dots.size = Vector2(keys.size() * DOT_DONE_W, 14)   # wide enough for every card done (all long bars)
	_dots.draw.connect(_draw_dots)
	add_child(_dots)
	var hint := UiTheme.label(tr("ui.cutscene.next"), 14, UiTheme.TEXT, "body_heavy")
	hint.position = Vector2(_dots.position.x + _dots.size.x + 14, 631)   # after the longest dot row, never under it
	add_child(hint)
	_show()


## One story card: picture (clipped to its own box, so the map never runs under the text), number badge and text.
func _make_card(i: int, pos: Vector2, sz: Vector2) -> Control:
	var pc := Panel.new()
	pc.position = pos
	pc.size = sz
	pc.clip_contents = true
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_theme_stylebox_override("panel", UiTheme.box(Color("#1D2A4D"), 26, Color(1, 1, 1, 0.08), 1))
	add_child(pc)
	var pic := Control.new()
	pic.size = Vector2(sz.x, PICTURE_H)
	pic.clip_contents = true
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.draw.connect(func() -> void: _draw_picture(pic, i))
	pc.add_child(pic)
	var num := UiTheme.pill(str(i + 1), UiTheme.GOLD, 15, true)
	num.position = Vector2(20, 300)
	pc.add_child(num)
	var body := UiTheme.label(tr(str(keys[i])), 16, UiTheme.TEXT, "body_heavy")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.position = Vector2(64, 298)
	body.size = Vector2(sz.x - 84, 120)
	pc.add_child(body)
	return pc


## Story pictures: a region map with the actors of the card; simple shapes only where the art is missing.
func _draw_picture(c: Control, i: int) -> void:
	var w := c.size.x
	var h := c.size.y
	match i:
		0:
			if not _draw_region(c, w, h, 0):   # MC Round 53: the skyline blocks read as placeholder
				c.draw_rect(Rect2(0, 0, w, h), Color("#2E1A35"))
				c.draw_rect(Rect2(0, h * 0.35, w, h * 0.12), Color("#5A2A45"))
				for k in 7:
					var bw := 22.0 + (k * 13) % 30
					c.draw_rect(Rect2(k * 56.0 + 10, h * 0.42 - (k * 17) % 40, bw, 80), Color("#1A1020"))
				c.draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("#3A2A3E"))
				c.draw_circle(Vector2(w * 0.8, 40), 16, Color("#FF9F80"))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(3, 3))
			if title_key.begins_with("story.act1_end"):   # the saved village: the hero and LunaMon stand, no monsters left
				_actor(c, "hero", "hero", "hero", Vector2(w / 6.0, h / 4.6), 40.0, Visuals.HERO_COLOR)
				if not Visuals.draw_art(c, "companion", "lunamon", Vector2(w / 6.0 + 20, h / 4.6 + 12), 16.0):
					Visuals.draw_shape(c, "swarm", Vector2(w / 6.0 + 15, h / 6.0), Visuals.element_color("light"))
				return
			_actor(c, "enemy", _monster("back", 0), "back", Vector2(w / 9.0, h / 6.0), 26.0, Color("#8A3FC0"))
			_actor(c, "enemy", _monster("back", 0), "back", Vector2(w / 4.2, h / 6.4), 26.0, Color("#8A3FC0"))
			_actor(c, "enemy", _monster("tank", 0), "tank", Vector2(w / 6.0, h / 3.9), 40.0, Color("#B83350"))
			_actor(c, "enemy", _monster("front", 0), "front", Vector2(w / 14.0, h / 3.5), 26.0, Color("#B83350"))
			_actor(c, "enemy", _monster("front", 0), "front", Vector2(w / 3.5, h / 3.4), 26.0, Color("#B83350"))
		1:
			if _draw_region(c, w, h, 1):   # a region map behind the hero (MC Round 41: the shapes read as placeholder)
				c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(3, 3))
				_actor(c, "hero", "hero", "hero", Vector2(w / 6.0, h / 4.6), 40.0, Visuals.HERO_COLOR)
				if not Visuals.draw_art(c, "companion", "lunamon", Vector2(w / 6.0 + 20, h / 4.6 + 12), 16.0):
					Visuals.draw_shape(c, "swarm", Vector2(w / 6.0 + 15, h / 6.0), Visuals.element_color("light"))
				return
			c.draw_rect(Rect2(0, 0, w, h * 0.5), Color("#3A5A8A"))
			c.draw_rect(Rect2(0, h * 0.3, w, h * 0.2), Color("#E0A070"))
			c.draw_rect(Rect2(0, h * 0.55, w, h * 0.45), Color("#4E9A48"))
			c.draw_rect(Rect2(0, h * 0.25, 70, h * 0.3), Color("#1F4A30"))
			c.draw_rect(Rect2(w - 70, h * 0.25, 70, h * 0.3), Color("#1F4A30"))
			c.draw_rect(Rect2(60, h * 0.36, 60, h * 0.2), Color("#C8A070"))
			c.draw_rect(Rect2(w - 120, h * 0.36, 60, h * 0.2), Color("#C8A070"))
			c.draw_rect(Rect2(w * 0.5 - 70, h * 0.7, 140, 26), Color("#9AA3B5"))
			c.draw_circle(Vector2(w * 0.5 + 44, h * 0.5), 26, Color("#FFE066", 0.25))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(3, 3))
			_actor(c, "hero", "hero", "hero", Vector2(w / 6.0, h / 4.6), 40.0, Visuals.HERO_COLOR)
			if not Visuals.draw_art(c, "companion", "lunamon", Vector2(w / 6.0 + 20, h / 4.6 + 12), 16.0):
				Visuals.draw_shape(c, "swarm", Vector2(w / 6.0 + 15, h / 6.0), Visuals.element_color("light"))
		2:
			c.draw_rect(Rect2(0, 0, w, h), Color("#16213D"))
			c.draw_rect(Rect2(0, h * 0.6, w, h * 0.4), Color("#1D2A4D"))
			c.draw_circle(Vector2(w * 0.55, h * 0.45), 60, Color("#4FC3F7", 0.12))
			c.draw_circle(Vector2(w * 0.55, h * 0.45), 36, Color("#4FC3F7", 0.18))
			c.draw_rect(Rect2(w * 0.55 - 24, h * 0.58, 48, 26), Color("#5A6688"))
			var s := 20.0
			var p := Vector2(w * 0.55, h * 0.45)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)]), UiTheme.NODECOIN)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(3, 3))
			_actor(c, "hero", "hero", "hero", Vector2(w / 11.0, h / 5.8), 40.0, Visuals.HERO_COLOR)
			if not Visuals.draw_art(c, "companion", "lunamon", Vector2(w / 11.0 + 20, h / 5.8 + 12), 16.0):
				Visuals.draw_shape(c, "swarm", Vector2(w / 11.0 + 14, h / 7.5), Visuals.element_color("light"))


## Draws the region map of card i (scenery strip, ground below, foreground strip) scaled to the picture width; false
## when the art is missing. The Act 1 ending shows the saved village and then the ruined last region, the finale an
## Act 2 one, every other story region 1.
func _draw_region(c: Control, w: float, h: float, i: int) -> bool:
	var F := 5
	if title_key.begins_with("story.act1_end"):
		F = 5 if i == 0 else 95
	elif title_key.begins_with("story.finale"):
		F = 195
	var top := Visuals.region_layer(F, "top")
	var ground := Visuals.region_layer(F, "ground")
	if top == null or ground == null:
		return false
	var k := w / top.get_size().x
	var top_h := top.get_size().y * k
	c.draw_texture_rect(ground, Rect2(0, top_h * 0.85, w, ground.get_size().y * k), false)
	c.draw_texture_rect(top, Rect2(0, 0, w, top_h), false)
	var front := Visuals.region_layer(F, "front")
	if front != null:
		var fh := front.get_size().y * k
		c.draw_texture_rect(front, Rect2(0, h - fh, w, fh), false)
	return true


## Draws a sprite of the given height, or its placeholder shape when the art is missing.
func _actor(c: CanvasItem, kind: String, id: String, role: String, p: Vector2, h: float, col: Color) -> void:
	if not Visuals.draw_art(c, kind, id, p, h):
		Visuals.draw_shape(c, role, p, col)


## File name of the first region's monster that plays a role ("" when the data has none).
func _monster(role: String, region: int) -> String:
	for m: Dictionary in GameData.regions[region]["monsters"]:
		if str(m["role"]) == role:
			return Visuals.slug(str(m["name"]))
	return ""


## Progress dots: done cards are long gold bars.
func _draw_dots() -> void:
	var x := 0.0
	for i in keys.size():
		if i <= _i:
			_dots.draw_style_box(UiTheme.box(UiTheme.GOLD, 5), Rect2(Vector2(x, 2), Vector2(28, 10)))
			x += DOT_DONE_W
		else:
			_dots.draw_circle(Vector2(x + 5, 7), 5, Color("#3A4A7A"))
			x += 18.0


## Reveals cards up to the current index; later ones stay dim.
func _show() -> void:
	for i in _cards.size():
		_cards[i].modulate = Color.WHITE if i <= _i else Color(1, 1, 1, 0.28)
	_dots.queue_redraw()


## Next card, or finish after the last one.
func _advance() -> void:
	_i += 1
	if _i >= keys.size():
		finished.emit()
	else:
		_show()


## Click anywhere advances.
func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		_advance()


## Space advances.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_SPACE:
		_advance()
