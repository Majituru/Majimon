## Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card.
extends Control

## Select Card was pressed (the Realm opens the Card Pick layer).
signal cards_requested
## The Merchant button was pressed.
signal shop_requested

## Seconds the Retreat button stays armed after its first click.
const RETREAT_ARM_S := 3.0

var _region_swatch: Panel
var _region: Label
var _floor: Label
var _zone: PanelContainer
var _resolve: PanelContainer        # Resolve stacks of this run (hidden at 0; the tooltip explains it)
var _shop_btn: Button               # Merchant: shown while an offer waits (GDD 5.4.1)
var _skill_btn: Dictionary = {}     # hero skill id -> Button (GDD 3.10)
var _skill_shade: Dictionary = {}   # hero skill id -> Panel that covers the button while it cools down
var _skill_time: Dictionary = {}    # hero skill id -> Label with the seconds left
var _wave: Label
var _rage: PanelContainer
var _segments: Control
var _retreat_button: Button
var _retreat_arm := 0.0   # seconds the Retreat button stays armed after its first click
var _coins: Dictionary = {}          # currency -> Label
var _mc_pill: Control
var _rc_pill: Control
var _notice: PanelContainer
var _notice_label: Label
var _notice_tile: Panel
var _notice_ok: Control
var _notice_warn: Control
var _notice_t := 0.0
var _hp_text: Label
var _regen: Label
var _armor: Label
var _shield: Control
var _hp_fill: Panel
var _hp_back: Panel
var _st_text: Label
var _st_drain: Label
var _fatigue: PanelContainer      # Late Fatigue badge: countdown in the last minute before it starts, then the drain multiplier
var _buy_run: RunState = null     # no-purchase hint: the run it watches, MonCoin seen, run time of the last purchase, shown
var _buy_mc := 0.0
var _buy_t := 0.0
var _buy_hinted := false
var _st_fill: Panel
var _st_back: Panel
var _st_warned := false              # the low-Stamina notice fired for this stretch
var _select: Button
var _badge: Label
var _bounce := 0.0
var _auto_card: PanelContainer
var _auto_label: Label
var _auto_tile: Panel
var _auto_t := 0.0
var _start: Button                   # Start Wave: shown during the Revive stop (GDD 2.4)
var _distribute: Button              # Auto-distribute under Start Floor: spends the purse cheapest first (decision 13 Dec 2026 (4))
var _start_note: Label
var _tip: HintBubble                 # field hints: click, boss pass, blitz, MutateCoin (GDD 12.4)
var _panel_tip: HintBubble           # hints that point at the right panel: buy, upgrades, evolve


## Builds the HUD widgets.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_floor_card()
	_build_wave_card()
	_build_buttons()
	_build_coins()
	_build_notice()
	_build_hp_card()
	_build_select_card()
	_build_skills()
	_build_shop_button()
	_build_start_floor()
	# hints sit in the empty strip above the bottom card, never over the enemy lane (GDD 12.4)
	_tip = HintBubble.make(Vector2(16, 512), 340)
	add_child(_tip)
	_panel_tip = HintBubble.make(Vector2(Visuals.FIELD_SIZE.x - 16 - 260, 512), 260)
	add_child(_panel_tip)
	EventBus.boss_killed.connect(func(_f: int, first: bool) -> void:
		if first:
			_tip.show_once("mutatecoin"))
	EventBus.boss_passed.connect(_on_boss_passed)
	EventBus.rebirth_right_earned.connect(func(rights: int) -> void: _notify(tr("ui.rebirth.right_earned").format({"count": rights})))
	EventBus.blitz_finished.connect(_on_blitz_finished)
	EventBus.boss_charge.connect(_on_boss_charge)
	EventBus.auto_strike_toggled.connect(_on_auto_strike)
	EventBus.ware_bought.connect(func(wid: String) -> void: _notify(tr("ui.shop.bought").format({"ware": tr("ware.%s.name" % wid)})))
	EventBus.chest_opened.connect(_on_chest_opened)
	EventBus.class_evolved.connect(_on_class_evolved)
	EventBus.boss_ability.connect(func(id: String) -> void: _notify(tr("boss_ability.%s.name" % id), true))
	EventBus.boss_phase.connect(func() -> void: _notify(tr("ui.hud.boss_phase"), true))
	EventBus.card_earned.connect(_on_card_earned)
	EventBus.card_picked.connect(_on_card_picked)


## A floating card at a rect.
func _card(pos: Vector2, sz: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.position = pos
	pc.size = sz
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_theme_stylebox_override("panel", UiTheme.card(18))
	add_child(pc)
	return pc


## Region swatch, region name, floor number and zone badge.
func _build_floor_card() -> void:
	var pc := _card(Vector2(16, 16), Vector2(300, 68))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	pc.add_child(h)
	_region_swatch = Panel.new()
	_region_swatch.custom_minimum_size = Vector2(40, 40)
	_region_swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_region_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_region_swatch)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	_region = UiTheme.label("", 13, UiTheme.TEXT_DIM)
	_region.clip_text = true
	v.add_child(_region)
	var row := HBoxContainer.new()   # the badge sits beside the floor number so the region name keeps the full width
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_floor = UiTheme.label("", 24, UiTheme.TEXT, "title")
	row.add_child(_floor)
	_zone = UiTheme.pill("", UiTheme.BLITZ, 14, true)
	_zone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_zone)


## Merchant button under Select Card: visible while an offer waits; opens the Merchant layer.
func _build_shop_button() -> void:
	_shop_btn = Button.new()
	_shop_btn.position = Vector2(Visuals.FIELD_SIZE.x - 16 - 136, 184)
	_shop_btn.size = Vector2(136, 40)
	_shop_btn.text = tr("ui.shop.button")
	_shop_btn.icon = Visuals.icon("merchant")
	for st: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		_shop_btn.add_theme_color_override(st, Color.WHITE)
	_shop_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shop_btn.focus_mode = Control.FOCUS_NONE
	_shop_btn.tooltip_text = tr("ui.shop.subtitle")
	var sb := UiTheme.box(UiTheme.TILE_ACTIVE, 14, UiTheme.GOLD, 2)   # the Select Card look: dark tile, gold rim
	sb.content_margin_left = 8
	sb.content_margin_right = 10
	_shop_btn.add_theme_stylebox_override("normal", sb)
	var hv := sb.duplicate() as StyleBoxFlat
	hv.bg_color = UiTheme.TILE_ACTIVE.lightened(0.12)
	_shop_btn.add_theme_stylebox_override("hover", hv)
	_shop_btn.add_theme_stylebox_override("pressed", hv)
	_shop_btn.add_theme_color_override("font_color", UiTheme.GOLD)
	_shop_btn.add_theme_color_override("font_hover_color", UiTheme.GOLD.lightened(0.2))
	_shop_btn.add_theme_color_override("font_pressed_color", UiTheme.GOLD)
	_shop_btn.pressed.connect(func() -> void: shop_requested.emit())
	_shop_btn.visible = false
	add_child(_shop_btn)


## Auto-distribute: spends the MonCoin cheapest first (Spending.distribute) and sounds the buy.
func _on_distribute() -> void:
	if RunManager.run != null and Spending.distribute(RunManager.run):
		Audio.play(&"buy")


## Start Wave (GDD 2.4): a large gold button in the middle of the field during the Revive stop, with one line above it
## and Auto-distribute under it.
func _build_start_floor() -> void:
	_start = Button.new()
	_start.text = tr("ui.hud.start_wave")
	_start.size = Vector2(240, 64)
	_start.position = Vector2((Visuals.FIELD_SIZE.x - _start.size.x) * 0.5, 404)   # above the hint bubbles
	_start.pivot_offset = _start.size * 0.5
	_start.focus_mode = Control.FOCUS_NONE
	_start.add_theme_font_size_override("font_size", 26)
	UiTheme.make_gold(_start)
	_start.pressed.connect(RunManager.leave_prep)
	_start.visible = false
	add_child(_start)
	_distribute = Button.new()
	_distribute.text = tr("ui.hud.auto_distribute")
	_distribute.tooltip_text = tr("ui.hud.auto_distribute_tip")
	_distribute.size = Vector2(200, 36)
	_distribute.position = Vector2((Visuals.FIELD_SIZE.x - _distribute.size.x) * 0.5, 474)   # under Start, above the hint bubbles
	_distribute.focus_mode = Control.FOCUS_NONE
	_distribute.add_theme_font_size_override("font_size", 17)
	_distribute.pressed.connect(_on_distribute)
	_distribute.visible = false
	add_child(_distribute)
	_start_note = UiTheme.label(tr("ui.climb.prep"), 16, UiTheme.TEXT, "body_heavy")
	_start_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_start_note.size = Vector2(Visuals.FIELD_SIZE.x, 24)
	_start_note.position = Vector2(0, 372)
	_start_note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_start_note.add_theme_constant_override("outline_size", 6)
	_start_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_start_note.visible = false
	add_child(_start_note)


## Hero skill bar (GDD 3.10): one button per unlocked skill at the right end of the strip above the bottom card;
## the shade shrinks as the cooldown runs out. Skills are used by hand: a click here or the skill's key.
func _build_skills() -> void:
	for i in HeroSkills.IDS.size():
		var id := HeroSkills.IDS[i]
		var look: Array = HeroSkills.LOOK[id]
		var b := Button.new()
		b.position = Vector2(Visuals.FIELD_SIZE.x - 16 - (HeroSkills.IDS.size() - i) * 60 + 8, 456)
		b.size = Vector2(52, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_contents = true
		UiTheme.make_icon_button(b, Color("#24335A"), Color(look[1], 0.75))
		var ic := UiIcon.make(str(look[0]), look[1], 32)
		ic.texture = Visuals.icon("skill_" + id)
		ic.position = Vector2(10, 3)
		b.add_child(ic)
		var key := UiTheme.label("", 10, UiTheme.TEXT_DIM)
		key.name = "Key"
		key.position = Vector2(0, 35)
		key.size = Vector2(52, 14)
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(key)
		var shade := Panel.new()   # rounded like the button, so the cooldown cover keeps its corners
		shade.add_theme_stylebox_override("panel", UiTheme.box(Color(0.03, 0.05, 0.12, 0.72), 13, Color(0, 0, 0, 0), 0))
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(shade)
		var secs := UiTheme.label("", 17, UiTheme.TEXT, "title")
		secs.position = Vector2(0, 12)
		secs.size = Vector2(52, 24)
		secs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		secs.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(secs)
		b.pressed.connect(func() -> void: RunManager.use_skill(id))
		add_child(b)
		_skill_btn[id] = b
		_skill_shade[id] = shade
		_skill_time[id] = secs


## Skill buttons: hidden until unlocked; cooldown shade and seconds; a bright border while the timed effect lasts.
func _update_skills() -> void:
	var P := GameData.P
	for id: String in _skill_btn:
		var b: Button = _skill_btn[id]
		b.visible = HeroSkills.unlocked(id)
		if not b.visible:
			continue
		var cd := float(RunManager.skills.cd[id])
		var total := HeroSkills.cooldown(id)
		var shade: Panel = _skill_shade[id]
		shade.visible = cd > 0.0
		shade.position = Vector2(0, 52.0 * (1.0 - cd / total))
		shade.size = Vector2(52, 52.0 * cd / total)
		(_skill_time[id] as Label).text = str(ceili(cd)) if cd > 0.0 else ""
		(b.get_node("Key") as Label).text = GameSettings.key_text("skill_" + id)
		b.modulate = Color.WHITE if cd <= 0.0 and RunManager.skill_usable(id) else Color(1, 1, 1, 0.62)
		if float(RunManager.skills.left.get(id, 0.0)) > 0.0:
			b.modulate = Color(1.25, 1.25, 1.1)
		var desc := tr("ui.skill.%s.desc" % id).format({
			"seconds": NumberFormat.fmt(float(P.get("skill_%s_s" % id, P["skill_nova_seconds"]))),
			"pct": NumberFormat.fmt(100.0 * float(P["skill_rally_bonus" if id == "rally" else "skill_guard_dr"])),
			"heal": NumberFormat.fmt(100.0 * float(P["skill_guard_heal"]))})
		b.tooltip_text = tr("ui.skill.tip").format({"name": tr("ui.skill.%s.name" % id), "key": GameSettings.key_text("skill_" + id),
			"cd": NumberFormat.fmt(total), "desc": desc})


## Floor label (enemies left of the stream), rage badge and progress bar.
func _build_wave_card() -> void:
	var pc := _card(Vector2(332, 16), Vector2(300, 68))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	_wave = UiTheme.label("", 16, UiTheme.TEXT, "button")
	_wave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_wave)
	_rage = UiTheme.pill(tr("ui.hud.wave_rage"), UiTheme.HP, 13, true)
	h.add_child(_rage)
	_segments = Control.new()
	_segments.custom_minimum_size = Vector2(0, 10)
	_segments.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_segments.draw.connect(_draw_segments)
	v.add_child(_segments)


## Retreat and Pause buttons (top right).
func _build_buttons() -> void:
	var specs := [
		["flag", UiTheme.RETREAT, Color("#B4475F"), "ui.hud.retreat"],
		["pause", Color("#24335A"), Color(1, 1, 1, 0.14), "ui.hud.paused"],
	]
	for i in specs.size():
		var sp: Array = specs[i]
		var b := Button.new()
		b.position = Vector2(780 + i * 56, 16)
		b.size = Vector2(48, 48)
		b.tooltip_text = [tr("ui.hud.retreat_tip"),
			tr("ui.tab.tip").format({"name": tr("ui.key.pause"), "key": GameSettings.key_text("pause")})][i]
		UiTheme.make_icon_button(b, sp[1], sp[2])
		var ic := UiIcon.make(str(sp[0]), Color("#FF9DB0") if i == 0 else UiTheme.TEXT, 22)
		ic.position = Vector2(13, 13)
		b.add_child(ic)
		add_child(b)
		match i:
			0:
				_retreat_button = b
				b.pressed.connect(_on_retreat_pressed)
			1:
				b.pressed.connect(func() -> void: RunManager.paused = not RunManager.paused)


## Retreat ends the run, and its button sits beside Pause: the first click arms it (a notice asks for a second one),
## a second click within RETREAT_ARM_S retreats.
func _on_retreat_pressed() -> void:
	if _retreat_arm > 0.0:
		_retreat_arm = 0.0
		RunManager.retreat()
		return
	_retreat_arm = RETREAT_ARM_S
	_notify(tr("ui.hud.retreat_confirm"), true)


## MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills, then the Resolve badge.
func _build_coins() -> void:
	var h := HBoxContainer.new()
	h.position = Vector2(16, 96)
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(h)
	for spec: Array in [["moncoin", UiTheme.MONCOIN], ["nodecoin", UiTheme.NODECOIN], ["mutatecoin", UiTheme.MUTATECOIN],
			["rebirthcoin", UiTheme.REBIRTHCOIN]]:
		var pc := PanelContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_PASS
		pc.tooltip_text = tr("ui.currency.%s" % spec[0])
		var sb := UiTheme.box(Color(UiTheme.INSET, 0.85), 999)
		sb.content_margin_left = 8
		sb.content_margin_right = 14
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		pc.add_theme_stylebox_override("panel", sb)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(row)
		row.add_child(UiIcon.make(str(spec[0]), spec[1], 20))
		var l := UiTheme.label("", 15, UiTheme.TEXT, "button")
		row.add_child(l)
		h.add_child(pc)
		_coins[spec[0]] = l
		if spec[0] == "mutatecoin":
			_mc_pill = pc
		if spec[0] == "rebirthcoin":
			_rc_pill = pc
	# the Resolve badge ends the coin row (in the floor card it was clipped behind the Enemies card; MC 13 Dec 2026)
	_resolve = UiTheme.pill("", UiTheme.GOLD, 13)
	_resolve.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_resolve.mouse_filter = Control.MOUSE_FILTER_STOP   # hover shows what Resolve does
	_resolve.visible = false
	h.add_child(_resolve)


## Toast card for Boss Pass and skipped-floor notices.
func _build_notice() -> void:
	_notice = _card(Vector2(16, 96), Vector2(320, 56))   # just under the top cards, clear of the enemy lane
	_notice.add_theme_stylebox_override("panel", UiTheme.card(16, Color("#1E3A47")))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	_notice.add_child(h)
	var tile := Panel.new()
	tile.custom_minimum_size = Vector2(36, 36)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_tile = tile
	_notice_ok = UiIcon.make("check", UiTheme.TEXT, 22)
	_notice_ok.position = Vector2(7, 7)
	tile.add_child(_notice_ok)
	_notice_warn = UiIcon.make("bolt", UiTheme.TEXT, 22)
	_notice_warn.position = Vector2(7, 7)
	tile.add_child(_notice_warn)
	h.add_child(tile)
	_notice_label = UiTheme.label("", 17, UiTheme.TEXT, "button")
	_notice_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_notice_label)
	_notice.visible = false
	UiTheme.click_to_close(_notice, func() -> void: _notice_t = 0.0)


## Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the
## same corner and the first-card hint (GDD 12.1).
func _build_select_card() -> void:
	_select = Button.new()
	_select.position = Vector2(Visuals.FIELD_SIZE.x - 16 - 104, 80)
	_select.size = Vector2(104, 96)
	_select.pivot_offset = _select.size * 0.5
	_select.focus_mode = Control.FOCUS_NONE
	_select.tooltip_text = tr("ui.card.select")
	var sb := UiTheme.box(UiTheme.TILE_ACTIVE, 20, UiTheme.GOLD, 3)
	sb.shadow_color = Color(UiTheme.GOLD, 0.18)
	sb.shadow_size = 5
	_select.add_theme_stylebox_override("normal", sb)
	var hv := sb.duplicate() as StyleBoxFlat
	hv.bg_color = UiTheme.TILE_ACTIVE.lightened(0.12)
	_select.add_theme_stylebox_override("hover", hv)
	_select.add_theme_stylebox_override("pressed", hv)
	_select.pressed.connect(func() -> void: cards_requested.emit())
	add_child(_select)
	var ic := UiIcon.make("card", UiTheme.GOLD, 30)
	ic.position = Vector2(37, 16)
	_select.add_child(ic)
	var l := UiTheme.label(tr("ui.card.select"), 15, UiTheme.TEXT, "button")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, 56)
	l.size = Vector2(104, 22)
	_select.add_child(l)
	var badge := PanelContainer.new()
	badge.position = Vector2(80, -10)
	badge.custom_minimum_size = Vector2(28, 28)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 999, UiTheme.GOLD, 2))
	_badge = UiTheme.label("", 15, UiTheme.TEXT, "title")
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_child(_badge)
	_select.add_child(badge)
	_auto_card = _card(Vector2(Visuals.FIELD_SIZE.x - 16 - 272, 96), Vector2(272, 60))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	_auto_card.add_child(h)
	_auto_tile = Panel.new()
	_auto_tile.custom_minimum_size = Vector2(36, 36)
	_auto_tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_auto_tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic2 := UiIcon.make("card", UiTheme.BG_DEEP, 22)
	ic2.position = Vector2(7, 7)
	_auto_tile.add_child(ic2)
	h.add_child(_auto_tile)
	_auto_label = UiTheme.label("", 15, UiTheme.TEXT, "button")
	_auto_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_auto_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_auto_label.clip_text = true
	h.add_child(_auto_label)
	_auto_card.visible = false
	UiTheme.click_to_close(_auto_card, func() -> void: _auto_t = 0.0)


## A right arrived: the badge bounces once (the first right of the profile is explained by the card guide; GDD 9.1).
func _on_card_earned(_pending: int) -> void:
	_bounce = 0.35


## Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity.
func _on_card_picked(id: String, auto: bool) -> void:
	if not auto:
		return
	var rar := str(GameData.card_by_id[id]["rarity"])
	_auto_tile.add_theme_stylebox_override("panel", UiTheme.box(Color(str(GameData.cards["rarity_colors"][rar])), 10))
	_auto_label.text = tr("ui.card.auto_picked").format({"card": tr("card.%s.name" % id)})
	_auto_t = 2.0


## Bottom card: Stamina row (run clock, GDD 2.6) and HP row (heart, HP text, regen, armor), each with its bar.
func _build_hp_card() -> void:
	var pc := _card(Vector2(16, 584), Vector2(868, 120))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 10)
	v.add_child(sh)
	var bolt := UiIcon.make("bolt", UiTheme.GOLD, 18)
	bolt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sh.add_child(bolt)
	_st_text = UiTheme.label("", 17, UiTheme.TEXT, "button")
	sh.add_child(_st_text)
	_st_drain = UiTheme.label("", 14, UiTheme.GOLD, "body_heavy")
	_st_drain.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sh.add_child(_st_drain)
	_fatigue = UiTheme.pill("", UiTheme.BLITZ, 13)
	_fatigue.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fatigue.mouse_filter = Control.MOUSE_FILTER_STOP   # hover explains Late Fatigue
	_fatigue.visible = false
	sh.add_child(_fatigue)
	_st_back = Panel.new()
	_st_back.custom_minimum_size = Vector2(0, 12)
	_st_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_st_back.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 6))
	v.add_child(_st_back)
	_st_fill = Panel.new()
	_st_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_st_fill.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.GOLD, 6))
	_st_back.add_child(_st_fill)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var heart := UiIcon.make("heart", UiTheme.HP, 18)
	heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(heart)
	_hp_text = UiTheme.label("", 17, UiTheme.TEXT, "button")
	h.add_child(_hp_text)
	_regen = UiTheme.label("", 14, UiTheme.READY, "body_heavy")
	_regen.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_regen)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(sp)
	_shield = UiIcon.make("shield", UiTheme.TEXT_DIM, 16)
	_shield.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_shield)
	_armor = UiTheme.label("", 14, UiTheme.TEXT_DIM)
	h.add_child(_armor)
	_hp_back = Panel.new()
	_hp_back.custom_minimum_size = Vector2(0, 14)
	_hp_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_back.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 7))
	v.add_child(_hp_back)
	_hp_fill = Panel.new()
	_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_fill.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.HP, 7))
	_hp_back.add_child(_hp_fill)


## Refreshes texts from the run each frame (UI only reads state).
func _process(delta: float) -> void:
	var run := RunManager.run
	if run == null:
		return
	var st := RunManager.state
	var region := GameData.region_for_floor(run.floor_num)
	_region.text = tr("region.%d.name" % int(region["idx"]))
	_region_swatch.add_theme_stylebox_override("panel", UiTheme.box(Visuals.region_color(run.floor_num), 10))
	_floor.text = tr("ui.hud.floor").format({"floor": run.floor_num})
	_update_zone()
	_update_skills()
	_shop_btn.visible = not run.shop.is_empty() and st != RunManager.State.END
	var prep := st == RunManager.State.PREP and RunManager.intro_left <= 0.0
	_start.visible = prep
	_start_note.visible = prep
	_distribute.visible = prep
	if prep:
		_distribute.disabled = not Formulas.can_afford(Spending.spendable(run), Spending.cheapest_price(run))
	if prep:   # a slow breath so the eye finds it
		_start.scale = Vector2.ONE * (1.0 + 0.03 * sin(Time.get_ticks_msec() / 1000.0 * 4.0))
	if st == RunManager.State.BOSS:
		_wave.text = tr("ui.hud.wave_boss")
	else:
		_wave.text = tr("ui.hud.wave").format({"left": RunManager.creatures_left(), "total": RunManager.floor_creatures})
	_rage.visible = RunManager.rage_mult() > 1.0 and (st == RunManager.State.FIGHT or st == RunManager.State.BOSS)
	if _rage.visible:   # the multiplier on the badge (MC Round 18c: Floor Rage reached x25 unseen)
		(_rage.get_node("Text") as Label).text = tr("ui.hud.rage_mult").format({"name": tr("ui.hud.boss_rage"
			if st == RunManager.State.BOSS else "ui.hud.wave_rage"), "mult": NumberFormat.fmt(RunManager.rage_mult())})
	_segments.queue_redraw()
	_retreat_arm = maxf(0.0, _retreat_arm - delta)
	_retreat_button.modulate = Color.WHITE if _retreat_arm <= 0.0 else Color(1.0, 1.0, 1.0).lerp(Color(1.7, 1.2, 1.2), 0.5 + 0.5 * sin(_retreat_arm * 12.0))
	(_coins["moncoin"] as Label).text = NumberFormat.fmt(run.moncoin)
	(_coins["nodecoin"] as Label).text = NumberFormat.fmt(Profile.nodecoin)
	(_coins["mutatecoin"] as Label).text = str(Profile.mutatecoin)
	_mc_pill.visible = Profile.mutatecoin > 0 or run.mc_earned > 0
	(_coins["rebirthcoin"] as Label).text = str(Profile.rebirthcoin)
	_rc_pill.visible = Profile.rebirths > 0 or Profile.rebirthcoin > 0
	_hp_text.text = tr("ui.hud.hp").format({"hp": NumberFormat.fmt(run.hero_hp), "max_hp": NumberFormat.fmt(run.max_hp)})
	var regen := RunManager.regen_per_s()
	_regen.visible = regen > 0.0
	_regen.text = tr("ui.hud.regen").format({"value": NumberFormat.fmt(regen)})
	var dr := RunManager.damage_reduction()
	_armor.visible = dr > 0.0
	_shield.visible = dr > 0.0
	_armor.text = tr("ui.hud.armor").format({"value": int(round(dr * 100.0))})
	var f := clampf(run.hero_hp / maxf(1.0, run.max_hp), 0.0, 1.0)
	_hp_fill.size = Vector2(_hp_back.size.x * f, _hp_back.size.y)
	_hp_fill.visible = f > 0.02
	_update_stamina(run)
	_notice_t -= delta
	_notice.visible = _notice_t > 0.0
	var waiting := run.pending_cards()
	_select.visible = waiting > 0 and not RunManager.auto_pick_on() and st != RunManager.State.END
	_badge.text = str(waiting)
	_bounce = maxf(0.0, _bounce - delta)
	var s := 1.0 + 0.12 * sin(_bounce / 0.35 * PI)
	_select.scale = Vector2(s, s)
	_auto_t -= delta
	_auto_card.visible = _auto_t > 0.0
	_ftue(run, st)


## Stamina row: whole numbers, the drain rate while it drains (nothing while it does not: the Revive stop and Overrun
## floors; decision 12 Dec 2026 (3)), the bar, and one warning when it drops under 25%.
func _update_stamina(run: RunState) -> void:
	_st_text.text = tr("ui.hud.stamina").format({"stamina": NumberFormat.fmt(ceilf(run.stamina)),
		"max_stamina": NumberFormat.fmt(run.max_stamina)})
	var draining := RunManager.stamina_draining()
	_st_drain.text = tr("ui.hud.stamina_drain").format({"value": NumberFormat.fmt(RunManager.stamina_drain_per_s())}) \
		if draining else ""
	_st_drain.add_theme_color_override("font_color", UiTheme.GOLD)
	_update_fatigue(run)
	_watch_purchases(run)
	var f := clampf(run.stamina / maxf(1.0, run.max_stamina), 0.0, 1.0)
	_st_fill.size = Vector2(_st_back.size.x * f, _st_back.size.y)
	_st_fill.visible = f > 0.01
	_st_fill.modulate = Color("#FF8A5C") if f < 0.25 else Color.WHITE
	if f >= 0.25:
		_st_warned = false
	elif not _st_warned and RunManager.state != RunManager.State.END and run.time > 12.0:
		_st_warned = true
		_notify(tr("ui.hud.stamina_low"), true)


## No-purchase hint (decision 12 Dec 2026 (7)): once per run, after no_buy_hint_s of fighting without a purchase while
## nothing is affordable, the hint suggests Retreat and the Node Tree. A purchase is any drop of MonCoin.
func _watch_purchases(run: RunState) -> void:
	if run != _buy_run:
		_buy_run = run
		_buy_mc = run.moncoin
		_buy_t = run.time
		_buy_hinted = false
	if run.moncoin < _buy_mc - 0.5:
		_buy_t = run.time
	_buy_mc = run.moncoin
	var fighting := RunManager.state in [RunManager.State.FIGHT, RunManager.State.BOSS, RunManager.State.FLOOR_TRANSITION]
	if _buy_hinted or not fighting:
		return
	if run.time - _buy_t >= float(GameData.P["no_buy_hint_s"]) and Spending.spendable(run) < Spending.cheapest_price(run):
		_buy_hinted = true
		_tip.show_again("no_buy")


## Late Fatigue badge (GDD 2.6, decision 12 Dec 2026 (6)): an orange countdown in the last minute before it starts, then a red drain multiplier, so the end of a long run never feels arbitrary.
func _update_fatigue(run: RunState) -> void:
	var start := float(GameData.P["late_fatigue_start_s"])
	var left := start - run.time
	_fatigue.visible = RunManager.state != RunManager.State.END and left <= 60.0
	if not _fatigue.visible:
		return
	var l := _fatigue.get_node("Text") as Label
	var col := UiTheme.BLITZ if left > 0.0 else UiTheme.HP
	if left > 0.0:
		l.text = tr("ui.hud.fatigue_soon").format({"s": str(ceili(left))})
	else:
		l.text = tr("ui.hud.fatigue").format({"mult": NumberFormat.fmt(Formulas.late_fatigue_mult(run.time))})
	l.add_theme_color_override("font_color", col)
	(_fatigue.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(col, 0.16)
	(_fatigue.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(col, 0.55)
	_fatigue.tooltip_text = tr("ui.hud.fatigue_tip").format({"min": NumberFormat.fmt(start / 60.0),
		"double": NumberFormat.fmt(float(GameData.P["late_fatigue_double_s"]))})


## Screen rectangle of the HUD control a guide points at (empty while it is hidden).
func guide_rect(id: String) -> Rect2:
	var c: Control = null
	match id:
		"card_ready":
			c = _select
		"shop":
			c = _shop_btn
		"skill":
			c = _skill_btn.get(Guide.ready_skill())
		"new_skill_rally", "new_skill_guard":
			c = _skill_btn.get(id.trim_prefix("new_skill_"))
		"start_wave":
			c = _start
	return c.get_global_rect() if c != null and c.is_visible_in_tree() else Rect2()


## The Auto-Strike switch changed (right click, Auto strip): a short notice says which way.
func _on_auto_strike(on: bool) -> void:
	_notify(tr("ui.hud.auto_strike_on" if on else "ui.hud.auto_strike_off"))


## FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time.
func _ftue(run: RunState, st: int) -> void:
	if st == RunManager.State.END or _tip.showing() or _panel_tip.showing():
		return
	if not Profile.hints_seen.has("click") and st != RunManager.State.PREP:   # no monsters at the Revive stop
		_tip.show_once("click")
		return
	if not Profile.hints_seen.has("stamina") and run.time > 9.0:
		_tip.show_once("stamina")
		return
	if not Profile.hints_seen.has("stamina_region") and Formulas.region_number(run.floor_num) >= 2 \
			and RunManager.zone == RunManager.Zone.NEW_GROUND:
		_tip.show_once("stamina_region")
		return
	if not Profile.hints_seen.has("late_fatigue") and run.time > float(GameData.P["late_fatigue_start_s"]):
		_tip.show_once("late_fatigue")
		return
	if st == RunManager.State.PREP and RunManager.blitz_to > 0 and RunManager.intro_left <= 0.0:
		_tip.show_once("blitz")
		return
	if st == RunManager.State.OVERRUN and not Profile.hints_seen.has("overrun"):
		_tip.show_once("overrun")
		return
	if run.resolve > 0 and not Profile.hints_seen.has("resolve") and run.time > 4.0:
		_tip.show_once("resolve")
		return


## Zone badge: CRUISE / New Ground once a Record Boss exists, OVERRUN on a floor the army melts at once; beside
## it the Resolve badge while the run has stacks.
func _update_zone() -> void:
	var run := RunManager.run
	_resolve.visible = run.resolve > 0
	if run.resolve > 0:
		(_resolve.get_node("Text") as Label).text = tr("ui.climb.resolve").format({"count": run.resolve})
		_resolve.tooltip_text = tr("ui.climb.resolve_tip").format({"count": run.resolve,
			"pct": NumberFormat.fmt(100.0 * Formulas.resolve_bonus(run.resolve))})
	var over := RunManager.state == RunManager.State.OVERRUN
	var show := run.record_boss > 0 or over
	_zone.visible = show
	if not show:
		return
	var key := "ui.climb.frontier"
	var col := UiTheme.READY
	match RunManager.zone:
		RunManager.Zone.CRUISE:
			key = "ui.climb.cruise"
			col = UiTheme.PROGRESS
	if over:
		key = "ui.climb.overrun"
		col = UiTheme.BLITZ
	(_zone.get_node("Text") as Label).text = tr(key)
	(_zone.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = col


## Floor progress bar: share of the stream already killed (empty at the Revive stop); in the boss fight the Boss's
## HP left, in the HP colour (MC Round 34: a full bar read as the Boss's HP and did not move).
func _draw_segments() -> void:
	var run := RunManager.run
	if run == null:
		return
	var total := maxi(1, RunManager.floor_creatures)
	var done := clampf(1.0 - float(RunManager.creatures_left()) / total, 0.0, 1.0)
	var col := UiTheme.PROGRESS
	var ai := RunManager.combat.boss_ai if RunManager.combat != null else null
	if RunManager.state == RunManager.State.BOSS:
		done = 1.0
		if ai != null and float(ai.boss.get("max_hp", 0.0)) > 0.0:
			done = clampf(float(ai.boss["hp"]) / float(ai.boss["max_hp"]), 0.0, 1.0)
			col = UiTheme.HP
	var sz := _segments.size
	_segments.draw_style_box(UiTheme.box(UiTheme.INSET, 4), Rect2(Vector2.ZERO, sz))
	if done > 0.0:
		_segments.draw_style_box(UiTheme.box(col, 4), Rect2(Vector2.ZERO, Vector2(maxf(8.0, sz.x * done), sz.y)))


## Shows a short notice toast; warn = boss threat style (red tile, bolt icon).
func _notify(text: String, warn := false) -> void:
	_notice_tile.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.HP if warn else Color("#3FB98F"), 10))
	_notice_ok.visible = not warn
	_notice_warn.visible = warn
	_notice_label.text = text
	_notice.reset_size()
	_notice_t = 2.5


## Boss Pass notice.
func _on_boss_passed(f: int) -> void:
	_notify(tr("ui.climb.boss_pass").format({"floor": f}))
	_tip.show_once("boss_pass")


## Boss charged attack: a warning while it charges (and the hint the first time), then what became of it.
func _on_boss_charge(what: StringName, _pos: Vector2, _value: float) -> void:
	match what:
		&"start":
			_notify(tr("ui.hud.boss_charge"), true)
		&"broken":
			_notify(tr("ui.hud.boss_broken"))
		&"hit":
			_notify(tr("ui.hud.boss_charge_hit"), true)


## A chest was opened: what it paid.
func _on_chest_opened(_pos: Vector2, moncoin: float, nodecoin: float) -> void:
	_notify(tr("ui.hud.chest").format({"moncoin": NumberFormat.fmt(moncoin), "nodecoin": NumberFormat.fmt(nodecoin)}))


## Revive skipped the finished regions below the start floor: the Head Start MonCoin the run begins with.
func _on_blitz_finished(_from: int, to: int, moncoin: float, _nodecoin: float) -> void:
	_notify(tr("ui.climb.blitz_reward").format({"to": to, "moncoin": NumberFormat.fmt(moncoin)}))


## Evolve notice with the class's total stars.
func _on_class_evolved(cid: String, _stars: int) -> void:
	var run := RunManager.run
	var total := 0 if run == null else int(run.evo_stars[cid])
	_notify(tr("ui.majimon.evolved").format({"form": tr("class.%s.evo" % cid), "stars": total}))
