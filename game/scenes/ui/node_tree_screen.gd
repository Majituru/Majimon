## Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Revive.
extends Control

## Player chose Revive.
signal revive_pressed
## The gear button was pressed (the game menu: Settings, Main Menu).
signal menu_requested
## Player opened the Rebirth screen (offer or Rebirth Tree; Act 2).
signal rebirth_pressed
## Player opened the Eternal Ascension screen (Endless).
signal ascension_pressed

## Grid cell size in pixels at zoom 1.
const CELL := 150.0
## Node tile size at zoom 1.
const TILE := 76.0
## Icon box inside a tile: 32 px icon art is drawn at twice its size, a form's sprite is fitted; glyphs use GLYPH.
const ICON := 56.0
const GLYPH := 32.0
## Width of a tile's requirement line: a cell less a gap, so the lines of side-by-side tiles stay apart.
const REQ_W := CELL - 16.0
## Smallest zoom the first-visit fit uses (tiles stay readable); a wider tree is centred and the rim arrows show the rest.
const FIT_ZOOM_MIN := 0.55
## Rim arrows: distance from the view's edge, and how close two arrows may be before they merge into one.
const EDGE_PAD := 22.0
const EDGE_MERGE := 40.0
## Tree canvas rect on screen.
const VIEW_RECT := Rect2(24, 84, 884, 612)
## Branch colour and placeholder icon.
const BRANCH := {
	"root": [Color("#F2C94C"), "person"], "naji": [Color("#D6DCE8"), "person"], "health": [Color("#FF5C6C"), "heart"],
	"attack": [Color("#FF9F43"), "cursor"], "utility": [Color("#7EE0C3"), "chevrons"], "chance": [Color("#4FC3F7"), "star"],
	"pact": [Color("#F06FB6"), "heart"], "echo": [Color("#B39DFF"), "waves"],
	"stamina": [Color("#B9F27C"), "bolt"],
}
## Tile looks (GDD 12.1, legend): every state has its own border, fill and marker. Can buy: bright border
## (MutateCoin Nodes violet), pulsing glow, arrow bubble, price in the same colour. Not enough coin: grey border,
## dimmed icon, red price. Maxed: gold tile, dark icon, check bubble, MAX badge. Locked: dim tile with a lock.
## Selected: a white ring around the tile, whatever its state. Owned levels show as a gold bar inside the tile.
const BUY := Color("#4FC3F7")
const SHORT := Color("#FF8A8A")
const MAXED := Color("#F2C94C")
const LOCKED := Color(1, 1, 1, 0.28)
const SELECTED := Color.WHITE
const LEVEL := Color("#F2C94C")
const TILE_FILL := Color("#26365A")
const TILE_FILL_SHORT := Color("#202B49")
const MAXED_INK := Color("#2B2200")
## Pulses per second of the glow on the tiles that can be bought, and the most level-bar segments drawn one by one.
const PULSE_HZ := 0.7
const BAR_SEGMENTS_MAX := 8

var _zoom := 0.8
static var _kept_zoom := 0.0          # zoom of the last visit (0 = none yet)
static var _kept_pos := Vector2.ZERO  # pan of the last visit
var _drag := false
var _drag_moved := 0.0
var _drag_last := Vector2.ZERO      # cursor position at the last drag step
var _selected := "awakening"
var _view: Control
var _world: Control
var _tiles: Dictionary = {}         # id -> {button, icon, badge, name, req, ring, bar, mark, mark_icon, price, price_icon, price_text, center}
var _pulse: Array[Dictionary] = []  # tiles that can be bought now: {box (their style), mark (their bubble)}
var _nc: Label
var _mc: Label
var _confirm: ConfirmationDialog
var _start_pick: OptionButton          # start floor of the next run (GDD 2.4)
var _d: Dictionary = {}             # detail panel widgets
var _tpl := 0                       # selected Node Template slot (GDD 6.1; Auto-Node Architect buys it)
var _tpl_ui: Dictionary = {}        # template widgets: title, slots, load
var _tip: HintBubble
var _edge: Control                   # rim arrows toward open Nodes outside the view
var _looks: Dictionary = {}          # id -> look() at the last refresh (the rim arrows redraw every frame)


## Builds the top bar, tree canvas, detail panel and dialogs.
func _ready() -> void:
	add_child(UiTheme.backdrop(Vector2(0.3, 0.1)))
	_build_top_bar()
	var frame := Panel.new()
	frame.position = VIEW_RECT.position
	frame.size = VIEW_RECT.size
	frame.add_theme_stylebox_override("panel", UiTheme.box(Color("#121A31"), 24, Color(1, 1, 1, 0.06), 1))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	_view = Control.new()
	_view.position = VIEW_RECT.position
	_view.size = VIEW_RECT.size
	_view.clip_contents = true
	_view.gui_input.connect(_view_input)
	add_child(_view)
	_world = Control.new()
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.draw.connect(_draw_links)
	_view.add_child(_world)
	for n: Dictionary in GameData.nodes:
		_make_tile(n)
	var hint := PanelContainer.new()   # on a dark plate: node tiles can pass under it while panning
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate := UiTheme.box(Color(UiTheme.BG_DEEP, 0.82), 10)
	plate.content_margin_left = 10
	plate.content_margin_right = 10
	plate.content_margin_top = 4
	plate.content_margin_bottom = 4
	hint.add_theme_stylebox_override("panel", plate)
	hint.add_child(UiTheme.label(tr("ui.nodes.hint"), 13, UiTheme.TEXT_DIM))
	hint.position = VIEW_RECT.position + Vector2(14, VIEW_RECT.size.y - 40)
	add_child(hint)
	_build_detail()
	_tip = HintBubble.make(VIEW_RECT.position + Vector2(20, 20), 300)
	add_child(_tip)
	if Profile.node_level("awakening") == 0:
		_tip.show_once("awakening")
	_confirm = ConfirmationDialog.new()
	_confirm.dialog_text = tr("ui.nodes.respec_confirm")
	_confirm.ok_button_text = tr("ui.common.confirm")
	_confirm.cancel_button_text = tr("ui.common.cancel")
	_confirm.confirmed.connect(Profile.respec)
	add_child(_confirm)
	EventBus.nodes_changed.connect(_refresh)
	_edge = Control.new()   # arrows at the rim of the view toward open Nodes outside it (drawn over the tiles)
	_edge.position = VIEW_RECT.position
	_edge.size = VIEW_RECT.size
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge.draw.connect(_draw_edge)
	add_child(_edge)
	_world.position = VIEW_RECT.size * 0.5
	_selected = _first_affordable()
	_refresh()
	if _kept_zoom > 0.0:   # the view of the last visit (pan and zoom) is kept for the session
		_zoom = _kept_zoom
		_world.position = _kept_pos
		_world.scale = Vector2(_zoom, _zoom)
	else:
		_fit_view()   # first visit: the whole open tree in view


## Start floor picker (GDD 2.4): the highest first (0 in the profile = follow the highest). Shown once a region is
## finished (no Node needed; decision 12 Dec 2026 (3)). Rebuilt when Nodes change.
func _fill_start_pick() -> void:
	var floors := RunManager.start_floors()
	var finished := Formulas.top_start_floor(Profile.cycle_cleared) > 1
	_start_pick.visible = floors.size() > 1 or finished
	_start_pick.clear()
	_start_pick.disabled = floors.size() <= 1
	_start_pick.tooltip_text = tr("ui.nodes.start_floor_tip")
	var sel := 0
	for i in floors.size():
		var f: int = floors[floors.size() - 1 - i]
		_start_pick.add_item(tr("ui.nodes.start_floor").format({"floor": f}), f)
		if f == Profile.start_floor:
			sel = i
	_start_pick.select(sel)


## Zooms and pans so every tile that is not hidden fits the view (zoom between FIT_ZOOM_MIN and 1); a tree too wide
## for that is centred, and the rim arrows point to what is left outside.
func _fit_view() -> void:
	var box := Rect2()
	var first := true
	for id: String in _tiles:
		if look(id) == "hidden":
			continue
		var c: Vector2 = _tiles[id]["center"]
		var r := Rect2(c - Vector2(CELL * 0.5, TILE * 0.5 + 10), Vector2(CELL, TILE + 70))   # tile, name and price lines
		box = r if first else box.merge(r)
		first = false
	if first:
		box = Rect2(Vector2.ZERO, Vector2(CELL, CELL))
	_zoom = clampf(minf(VIEW_RECT.size.x / box.size.x, VIEW_RECT.size.y / box.size.y), FIT_ZOOM_MIN, 1.0)
	_world.scale = Vector2(_zoom, _zoom)
	_world.position = VIEW_RECT.size * 0.5 - box.get_center() * _zoom


## Open Nodes (can buy / not enough coin) whose tile is outside the view, merged into one arrow per stretch of the rim:
## [{at (point on the rim, view space), dir (toward the Nodes), buy (one of them can be bought now), id (the nearest)}].
func _edge_marks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var inner := Rect2(Vector2.ZERO, VIEW_RECT.size).grow(-EDGE_PAD)
	var mid := VIEW_RECT.size * 0.5
	for id: String in _tiles:
		var lk := str(_looks.get(id, "hidden"))
		if lk != "buy" and lk != "short":
			continue
		var p: Vector2 = _world.position + (_tiles[id]["center"] as Vector2) * _zoom
		if Rect2(Vector2.ZERO, VIEW_RECT.size).grow(-TILE * 0.3 * _zoom).has_point(p):
			continue
		var d := (p - mid).normalized()
		# where the line from the view centre to the tile leaves the inner rect
		var tx := (inner.size.x * 0.5) / maxf(absf(d.x), 1e-6)
		var ty := (inner.size.y * 0.5) / maxf(absf(d.y), 1e-6)
		var at := mid + d * minf(tx, ty)
		var dist := p.distance_to(mid)
		var merged := false
		for m in out:
			if (m["at"] as Vector2).distance_to(at) < EDGE_MERGE:
				m["buy"] = bool(m["buy"]) or lk == "buy"
				if dist < float(m["dist"]):
					m["id"] = id
					m["dist"] = dist
				merged = true
				break
		if not merged:
			out.append({"at": at, "dir": d, "buy": lk == "buy", "id": id, "dist": dist})
	return out


## Rim arrows (GDD 12.1): bright and pulsing toward a Node that can be bought, dim toward the rest; a click pans there.
func _draw_edge() -> void:
	var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU * PULSE_HZ)
	for m in _edge_marks():
		var at: Vector2 = m["at"]
		var d: Vector2 = m["dir"]
		var side := d.orthogonal()
		var col := BUY if bool(m["buy"]) else Color(UiTheme.TEXT_DIM, 0.8)
		var s := 13.0 + (3.0 * k if bool(m["buy"]) else 0.0)
		_edge.draw_circle(at, s + 5.0, Color(UiTheme.BG_DEEP, 0.85))
		_edge.draw_colored_polygon(PackedVector2Array([at + d * s, at - d * s * 0.6 + side * s * 0.75,
			at - d * s * 0.6 - side * s * 0.75]), col)


## Centres the view on a Node and selects it (a click on a rim arrow).
func _focus_node(id: String) -> void:
	_world.position = VIEW_RECT.size * 0.5 - (_tiles[id]["center"] as Vector2) * _zoom
	_selected = id
	_refresh()


## Remembers the view (pan and zoom) for the next visit.
func _exit_tree() -> void:
	_kept_zoom = _zoom
	_kept_pos = _world.position


## Title, coin pills, Respec, the start floor, Revive and the gear button of the game menu.
func _build_top_bar() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(28, 18)
	bar.size = Vector2(1228, 50)
	bar.add_theme_constant_override("separation", 14)
	add_child(bar)
	var title := UiTheme.title_label(tr("ui.nodes.title"), 32)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(title)
	_nc = _coin_pill(bar, "nodecoin", UiTheme.NODECOIN)
	_mc = _coin_pill(bar, "mutatecoin", UiTheme.MUTATECOIN)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(sp)
	if Profile.crown:   # Endless: Eternal Ascension screen (GDD 8, UI reference Ascension)
		var en := Button.new()
		en.text = tr("ui.nodes.endless")
		en.custom_minimum_size = Vector2(0, 46)
		en.add_theme_font_size_override("font_size", 16)
		en.pressed.connect(func() -> void: ascension_pressed.emit())
		bar.add_child(en)
	if Profile.rebirths > 0 or Profile.rebirth_ready():   # Rebirth waits here after Later (GDD 7.1)
		var rb := Button.new()
		var ready := Profile.rebirth_ready()
		rb.text = tr("ui.rebirth.title" if ready else "ui.nodes.rebirth_tree")
		rb.custom_minimum_size = Vector2(0, 46)
		rb.add_theme_font_size_override("font_size", 18 if ready else 16)
		if ready:
			UiTheme.make_gold(rb)
		rb.pressed.connect(func() -> void: rebirth_pressed.emit())
		bar.add_child(rb)
	var respec := Button.new()
	respec.text = tr("ui.nodes.respec")
	respec.custom_minimum_size = Vector2(0, 46)
	respec.add_theme_font_size_override("font_size", 16)
	respec.pressed.connect(func() -> void: _confirm.popup_centered())
	bar.add_child(respec)
	_start_pick = OptionButton.new()   # start floor of the next run (GDD 2.4)
	_start_pick.custom_minimum_size = Vector2(0, 46)
	_start_pick.add_theme_font_size_override("font_size", 16)
	_start_pick.focus_mode = Control.FOCUS_NONE
	_start_pick.item_selected.connect(func(i: int) -> void:
		Profile.start_floor = 0 if i == 0 else _start_pick.get_item_id(i)
		SaveManager.request_save())
	bar.add_child(_start_pick)
	_fill_start_pick()
	var revive := Button.new()
	revive.text = tr("ui.menu.revive")
	revive.custom_minimum_size = Vector2(150, 46)
	revive.add_theme_font_size_override("font_size", 20)
	UiTheme.make_gold(revive)
	revive.pressed.connect(func() -> void: revive_pressed.emit())
	bar.add_child(revive)
	var gear := UiTheme.menu_button(46.0)
	gear.pressed.connect(func() -> void: menu_requested.emit())
	bar.add_child(gear)


## Inset pill with a coin icon; returns its value label.
func _coin_pill(parent: Node, icon: String, col: Color) -> Label:
	var pc := PanelContainer.new()
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := UiTheme.box(Color(UiTheme.INSET, 0.9), 999)
	sb.content_margin_left = 12
	sb.content_margin_right = 16
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	pc.add_child(h)
	var ic := UiIcon.make(icon, col, 18)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var l := UiTheme.label("", 17, UiTheme.TEXT, "button")
	h.add_child(l)
	parent.add_child(pc)
	return l


## One node tile (button) with icon, level badge, name and requirement label.
func _make_tile(n: Dictionary) -> void:
	var id := str(n["id"])
	var center := Vector2(float(n["grid"][0]), float(n["grid"][1])) * CELL
	var b := Button.new()
	b.size = Vector2(TILE, TILE)
	b.position = center - b.size * 0.5
	b.pivot_offset = b.size * 0.5
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _on_tile(id))
	b.gui_input.connect(func(ev: InputEvent) -> void: _on_tile_input(id, ev))
	_world.add_child(b)
	var ring := Panel.new()   # selection ring, just outside the tile
	ring.position = Vector2(-7, -7)
	ring.size = Vector2(TILE + 14, TILE + 14)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.add_theme_stylebox_override("panel", UiTheme.box(Color(0, 0, 0, 0), 24, SELECTED, 3))
	ring.visible = false
	b.add_child(ring)
	var br: Array = BRANCH.get(str(n["branch"]), [Color.WHITE, "star"])
	var ic := UiIcon.make(str(br[1]), br[0], ICON)
	ic.glyph_size = GLYPH
	ic.position = (b.size - ic.size) * 0.5 + Vector2(0, -4)
	b.add_child(ic)
	var bar := Control.new()   # owned levels
	bar.position = Vector2(9, TILE - 13)
	bar.size = Vector2(TILE - 18, 5)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func() -> void: _draw_level_bar(bar, id))
	b.add_child(bar)
	var badge := UiTheme.pill("", UiTheme.TEXT, 12, false)
	badge.position = Vector2(TILE - 30, -12)
	b.add_child(badge)
	var mark := Panel.new()   # corner bubble: an arrow when it can be bought, a check when maxed
	mark.size = Vector2(24, 24)
	mark.position = Vector2(-10, -10)
	mark.pivot_offset = mark.size * 0.5
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark_icon := UiIcon.make("chevrons", UiTheme.BG_DEEP, 14)
	mark_icon.position = Vector2(5, 5)
	mark.add_child(mark_icon)
	b.add_child(mark)
	var name := UiTheme.label(tr("node.%s.name" % id), 14, UiTheme.TEXT, "button")
	name.position = Vector2(TILE * 0.5 - 80, TILE + 6)
	name.size = Vector2(160, 20)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(name)
	# requirement line: narrower than a grid cell and wrapped to two lines, so neighbouring tiles' lines never overlap
	var req := UiTheme.label("", 11, UiTheme.TEXT_DIM)
	req.position = Vector2(TILE * 0.5 - REQ_W * 0.5, TILE + 24)
	req.size = Vector2(REQ_W, 30)
	req.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	req.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	req.max_lines_visible = 2
	req.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	req.add_theme_constant_override("line_spacing", -3)
	b.add_child(req)
	var price := HBoxContainer.new()   # price of the next level, under the name
	price.position = Vector2(TILE * 0.5 - 70, TILE + 25)
	price.size = Vector2(140, 16)
	price.alignment = BoxContainer.ALIGNMENT_CENTER
	price.add_theme_constant_override("separation", 4)
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var price_icon := UiIcon.make("mutatecoin" if n["currency"] == "mc" else "nodecoin", BUY, 12)
	price_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	price.add_child(price_icon)
	var price_text := UiTheme.label("", 13, BUY, "button")
	price.add_child(price_text)
	b.add_child(price)
	_tiles[id] = {"button": b, "icon": ic, "badge": badge, "name": name, "req": req, "center": center, "ring": ring, "bar": bar,
		"mark": mark, "mark_icon": mark_icon, "price": price, "price_icon": price_icon, "price_text": price_text}


## Level bar of a tile: one gold segment per owned level (a plain share bar for long Nodes); drawn only while the
## Node is owned and not maxed.
func _draw_level_bar(bar: Control, id: String) -> void:
	var mx := int(GameData.node_by_id[id]["max_lv"])
	var lv := Profile.node_level(id)
	if lv <= 0 or lv >= mx:
		return
	var w := bar.size.x
	var h := bar.size.y
	if mx > BAR_SEGMENTS_MAX:
		bar.draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, 0.45))
		bar.draw_rect(Rect2(0, 0, w * float(lv) / mx, h), LEVEL)
		return
	var gap := 2.0
	var sw := (w - gap * (mx - 1)) / mx
	for i in mx:
		bar.draw_rect(Rect2(i * (sw + gap), 0, sw, h), LEVEL if i < lv else Color(0, 0, 0, 0.45))


## What a tile looks like: "maxed", "buy" (the next level can be bought now), "short" (open, not enough coin),
## "locked" (its parent is not owned, or it is sealed) or "hidden" (further out).
func look(id: String) -> String:
	var n: Dictionary = GameData.node_by_id[id]
	if Profile.node_level(id) >= int(n["max_lv"]):
		return "maxed"
	if Profile.rebirths == 0 and int(n.get("req_rebirth", 0)) > 0 and not bool(n.get("sealed_until_rebirth", false)):
		return "hidden"   # the Echo branch does not exist in Act 1 (no spoilers)
	if Profile.node_parent_ok(id):
		if _sealed(id) or Profile.node_barred_by(id) != "":
			return "locked"
		return "buy" if Profile.can_buy_node(id) else "short"
	if n["parent"] != null and Profile.node_parent_ok(str(n["parent"])):
		return "locked"
	return "hidden"


## What a node whose parent rule is not met waits for: one level of its parent.
func _parent_text(id: String) -> String:
	var n: Dictionary = GameData.node_by_id[id]
	return tr("ui.nodes.locked").format({"node": tr("node.%s.name" % str(n["parent"]))})


## True for a node sealed until a later Rebirth (no Act 1 spoilers; the Echo branch opens one node per Rebirth).
func _sealed(id: String) -> bool:
	return Profile.rebirths < int(GameData.node_by_id[id].get("req_rebirth", 0))


## Why an open node cannot be bought, as a short line for its tile and the detail panel ("" = no such reason):
## it waits for a Rebirth, or an owned node excludes it (GDD 6.6).
func _block_text(id: String) -> String:
	var need := int(GameData.node_by_id[id].get("req_rebirth", 0))
	if Profile.rebirths < need and Profile.rebirths > 0:
		return tr("ui.nodes.needs_rebirth").format({"count": need})
	var by := Profile.node_barred_by(id)
	if by != "":
		return tr("ui.nodes.barred").format({"node": tr("node.%s.name" % by)})
	return ""


## Restyles every tile and the detail panel.
func _refresh() -> void:
	_pulse.clear()
	if _start_pick != null:
		_fill_start_pick()
	for id: String in _tiles:
		var t: Dictionary = _tiles[id]
		var n: Dictionary = GameData.node_by_id[id]
		var lk := look(id)
		_looks[id] = lk
		var b: Button = t["button"]
		b.visible = lk != "hidden"
		var mc: bool = n["currency"] == "mc"
		var lv := Profile.node_level(id)
		var mx := int(n["max_lv"])
		var accent := UiTheme.MUTATECOIN if mc else BUY
		var branch_col: Color = BRANCH.get(str(n["branch"]), [Color.WHITE])[0]
		var border := Color(1, 1, 1, 0.2)
		var fill := TILE_FILL_SHORT
		var icon_col := Color(branch_col.lerp(Color("#8892AA"), 0.55), 0.7)
		var bw := 2
		match lk:
			"maxed":
				fill = MAXED.darkened(0.06)
				border = MAXED.lightened(0.45)
				icon_col = MAXED_INK
			"buy":
				fill = TILE_FILL.lerp(accent, 0.16)
				border = accent
				icon_col = branch_col
				bw = 3
			"short":
				if lv > 0:
					border = Color(LEVEL, 0.5)
			"locked":
				fill = Color("#1A2440", 0.6)
				border = LOCKED
				icon_col = UiTheme.TEXT_DIM
				bw = 1
		var sb := UiTheme.box(fill, 18, border, bw)
		if lk == "buy":
			sb.shadow_color = Color(accent, 0.5)
			sb.shadow_size = 8
			_pulse.append({"box": sb, "mark": t["mark"]})
		for k: String in ["normal", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(k, sb)
		var hv := sb.duplicate() as StyleBoxFlat
		hv.bg_color = fill.lightened(0.12)
		b.add_theme_stylebox_override("hover", hv)
		var selected := id == _selected
		(t["ring"] as Control).visible = selected
		b.scale = Vector2.ONE * (1.08 if selected else 1.0)
		b.z_index = 1 if selected else 0
		var ic: UiIcon = t["icon"]
		ic.kind = "lock" if lk == "locked" else str(BRANCH.get(str(n["branch"]), [Color.WHITE, "star"])[1])
		ic.color = icon_col
		# icon art by what the Node grants (GDD 13); locked tiles keep the lock, tiles the coin cannot reach yet are dimmed
		ic.texture = null if lk == "locked" else Visuals.icon(str(n.get("icon", "")))
		ic.self_modulate = Color(0.62, 0.64, 0.72, 0.85) if lk == "short" and ic.texture != null else Color.WHITE
		ic.queue_redraw()
		(t["bar"] as Control).queue_redraw()
		var mark: Panel = t["mark"]
		mark.visible = lk == "buy" or lk == "maxed"
		mark.scale = Vector2.ONE
		if mark.visible:
			var mcol := MAXED.lightened(0.45) if lk == "maxed" else accent
			mark.add_theme_stylebox_override("panel", UiTheme.box(mcol, 12, UiTheme.BG_DEEP, 2))
			var mi: UiIcon = t["mark_icon"]
			mi.kind = "check" if lk == "maxed" else "chevrons"
			mi.queue_redraw()
		var badge: PanelContainer = t["badge"]
		var btext: Label = badge.get_node("Text")
		badge.visible = lk != "locked"
		if lk == "maxed":
			btext.text = tr("ui.nodes.max")
			badge.add_theme_stylebox_override("panel", _badge_box(MAXED.lightened(0.45), MAXED_INK))
			btext.add_theme_color_override("font_color", MAXED.lightened(0.45))
		else:
			btext.text = "%d/%d" % [lv, mx]
			var bcol := LEVEL if lv > 0 else (accent if lk == "buy" else UiTheme.TEXT_DIM)
			badge.add_theme_stylebox_override("panel", _badge_box(bcol))
			btext.add_theme_color_override("font_color", bcol.lightened(0.2))
		var name: Label = t["name"]
		name.text = tr("ui.nodes.sealed") if _sealed(id) else tr("node.%s.name" % id)
		name.add_theme_color_override("font_color", UiTheme.TEXT_DIM if lk == "locked" else (MAXED.lightened(0.3) if lk == "maxed" else UiTheme.TEXT))
		var req: Label = t["req"]
		var block := _block_text(id)
		req.visible = lk == "locked" and (not Profile.node_parent_ok(id) or block != "")
		if req.visible:
			req.text = block if block != "" and Profile.node_parent_ok(id) else _parent_text(id)
		var price: Control = t["price"]
		price.visible = lk == "buy" or lk == "short"
		if price.visible:
			# a MutateCoin price keeps its own violet (never the red of "not enough NodeCoin"); dimmed when short
			var pcol := accent if lk == "buy" else (UiTheme.MUTATECOIN.darkened(0.25) if mc else SHORT)
			var pi: UiIcon = t["price_icon"]
			pi.color = pcol
			pi.queue_redraw()
			var pt: Label = t["price_text"]
			pt.text = NumberFormat.fmt(Profile.node_next_cost(id))
			pt.add_theme_color_override("font_color", pcol)
	_world.queue_redraw()
	_update_detail()


## Badge style: dark pill with a coloured border.
func _badge_box(col: Color, fill := Color("#121A31")) -> StyleBoxFlat:
	var sb := UiTheme.box(fill, 999, col, 2)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	return sb


## Links between visible nodes; owned links take the branch colour.
func _draw_links() -> void:
	for n: Dictionary in GameData.nodes:
		if n["parent"] == null:
			continue
		var id := str(n["id"])
		var lk := look(id)
		if lk == "hidden":
			continue
		var a: Vector2 = _tiles[str(n["parent"])]["center"]
		var b: Vector2 = _tiles[id]["center"]
		if lk == "locked":
			_world.draw_dashed_line(a, b, Color(1, 1, 1, 0.18), 3.0, 8.0)
		elif Profile.node_level(id) > 0:
			_world.draw_line(a, b, Color(BRANCH.get(str(n["branch"]), [Color.WHITE])[0], 0.85), 4.0, true)
		else:
			_world.draw_line(a, b, Color(1, 1, 1, 0.22), 3.0, true)


## Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend.
func _build_detail() -> void:
	var pc := PanelContainer.new()
	pc.position = Vector2(926, 84)
	pc.size = Vector2(330, 612)
	var cs := UiTheme.card(26)
	cs.content_margin_left = 22
	cs.content_margin_right = 22
	cs.content_margin_top = 22
	cs.content_margin_bottom = 20
	pc.add_theme_stylebox_override("panel", cs)
	add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	v.add_child(head)
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(72, 72)
	head.add_child(tile)
	var ic := UiIcon.make("star", Color.WHITE, ICON)
	ic.glyph_size = GLYPH
	ic.position = Vector2(8, 8)
	tile.add_child(ic)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", -2)
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hv)
	var branch := UiTheme.label("", 14, UiTheme.NODECOIN, "body_heavy")
	hv.add_child(branch)
	var name := UiTheme.title_label("", 24)
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(name)
	var lvl_row := HBoxContainer.new()
	v.add_child(lvl_row)
	var lvl := UiTheme.pill("", UiTheme.TEXT, 13)
	lvl_row.add_child(lvl)
	var desc := UiTheme.label("", 16, UiTheme.TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(286, 0)
	v.add_child(desc)
	var next := _cost_row(v)
	var then := _cost_row(v)
	var buy := Button.new()
	buy.custom_minimum_size = Vector2(0, 54)
	buy.add_theme_font_size_override("font_size", 21)
	UiTheme.make_gold(buy, 16)
	buy.pressed.connect(func() -> void: _buy(_selected))
	v.add_child(buy)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fill)
	_build_templates(v)
	var legend := GridContainer.new()
	legend.columns = 2
	legend.add_theme_constant_override("h_separation", 30)
	legend.add_theme_constant_override("v_separation", 8)
	v.add_child(legend)
	_legend(legend, "ui.nodes.legend_buy", TILE_FILL.lerp(BUY, 0.16), BUY, 2)
	_legend(legend, "ui.nodes.legend_short", TILE_FILL_SHORT, Color(1, 1, 1, 0.3), 2)
	_legend(legend, "ui.nodes.legend_maxed", MAXED.darkened(0.06), MAXED.lightened(0.45), 2)
	_legend(legend, "ui.nodes.legend_locked", Color("#1A2440", 0.6), LOCKED, 1)
	_legend(legend, "ui.nodes.legend_selected", Color(0, 0, 0, 0), SELECTED, 2)
	_legend(legend, "ui.currency.mutatecoin", TILE_FILL.lerp(UiTheme.MUTATECOIN, 0.16), UiTheme.MUTATECOIN, 2)
	_d = {"tile": tile, "icon": ic, "branch": branch, "name": name, "lvl": lvl, "desc": desc, "next": next, "then": then, "buy": buy}


## Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy).
func _build_templates(v: VBoxContainer) -> void:
	_tpl = Profile.node_template
	var title := UiTheme.label("", 15, UiTheme.TEXT_DIM, "body_heavy")
	v.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	v.add_child(row)
	var slots: Array[Button] = []
	for i in Profile.TEMPLATE_SLOTS:
		var b := Button.new()
		b.text = str(i + 1)
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			_tpl = i
			Profile.node_template = i
			SaveManager.request_save()
			_refresh_templates())
		row.add_child(b)
		slots.append(b)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 8)
	v.add_child(acts)
	var save := Button.new()
	save.text = tr("ui.nodes.template_save")
	save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save.custom_minimum_size = Vector2(0, 40)
	save.add_theme_font_size_override("font_size", 15)
	save.pressed.connect(func() -> void:
		Profile.save_template(_tpl)
		_refresh_templates())
	acts.add_child(save)
	var load := Button.new()
	load.text = tr("ui.nodes.template_load")
	load.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load.custom_minimum_size = Vector2(0, 40)
	load.add_theme_font_size_override("font_size", 15)
	load.pressed.connect(func() -> void: Profile.apply_template(_tpl))
	acts.add_child(load)
	var auto := UiTheme.label("", 12, UiTheme.TEXT_DIM, "body_heavy")
	auto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(auto)
	_tpl_ui = {"title": title, "slots": slots, "load": load, "auto": auto}
	_refresh_templates()


## Highlights the selected template slot; Load works only on a saved slot.
func _refresh_templates() -> void:
	(_tpl_ui["title"] as Label).text = tr("ui.nodes.template").format({"n": _tpl + 1})
	var slots: Array[Button] = _tpl_ui["slots"]
	for i in slots.size():
		slots[i].button_pressed = i == _tpl
		slots[i].modulate = Color.WHITE if Profile.templates[i] is Dictionary else Color(1, 1, 1, 0.55)
	(_tpl_ui["load"] as Button).disabled = not Profile.templates[_tpl] is Dictionary
	var auto: Label = _tpl_ui["auto"]
	auto.visible = Profile.has_rb("rb_auto_node")
	auto.text = tr("ui.nodes.template_auto").format({"n": _tpl + 1})


## Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}.
func _cost_row(parent: Node) -> Dictionary:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var h := HBoxContainer.new()
	pc.add_child(h)
	var a := UiTheme.label("", 15, UiTheme.TEXT, "body_heavy")
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	var b := UiTheme.label("", 15, UiTheme.TEXT_DIM, "body_heavy")
	h.add_child(b)
	return {"panel": pc, "a": a, "b": b}


## One legend entry: outlined square swatch and label.
func _legend(parent: Node, key: String, fill: Color, border: Color, width: int) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	parent.add_child(h)
	var sw := Panel.new()
	sw.custom_minimum_size = Vector2(16, 16)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw.add_theme_stylebox_override("panel", UiTheme.box(fill, 5, border, width))
	h.add_child(sw)
	h.add_child(UiTheme.label(tr(key), 14, UiTheme.TEXT_DIM))


## Fills the detail panel for the selected node.
func _update_detail() -> void:
	var id := _selected
	var n: Dictionary = GameData.node_by_id[id]
	var br: Array = BRANCH.get(str(n["branch"]), [Color.WHITE, "star"])
	var sealed := _sealed(id)
	var lv := Profile.node_level(id)
	var mx := int(n["max_lv"])
	var mc: bool = n["currency"] == "mc"
	var cur := tr("ui.currency.mutatecoin") if mc else tr("ui.currency.nodecoin")
	(_d["tile"] as Panel).add_theme_stylebox_override("panel", UiTheme.box(Color("#1F2B4A"), 16, br[0], 2))
	var ic: UiIcon = _d["icon"]
	ic.kind = "lock" if sealed else str(br[1])
	ic.color = br[0]
	ic.texture = null if sealed else Visuals.icon(str(n.get("icon", "")))
	ic.queue_redraw()
	(_d["branch"] as Label).text = tr("ui.nodes.branch.%s" % str(n["branch"]))
	(_d["branch"] as Label).add_theme_color_override("font_color", br[0])
	(_d["name"] as Label).text = tr("ui.nodes.sealed") if sealed else tr("node.%s.name" % id)
	(_d["lvl"].get_node("Text") as Label).text = tr("ui.nodes.level").format({"level": lv, "max": mx})
	(_d["desc"] as Label).text = "" if sealed else tr("node.%s.desc" % id)
	var next: Dictionary = _d["next"]
	var then: Dictionary = _d["then"]
	var buy: Button = _d["buy"]
	(then["panel"] as Control).visible = false
	if lv >= mx:
		(next["a"] as Label).text = tr("ui.nodes.maxed")
		(next["b"] as Label).text = ""
		buy.visible = false
		return
	buy.visible = true
	if not Profile.node_parent_ok(id):
		(next["a"] as Label).text = _parent_text(id)
		(next["b"] as Label).text = ""
		buy.text = tr("ui.nodes.sealed") if sealed else tr("ui.nodes.legend_locked")
		buy.disabled = true
		return
	var block := _block_text(id)
	if sealed or block != "":
		(next["a"] as Label).text = block if block != "" else tr("ui.nodes.sealed")
		(next["b"] as Label).text = ""
		buy.text = tr("ui.nodes.sealed") if sealed else tr("ui.nodes.legend_locked")
		buy.disabled = true
		return
	var cost := Profile.node_next_cost(id)
	var can := Profile.can_buy_node(id)
	(next["a"] as Label).text = tr("ui.nodes.next").format({"level": lv + 1})
	(next["b"] as Label).text = tr("ui.nodes.cost").format({"cost": "%s %s" % [NumberFormat.fmt(cost), cur]})
	(next["b"] as Label).add_theme_color_override("font_color", (UiTheme.MUTATECOIN if mc else BUY) if can else SHORT)
	var costs: Array = n["costs"]
	if lv + 1 < mx and lv + 1 < costs.size():
		(then["panel"] as Control).visible = true
		(then["a"] as Label).text = tr("ui.nodes.then").format({"level": lv + 2})
		(then["b"] as Label).text = tr("ui.nodes.cost").format({"cost": "%s %s" % [NumberFormat.fmt(float(costs[lv + 1])), cur]})
	buy.text = tr("ui.nodes.buy").format({"cost": NumberFormat.fmt(cost)})
	buy.disabled = not can


## Selects a node on click (ignored after a drag).
func _on_tile(id: String) -> void:
	if _drag_moved > 6.0:
		return
	_selected = id
	_refresh()


## A double click on a node tile buys one level of it (the same purchase as the Buy button; ignored after a drag).
func _on_tile_input(id: String, event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or not mb.double_click or mb.button_index != MOUSE_BUTTON_LEFT or _drag_moved > 6.0:
		return
	_selected = id
	if not _buy(id):
		_refresh()


## Buys a level of Node id with its sound (a soft "no" when it cannot be bought); true when bought.
func _buy(id: String) -> bool:
	var ok := Profile.buy_node(id)
	Audio.play(&"node_buy" if ok else &"deny")
	return ok


## First node the player can buy now (default selection), else the Root.
func _first_affordable() -> String:
	for n: Dictionary in GameData.nodes:
		if Profile.can_buy_node(str(n["id"])):
			return str(n["id"])
	return "awakening"


## Zoom with the wheel around the cursor; a click on a rim arrow pans to the Node it points to.
func _view_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		for m in _edge_marks():   # a click on a rim arrow pans to the nearest Node it points to
			if (m["at"] as Vector2).distance_to(mb.position) <= 20.0:
				_focus_node(str(m["id"]))
				accept_event()
				return
	if mb != null:
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			var f := 1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1
			var nz := clampf(_zoom * f, 0.35, 1.4)
			_world.position = mb.position - (mb.position - _world.position) * (nz / _zoom)
			_zoom = nz
			_world.scale = Vector2(_zoom, _zoom)


## Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. The tree follows the cursor:
## the step is the change of the cursor position (not the event's relative motion, which some input sources report
## with the opposite sign).
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_drag = VIEW_RECT.has_point(mb.position) and not _confirm.visible
			_drag_moved = 0.0
			_drag_last = mb.position
		else:
			_drag = false
		return
	var mm := event as InputEventMouseMotion
	if mm != null and _drag:
		var step := mm.position - _drag_last
		_drag_last = mm.position
		_world.position += step
		_drag_moved += step.length()


## Refreshes the coin pills and pulses the glow of the tiles that can be bought.
func _process(_delta: float) -> void:
	var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU * PULSE_HZ)
	for p in _pulse:
		(p["box"] as StyleBoxFlat).shadow_size = roundi(5.0 + 9.0 * k)
		(p["mark"] as Control).scale = Vector2.ONE * (1.0 + 0.14 * k)
	_edge.queue_redraw()
	_nc.text = "%s %s" % [NumberFormat.fmt(Profile.nodecoin), tr("ui.currency.nodecoin")]
	_mc.text = "%d %s" % [Profile.mutatecoin, tr("ui.currency.mutatecoin")]
