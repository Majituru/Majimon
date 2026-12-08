## Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the
## 3-slot table, Collection (28 recipes, "?" until discovered, click = favourite), Favorites (one-click fuse,
## Auto-Fusion Favorite switch), and under them Fusion Reserve and Excluded Classes.
extends Control

## Sub-tab label keys.
const SUBTABS := ["ui.fusion.table", "ui.fusion.collection", "ui.fusion.favorites"]
## Excluded Classes chips shown before the "+N" chip.
const CHIPS_SHOWN := 3
## Height of the Reserve / Excluded box at the bottom.
const RULES_H := 96.0

var _sub := 0
var _sub_buttons: Array[Button] = []
var _pages: Array[Control] = []
var _slots: Array[String] = ["", ""]     # elements put on the table (NovajiMon is implied)
var _inv_grid: GridContainer
var _inv_sig := ""
var _inv: Dictionary = {}                # class id -> {tile, badge}
var _slot_tiles: Array[Control] = []
var _result_icon: Control
var _result_name: Label
var _result_sub: Label
var _result_prompt: Label
var _card: Panel
var _fee: Label
var _status: Label
var _fuse: Button
var _coll_head: Label
var _coll_tiles: Dictionary = {}         # recipe id -> {tile, name, stars}
var _fav_box: VBoxContainer
var _fav_sig := ""
var _fav_rows: Dictionary = {}           # recipe id -> {status, fuse}
var _fav_empty: Label
var _auto_btn: Button
var _auto_knob: Control
var _auto_lock: UiIcon
var _reserve: HSlider
var _reserve_val: Label
var _chips: HBoxContainer
var _chip_sig := ""
var _more: PopupPanel


## Builds the sub-tabs, the three pages and the rules box (size is set by the panel before it enters the tree).
func _ready() -> void:
	_build_subtabs()
	var page_h := size.y - 48.0 - RULES_H - 8.0
	for i in SUBTABS.size():
		var pg := Control.new()
		pg.position = Vector2(0, 48)
		pg.size = Vector2(size.x, page_h)
		add_child(pg)
		_pages.append(pg)
	_build_table(_pages[0])
	_build_collection(_pages[1])
	_build_favorites(_pages[2])
	_build_rules()
	_select(0)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--fusion-pick="):  # developer: put two elements on the table (screenshots)
			var ab := a.trim_prefix("--fusion-pick=").split("+")
			_slots = [ab[0], ab[1]]
		if a.begins_with("--fusion-sub="):  # developer: open a sub-tab (0 Table, 1 Collection, 2 Favorites)
			_select(int(a.get_slice("=", 1)))


## Segmented Fusion Table / Collection / Favorites switch.
func _build_subtabs() -> void:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 14)
	for side: String in ["left", "right", "top", "bottom"]:
		sb.set("content_margin_" + side, 4)
	pc.add_theme_stylebox_override("panel", sb)
	pc.size = Vector2(size.x, 40)
	add_child(pc)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	pc.add_child(h)
	for i in SUBTABS.size():
		var b := Button.new()
		b.text = tr(SUBTABS[i])
		b.custom_minimum_size = Vector2(0, 32)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(func() -> void: _select(i))
		h.add_child(b)
		_sub_buttons.append(b)


## Shows one sub-tab.
func _select(i: int) -> void:
	_sub = i
	for k in _pages.size():
		_pages[k].visible = k == i
		var b := _sub_buttons[k]
		var sb: StyleBox = UiTheme.box(UiTheme.TILE_ACTIVE, 11) if k == i else StyleBoxEmpty.new()
		for st: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_color_override("font_color", UiTheme.TEXT if k == i else UiTheme.TEXT_DIM)
		b.add_theme_color_override("font_hover_color", UiTheme.TEXT)


# --- Fusion Table -------------------------------------------------------------------------------------------------

## Inventory grid (NovajiMon and the unlocked elements with their ★) and the table card.
func _build_table(pg: Control) -> void:
	var inv_l := UiTheme.label(tr("ui.fusion.inventory"), 13, UiTheme.TEXT_DIM, "body_heavy")
	pg.add_child(inv_l)
	_inv_grid = GridContainer.new()
	_inv_grid.columns = 5
	_inv_grid.position = Vector2(0, 26)
	_inv_grid.size = Vector2(size.x, 0)
	_inv_grid.add_theme_constant_override("h_separation", 8)
	_inv_grid.add_theme_constant_override("v_separation", 10)
	pg.add_child(_inv_grid)
	var card := Panel.new()
	card.position = Vector2(0, 150)
	card.size = Vector2(size.x, 222)
	_card = card
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE, 20, Color(1, 1, 1, 0.08), 1))
	pg.add_child(card)
	var w := card.size.x
	var slot_x := [w * 0.5 - 132.0, w * 0.5 - 26.0, w * 0.5 + 80.0]
	for k in 3:
		var t := _slot_tile(k)
		t.position = Vector2(slot_x[k], 12)
		card.add_child(t)
		_slot_tiles.append(t)
		if k < 2:
			var plus := UiTheme.label("+", 20, UiTheme.TEXT_DIM, "button")
			plus.position = Vector2(slot_x[k] + 60, 24)
			card.add_child(plus)
	var res := Panel.new()
	res.position = Vector2(10, 74)
	res.size = Vector2(w - 20, 52)
	res.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_ACTIVE, 14, Color(1, 1, 1, 0.14), 1))
	card.add_child(res)
	var arrow := UiIcon.make("play", Color("#FFE58A"), 16)
	arrow.position = Vector2(10, 18)
	res.add_child(arrow)
	_result_icon = Control.new()
	_result_icon.position = Vector2(32, 5)
	_result_icon.size = Vector2(42, 42)
	_result_icon.draw.connect(_draw_result)
	res.add_child(_result_icon)
	_result_name = UiTheme.label("", 15, UiTheme.TEXT, "button")
	_result_name.position = Vector2(82, 5)
	_result_name.size = Vector2(res.size.x - 90, 22)
	_result_name.clip_text = true
	res.add_child(_result_name)
	_result_sub = UiTheme.label("", 12, Color("#C9D4F0"), "body_heavy")
	_result_sub.position = Vector2(82, 27)
	_result_sub.size = Vector2(res.size.x - 90, 18)
	_result_sub.clip_text = true
	res.add_child(_result_sub)
	_result_prompt = UiTheme.label(tr("ui.fusion.pick"), 13, Color("#C9D4F0"), "body_heavy")
	_result_prompt.position = Vector2(82, 6)
	_result_prompt.size = Vector2(res.size.x - 90, 40)
	_result_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	res.add_child(_result_prompt)
	_fee = UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	_fee.position = Vector2(12, 134)
	card.add_child(_fee)
	_status = UiTheme.label("", 13, UiTheme.READY, "button")
	_status.position = Vector2(w * 0.5, 134)
	_status.size = Vector2(w * 0.5 - 12, 20)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.clip_text = true
	card.add_child(_status)
	_fuse = Button.new()
	_fuse.text = tr("ui.fusion.fuse")
	_fuse.position = Vector2(10, card.size.y - 50)
	_fuse.size = Vector2(w - 20, 40)
	_fuse.focus_mode = Control.FOCUS_NONE
	_fuse.add_theme_font_size_override("font_size", 18)
	UiTheme.make_gold(_fuse)
	_fuse.pressed.connect(_on_fuse)
	card.add_child(_fuse)


## One round table slot: 0 = NovajiMon (faint silhouette until it has a star), 1-2 = the chosen elements.
func _slot_tile(k: int) -> Control:
	var t := Button.new()
	t.size = Vector2(52, 52)
	t.focus_mode = Control.FOCUS_NONE
	t.flat = true
	t.pressed.connect(func() -> void:
		if k > 0:
			_slots[k - 1] = "")
	t.draw.connect(func() -> void:
		var cid := "naji" if k == 0 else _slots[k - 1]
		var filled := cid != "" and RunManager.run != null and int(RunManager.run.evo_stars[cid]) > 0
		t.draw_style_box(UiTheme.box(Color("#121A2E"), 26, UiTheme.GOLD if filled else Color(1, 1, 1, 0.16), 2),
			Rect2(Vector2.ZERO, t.size))
		if cid == "":
			return
		if filled:
			Visuals.draw_majimon(t, cid, true, t.size * 0.5, 1.3)
		else:   # faint silhouette: this slot wants that Majimon
			t.draw_circle(t.size * 0.5, 13.0, Color(1, 1, 1, 0.18)))
	return t


## Rebuilds the Inventory tiles when the set of unlocked classes changes.
func _sync_inventory() -> void:
	var ids: Array[String] = []
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if cid == "naji" or Profile.class_unlocked(cid):
			ids.append(cid)
	var sig := ",".join(ids)
	if sig == _inv_sig:
		return
	_inv_sig = sig
	_inv.clear()
	for ch in _inv_grid.get_children():
		ch.queue_free()
	for cid in ids:
		var b := Button.new()
		b.custom_minimum_size = Vector2(62, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_contents = false
		b.tooltip_text = tr("class.%s.evo" % cid)
		b.pressed.connect(func() -> void: _toggle_slot(cid))
		b.draw.connect(func() -> void: Visuals.draw_majimon(b, cid, true, Vector2(31, 21), 1.05))
		var name_l := UiTheme.label(tr("class.%s.evo" % cid), 11, UiTheme.TEXT, "button")
		name_l.position = Vector2(0, 34)
		name_l.size = Vector2(62, 16)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.clip_text = true
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(name_l)
		var badge := UiTheme.pill("", UiTheme.GOLD, 11)
		var bs := badge.get_theme_stylebox("panel") as StyleBoxFlat
		bs.content_margin_left = 6
		bs.content_margin_right = 6
		bs.content_margin_top = 1
		bs.content_margin_bottom = 1
		bs.bg_color = UiTheme.INSET
		badge.position = Vector2(38, -9)
		b.add_child(badge)
		_inv_grid.add_child(b)
		_inv[cid] = {"tile": b, "badge": badge}
	var rows := ceili(ids.size() / float(_inv_grid.columns))
	_card.position.y = 26.0 + rows * 62.0 + 6.0   # the table sits right under the Inventory


## Puts an element on the table or takes it off (the second slot is replaced when both are full).
func _toggle_slot(cid: String) -> void:
	if cid == "naji":
		return
	var i := _slots.find(cid)
	if i >= 0:
		_slots[i] = ""
	elif _slots[0] == "":
		_slots[0] = cid
	elif _slots[1] == "":
		_slots[1] = cid
	else:
		_slots[1] = cid


## Recipe on the table, or "" when two different elements are not chosen.
func _table_recipe() -> String:
	if _slots[0] == "" or _slots[1] == "":
		return ""
	return FusionTable.recipe_id(_slots[0], _slots[1])


## Fuses the recipe on the table; an element whose last star went into it leaves its slot.
func _on_fuse() -> void:
	var run := RunManager.run
	var fid := _table_recipe()
	if run == null or fid == "" or not FusionTable.fuse(run, fid):
		return
	for k in 2:
		if _slots[k] != "" and int(run.evo_stars[_slots[k]]) <= 0:
			_slots[k] = ""


## Draws the result: the Fusion form, or a faint "?" body for an undiscovered recipe.
func _draw_result() -> void:
	var fid := _table_recipe()
	_result_icon.draw_style_box(UiTheme.box(Color("#142030"), 12), Rect2(Vector2.ZERO, _result_icon.size))
	if fid != "" and Profile.fusion_collection.has(fid):
		Visuals.draw_fusion(_result_icon, fid, _result_icon.size * 0.5 + Vector2(0, 3), 1.15)
	elif fid != "":
		_result_icon.draw_circle(_result_icon.size * 0.5, 12.0, Color(1, 1, 1, 0.18))


## Inventory badges, slot drawings, result line, fee, status and the Fuse button.
func _refresh_table(run: RunState) -> void:
	_sync_inventory()
	for cid: String in _inv:
		var d: Dictionary = _inv[cid]
		var stars := 0 if run == null else int(run.evo_stars[cid])
		var b: Button = d["tile"]
		var sel := cid == "naji" or _slots.has(cid)
		var bg := UiTheme.box(UiTheme.TILE_ACTIVE if sel and stars > 0 else (UiTheme.TILE_DARK if stars > 0 else Color("#161F36")), 14,
			UiTheme.GOLD if sel and stars > 0 else Color(1, 1, 1, 0.08), 3 if sel and stars > 0 else 1)
		for st: String in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, bg)
		b.modulate = Color.WHITE if stars > 0 else Color(1, 1, 1, 0.6)
		((d["badge"] as PanelContainer).get_child(0) as Label).text = "★%d" % stars
		b.queue_redraw()
	for t in _slot_tiles:
		t.queue_redraw()
	_result_icon.queue_redraw()
	var fid := _table_recipe()
	_result_prompt.visible = fid == ""
	if fid == "":
		_result_name.text = ""
		_result_sub.text = ""
	elif Profile.fusion_collection.has(fid):
		_result_name.text = tr("fusion.%s.name" % fid)
		_result_sub.text = "%s · %s" % [tr("fusion.%s.theme" % fid), tr("fusion.%s.skill" % fid)]
	else:
		_result_name.text = tr("ui.fusion.unknown")
		_result_sub.text = tr("ui.fusion.undiscovered")
	var fee := 0.0 if run == null else FusionTable.fee(run)
	_fee.text = tr("ui.fusion.fee").format({"cost": NumberFormat.fmt(fee)})
	var miss: Array[String] = []
	if run != null and fid != "":
		miss = FusionTable.missing(run, fid)
	if fid == "":
		_status.text = ""
	elif not miss.is_empty():
		var names: Array[String] = []
		for cid in miss:
			names.append(tr("class.%s.evo" % cid))
		_status.text = tr("ui.fusion.missing").format({"items": ", ".join(names)})
		_status.add_theme_color_override("font_color", UiTheme.HP)
	else:
		_status.text = tr("ui.fusion.ready")
		_status.add_theme_color_override("font_color", UiTheme.READY)
	_fuse.disabled = run == null or fid == "" or not FusionTable.can_fuse(run, fid) \
		or RunManager.state == RunManager.State.END


# --- Collection ---------------------------------------------------------------------------------------------------

## 28 recipe tiles in 4 columns; undiscovered ones show "???"; a discovered one toggles its favourite.
func _build_collection(pg: Control) -> void:
	_coll_head = UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	_coll_head.tooltip_text = tr("ui.fusion.favorite_tip")
	_coll_head.mouse_filter = Control.MOUSE_FILTER_PASS
	pg.add_child(_coll_head)
	var sc := ScrollContainer.new()
	sc.position = Vector2(0, 24)
	sc.size = Vector2(size.x, pg.size.y - 24)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pg.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	sc.add_child(grid)
	for f: Dictionary in GameData.fusions:
		var fid := str(f["id"])
		var b := Button.new()
		b.custom_minimum_size = Vector2((size.x - 18.0) / 4.0 - 1.0, 44)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: Profile.toggle_favorite(fid))
		b.draw.connect(func() -> void: _draw_coll_tile(b, fid))
		var nm := UiTheme.label("", 11, UiTheme.TEXT, "button")
		nm.position = Vector2(26, 5)
		nm.size = Vector2(b.custom_minimum_size.x - 40, 16)
		nm.clip_text = true
		b.add_child(nm)
		var st := UiTheme.label("", 11, UiTheme.GOLD, "button")
		st.position = Vector2(26, 22)
		b.add_child(st)
		grid.add_child(b)
		_coll_tiles[fid] = {"tile": b, "name": nm, "stars": st}


## A Collection tile: the Fusion body and its name (discovered), a ★ corner for favourites.
func _draw_coll_tile(b: Button, fid: String) -> void:
	if not Profile.fusion_collection.has(fid):
		return
	Visuals.draw_fusion(b, fid, Vector2(14, 24), 0.75)
	if Profile.fusion_favorites.has(fid):
		var c := Vector2(b.size.x - 8, 8)
		var pts: PackedVector2Array = []
		for i in 10:
			pts.append(c + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * (6.0 if i % 2 == 0 else 2.6))
		b.draw_colored_polygon(pts, UiTheme.GOLD)


## Collection header and tile states.
func _refresh_collection(run: RunState) -> void:
	_coll_head.text = tr("ui.fusion.discovered").format({"count": Profile.fusion_collection.size(),
		"total": GameData.fusions.size()})
	for fid: String in _coll_tiles:
		var b: Button = _coll_tiles[fid]["tile"]
		var known := Profile.fusion_collection.has(fid)
		var stars := 0 if run == null else run.fusion_stars(fid)
		var nm: Label = _coll_tiles[fid]["name"]
		nm.text = tr("fusion.%s.name" % fid) if known else tr("ui.fusion.unknown")
		nm.position.x = 26.0 if known else 8.0
		nm.add_theme_color_override("font_color", UiTheme.TEXT if known else UiTheme.TEXT_DIM)
		(_coll_tiles[fid]["stars"] as Label).text = "★%d" % stars if stars > 0 else ""
		b.disabled = not known
		b.tooltip_text = "%s · %s · %s" % [tr("fusion.%s.name" % fid), tr("fusion.%s.theme" % fid),
			tr("fusion.%s.skill" % fid)] if known else tr("ui.fusion.undiscovered")
		var fav := Profile.fusion_favorites.has(fid)
		var sb := UiTheme.box(UiTheme.TILE_DARK if known else Color("#161F36"), 12,
			UiTheme.GOLD if fav else Color(1, 1, 1, 0.08), 2 if fav else 1)
		for st: String in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		b.queue_redraw()


# --- Favorites ----------------------------------------------------------------------------------------------------

## Auto-Fusion Favorite switch and one row per favourite with a one-click Fuse.
func _build_favorites(pg: Control) -> void:
	_auto_btn = Button.new()
	_auto_btn.size = Vector2(size.x, 44)
	_auto_btn.focus_mode = Control.FOCUS_NONE
	_auto_btn.pressed.connect(func() -> void:
		Profile.automation["fusion"] = not bool(Profile.automation["fusion"])
		SaveManager.request_save())
	pg.add_child(_auto_btn)
	var l := UiTheme.label(tr("ui.fusion.auto"), 14, UiTheme.TEXT, "body_heavy")
	l.position = Vector2(12, 11)
	_auto_btn.add_child(l)
	_auto_knob = Control.new()
	_auto_knob.position = Vector2(size.x - 40, 14)
	_auto_knob.size = Vector2(26, 15)
	_auto_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_auto_knob.draw.connect(func() -> void:
		var on := bool(Profile.automation["fusion"])
		_auto_knob.draw_style_box(UiTheme.box(Color("#3FB98F") if on else Color("#3A4566"), 8), Rect2(Vector2.ZERO, _auto_knob.size))
		var r := _auto_knob.size.y * 0.5 - 2.0
		_auto_knob.draw_circle(Vector2(_auto_knob.size.x - r - 2.0 if on else r + 2.0, _auto_knob.size.y * 0.5), r,
			Color.WHITE if on else UiTheme.TEXT_DIM))
	_auto_btn.add_child(_auto_knob)
	_auto_lock = UiIcon.make("lock", UiTheme.TEXT_DIM, 14)
	_auto_lock.position = Vector2(size.x - 30, 15)
	_auto_btn.add_child(_auto_lock)
	var sc := ScrollContainer.new()
	sc.position = Vector2(0, 54)
	sc.size = Vector2(size.x, pg.size.y - 54)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pg.add_child(sc)
	_fav_box = VBoxContainer.new()
	_fav_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fav_box.add_theme_constant_override("separation", 8)
	sc.add_child(_fav_box)
	_fav_empty = UiTheme.label(tr("ui.fusion.no_favorites"), 13, UiTheme.TEXT_DIM)
	_fav_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fav_empty.position = Vector2(4, 62)
	_fav_empty.size = Vector2(size.x - 8, 40)
	pg.add_child(_fav_empty)


## Rebuilds the favourite rows when the list changes.
func _sync_favorites() -> void:
	var sig := ",".join(Profile.fusion_favorites)
	if sig == _fav_sig:
		return
	_fav_sig = sig
	_fav_rows.clear()
	for ch in _fav_box.get_children():
		ch.queue_free()
	for fid: String in Profile.fusion_favorites:
		var pc := PanelContainer.new()
		var sb := UiTheme.box(Color("#22305A"), 16, Color(1, 1, 1, 0.08), 1)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		pc.add_theme_stylebox_override("panel", sb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		pc.add_child(h)
		var ic := Control.new()
		ic.custom_minimum_size = Vector2(40, 40)
		ic.draw.connect(func() -> void: Visuals.draw_fusion(ic, fid, Vector2(20, 23), 1.0))
		h.add_child(ic)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", -2)
		h.add_child(v)
		var nm := UiTheme.label(tr("fusion.%s.name" % fid), 15, UiTheme.TEXT, "button")
		nm.clip_text = true
		v.add_child(nm)
		var st := UiTheme.label("", 12, UiTheme.TEXT_DIM, "body_heavy")
		st.clip_text = true
		v.add_child(st)
		var b := Button.new()
		b.custom_minimum_size = Vector2(96, 38)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 15)
		UiTheme.make_gold(b, 12)
		b.pressed.connect(func() -> void:
			if RunManager.run != null:
				FusionTable.fuse(RunManager.run, fid))
		h.add_child(b)
		_fav_box.add_child(pc)
		_fav_rows[fid] = {"status": st, "fuse": b}


## Switch state and per-favourite status (stars, Ready / Missing) and Fuse price.
func _refresh_favorites(run: RunState) -> void:
	_sync_favorites()
	var unlocked := Profile.has_rb("rb_auto_fusion")
	_auto_btn.disabled = not unlocked
	var on := unlocked and bool(Profile.automation["fusion"])
	var sb := UiTheme.box(Color("#1E4442") if on else (Color("#1C2846") if unlocked else Color(UiTheme.INSET, 0.4)), 12,
		UiTheme.TEAL_BORDER if on else Color(1, 1, 1, 0.12), 1)
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		_auto_btn.add_theme_stylebox_override(st, sb)
	_auto_btn.tooltip_text = tr("ui.fusion.auto_tip") if unlocked \
		else tr("ui.auto.locked").format({"node": tr("rb.rb_auto_fusion.name")})
	_auto_knob.visible = unlocked
	_auto_knob.queue_redraw()
	_auto_lock.visible = not unlocked
	_fav_empty.visible = Profile.fusion_favorites.is_empty()
	for fid: String in _fav_rows:
		var d: Dictionary = _fav_rows[fid]
		var stars := 0 if run == null else run.fusion_stars(fid)
		var miss: Array[String] = []
		if run != null:
			miss = FusionTable.missing(run, fid)
		var st: Label = d["status"]
		if miss.is_empty():
			st.text = "★%d · %s" % [stars, tr("ui.fusion.ready")]
			st.add_theme_color_override("font_color", UiTheme.READY)
		else:
			var names: Array[String] = []
			for cid in miss:
				names.append(tr("class.%s.evo" % cid))
			st.text = "★%d · %s" % [stars, tr("ui.fusion.missing").format({"items": ", ".join(names)})]
			st.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		var b: Button = d["fuse"]
		b.text = NumberFormat.fmt(0.0 if run == null else FusionTable.fee(run))
		b.disabled = run == null or not FusionTable.can_fuse(run, fid) or RunManager.state == RunManager.State.END


# --- Reserve and Excluded Classes ---------------------------------------------------------------------------------

## Fusion Reserve slider (0..fusion_reserve_max) and Excluded Classes chips with a "+N" popup of every class.
func _build_rules() -> void:
	var box := Panel.new()
	box.position = Vector2(0, size.y - RULES_H)
	box.size = Vector2(size.x, RULES_H)
	box.add_theme_stylebox_override("panel", UiTheme.box(Color("#141C30"), 18, Color(1, 1, 1, 0.08), 1))
	add_child(box)
	var rl := UiTheme.label(tr("ui.fusion.reserve"), 14, UiTheme.TEXT, "button")
	rl.position = Vector2(12, 8)
	rl.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(rl)
	_reserve = HSlider.new()
	_reserve.min_value = 0.0
	_reserve.max_value = float(GameData.P["fusion_reserve_max"]) * 100.0
	_reserve.step = 5.0
	_reserve.position = Vector2(132, 10)
	_reserve.size = Vector2(size.x - 132 - 56, 20)
	_reserve.focus_mode = Control.FOCUS_NONE
	_reserve.value = float(Profile.automation["fusion_reserve"]) * 100.0
	_reserve.value_changed.connect(func(v: float) -> void:
		Profile.automation["fusion_reserve"] = v / 100.0
		SaveManager.request_save())
	box.add_child(_reserve)
	_reserve_val = UiTheme.label("", 14, Color("#FFE58A"), "button")
	_reserve_val.position = Vector2(size.x - 50, 8)
	_reserve_val.size = Vector2(40, 20)
	_reserve_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(_reserve_val)
	var el := UiTheme.label(tr("ui.fusion.exclude"), 14, UiTheme.TEXT, "button")
	el.position = Vector2(12, 36)
	el.tooltip_text = tr("ui.fusion.exclude_tip")
	el.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(el)
	_chips = HBoxContainer.new()
	_chips.position = Vector2(10, 60)
	_chips.size = Vector2(size.x - 20, 28)
	_chips.add_theme_constant_override("separation", 6)
	box.add_child(_chips)
	_more = PopupPanel.new()
	_more.add_theme_stylebox_override("panel", UiTheme.box(Color("#141C30"), 14, Color(1, 1, 1, 0.12), 1))
	add_child(_more)


## A class chip: red with "×" when excluded; click toggles.
func _chip(cid: String) -> Button:
	var ex := Profile.excluded(cid)
	var b := Button.new()
	b.text = tr("class.%s.base" % cid) + ("  ×" if ex else "")
	b.custom_minimum_size = Vector2(0, 28)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	var sb := UiTheme.box(Color(1.0, 0.36, 0.42, 0.16) if ex else UiTheme.INSET, 999,
		Color(1.0, 0.36, 0.42, 0.6) if ex else Color(1, 1, 1, 0.1), 1)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	for st: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_color_override("font_color", Color("#FFD3D8") if ex else UiTheme.TEXT_DIM)
	b.add_theme_color_override("font_hover_color", UiTheme.TEXT)
	b.tooltip_text = tr("ui.fusion.exclude_tip")
	b.pressed.connect(func() -> void:
		Profile.toggle_exclude(cid)
		_chip_sig = "")
	return b


## Unlocked classes, excluded ones first.
func _chip_order() -> Array[String]:
	var ex: Array[String] = []
	var rest: Array[String] = []
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if not Profile.class_unlocked(cid):
			continue
		if Profile.excluded(cid):
			ex.append(cid)
		else:
			rest.append(cid)
	return ex + rest


## Rebuilds the chip row (and the popup) when exclusions or unlocked classes change.
func _refresh_rules() -> void:
	_reserve_val.text = "%d%%" % roundi(_reserve.value)
	var order := _chip_order()
	var sig := ",".join(order) + "|" + ",".join(PackedStringArray(Profile.automation["exclude"]))
	if sig == _chip_sig:
		return
	_chip_sig = sig
	for ch in _chips.get_children():
		ch.queue_free()
	for i in mini(CHIPS_SHOWN, order.size()):
		_chips.add_child(_chip(order[i]))
	if order.size() > CHIPS_SHOWN:
		var more := Button.new()
		more.text = tr("ui.fusion.more").format({"count": order.size() - CHIPS_SHOWN})
		more.custom_minimum_size = Vector2(0, 28)
		more.focus_mode = Control.FOCUS_NONE
		more.add_theme_font_size_override("font_size", 13)
		more.pressed.connect(func() -> void:
			_more.popup(Rect2i(Vector2i(get_global_rect().position + Vector2(0, size.y - RULES_H - 120)), Vector2i(int(size.x), 110))))
		_chips.add_child(more)
	for ch in _more.get_children():
		ch.queue_free()
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	_more.add_child(flow)
	for cid in order:
		flow.add_child(_chip(cid))


## Refreshes the visible sub-tab and the rules box.
func refresh() -> void:
	var run := RunManager.run
	match _sub:
		0:
			_refresh_table(run)
		1:
			_refresh_collection(run)
		2:
			_refresh_favorites(run)
	_refresh_rules()
