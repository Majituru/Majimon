## Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth /
## Later); after it (or when opened from the Node Tree) it shows the cycle and Continue. The right side is the Rebirth
## Tree: 16 RC nodes in three paths, then Crown of Eternity and Eternal Power; RC is spent here.
extends Control

## Back to the Node Tree (Later, Continue or Back).
signal finished

## Pink accents of the reference.
const PINK := Color("#FF7AA2")
const PINK_TEXT := Color("#FFC9DA")
## Rebirth Tree panel rectangle and tile sizes.
const TREE_RECT := Rect2(784, 48, 440, 624)
const ROOT_TILE := 72.0
const TILE := 50.0
## Column centre x (inside the tree panel) of each path, and tile row y.
const PATH_X := {"automation": 80.0, "economy": 220.0, "power": 360.0}
const ROW_Y := [104.0, 206.0, 286.0, 362.0, 436.0]
## Placeholder glyph per path.
const PATH_ICON := {"root": "fusion", "automation": "bolt", "economy": "mutatecoin", "power": "star"}

var _offer := false                  # Rebirth rights wait (Act 1 gate boss, or Act 2 step bosses)
var _done := false                   # Rebirth was made on this screen
var _left: Control
var _tree: Control
var _links: Control
var _tiles: Dictionary = {}          # rb id -> {button, icon, badge}
var _pos: Dictionary = {}            # rb id -> tile centre inside the tree panel
var _selected := ""
var _sub: Label
var _d: Dictionary = {}              # detail widgets


## Builds both halves.
func _ready() -> void:
	_offer = Profile.rebirth_ready()
	add_child(_backdrop())
	_left = Control.new()
	_left.position = Vector2(56, 48)
	_left.size = Vector2(TREE_RECT.position.x - 28 - 56, 624)
	add_child(_left)
	_build_tree()
	_build_left()
	EventBus.rb_bought.connect(func(_id: String) -> void: _refresh())
	_selected = "rb_elemental_fusion"
	_refresh()


## Purple radial backdrop of the reference.
func _backdrop() -> TextureRect:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color("#3A2550"), Color("#1A1A36"), UiTheme.BG_DEEP])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.3, 0.3)
	gt.fill_to = Vector2(1.1, 1.1)
	gt.width = 256
	gt.height = 144
	var t := TextureRect.new()
	t.texture = gt
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


# --- left card ----------------------------------------------------------------------------------------------------

## The left card for the current mode (offer, done, or a look from the Node Tree).
func _build_left() -> void:
	for ch in _left.get_children():
		ch.queue_free()
	var card := Panel.new()
	card.size = _left.size
	var cs := UiTheme.box(Color("#262447"), 28, Color(1, 1, 1, 0.10), 1)
	cs.shadow_color = Color(0, 0, 0, 0.45)
	cs.shadow_size = 16
	cs.shadow_offset = Vector2(0, 8)
	card.add_theme_stylebox_override("panel", cs)
	_left.add_child(card)
	var v := VBoxContainer.new()
	v.position = Vector2(34, 32)
	v.size = Vector2(card.size.x - 68, card.size.y - 64)
	v.add_theme_constant_override("separation", 18)
	card.add_child(v)
	var top := ""
	var rights := Profile.rebirth_rights()
	if _offer and Profile.rebirths == 0:
		top = tr("ui.rebirth.gate_defeated").format({"floor": Formulas.gate_floor(0)})
	elif _offer:
		top = tr("ui.rebirth.rights").format({"count": rights})
	elif _done:
		top = tr("ui.rebirth.done").format({"count": Profile.rebirths})
	else:
		top = tr("ui.rebirth.current").format({"count": Profile.rebirths})
	v.add_child(UiTheme.label(top, 15, Color("#FFB3CB"), "body_heavy"))
	v.add_child(UiTheme.title_label(tr("ui.rebirth.title"), 64))
	var r := Profile.rebirths + (rights if _offer else 0)
	var mults := tr("ui.rebirth.multipliers").format({
		"mc": NumberFormat.fmt(pow(float(GameData.P["rebirth_moncoin_mult"]), r)),
		"nc": NumberFormat.fmt(pow(float(GameData.P["rebirth_nodecoin_mult"]), r))})
	var big := tr("ui.rebirth.gain").format({"rc": rights * int(GameData.P["rebirth_rc_per_rebirth"])}) if _offer \
		else tr("ui.rebirth.balance").format({"rc": Profile.rebirthcoin})
	v.add_child(_gain_box(big, mults))
	if not _offer:
		var gate := Formulas.gate_floor(Profile.rebirths)
		var note := tr("ui.rebirth.spend_hint")
		if gate < int(GameData.P["act2_last_floor"]) and not Profile.crown:
			note += "  " + tr("ui.rebirth.next_gate").format({"floor": gate})
		var nl := UiTheme.label(note, 15, UiTheme.TEXT_DIM, "body_heavy")
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(nl)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	v.add_child(grid)
	grid.add_child(_info_box("ui.rebirth.resets", "ui.rebirth.resets_list", UiTheme.HP, Color("#FFB3BC")))
	grid.add_child(_info_box("ui.rebirth.keeps", "ui.rebirth.keeps_list", UiTheme.READY, Color("#A6F0BF")))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	if _offer:
		var go := _button(row, "ui.rebirth.confirm", true)
		go.pressed.connect(_on_rebirth)
		var later := _button(row, "ui.rebirth.later", false)
		later.pressed.connect(func() -> void: finished.emit())
		go.grab_focus.call_deferred()
	else:
		var cont := _button(row, "ui.rebirth.continue" if _done else "ui.common.back", false)
		UiTheme.make_gold(cont, 18)
		cont.pressed.connect(func() -> void: finished.emit())


## Pink box with the Rebirth Coin icon, a big line and the coin multipliers.
func _gain_box(big: String, small: String) -> Control:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(Color("#4C2847"), 20, PINK, 3)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	pc.add_child(h)
	var ic := UiIcon.make("rebirthcoin", PINK, 48)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(UiTheme.label(big, 28, UiTheme.TEXT, "title"))
	v.add_child(UiTheme.label(small, 15, PINK_TEXT, "body_heavy"))
	return pc


## Tinted Resets / Keeps box.
func _info_box(title_key: String, body_key: String, col: Color, title_col: Color) -> Control:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2((_left.size.x - 68 - 12) * 0.5, 0)
	var sb := UiTheme.box(Color(col, 0.10), 18, Color(col, 0.35), 1)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	v.add_child(UiTheme.label(tr(title_key), 16, title_col, "button"))
	var b := UiTheme.label(tr(body_key), 15, UiTheme.TEXT, "body_heavy")
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(b)
	return pc


## A big bottom button: pink (Rebirth) or plain.
func _button(parent: Control, key: String, pink: bool) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.custom_minimum_size = Vector2(0, 60)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 24)
	if pink:
		_style_pink(b, 18)
	parent.add_child(b)
	return b


## Pink button style (Rebirth, RC buys).
func _style_pink(b: Button, radius: int) -> void:
	var n := UiTheme.box(Color("#F0648F"), radius)
	n.border_width_bottom = 5
	n.border_color = Color("#B23A62")
	var hv := UiTheme.box(Color("#FF9DBA"), radius)
	hv.border_width_bottom = 5
	hv.border_color = Color("#B23A62")
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", n)
	b.add_theme_stylebox_override("disabled", UiTheme.box(Color("#3A2A48"), radius, Color(1, 1, 1, 0.06), 1))
	for st: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, Color("#3A0C1E"))
	b.add_theme_color_override("font_disabled_color", Color("#8D7A9A"))


## Rebirth: profile resets and +RC (Profile.do_rebirth); the card turns to Continue and the tree to spending.
func _on_rebirth() -> void:
	Profile.do_rebirth()
	_offer = false
	_done = true
	_build_left()
	_refresh()


# --- Rebirth Tree -------------------------------------------------------------------------------------------------

## Tree panel: title, path labels, connector layer, tiles laid out from the parent links, and the detail box.
func _build_tree() -> void:
	_tree = Panel.new()
	_tree.position = TREE_RECT.position
	_tree.size = TREE_RECT.size
	_tree.add_theme_stylebox_override("panel", UiTheme.box(Color(14 / 255.0, 14 / 255.0, 32 / 255.0, 0.55), 28,
		Color(1, 1, 1, 0.08), 1))
	add_child(_tree)
	_tree.add_child(UiTheme.label(tr("ui.nodes.rebirth_tree"), 20, UiTheme.TEXT, "button"))
	(_tree.get_child(0) as Label).position = Vector2(26, 22)
	_sub = UiTheme.label("", 14, UiTheme.TEXT_DIM, "body_heavy")
	_sub.position = Vector2(26, 48)
	_tree.add_child(_sub)
	_layout()
	_links = Control.new()
	_links.size = _tree.size
	_links.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_links.draw.connect(_draw_links)
	_tree.add_child(_links)
	for path: String in PATH_X:
		var pl := UiTheme.label(tr("ui.rebirth.path." + path), 12, Color("#8D9ABA"), "body_heavy")
		pl.position = Vector2(float(PATH_X[path]) - 70.0, ROW_Y[3] + 30.0)   # under each path's column
		pl.size = Vector2(140, 16)
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tree.add_child(pl)
	for n: Dictionary in GameData.rebirth_nodes:
		_make_tile(n)
	_build_detail()


## Tile centres: Root on top; each path's first node in its column, its children left/right below, their children
## under them; Crown of Eternity and Eternal Power on the last row.
func _layout() -> void:
	var kids := {}
	for n: Dictionary in GameData.rebirth_nodes:
		var p: Variant = n["parent"]
		if p != null:
			if not kids.has(p):
				kids[p] = []
			kids[p].append(str(n["id"]))
	for n: Dictionary in GameData.rebirth_nodes:
		var id := str(n["id"])
		var path := str(n["path"])
		if path == "root":
			_pos[id] = Vector2(TREE_RECT.size.x * 0.5, ROW_Y[0])
			for first: String in kids.get(id, []):
				var fp := str(GameData.rb_by_id[first]["path"])
				var cx := float(PATH_X[fp])
				_pos[first] = Vector2(cx, ROW_Y[1])
				var second: Array = kids.get(first, [])
				for i in second.size():
					var sx := cx + (-34.0 if i == 0 else 34.0)
					_pos[second[i]] = Vector2(sx, ROW_Y[2])
					for third: String in kids.get(second[i], []):
						_pos[third] = Vector2(sx, ROW_Y[3])
		elif path == "hidden" and n["parent"] == null:
			_pos[id] = Vector2(TREE_RECT.size.x * 0.5 - 40.0, ROW_Y[4])
			for k: String in kids.get(id, []):
				_pos[k] = Vector2(TREE_RECT.size.x * 0.5 + 40.0, ROW_Y[4])


## One RC node tile: icon by path, cost badge while not owned.
func _make_tile(n: Dictionary) -> void:
	var id := str(n["id"])
	var sz := ROOT_TILE if str(n["path"]) == "root" else TILE
	var b := Button.new()
	b.size = Vector2(sz, sz)
	b.position = (_pos[id] as Vector2) - b.size * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tr("rb.%s.name" % id)
	b.pressed.connect(func() -> void:
		_selected = id
		_refresh())
	_tree.add_child(b)
	var kind: String = PATH_ICON.get(str(n["path"]), "star")
	if id == "rb_crown_of_eternity":
		kind = "flag"
	var ic := UiIcon.make(kind, Color.WHITE, sz * 0.46)
	ic.position = (b.size - ic.size) * 0.5
	b.add_child(ic)
	var badge := UiTheme.pill("", PINK, 12, false)
	var bs := badge.get_theme_stylebox("panel") as StyleBoxFlat
	bs.bg_color = Color("#160E24")
	bs.border_color = PINK
	bs.set_border_width_all(2)
	bs.content_margin_left = 7
	bs.content_margin_right = 7
	bs.content_margin_top = 1
	bs.content_margin_bottom = 1
	badge.position = Vector2(sz - 22, -10)
	b.add_child(badge)
	_tiles[id] = {"button": b, "icon": ic, "badge": badge}


## Elbow connectors from each parent down to its children.
func _draw_links() -> void:
	var col := Color("#4A3A6E")
	for n: Dictionary in GameData.rebirth_nodes:
		if n["parent"] == null or not _pos.has(n["parent"]):
			continue
		var a: Vector2 = _pos[n["parent"]]
		var b: Vector2 = _pos[str(n["id"])]
		var lit := Profile.has_rb(str(n["id"])) or (str(n["id"]) == "rb_eternal_power" and Profile.eternal_power > 0)
		var c := PINK if lit else col
		if is_equal_approx(a.y, b.y):
			_links.draw_line(a, b, c, 4.0)
			continue
		var mid := (a.y + b.y) * 0.5
		_links.draw_polyline(PackedVector2Array([a, Vector2(a.x, mid), Vector2(b.x, mid), b]), c, 4.0)


## Detail box at the bottom: name, effect, state and the Buy button.
func _build_detail() -> void:
	var box := Panel.new()
	box.position = Vector2(18, ROW_Y[4] + 36)
	box.size = Vector2(TREE_RECT.size.x - 36, TREE_RECT.size.y - box.position.y - 18)
	box.add_theme_stylebox_override("panel", UiTheme.box(Color("#1E1A3A"), 18, Color(1, 1, 1, 0.08), 1))
	_tree.add_child(box)
	_d["name"] = UiTheme.label("", 16, UiTheme.TEXT, "button")
	_d["name"].position = Vector2(14, 8)
	box.add_child(_d["name"])
	_d["desc"] = UiTheme.label("", 11, Color("#C9D4F0"), "body_heavy")
	_d["desc"].position = Vector2(14, 30)
	_d["desc"].size = Vector2(box.size.x - 28, 60)
	_d["desc"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_d["desc"])
	_d["state"] = UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	_d["state"].position = Vector2(14, box.size.y - 30)
	_d["state"].size = Vector2(box.size.x - 160, 20)
	_d["state"].clip_text = true
	box.add_child(_d["state"])
	var buy := Button.new()
	buy.position = Vector2(box.size.x - 140, box.size.y - 44)
	buy.size = Vector2(126, 36)
	buy.focus_mode = Control.FOCUS_NONE
	buy.add_theme_font_size_override("font_size", 15)
	_style_pink(buy, 12)
	buy.pressed.connect(func() -> void: Profile.buy_rb(_selected))
	box.add_child(buy)
	_d["buy"] = buy


## Tile looks, subtitle, connectors and the detail box.
func _refresh() -> void:
	var first := not Profile.has_rb("rb_elemental_fusion")
	_sub.text = tr("ui.rebirth.first_required") if first and Profile.rebirthcoin > 0 \
		else tr("ui.rebirth.balance").format({"rc": Profile.rebirthcoin})
	for id: String in _tiles:
		var t: Dictionary = _tiles[id]
		var n: Dictionary = GameData.rb_by_id[id]
		var owned := Profile.has_rb(id) or (bool(n["repeatable"]) and Profile.eternal_power > 0)
		var can := Profile.can_buy_rb(id)
		var b: Button = t["button"]
		var r := 28 if str(n["path"]) == "root" else 16
		var sb: StyleBoxFlat
		if owned:
			sb = UiTheme.box(Color("#9A4570"), r, PINK, 3)
		elif can:
			sb = UiTheme.box(Color("#2A2250"), r, Color(PINK, 0.85), 2)
		else:
			sb = UiTheme.box(Color(30 / 255.0, 26 / 255.0, 58 / 255.0, 0.9), r, Color(1, 1, 1, 0.2), 2)
		if id == _selected:
			sb.shadow_color = Color(PINK, 0.35)
			sb.shadow_size = 6
		for st: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, sb)
		(t["icon"] as UiIcon).color = Color.WHITE if owned or can else UiTheme.TEXT_DIM
		(t["icon"] as UiIcon).queue_redraw()
		var badge: PanelContainer = t["badge"]
		var cost := int(n["cost"])
		badge.visible = n["special_cost"] == null and (not owned or bool(n["repeatable"]))
		(badge.get_child(0) as Label).text = "RC %d" % cost if not bool(n["repeatable"]) or Profile.eternal_power == 0 \
			else "%d" % Profile.eternal_power
	_links.queue_redraw()
	_update_detail()


## Name, effect, state line and Buy for the selected node.
func _update_detail() -> void:
	var id := _selected
	var n: Dictionary = GameData.rb_by_id[id]
	(_d["name"] as Label).text = tr("ui.endless.eternal_power").format({"level": Profile.eternal_power}) \
		if bool(n["repeatable"]) and Profile.eternal_power > 0 else tr("rb.%s.name" % id)
	(_d["desc"] as Label).text = tr("rb.%s.desc" % id)
	var buy: Button = _d["buy"]
	var state: Label = _d["state"]
	var owned := Profile.has_rb(id) and not bool(n["repeatable"])
	buy.visible = not owned and n["special_cost"] == null
	buy.text = tr("ui.rebirth.buy").format({"cost": int(n["cost"])})
	buy.disabled = not Profile.can_buy_rb(id)
	if owned:
		state.text = tr("ui.rebirth.owned")
		state.add_theme_color_override("font_color", PINK)
	elif n["special_cost"] != null:
		state.text = tr("ui.rebirth.needs_relic")
		state.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	elif bool(n["repeatable"]) and not Profile.rc_tree_complete():
		state.text = tr("ui.rebirth.needs_tree")
		state.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	elif n["parent"] != null and not Profile.has_rb(str(n["parent"])):
		state.text = tr("ui.nodes.locked").format({"node": tr("rb.%s.name" % n["parent"])})
		state.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
	else:
		state.text = tr("ui.rebirth.balance").format({"rc": Profile.rebirthcoin})
		state.add_theme_color_override("font_color", PINK_TEXT)
