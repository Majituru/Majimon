## Right purchase panel (UI reference): diamond tabs, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),
## the MajiMon tab (units and Evolve), the Fusion tab (Act 2) and the Realm Auto strip.
extends Panel

## Buy modes: 1, 10, -1 = Max.
const MODES := [1, 10, -1]
## Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function.
const LINES := [
	["mouse_attack", "cursor", Color("#F7C33C"), Color("#3B2A06"), "ui.buy.detail_dmg", "M"],
	["hero_vitality", "heart", Color("#FF5C6C"), Color("#FFFFFF"), "ui.buy.detail_hp", "V"],
]
## Tabs: label key, icon. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought.
const TABS := [["ui.tab.upgrade", "chevrons"], ["ui.tab.majimon", "person"], ["ui.tab.fusion", "fusion"]]
## Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it.
const AUTO := [
	["upgrades", "ui.auto.buy", "ui.auto.upgrades", "ui.auto.upgrades_tip", "auto_upgrade"],
	["units", "ui.auto.buy", "ui.auto.units", "ui.auto.units_tip", "rb_auto_recruit"],
	["cards", "ui.auto.pick", "ui.auto.cards", "ui.auto.cards_tip", "auto_pick_cards"],
]
## Row background and the blue Evolve button colour.
const ROW_BG := Color("#22305A")
const EVOLVE_BLUE := Color("#4A6FD8")

var _tab := 0
var _shown_tab := -1
var _mode := 1
var _shown_mode := 0
var _mode_buttons: Array[Button] = []
var _tab_nodes: Array[Dictionary] = []   # per tab: {dia: Panel, icon: UiIcon, label: Label}
var _rows: Dictionary = {}               # upgrade line -> {detail, buy, fn, key}
var _row_sig := ""
var _upgrade_box: VBoxContainer
var _upgrade_page: Control
var _majimon_page: Control
var _cards_box: VBoxContainer
var _cards: Dictionary = {}              # class id -> widgets
var _card_sig := ""
var _army_label: Label
var _auto: Dictionary = {}               # key -> {button, knob, lock, small, big}
var _fusion_page: Control


## Builds the panel.
func _ready() -> void:
	var bg := UiTheme.box(UiTheme.PANEL_TOP, 0)
	bg.border_color = Color(1, 1, 1, 0.06)
	bg.border_width_left = 1
	add_theme_stylebox_override("panel", bg)
	_build_tabs()
	_build_upgrade_page()
	_build_majimon_page()
	_fusion_page = load("res://scenes/ui/fusion_page.gd").new()
	_fusion_page.position = Vector2(18, 128)
	_fusion_page.size = Vector2(size.x - 36, size.y - 128 - 84)
	_fusion_page.visible = false
	add_child(_fusion_page)
	_build_auto_strip()
	if OS.get_cmdline_user_args().has("--tab=2"):  # developer: open the MajiMon tab (screenshots)
		_tab = 1
	if OS.get_cmdline_user_args().has("--tab=3"):  # developer: open the Fusion tab (screenshots)
		_tab = 2


## Tab keys (default 1/2/3, rebindable) switch tabs (GDD 12.3); the Fusion tab stays locked in Act 1.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if GameSettings.pressed(event, "tab_upgrade"):
		_tab = 0
	elif GameSettings.pressed(event, "tab_majimon") and _majimon_open():
		_tab = 1
	elif GameSettings.pressed(event, "tab_fusion") and FusionTable.unlocked():
		_tab = 2


## Diamond tabs with labels under them; each is a flat button over the diamond.
func _build_tabs() -> void:
	var cw := (size.x - 36.0) / TABS.size()
	for i in TABS.size():
		var spec: Array = TABS[i]
		var cx := 18.0 + cw * (i + 0.5)
		var dia := Panel.new()
		dia.size = Vector2(46, 46)
		dia.pivot_offset = dia.size * 0.5
		dia.position = Vector2(cx, 52) - dia.size * 0.5
		dia.rotation_degrees = 45.0
		dia.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dia)
		var ic := UiIcon.make(str(spec[1]), UiTheme.TEXT_DIM, 22)
		ic.position = Vector2(cx - 11, 41)
		add_child(ic)
		var l := UiTheme.label("%s  %d" % [tr(str(spec[0])), i + 1], 15, UiTheme.TEXT_DIM, "button")
		l.position = Vector2(cx - cw * 0.5, 92)
		l.size = Vector2(cw, 22)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.position = Vector2(cx - cw * 0.5, 20)
		hit.size = Vector2(cw, 96)
		hit.pressed.connect(func() -> void: _select_tab(i))
		add_child(hit)
		_tab_nodes.append({"dia": dia, "icon": ic, "label": l, "hit": hit})


## Switches tab when it is open.
func _select_tab(i: int) -> void:
	if _tab_open(i):
		_tab = i


## A tab can be opened: Upgrade always, MajiMon with the first class, Fusion with Elemental Fusion (Root).
func _tab_open(i: int) -> bool:
	match i:
		0:
			return true
		1:
			return _majimon_open()
	return FusionTable.unlocked()


## The MajiMon tab opens with the first unlocked class (NajiMon comes with the Root).
func _majimon_open() -> bool:
	for c: Dictionary in GameData.classes:
		if Profile.class_unlocked(str(c["id"])):
			return true
	return false


## Restyles tabs after a switch or an unlock.
func _style_tabs() -> void:
	for i in _tab_nodes.size():
		var t: Dictionary = _tab_nodes[i]
		var active := i == _tab
		var open := _tab_open(i)
		var d := 46.0 if active else 40.0
		var dia: Panel = t["dia"]
		dia.size = Vector2(d, d)
		dia.pivot_offset = dia.size * 0.5
		var cx: float = (t["label"] as Label).position.x + (t["label"] as Label).size.x * 0.5
		dia.position = Vector2(cx, 52) - dia.size * 0.5
		var sb: StyleBoxFlat
		if active:
			sb = UiTheme.box(UiTheme.TILE_ACTIVE, 12, UiTheme.GOLD, 3)
		elif open:
			sb = UiTheme.box(UiTheme.TILE, 12, Color(1, 1, 1, 0.12), 1)
		else:
			sb = UiTheme.box(Color(UiTheme.TILE_DARK, 0.5), 12, Color(1, 1, 1, 0.12), 1)
		dia.add_theme_stylebox_override("panel", sb)
		(t["icon"] as UiIcon).color = UiTheme.TEXT if active else UiTheme.TEXT_DIM
		if i == 2:   # Fusion: "???" and a lock until it opens (GDD 12.2)
			(t["icon"] as UiIcon).kind = "fusion" if open else "lock"
			(t["label"] as Label).text = "%s  %d" % [tr("ui.tab.fusion" if open else "ui.tab.locked"), i + 1]
		(t["icon"] as UiIcon).queue_redraw()
		(t["label"] as Label).add_theme_color_override("font_color", UiTheme.TEXT if active else UiTheme.TEXT_DIM)
		(t["hit"] as Button).mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if open else Control.CURSOR_ARROW
	_upgrade_page.visible = _tab == 0
	_majimon_page.visible = _tab == 1
	_fusion_page.visible = _tab == 2


## Upgrade tab: x1/x10/Max and a scrolling list of rows.
func _build_upgrade_page() -> void:
	_upgrade_page = Control.new()
	_upgrade_page.position = Vector2(18, 132)
	_upgrade_page.size = Vector2(size.x - 36, size.y - 132 - 84)
	add_child(_upgrade_page)
	var modes := _build_modes()
	modes.size = Vector2(_upgrade_page.size.x, 44)
	_upgrade_page.add_child(modes)
	var sc := _scroll(Vector2(0, 54), Vector2(_upgrade_page.size.x, _upgrade_page.size.y - 54))
	_upgrade_page.add_child(sc)
	_upgrade_box = VBoxContainer.new()
	_upgrade_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrade_box.add_theme_constant_override("separation", 10)
	sc.add_child(_upgrade_box)


## A vertical scroll area without a visible horizontal bar.
func _scroll(pos: Vector2, sz: Vector2) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.position = pos
	sc.size = sz
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	return sc


## Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open).
func _sync_upgrade_rows() -> void:
	var run := RunManager.run
	var extra: Array[String] = [] if run == null else Spending.class_lines(run)
	var sig := ",".join(extra)
	if sig == _row_sig and not _rows.is_empty():
		return
	_row_sig = sig
	_rows.clear()
	for ch in _upgrade_box.get_children():
		ch.queue_free()
	for spec: Array in LINES:
		_upgrade_box.add_child(_make_row(str(spec[0]), _icon_tile_shape(str(spec[1]), spec[2], spec[3]),
			tr("upgrade.%s.name" % spec[0]), str(spec[4]), str(spec[5])))
	var power := extra.filter(func(l: String) -> bool: return l.begins_with("cp:"))
	var pas := extra.filter(func(l: String) -> bool: return l.begins_with("pas:"))
	if not power.is_empty():
		_upgrade_box.add_child(_section(tr("ui.upgrade.power")))
		for line: String in power:
			var cid := line.substr(3)
			_upgrade_box.add_child(_make_row(line, _icon_tile_majimon(cid),
				tr("upgrade.class_power.name").format({"class": tr("class.%s.base" % cid)}), "ui.buy.detail_dmg", "M"))
	if not pas.is_empty():
		_upgrade_box.add_child(_section(tr("ui.upgrade.passives")))
		for line: String in pas:
			var cid := line.substr(4)
			_upgrade_box.add_child(_make_row(line, _icon_tile_majimon(cid),
				tr("upgrade.passive.name").format({"class": tr("class.%s.base" % cid)}), "ui.buy.detail_passive", "P"))


## Small section heading inside a list.
func _section(text: String) -> Label:
	var l := UiTheme.label(text, 14, UiTheme.TEXT_DIM, "body_heavy")
	l.custom_minimum_size = Vector2(0, 22)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return l


## Segmented x1 / x10 / Max control.
func _build_modes() -> Control:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 14)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	pc.add_child(h)
	for i in MODES.size():
		var b := Button.new()
		b.text = tr(["ui.buy.x1", "ui.buy.x10", "ui.buy.max"][i])
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(func() -> void: _mode = MODES[i])
		h.add_child(b)
		_mode_buttons.append(b)
	return pc


## Icon tile with a vector icon.
func _icon_tile_shape(icon: String, tile_col: Color, icon_col: Color) -> Control:
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(42, 42)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.add_theme_stylebox_override("panel", UiTheme.box(tile_col, 12))
	var ic := UiIcon.make(icon, icon_col, 22)
	ic.position = Vector2(10, 10)
	tile.add_child(ic)
	return tile


## Icon tile with the class's placeholder Majimon (Evolved look once it has stars).
func _icon_tile_majimon(cid: String, sz := 42.0) -> Control:
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(sz, sz)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_DARK, 12))
	tile.draw.connect(func() -> void:
		var run := RunManager.run
		var evo := run != null and int(run.evo_stars.get(cid, 0)) > 0
		Visuals.draw_majimon(tile, cid, evo, tile.size * 0.5, sz / 32.0))
	return tile


## One upgrade row: icon tile, name, level detail and the gold buy button.
func _make_row(line: String, tile: Control, title: String, detail_key: String, fn: String) -> Control:
	var pc := PanelContainer.new()
	var rs := UiTheme.box(ROW_BG, 16, Color(1, 1, 1, 0.08), 1)
	rs.content_margin_left = 10
	rs.content_margin_right = 10
	rs.content_margin_top = 6
	rs.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", rs)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	pc.add_child(h)
	h.add_child(tile)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", -2)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(texts)
	var name_l := UiTheme.label(title, 16, UiTheme.TEXT, "button")
	name_l.clip_text = true
	texts.add_child(name_l)
	var detail := UiTheme.label("", 13, UiTheme.TEXT_DIM)
	texts.add_child(detail)
	var buy := _gold_button(Vector2(104, 40))
	buy.pressed.connect(func() -> void: _buy(line))
	h.add_child(buy)
	_rows[line] = {"detail": detail, "buy": buy, "fn": fn, "key": detail_key}
	return pc


## Gold buy button with a MonCoin icon on its left.
func _gold_button(min_size: Vector2) -> Button:
	var b := Button.new()
	b.custom_minimum_size = min_size
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 16)
	UiTheme.make_gold(b, 12)
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		(b.get_theme_stylebox(st) as StyleBoxFlat).content_margin_left = 30
	var coin := UiIcon.make("moncoin", Color("#9A6A08"), 14)
	coin.position = Vector2(12, 13)
	b.add_child(coin)
	return b


## MajiMon tab: army header and a card per unlocked class.
func _build_majimon_page() -> void:
	_majimon_page = Control.new()
	_majimon_page.position = Vector2(18, 128)
	_majimon_page.size = Vector2(size.x - 36, size.y - 128 - 84)
	_majimon_page.visible = false
	add_child(_majimon_page)
	_army_label = UiTheme.label("", 16, UiTheme.TEXT, "button")
	_army_label.position = Vector2(2, 0)
	_majimon_page.add_child(_army_label)
	var hint := UiTheme.label(tr("ui.majimon.only_unlocked"), 13, UiTheme.TEXT_DIM)
	hint.position = Vector2(0, 2)
	hint.size = Vector2(_majimon_page.size.x - 2, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_majimon_page.add_child(hint)
	var sc := _scroll(Vector2(0, 30), Vector2(_majimon_page.size.x, _majimon_page.size.y - 30))
	_majimon_page.add_child(sc)
	_cards_box = VBoxContainer.new()
	_cards_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_box.add_theme_constant_override("separation", 10)
	sc.add_child(_cards_box)


## Rebuilds class cards when the unlocked set changes.
func _sync_cards() -> void:
	var ids: Array[String] = []
	for c: Dictionary in GameData.classes:
		if Profile.class_unlocked(str(c["id"])):
			ids.append(str(c["id"]))
	var sig := ",".join(ids)
	if sig == _card_sig:
		return
	_card_sig = sig
	_cards.clear()
	for ch in _cards_box.get_children():
		ch.queue_free()
	for cid in ids:
		_cards_box.add_child(_make_card(cid))


## One class card: icon, name, kit line, status, Evolve progress segments, Buy and Evolve buttons.
func _make_card(cid: String) -> Control:
	var pc := PanelContainer.new()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	var tile := _icon_tile_majimon(cid, 44.0)
	top.add_child(tile)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", -2)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(texts)
	texts.add_child(UiTheme.label(tr("class.%s.base" % cid), 17, UiTheme.TEXT, "button"))
	var sub := UiTheme.label("", 12, UiTheme.TEXT_DIM)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(sub)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 4)
	top.add_child(side)
	var status := UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	side.add_child(status)
	# Focus / Spread switch for the volley (GDD 4.2); shown once the class fires a volley
	var mode := Button.new()
	mode.custom_minimum_size = Vector2(78, 24)
	mode.size_flags_horizontal = Control.SIZE_SHRINK_END
	mode.focus_mode = Control.FOCUS_NONE
	mode.add_theme_font_size_override("font_size", 12)
	mode.tooltip_text = tr("ui.majimon.target_tip")
	mode.pressed.connect(func() -> void:
		Profile.toggle_focus(cid)
		_refresh_card(cid))
	side.add_child(mode)
	var segs := Control.new()
	segs.custom_minimum_size = Vector2(0, 8)
	segs.draw.connect(func() -> void: _draw_segments(segs, cid))
	v.add_child(segs)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 8)
	v.add_child(btns)
	var buy := _gold_button(Vector2(0, 40))
	buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy.pressed.connect(func() -> void:
		if RunManager.run != null and RunManager.state != RunManager.State.END:
			Spending.buy_unit(RunManager.run, cid))
	btns.add_child(buy)
	var evo := Button.new()
	evo.custom_minimum_size = Vector2(0, 40)
	evo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	evo.focus_mode = Control.FOCUS_NONE
	evo.add_theme_font_size_override("font_size", 15)
	evo.pressed.connect(func() -> void:
		if RunManager.run != null and RunManager.state != RunManager.State.END:
			Spending.evolve(RunManager.run, cid))
	btns.add_child(evo)
	_cards[cid] = {"panel": pc, "sub": sub, "status": status, "mode": mode, "segs": segs, "buy": buy, "evo": evo,
		"tile": tile}
	return pc


## Evolve progress: one segment per required unit, filled by base units on the field.
func _draw_segments(c: Control, cid: String) -> void:
	var run := RunManager.run
	var req := Spending.evolve_req()
	var have := 0 if run == null else int(run.base[cid])
	var gap := 3.0
	var w := (c.size.x - gap * (req - 1)) / req
	var col := Visuals.element_color(str(GameData.class_by_id[cid]["element"]))
	var ready := run != null and Spending.evolve_ready(run, cid)
	for i in req:
		var filled := i < have
		var sb := UiTheme.box((UiTheme.GOLD if ready else col) if filled else UiTheme.INSET, 4)
		c.draw_style_box(sb, Rect2(Vector2(i * (w + gap), 0), Vector2(w, c.size.y)))


## Refreshes one class card.
func _refresh_card(cid: String) -> void:
	var d: Dictionary = _cards[cid]
	var run := RunManager.run
	var ended := run == null or RunManager.state == RunManager.State.END
	var stars := 0 if run == null else int(run.evo_stars[cid])
	var sub_text := tr("class.%s.hit_type" % cid)
	if stars > 0:
		sub_text += " · " + tr("ui.majimon.on_field").format({"form": tr("class.%s.evo" % cid), "stars": stars})
	(d["sub"] as Label).text = sub_text
	var ready := run != null and Spending.evolve_ready(run, cid)
	var status: Label = d["status"]
	var owned := 0 if run == null else int(run.base[cid])
	status.text = tr("ui.majimon.evolve_ready") if ready else tr("ui.majimon.owned").format({"count": owned})
	status.add_theme_color_override("font_color", UiTheme.BUTTON_GOLD if ready else UiTheme.TEXT_DIM)
	var ps := UiTheme.box(Color("#27366A") if ready else ROW_BG, 18, UiTheme.BUTTON_GOLD if ready else Color(1, 1, 1, 0.08), 3 if ready else 1)
	ps.content_margin_left = 12
	ps.content_margin_right = 12
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	(d["panel"] as PanelContainer).add_theme_stylebox_override("panel", ps)
	var buy: Button = d["buy"]
	var cost := 0.0 if run == null else Spending.unit_price(run, cid)
	buy.text = tr("ui.majimon.buy").format({"cost": NumberFormat.fmt(cost)})
	buy.disabled = ended or not Formulas.can_afford(run.moncoin, cost)
	var evo: Button = d["evo"]
	var can := false
	if not Profile.evolve_unlocked(cid):
		evo.text = tr("node.%s.name" % ("novaji_evolve" if cid == "naji" else "evolve_" + cid))
	elif ready:
		var fee := Spending.evolve_fee(run, cid)
		evo.text = tr("ui.majimon.evolve_cost").format({"cost": NumberFormat.fmt(fee)})
		can = not ended and Formulas.can_afford(run.moncoin, fee)
	else:
		evo.text = tr("ui.majimon.evolve_progress").format({"have": owned, "req": Spending.evolve_req()})
	evo.disabled = not can
	var es := UiTheme.box(EVOLVE_BLUE if can else Color(UiTheme.INSET, 0.6), 12)
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		evo.add_theme_stylebox_override(st, es)
	evo.add_theme_color_override("font_color", UiTheme.TEXT)
	evo.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
	_refresh_mode(d["mode"], cid, owned >= int(GameData.P["stack_tier_volley"]) or stars > 0)
	(d["segs"] as Control).queue_redraw()
	(d["tile"] as Control).queue_redraw()


## Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden before the first volley.
func _refresh_mode(b: Button, cid: String, has_volley: bool) -> void:
	b.visible = has_volley
	if not has_volley:
		return
	var foc := Profile.focus_on(cid)
	b.text = tr("ui.majimon.focus" if foc else "ui.majimon.spread")
	var col := UiTheme.BUTTON_GOLD if foc else Visuals.element_color(str(GameData.class_by_id[cid]["element"]))
	var st := UiTheme.box(Color(col, 0.18), 12, col, 2)
	st.content_margin_left = 10
	st.content_margin_right = 10
	for k: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(k, st)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, UiTheme.TEXT)


## Realm Auto strip: three switch tiles at the bottom.
func _build_auto_strip() -> void:
	var w := (size.x - 36.0 - 12.0) / 3.0
	for i in AUTO.size():
		var a: Array = AUTO[i]
		var key: String = a[0]
		var b := Button.new()
		b.position = Vector2(18 + i * (w + 6), size.y - 70)
		b.size = Vector2(w, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			Profile.automation[key] = not bool(Profile.automation[key])
			SaveManager.request_save()
			if key == "cards":
				RunManager.auto_pick_cards())
		add_child(b)
		var small := UiTheme.label(tr(a[1]), 11, UiTheme.TEXT_DIM)
		small.position = Vector2(10, 7)
		b.add_child(small)
		var big := UiTheme.label(tr(a[2]), 14, UiTheme.TEXT, "body_heavy")
		big.position = Vector2(10, 23)
		b.add_child(big)
		var knob := Control.new()
		knob.position = Vector2(w - 36, 19)
		knob.size = Vector2(26, 15)
		knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
		knob.draw.connect(func() -> void: _draw_switch(knob, key))
		b.add_child(knob)
		var lock := UiIcon.make("lock", UiTheme.TEXT_DIM, 13)
		lock.position = Vector2(w - 26, 20)
		b.add_child(lock)
		_auto[key] = {"button": b, "knob": knob, "lock": lock, "small": small, "big": big}


## Draws an on/off switch.
func _draw_switch(c: Control, key: String) -> void:
	var on := bool(Profile.automation[key])
	var track := UiTheme.box(Color("#3FB98F") if on else Color("#3A4566"), 8)
	c.draw_style_box(track, Rect2(Vector2.ZERO, c.size))
	var r := c.size.y * 0.5 - 2.0
	var x := c.size.x - r - 2.0 if on else r + 2.0
	c.draw_circle(Vector2(x, c.size.y * 0.5), r, Color.WHITE if on else Color("#A3B0CF"))


## Buys the current mode amount of a line.
func _buy(line: String) -> void:
	var run := RunManager.run
	if run == null or RunManager.state == RunManager.State.END:
		return
	Spending.buy_upgrade(run, line, Spending.amount(run, line, _mode))


## Restyles the x1/x10/Max buttons after a mode change.
func _style_modes() -> void:
	for i in MODES.size():
		var b := _mode_buttons[i]
		if MODES[i] == _mode:
			UiTheme.make_gold(b, 11)
		else:
			for st: String in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			b.add_theme_color_override("font_hover_color", UiTheme.TEXT)


## Refreshes tabs, prices, levels, cards and switch states.
func _process(_delta: float) -> void:
	if not _tab_open(_tab):
		_tab = 0
	var sig_tab := _tab * 4 + (1 if _majimon_open() else 0) + (2 if FusionTable.unlocked() else 0)
	if sig_tab != _shown_tab:
		_shown_tab = sig_tab
		_style_tabs()
	if _mode != _shown_mode:
		_shown_mode = _mode
		_style_modes()
	if _tab == 0:
		_sync_upgrade_rows()
		_refresh_rows()
	elif _tab == 2:
		_fusion_page.call("refresh")
	else:
		_sync_cards()
		var run := RunManager.run
		_army_label.text = tr("ui.majimon.army").format({"count": 0 if run == null else run.army_size()})
		for cid: String in _cards:
			_refresh_card(cid)
	_refresh_auto()


## Upgrade rows: level detail and the buy button for the current mode.
func _refresh_rows() -> void:
	var run := RunManager.run
	for line: String in _rows:
		var r: Dictionary = _rows[line]
		var lv := 0 if run == null else run.level(line)
		var mult := 1.0
		match str(r["fn"]):
			"M":
				mult = Formulas.M(lv)
			"V":
				mult = Formulas.V(lv)
			"P":
				mult = Formulas.passive_mult(lv)
		var detail := tr(str(r["key"])).format({"level": lv, "mult": NumberFormat.fmt(mult)}) \
			if lv > 0 else tr("ui.buy.level").format({"level": lv})
		var b: Button = r["buy"]
		if run == null:
			(r["detail"] as Label).text = detail
			b.disabled = true
			continue
		# soft cap: the row shows the cap once it is close; above it the detail turns gold and the price tooltip explains
		var cap := Spending.level_cap(run)
		var over := Spending.over_cap(run, line)
		(r["detail"] as Label).text = tr("ui.buy.detail_cap").format({"detail": detail, "cap": cap}) if lv * 2 >= cap else detail
		var n := Spending.amount(run, line, _mode)
		var cost := Spending.price(run, line, n)
		b.text = NumberFormat.fmt(cost)
		b.tooltip_text = tr("ui.buy.overcap").format({"cap": cap,
			"mult": NumberFormat.fmt(float(GameData.P["upgrade_overcap_growth"]))}) if over else ""
		(r["detail"] as Label).add_theme_color_override("font_color", UiTheme.GOLD if over else UiTheme.TEXT_DIM)
		b.disabled = not Formulas.can_afford(run.moncoin, cost) or RunManager.state == RunManager.State.END


## Auto strip tiles: lock state, switch and tooltip.
func _refresh_auto() -> void:
	for a: Array in AUTO:
		var key: String = a[0]
		var d: Dictionary = _auto[key]
		var b: Button = d["button"]
		var unlocked := _unlocked(str(a[4]))
		b.disabled = not unlocked
		var on := unlocked and bool(Profile.automation[key])
		var sb: StyleBoxFlat
		if not unlocked:
			sb = UiTheme.box(Color(UiTheme.INSET, 0.4), 12, Color(1, 1, 1, 0.14), 1)
		elif on:
			sb = UiTheme.box(Color("#1E4442"), 12, UiTheme.TEAL_BORDER, 1)
		else:
			sb = UiTheme.box(Color("#1C2846"), 12, Color(1, 1, 1, 0.12), 1)
		for st: String in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		(d["knob"] as Control).visible = unlocked
		(d["knob"] as Control).queue_redraw()
		(d["lock"] as Control).visible = not unlocked
		(d["big"] as Label).add_theme_color_override("font_color", UiTheme.TEXT if unlocked else UiTheme.TEXT_DIM)
		(d["small"] as Label).add_theme_color_override("font_color", Color("#7FE3C9") if on else UiTheme.TEXT_DIM)
		b.tooltip_text = tr(a[3]) if unlocked else tr("ui.auto.locked").format({"node": tr(_unlock_name_key(str(a[4])))})


## True when the node (or rebirth node) behind a switch is owned.
func _unlocked(id: String) -> bool:
	if id.begins_with("rb_"):
		return Profile.has_rb(id)
	return Profile.node_level(id) > 0


## String key of the unlocking node's name.
func _unlock_name_key(id: String) -> String:
	return ("rb.%s.name" % id) if id.begins_with("rb_") else ("node.%s.name" % id)
