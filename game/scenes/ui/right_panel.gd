## Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),
## the MajiMon tab (Evolve and Focus / Spread; one MajiMon per class, Round 47), the Fusion tab (Act 2) and the Realm Auto
## strip.
extends Panel

## Buy modes: 1, 10, -1 = Max.
const MODES := [1, 10, -1]
## Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function.
const LINES := [
	["mouse_attack", "cursor", Color("#F7C33C"), Color("#3B2A06"), "ui.buy.detail_dmg", "M"],
	["hero_vitality", "heart", Color("#FF5C6C"), Color("#FFFFFF"), "ui.buy.detail_hp", "V"],
]
## Tabs: label key, icon, key action. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought.
const TABS := [["ui.tab.upgrade", "chevrons", "tab_upgrade"], ["ui.tab.majimon", "person", "tab_majimon"],
	["ui.tab.fusion", "fusion", "tab_fusion"]]
## The tab bar and the top of the pages under it (panel px).
const TAB_RECT := Rect2(18, 16, 344, 58)
const PAGE_TOP := 88.0
## Seconds between two checks of the tab pips.
const PIP_EVERY := 0.25
## Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it.
const AUTO := [
	["strike", "ui.auto.auto", "ui.auto.strike", "ui.auto.strike_tip", "auto_strike"],
	["upgrades", "ui.auto.auto", "ui.auto.upgrades", "ui.auto.upgrades_tip", "auto_upgrade"],
	["cards", "ui.auto.auto", "ui.auto.cards", "ui.auto.cards_tip", "auto_pick_cards"],
	["wave", "ui.auto.auto", "ui.auto.wave", "ui.auto.wave_tip", "auto_wave_start"],
]
## Segments of a class card's Evolve bar (MonCoin progress toward the next Evolve stage).
const EVOLVE_SEGMENTS := 10
## Row background and the blue Evolve button colour.
const ROW_BG := Color("#22305A")
## Side padding inside an Upgrade row.
const ROW_PAD := 10.0
## Gap between a row's tile, texts and buy button.
const ROW_GAP := 12.0
## Width of a row's buy button.
const BUY_W := 104.0
## Largest font size of a row name; it shrinks until the name fits (name_size).
const NAME_MAX := 16
## Smallest font size of a row name.
const NAME_MIN := 11
## Font size of a row's detail line; it shrinks down to DETAIL_MIN until the whole line (the multiplier at its end) fits.
const DETAIL_MAX := 13
## Smallest font size of a row's detail line; a line still too long drops its word and keeps the numbers.
const DETAIL_MIN := 10
const EVOLVE_BLUE := Color("#4A6FD8")

var _tab := 0
var _shown_tab := -1
var _shown_mode := 0
var _mode_buttons: Array[Button] = []
var _tab_nodes: Array[Dictionary] = []   # per tab: {button, icon, label, pip}
var _pip_t := 0.0
var _rows: Dictionary = {}               # upgrade line -> {detail, buy, fn, key}
var _row_sig := ""
var _upgrade_box: VBoxContainer
var _upgrade_scroll: ScrollContainer
var _upgrade_page: Control
var _majimon_page: Control
var _cards_box: VBoxContainer
var _cards: Dictionary = {}              # class id -> widgets
var _card_sig := ""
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
	_fusion_page.position = Vector2(18, PAGE_TOP)
	_fusion_page.size = Vector2(size.x - 36, size.y - PAGE_TOP - 84)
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


## The tab bar: three wide segments (icon and name) in one inset strip. A tab switches on the press itself, glows on
## hover and shows a gold pip when something waits on it; a locked tab shows a lock and "???". The key of a tab is
## named in its tooltip, not on the tab.
func _build_tabs() -> void:
	var strip := PanelContainer.new()
	strip.position = TAB_RECT.position
	strip.size = TAB_RECT.size
	var sb := UiTheme.box(UiTheme.INSET, 18)
	sb.set_content_margin_all(5)
	strip.add_theme_stylebox_override("panel", sb)
	add_child(strip)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	strip.add_child(h)
	for i in TABS.size():
		var spec: Array = TABS[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, TAB_RECT.size.y - 10.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # a tab answers the press, not the release
		b.pressed.connect(func() -> void: _select_tab(i))
		h.add_child(b)
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 7)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		var ic := UiIcon.make(str(spec[1]), UiTheme.TEXT_DIM, 18)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ic)
		var l := UiTheme.label(tr(str(spec[0])), 16, UiTheme.TEXT_DIM, "button")
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(l)
		var pip := Panel.new()
		pip.size = Vector2(10, 10)
		pip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		pip.position = Vector2(-16, 6)
		pip.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.BUTTON_GOLD, 5, UiTheme.INSET, 2))
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.visible = false
		b.add_child(pip)
		_tab_nodes.append({"button": b, "icon": ic, "label": l, "pip": pip})


## Switches tab when it is open.
func _select_tab(i: int) -> void:
	if _tab_open(i):
		_tab = i


## Opens the tab a guide points into (GDD 12.4).
func guide_prepare(id: String) -> void:
	match id:
		"upgrades", "over_cap":
			_select_tab(0)
		"evolve":
			_select_tab(1)


## Screen rectangle of the control a guide points at (empty while it is not on screen yet).
func guide_rect(id: String) -> Rect2:
	guide_prepare(id)   # keep the guide's tab open while it waits (MC Round 23: a tab key hid the row it pointed at)
	var c: Control = null
	match id:
		"upgrades":
			if _rows.has("mouse_attack"):
				c = _rows["mouse_attack"]["panel"]   # the whole row: what it is and its price button
		"evolve":
			var cid := Guide.evolve_class(RunManager.run)
			if _cards.has(cid):
				c = _cards[cid]["evo"]
		"fusion":
			c = _tab_nodes[2]["button"]
		"auto_strike":
			c = _auto["strike"]["button"]
		"over_cap":
			var line := Guide.over_cap_line(RunManager.run)
			if _rows.has(line):
				c = _rows[line]["panel"]
	if c == null or not c.is_visible_in_tree():
		return Rect2()
	var p := c.get_parent()
	while p != null and not (p is ScrollContainer):
		p = p.get_parent()
	if p is ScrollContainer:
		(p as ScrollContainer).ensure_control_visible(c)
	return c.get_global_rect()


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
		var b: Button = t["button"]
		var fill := UiTheme.box(UiTheme.TILE_ACTIVE, 14, UiTheme.GOLD, 0) if active else UiTheme.box(Color(1, 1, 1, 0.0), 14)
		if active:
			fill.border_width_bottom = 3
		var hover := fill if active or not open else UiTheme.box(Color(1, 1, 1, 0.08), 14)
		b.add_theme_stylebox_override("normal", fill)
		b.add_theme_stylebox_override("hover", hover)
		b.add_theme_stylebox_override("pressed", hover)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if open and not active else Control.CURSOR_ARROW
		var col := UiTheme.TEXT if active else (UiTheme.TEXT_DIM if open else Color(UiTheme.TEXT_DIM, 0.55))
		var ic: UiIcon = t["icon"]
		ic.kind = str(TABS[i][1]) if open else "lock"
		ic.color = UiTheme.GOLD if active else col
		ic.queue_redraw()
		var l: Label = t["label"]
		l.text = tr(str(TABS[i][0])) if open or i < 2 else tr("ui.tab.locked")
		l.add_theme_color_override("font_color", col)
		b.tooltip_text = tr("ui.tab.tip").format({"name": tr(str(TABS[i][0])), "key": GameSettings.key_text(str(TABS[i][2]))}) \
			if open else tr("ui.tab.locked_tip")
	_upgrade_page.visible = _tab == 0
	_majimon_page.visible = _tab == 1
	_fusion_page.visible = _tab == 2


## True when a tab that is not shown has something to buy: an affordable upgrade level (Upgrade), an affordable Evolve
## (MajiMon), a Fusion that can be made (Fusion). A tab whose buying is automated shows no pip.
func tab_waiting(i: int) -> bool:
	var run := RunManager.run
	if run == null or i == _tab or not _tab_open(i) or RunManager.state == RunManager.State.END:
		return false
	match i:
		0:
			if _unlocked("auto_upgrade") and bool(Profile.automation["upgrades"]):
				return false
			var lines: Array[String] = []
			for spec: Array in LINES:
				lines.append(str(spec[0]))
			lines.append_array(Spending.class_lines(run))
			lines.append_array(Spending.fusion_lines(run))
			for line in lines:
				if not Spending.at_cap(run, line) and Formulas.can_afford(run.moncoin, Spending.price(run, line, 1)):
					return true
			return false
		1:
			for c: Dictionary in GameData.classes:
				var cid := str(c["id"])
				if Spending.can_evolve(run, cid) and Formulas.can_afford(run.moncoin, Spending.evolve_price(run, cid)):
					return true
			return false
	for f: Dictionary in GameData.fusions:
		if FusionTable.can_fuse(run, str(f["id"])):
			return true
	return false


## Upgrade tab: x1/x10/Max and a scrolling list of rows.
func _build_upgrade_page() -> void:
	_upgrade_page = Control.new()
	_upgrade_page.position = Vector2(18, PAGE_TOP)
	_upgrade_page.size = Vector2(size.x - 36, size.y - PAGE_TOP - 84)
	add_child(_upgrade_page)
	var modes := _build_modes()
	modes.size = Vector2(_upgrade_page.size.x, 44)
	_upgrade_page.add_child(modes)
	var sc := _scroll(Vector2(0, 54), Vector2(_upgrade_page.size.x, _upgrade_page.size.y - 54))
	_upgrade_scroll = sc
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


## Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open, a class evolves: its Power row
## becomes "<Evolved> Power" in place; a Fusion recipe is bought: its Fusion Power row joins; Round 56 E).
func _sync_upgrade_rows() -> void:
	var run := RunManager.run
	var extra: Array[String] = [] if run == null else Spending.class_lines(run)
	if run != null:
		extra.append_array(Spending.fusion_lines(run))
	var sig := ",".join(extra)
	if run != null:
		for cid in run.present_classes():
			sig += "|" + cid if run.is_evolved(cid) else ""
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
	var skl := extra.filter(func(l: String) -> bool: return l.begins_with("sk:"))
	if not power.is_empty():
		_upgrade_box.add_child(_section(tr("ui.upgrade.power")))
		for line: String in power:
			var cid := line.substr(3)
			_upgrade_box.add_child(_make_row(line, _icon_tile_majimon(cid),
				tr("upgrade.class_power.name").format({"class": tr("class.%s.%s" % [cid, "evo" if run.is_evolved(cid) else "base"])}),
				"ui.buy.detail_dmg", "M"))
	var fus := extra.filter(func(l: String) -> bool: return l.begins_with("fp:"))
	if not fus.is_empty():   # Fusion Power (GDD 4.5, Round 56 E): one row per recipe bought this run, no cap
		_upgrade_box.add_child(_section(tr("ui.upgrade.fusion")))
		for line: String in fus:
			var fid := line.substr(3)
			_upgrade_box.add_child(_make_row(line, _icon_tile_fusion(fid),
				tr("ui.upgrade.fusion_row").format({"name": tr("fusion.%s.name" % fid)}), "ui.buy.detail_fusion", "F"))
	if not skl.is_empty():   # Skill Mastery (GDD 5.4.1): a costly, class-specific sink
		_upgrade_box.add_child(_section(tr("ui.upgrade.skills")))
		for line: String in skl:
			var cid := line.substr(3)
			_upgrade_box.add_child(_make_row(line, _icon_tile_majimon(cid),
				tr("upgrade.skill_mastery.name").format({"class": tr("class.%s.base" % cid)}), "ui.buy.detail_skill", "S"))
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
		b.pressed.connect(func() -> void:
			Profile.buy_mode = MODES[i]
			SaveManager.request_save())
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


## Icon tile with a Fusion's body.
func _icon_tile_fusion(fid: String, sz := 42.0) -> Control:
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(sz, sz)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_DARK, 12))
	tile.draw.connect(func() -> void: Visuals.draw_fusion(tile, fid, tile.size * 0.5 + Vector2(0, 2), sz / 44.0))
	return tile


## Icon tile with the class's placeholder Majimon (Evolved look once it evolved).
func _icon_tile_majimon(cid: String, sz := 42.0) -> Control:
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(sz, sz)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.TILE_DARK, 12))
	tile.draw.connect(func() -> void:
		var run := RunManager.run
		var evo := run != null and run.is_evolved(cid)
		Visuals.draw_majimon(tile, cid, evo, tile.size * 0.5, sz / 32.0))
	return tile


## One upgrade row: icon tile, name, level detail and the gold buy button.
func _make_row(line: String, tile: Control, title: String, detail_key: String, fn: String) -> Control:
	var pc := PanelContainer.new()
	var rs := UiTheme.box(ROW_BG, 16, Color(1, 1, 1, 0.08), 1)
	rs.content_margin_left = ROW_PAD
	rs.content_margin_right = ROW_PAD
	rs.content_margin_top = 6
	rs.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", rs)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(ROW_GAP))
	pc.add_child(h)
	h.add_child(tile)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", -2)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(texts)
	var name_l := UiTheme.label(title, 16, UiTheme.TEXT, "button")
	name_l.clip_text = true
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# a long name ("NajiMon Skill Mastery") gets a smaller font instead of being cut, also with the scrollbar showing
	name_l.add_theme_font_size_override("font_size", name_size(title, name_room(tile.custom_minimum_size.x)))
	texts.add_child(name_l)
	# the detail never widens the row: whatever its text, the buy buttons of every row stay on screen (MC Round 53)
	var detail := UiTheme.label("", DETAIL_MAX, UiTheme.TEXT_DIM)
	detail.clip_text = true
	detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	texts.add_child(detail)
	var buy := _gold_button(Vector2(BUY_W, 40))
	buy.pressed.connect(func() -> void: _buy(line))
	h.add_child(buy)
	_rows[line] = {"detail": detail, "buy": buy, "fn": fn, "key": detail_key, "panel": pc, "name": name_l,
		"tile_w": tile.custom_minimum_size.x}
	return pc


## Width left for a row's name and detail next to a tile of this width, with the scrollbar showing.
func name_room(tile_w: float) -> float:
	var bar := 0.0 if _upgrade_scroll == null else _upgrade_scroll.get_v_scroll_bar().get_combined_minimum_size().x
	return _upgrade_page.size.x - bar - 2.0 * ROW_PAD - tile_w - 2.0 * ROW_GAP - BUY_W


## Largest font size (NAME_MAX down to NAME_MIN) at which a row name fits the room.
func name_size(title: String, room: float) -> int:
	var f := UiTheme.font("button")
	for fs in range(NAME_MAX, NAME_MIN, -1):
		if f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room:
			return fs
	return NAME_MIN


## Largest font size (DETAIL_MAX down to DETAIL_MIN) at which a row's detail line fits the room; 0 when it does not
## fit even at DETAIL_MIN (MC Round 57: "Lv 109/120 · dmg ×22...." was cut at the multiplier).
func detail_size(text: String, room: float) -> int:
	var f := UiTheme.font("body")
	for fs in range(DETAIL_MAX, DETAIL_MIN - 1, -1):
		if f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= room:
			return fs
	return 0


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


## MajiMon tab: a card per unlocked class (no buying: one MajiMon per class, Round 47 A).
func _build_majimon_page() -> void:
	_majimon_page = Control.new()
	_majimon_page.position = Vector2(18, PAGE_TOP)
	_majimon_page.size = Vector2(size.x - 36, size.y - PAGE_TOP - 84)
	_majimon_page.visible = false
	add_child(_majimon_page)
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


## One class card: icon, name, kit line, Focus / Spread, then the Evolve area: a "?" before the class's Evolve node, after
## it the MonCoin bar (10 segments) and the Evolve button (Round 47 B).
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
	# Focus / Spread switch for the volley (GDD 4.2); every class has it from the start (Round 49)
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
	var unknown := UiTheme.label(tr("ui.majimon.evolve_unknown"), 22, UiTheme.TEXT_DIM, "button")
	unknown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unknown.mouse_filter = Control.MOUSE_FILTER_IGNORE   # no hint: the player should not know what is coming (Round 49)
	v.add_child(unknown)
	var segs := Control.new()
	segs.custom_minimum_size = Vector2(0, 8)
	segs.draw.connect(func() -> void: _draw_segments(segs, cid))
	v.add_child(segs)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 8)
	v.add_child(btns)
	var evo := Button.new()
	evo.custom_minimum_size = Vector2(0, 40)
	evo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	evo.focus_mode = Control.FOCUS_NONE
	evo.add_theme_font_size_override("font_size", 15)
	evo.tooltip_text = tr("ui.majimon.evolve_tip")
	evo.pressed.connect(func() -> void:
		if RunManager.run != null and RunManager.state != RunManager.State.END and Spending.evolve(RunManager.run, cid):
			_flash(pc))
	btns.add_child(evo)
	_cards[cid] = {"panel": pc, "sub": sub, "status": status, "mode": mode, "segs": segs, "evo": evo, "unknown": unknown,
		"tile": tile}
	return pc


## Evolve bar: EVOLVE_SEGMENTS segments filled by the MonCoin held toward the Evolve price (gold when affordable).
func _draw_segments(c: Control, cid: String) -> void:
	var run := RunManager.run
	var price := INF if run == null else Spending.evolve_price(run, cid)
	var share := 0.0 if run == null or price <= 0.0 else clampf(run.moncoin / price, 0.0, 1.0)
	var filled_n := EVOLVE_SEGMENTS if run != null and Formulas.can_afford(run.moncoin, price) \
		else mini(EVOLVE_SEGMENTS - 1, int(share * EVOLVE_SEGMENTS))
	var gap := 3.0
	var w := (c.size.x - gap * (EVOLVE_SEGMENTS - 1)) / EVOLVE_SEGMENTS
	var col := Visuals.element_color(str(GameData.class_by_id[cid]["element"]))
	var ready := filled_n >= EVOLVE_SEGMENTS
	for i in EVOLVE_SEGMENTS:
		var sb := UiTheme.box((UiTheme.GOLD if ready else col) if i < filled_n else UiTheme.INSET, 4)
		c.draw_style_box(sb, Rect2(Vector2(i * (w + gap), 0), Vector2(w, c.size.y)))


## Refreshes one class card.
func _refresh_card(cid: String) -> void:
	var d: Dictionary = _cards[cid]
	var run := RunManager.run
	var ended := run == null or RunManager.state == RunManager.State.END
	var evolved := run != null and run.is_evolved(cid)   # Round 56 E: Evolve is bought once
	var sub_text := tr("class.%s.hit_type" % cid)
	if evolved:
		sub_text += " · " + tr("ui.majimon.on_field").format({"form": tr("class.%s.evo" % cid)})
	(d["sub"] as Label).text = sub_text
	var known := Profile.evolve_unlocked(cid)
	var price := INF if run == null or not known else Spending.evolve_price(run, cid)
	var can := known and not ended and Spending.can_evolve(run, cid) and Formulas.can_afford(run.moncoin, price)
	var status: Label = d["status"]
	status.text = ""
	var ps := UiTheme.box(Color("#27366A") if can else ROW_BG, 18, UiTheme.BUTTON_GOLD if can else Color(1, 1, 1, 0.08), 3 if can else 1)
	ps.content_margin_left = 12
	ps.content_margin_right = 12
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	(d["panel"] as PanelContainer).add_theme_stylebox_override("panel", ps)
	(d["unknown"] as Control).visible = not known
	(d["segs"] as Control).visible = known and not evolved
	var evo: Button = d["evo"]
	evo.visible = known
	if known:
		evo.text = tr("ui.majimon.evolved_done") if evolved else tr("ui.majimon.evolve_cost").format({"cost": NumberFormat.fmt(price)})
	evo.disabled = not can
	var es := UiTheme.box(EVOLVE_BLUE if can else Color(UiTheme.INSET, 0.6), 12)
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		evo.add_theme_stylebox_override(st, es)
	evo.add_theme_color_override("font_color", UiTheme.TEXT)
	evo.add_theme_color_override("font_disabled_color", UiTheme.TEXT_DIM)
	_refresh_mode(d["mode"], cid, run != null)
	(d["segs"] as Control).queue_redraw()
	(d["tile"] as Control).queue_redraw()


## Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden only outside a run.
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


## Realm Auto strip: one switch tile per AUTO row at the bottom.
func _build_auto_strip() -> void:
	var w := (size.x - 36.0 - 6.0 * (AUTO.size() - 1)) / AUTO.size()
	for i in AUTO.size():
		var a: Array = AUTO[i]
		var key: String = a[0]
		var b := Button.new()
		b.position = Vector2(18 + i * (w + 6), size.y - 70)
		b.size = Vector2(w, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			if key == "strike":
				RunManager.toggle_auto_strike()   # the same switch as a right click in the field
				return
			Profile.automation[key] = not bool(Profile.automation[key])
			SaveManager.request_save()
			if key == "cards":
				RunManager.auto_pick_cards())
		add_child(b)
		var small := UiTheme.label(tr(a[1]), 11, UiTheme.TEXT_DIM)
		small.position = Vector2(8, 6)
		b.add_child(small)
		var big := UiTheme.label(tr(a[2]), 13, UiTheme.TEXT, "body_heavy")
		big.position = Vector2(8, 26)
		b.add_child(big)
		var knob := Control.new()   # switch in the top right corner; the name has the whole second line
		knob.position = Vector2(w - 32, 7)
		knob.size = Vector2(24, 13)
		knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
		knob.draw.connect(func() -> void: _draw_switch(knob, key))
		b.add_child(knob)
		var lock := UiIcon.make("lock", UiTheme.TEXT_DIM, 13)
		lock.position = Vector2(w - 22, 7)
		b.add_child(lock)
		_auto[key] = {"button": b, "knob": knob, "lock": lock, "small": small, "big": big}


## Draws an on/off switch.
func _draw_switch(c: Control, key: String) -> void:
	var on := bool(Profile.automation.get(key, true))
	var track := UiTheme.box(Color("#3FB98F") if on else Color("#3A4566"), 8)
	c.draw_style_box(track, Rect2(Vector2.ZERO, c.size))
	var r := c.size.y * 0.5 - 2.0
	var x := c.size.x - r - 2.0 if on else r + 2.0
	c.draw_circle(Vector2(x, c.size.y * 0.5), r, Color.WHITE if on else Color("#A3B0CF"))


## Buys the current mode amount of a line; Max falls back to one level when that one is affordable (MC 13 Dec 2026:
## Max must never sit idle while a level can be bought).
func _buy(line: String) -> void:
	var run := RunManager.run
	if run == null or RunManager.state == RunManager.State.END:
		return
	if Spending.buy_upgrade(run, line, Spending.amount(run, line, Profile.buy_mode)) \
			or (Profile.buy_mode < 0 and Spending.buy_upgrade(run, line, 1)):
		_flash(_rows[line]["panel"])


## Purchase feedback: the row or card just bought from lights up for a moment (only for the player's own clicks).
func _flash(c: Control) -> void:
	Audio.play(&"buy")
	c.modulate = Color(1.45, 1.35, 1.1)
	c.create_tween().tween_property(c, "modulate", Color.WHITE, 0.22)


## Restyles the x1/x10/Max buttons after a mode change.
func _style_modes() -> void:
	for j in _mode_buttons.size():   # one bar on the Upgrade tab, one on the MajiMon tab
		var b := _mode_buttons[j]
		if MODES[j % MODES.size()] == Profile.buy_mode:
			UiTheme.make_gold(b, 11)
		else:
			for st: String in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
			b.add_theme_color_override("font_hover_color", UiTheme.TEXT)


## Refreshes tabs, prices, levels, cards and switch states.
func _process(delta: float) -> void:
	if not _tab_open(_tab):
		_tab = 0
	_pip_t -= delta
	if _pip_t <= 0.0:
		_pip_t = PIP_EVERY
		for i in _tab_nodes.size():
			(_tab_nodes[i]["pip"] as Control).visible = tab_waiting(i)
	var sig_tab := _tab * 4 + (1 if _majimon_open() else 0) + (2 if FusionTable.unlocked() else 0)
	if sig_tab != _shown_tab:
		_shown_tab = sig_tab
		_style_tabs()
	if Profile.buy_mode != _shown_mode:
		_shown_mode = Profile.buy_mode
		_style_modes()
	if _tab == 0:
		_sync_upgrade_rows()
		_refresh_rows()
	elif _tab == 2:
		_fusion_page.call("refresh")
	else:
		_sync_cards()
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
			"S":
				mult = Formulas.skill_mastery_mult(lv)
			"F":
				mult = Formulas.fusion_units(lv)
		var b: Button = r["buy"]
		if run == null:
			(r["detail"] as Label).text = tr("ui.buy.level").format({"level": lv, "cap": int(GameData.P["upgrade_cap_base"])})
			b.disabled = true
			continue
		# hard cap (Round 47 F): "Lv n/cap"; at the cap the row stops, turns gold and points to the Upgrade Cap Node
		var cap := Spending.line_cap(run, line)
		var full := Spending.at_cap(run, line)
		# an uncapped row (Fusion Power) always uses its own text: it has no "/cap" to show (AG R56-E)
		var detail := tr(str(r["key"])).format({"level": lv, "cap": cap, "mult": NumberFormat.fmt(mult)}) \
			if lv > 0 or cap >= Spending.NO_CAP else tr("ui.buy.level").format({"level": lv, "cap": cap})
		var shown_lv := lv
		# an Evolved row reads as a fresh row on top of its base levels: "Lv 0/40 · +30 base" (Round 56 E)
		var base_lv := int(run.evo_base.get(line.trim_prefix("cp:"), 0)) if line.begins_with("cp:") and run.is_evolved(line.trim_prefix("cp:")) else 0
		if base_lv > 0:
			shown_lv = maxi(0, lv - base_lv)
			cap -= base_lv
			detail = tr("ui.buy.detail_evolved").format({"level": shown_lv, "cap": cap, "base": base_lv})
		var line_text := tr("ui.buy.detail_at_cap").format({"cap": cap}) if full else detail
		var room := name_room(float(r["tile_w"]))   # measured now: the scrollbar may have come since the row was built
		var fs := detail_size(line_text, room)
		if fs == 0 and not full and base_lv == 0 and lv > 0 and cap < Spending.NO_CAP:   # still too long: numbers only
			line_text = tr("ui.buy.detail_short").format({"level": lv, "cap": cap, "mult": NumberFormat.fmt(mult)})
			fs = detail_size(line_text, room)
		(r["detail"] as Label).text = line_text
		(r["detail"] as Label).add_theme_font_size_override("font_size", fs if fs > 0 else DETAIL_MIN)
		(r["detail"] as Label).add_theme_color_override("font_color", UiTheme.GOLD if full else UiTheme.TEXT_DIM)
		b.tooltip_text = tr("ui.buy.at_cap").format({"cap": cap}) if full else ""
		(r["panel"] as Control).tooltip_text = b.tooltip_text   # the short row text + the full hint on hover
		if full:
			b.text = tr("ui.nodes.max")
			b.disabled = true
			continue
		var n := Spending.amount(run, line, Profile.buy_mode)
		var cost := Spending.price(run, line, n)
		if Profile.buy_mode < 0 and n > 1 and not Formulas.can_afford(run.moncoin, cost):
			cost = Spending.price(run, line, 1)   # the button shows what a click buys (see _buy)
		b.text = NumberFormat.fmt(cost)
		b.disabled = not Formulas.can_afford(run.moncoin, cost) or RunManager.state == RunManager.State.END


## Auto strip tiles: lock state, switch and tooltip.
func _refresh_auto() -> void:
	for a: Array in AUTO:
		var key: String = a[0]
		var d: Dictionary = _auto[key]
		var b: Button = d["button"]
		var unlocked := _unlocked(str(a[4]))
		b.disabled = not unlocked
		var on := unlocked and bool(Profile.automation.get(key, true))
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
		(d["small"] as Label).text = tr(str(a[1]))
		(d["small"] as Label).add_theme_color_override("font_color", Color("#7FE3C9") if on else UiTheme.TEXT_DIM)
		var tip := tr(a[3])
		if key == "strike":
			tip = tip.format({"rate": NumberFormat.fmt(RunManager.auto_strike_rate() if RunManager.run != null
				else Formulas.auto_strike_rate(Profile.node_level("auto_strike")))})
		b.tooltip_text = tip if unlocked else _locked_tip(str(a[4]))


## True when the node (or rebirth node) behind a switch is owned.
func _unlocked(id: String) -> bool:
	if id.begins_with("rb_"):
		return Profile.has_rb(id)
	return Profile.node_level(id) > 0


## Tooltip of a locked Auto tile: the Node that unlocks it; a later unlock (not in the Node Tree) says so without naming
## it before the first Rebirth (no Act 1 spoiler; MC Round 3 could not find the Auto Majimon node).
func _locked_tip(id: String) -> String:
	if id.begins_with("rb_") and Profile.rebirths == 0:
		return tr("ui.auto.locked_later")
	return tr("ui.auto.locked").format({"node": tr(_unlock_name_key(id))})


## String key of the unlocking node's name.
func _unlock_name_key(id: String) -> String:
	return ("rb.%s.name" % id) if id.begins_with("rb_") else ("node.%s.name" % id)
