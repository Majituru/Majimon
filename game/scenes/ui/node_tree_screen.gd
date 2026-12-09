## Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Revive.
extends Control

## Player chose Revive.
signal revive_pressed
## Player opened the Rebirth screen (offer or Rebirth Tree; Act 2).
signal rebirth_pressed
## Player opened the Eternal Ascension screen (Endless).
signal ascension_pressed

## Grid cell size in pixels at zoom 1.
const CELL := 150.0
## Node tile size at zoom 1.
const TILE := 76.0
## Tree canvas rect on screen.
const VIEW_RECT := Rect2(24, 84, 884, 612)
## Branch colour and placeholder icon.
const BRANCH := {
	"root": [Color("#F2C94C"), "person"], "naji": [Color("#D6DCE8"), "person"], "health": [Color("#FF5C6C"), "heart"],
	"attack": [Color("#FF9F43"), "cursor"], "utility": [Color("#7EE0C3"), "chevrons"], "chance": [Color("#4FC3F7"), "star"],
	"stamina": [Color("#B9F27C"), "bolt"],
}
## Tile border colours by state (legend).
const OWNED := Color("#F2C94C")
const AFFORDABLE := Color("#4FC3F7")
const LOCKED := Color(1, 1, 1, 0.28)

var _zoom := 0.8
var _drag := false
var _drag_moved := 0.0
var _selected := "awakening"
var _view: Control
var _world: Control
var _tiles: Dictionary = {}         # id -> {button, icon, badge, name, req}
var _nc: Label
var _mc: Label
var _confirm: ConfirmationDialog
var _d: Dictionary = {}             # detail panel widgets
var _tpl := 0                       # selected Node Template slot (GDD 6.1; Auto-Node Architect buys it)
var _tpl_ui: Dictionary = {}        # template widgets: title, slots, load
var _tip: HintBubble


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
	_world.position = VIEW_RECT.size * 0.5
	_world.scale = Vector2(_zoom, _zoom)
	_selected = _first_affordable()
	_refresh()


## Title, coin pills, Respec and Revive.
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
	var revive := Button.new()
	revive.text = tr("ui.menu.revive")
	revive.custom_minimum_size = Vector2(150, 46)
	revive.add_theme_font_size_override("font_size", 20)
	UiTheme.make_gold(revive)
	revive.pressed.connect(func() -> void: revive_pressed.emit())
	bar.add_child(revive)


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
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: _on_tile(id))
	b.gui_input.connect(func(ev: InputEvent) -> void: _on_tile_input(id, ev))
	_world.add_child(b)
	var br: Array = BRANCH.get(str(n["branch"]), [Color.WHITE, "star"])
	var ic := UiIcon.make(str(br[1]), br[0], 32)
	ic.position = (b.size - ic.size) * 0.5
	b.add_child(ic)
	var badge := UiTheme.pill("", UiTheme.TEXT, 12, false)
	badge.position = Vector2(TILE - 30, -12)
	b.add_child(badge)
	var name := UiTheme.label(tr("node.%s.name" % id), 14, UiTheme.TEXT, "button")
	name.position = Vector2(TILE * 0.5 - 80, TILE + 6)
	name.size = Vector2(160, 20)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(name)
	var req := UiTheme.label("", 12, UiTheme.TEXT_DIM)
	req.position = Vector2(TILE * 0.5 - 90, TILE + 24)
	req.size = Vector2(180, 18)
	req.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(req)
	_tiles[id] = {"button": b, "icon": ic, "badge": badge, "name": name, "req": req, "center": center}


## Tile state: "owned", "affordable", "open", "locked" or "hidden".
func _state(id: String) -> String:
	var n: Dictionary = GameData.node_by_id[id]
	if Profile.node_level(id) > 0:
		return "owned"
	if Profile.node_parent_ok(id):
		return "affordable" if Profile.can_buy_node(id) else "open"
	if n["parent"] != null and Profile.node_parent_ok(str(n["parent"])):
		return "locked"
	return "hidden"


## True for a node sealed until the first Rebirth (no Act 1 spoilers).
func _sealed(id: String) -> bool:
	return bool(GameData.node_by_id[id].get("sealed_until_rebirth", false)) and Profile.rebirths == 0


## Restyles every tile and the detail panel.
func _refresh() -> void:
	for id: String in _tiles:
		var t: Dictionary = _tiles[id]
		var n: Dictionary = GameData.node_by_id[id]
		var st := _state(id)
		var b: Button = t["button"]
		b.visible = st != "hidden"
		var mc: bool = n["currency"] == "mc"
		var lv := Profile.node_level(id)
		var border := Color(1, 1, 1, 0.12)
		var fill := Color("#26365A")
		var bw := 2
		match st:
			"owned":
				border = OWNED
				bw = 3
				if id == "awakening":
					fill = UiTheme.TILE_ACTIVE
			"affordable":
				border = UiTheme.MUTATECOIN if mc else AFFORDABLE
				bw = 3
			"open":
				border = Color(UiTheme.MUTATECOIN, 0.6) if mc else Color(1, 1, 1, 0.16)
			"locked":
				fill = Color("#1A2440", 0.6)
				border = LOCKED
		var sb := UiTheme.box(fill, 18, border, bw)
		if id == _selected:
			sb.shadow_color = Color(border, 0.45)
			sb.shadow_size = 12
		elif st == "affordable":
			sb.shadow_color = Color(border, 0.25)
			sb.shadow_size = 8
		for k: String in ["normal", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(k, sb)
		var hv := sb.duplicate() as StyleBoxFlat
		hv.bg_color = fill.lightened(0.12)
		b.add_theme_stylebox_override("hover", hv)
		var ic: UiIcon = t["icon"]
		var locked := st == "locked" or _sealed(id)
		ic.kind = "lock" if locked else str(BRANCH.get(str(n["branch"]), [Color.WHITE, "star"])[1])
		ic.color = UiTheme.TEXT_DIM if locked else BRANCH.get(str(n["branch"]), [Color.WHITE])[0]
		ic.queue_redraw()
		var badge: PanelContainer = t["badge"]
		badge.visible = not locked
		(badge.get_node("Text") as Label).text = "%d/%d" % [lv, int(n["max_lv"])]
		var bcol := OWNED if lv > 0 else (UiTheme.MUTATECOIN if mc else UiTheme.TEXT_DIM)
		badge.add_theme_stylebox_override("panel", _badge_box(bcol))
		(badge.get_node("Text") as Label).add_theme_color_override("font_color", bcol.lightened(0.2))
		var name: Label = t["name"]
		name.text = tr("ui.nodes.sealed") if _sealed(id) else tr("node.%s.name" % id)
		name.add_theme_color_override("font_color", UiTheme.TEXT_DIM if locked else UiTheme.TEXT)
		var req: Label = t["req"]
		req.visible = st == "locked"
		if st == "locked":
			req.text = tr("ui.nodes.locked").format({"node": tr("node.%s.name" % str(n["parent"]))})
	_world.queue_redraw()
	_update_detail()


## Badge style: dark pill with a coloured border.
func _badge_box(col: Color) -> StyleBoxFlat:
	var sb := UiTheme.box(Color("#121A31"), 999, col, 2)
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
		var st := _state(id)
		if st == "hidden":
			continue
		var a: Vector2 = _tiles[str(n["parent"])]["center"]
		var b: Vector2 = _tiles[id]["center"]
		if st == "locked":
			_world.draw_dashed_line(a, b, Color(1, 1, 1, 0.18), 3.0, 8.0)
		elif st == "owned":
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
	tile.custom_minimum_size = Vector2(64, 64)
	head.add_child(tile)
	var ic := UiIcon.make("star", Color.WHITE, 30)
	ic.position = Vector2(17, 17)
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
	buy.pressed.connect(func() -> void: Profile.buy_node(_selected))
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
	_legend(legend, "ui.nodes.legend_owned", OWNED, false)
	_legend(legend, "ui.nodes.legend_affordable", AFFORDABLE, false)
	_legend(legend, "ui.currency.mutatecoin", UiTheme.MUTATECOIN, false)
	_legend(legend, "ui.nodes.legend_locked", LOCKED, true)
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
func _legend(parent: Node, key: String, col: Color, dashed: bool) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	parent.add_child(h)
	var sw := Panel.new()
	sw.custom_minimum_size = Vector2(16, 16)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw.add_theme_stylebox_override("panel", UiTheme.box(Color(0, 0, 0, 0), 4, col, 1 if dashed else 2))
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
		(next["a"] as Label).text = tr("ui.nodes.locked").format({"node": tr("node.%s.name" % str(n["parent"]))})
		(next["b"] as Label).text = ""
		buy.text = tr("ui.nodes.sealed") if sealed else tr("ui.nodes.legend_locked")
		buy.disabled = true
		return
	var cost := Profile.node_next_cost(id)
	var can := Profile.can_buy_node(id)
	(next["a"] as Label).text = tr("ui.nodes.next").format({"level": lv + 1})
	(next["b"] as Label).text = tr("ui.nodes.cost").format({"cost": "%s %s" % [NumberFormat.fmt(cost), cur]})
	(next["b"] as Label).add_theme_color_override("font_color", AFFORDABLE if can else UiTheme.TEXT_DIM)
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
	if not Profile.buy_node(id):
		_refresh()


## First node the player can buy now (default selection), else the Root.
func _first_affordable() -> String:
	for n: Dictionary in GameData.nodes:
		if Profile.can_buy_node(str(n["id"])):
			return str(n["id"])
	return "awakening"


## Zoom with the wheel around the cursor.
func _view_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null:
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			var f := 1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1
			var nz := clampf(_zoom * f, 0.35, 1.4)
			_world.position = mb.position - (mb.position - _world.position) * (nz / _zoom)
			_zoom = nz
			_world.scale = Vector2(_zoom, _zoom)


## Left-drag pans the tree; tracked globally so presses on node tiles still start a pan.
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_drag = VIEW_RECT.has_point(mb.position) and not _confirm.visible
			_drag_moved = 0.0
		else:
			_drag = false
		return
	var mm := event as InputEventMouseMotion
	if mm != null and _drag:
		_world.position += mm.relative
		_drag_moved += mm.relative.length()


## Refreshes the coin pills.
func _process(_delta: float) -> void:
	_nc.text = "%s %s" % [NumberFormat.fmt(Profile.nodecoin), tr("ui.currency.nodecoin")]
	_mc.text = "%d %s" % [Profile.mutatecoin, tr("ui.currency.mutatecoin")]
