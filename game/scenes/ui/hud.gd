## Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card.
extends Control

## Select Card was pressed (the Realm opens the Card Pick layer).
signal cards_requested

## Seconds the Retreat button stays armed after its first click.
const RETREAT_ARM_S := 3.0

var _region_swatch: Panel
var _region: Label
var _floor: Label
var _zone: PanelContainer
var _wave: Label
var _rage: PanelContainer
var _segments: Control
var _cw_button: Button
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
var _hint: HintBubble                # card_ready, next to Select Card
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
	EventBus.blitz_ended.connect(_on_blitz_ended)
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


## Wave label, rage badge and progress segments.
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


## Continuous Wave, Retreat and Pause buttons (top right).
func _build_buttons() -> void:
	var specs := [
		["cycle", UiTheme.TEAL, UiTheme.TEAL_BORDER, "ui.hud.continuous_wave"],
		["flag", UiTheme.RETREAT, Color("#B4475F"), "ui.hud.retreat"],
		["pause", Color("#24335A"), Color(1, 1, 1, 0.14), "ui.hud.paused"],
	]
	for i in specs.size():
		var sp: Array = specs[i]
		var b := Button.new()
		b.position = Vector2(724 + i * 56, 16)
		b.size = Vector2(48, 48)
		b.tooltip_text = [tr("ui.tab.tip").format({"name": tr("ui.hud.continuous_wave"), "key": GameSettings.key_text("continuous_wave")}),
			tr("ui.hud.retreat_tip"),
			tr("ui.tab.tip").format({"name": tr("ui.key.pause"), "key": GameSettings.key_text("pause")})][i]
		UiTheme.make_icon_button(b, sp[1], sp[2])
		var ic := UiIcon.make(str(sp[0]), Color("#FF9DB0") if i == 1 else UiTheme.TEXT, 22)
		ic.position = Vector2(13, 13)
		b.add_child(ic)
		add_child(b)
		match i:
			0:
				_cw_button = b
				b.pressed.connect(func() -> void: RunManager.continuous_wave = not RunManager.continuous_wave)
			1:
				_retreat_button = b
				b.pressed.connect(_on_retreat_pressed)
			2:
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


## MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills.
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


## Toast card for Boss Pass and Blitz guard notices.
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
	_select.pressed.connect(func() -> void:
		_hint.dismiss()
		cards_requested.emit())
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
	_hint = HintBubble.make(Vector2(_select.position.x - 236, 110), 220)
	add_child(_hint)


## A right arrived: the badge bounces once; the first right of the profile shows the hint (GDD 9.1).
func _on_card_earned(_pending: int) -> void:
	_bounce = 0.35
	if not RunManager.auto_pick_on():
		_hint.show_once("card_ready")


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
	if st == RunManager.State.BLITZ:
		_wave.text = tr("ui.climb.blitz_progress").format({"floor": run.floor_num, "to": _blitz_to()})
	else:
		_wave.text = tr("ui.hud.wave").format({"wave": RunManager.wave + 1, "waves": RunManager.waves_this_floor})
	_rage.visible = RunManager.rage_mult() > 1.0 and (st == RunManager.State.WAVE or st == RunManager.State.BOSS)
	(_rage.get_node("Text") as Label).text = tr("ui.hud.boss_rage") if st == RunManager.State.BOSS else tr("ui.hud.wave_rage")
	_segments.queue_redraw()
	var cw_on := RunManager.continuous_wave and StatSystem.flag("continuous_wave")
	_cw_button.modulate = Color.WHITE if cw_on else Color(1, 1, 1, 0.45)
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
	if not _select.visible:
		_hint.dismiss()
	_ftue(run, st)


## Stamina row: whole numbers, the drain rate while it drains ("No Stamina cost" in Blitz and Boss fights), the bar,
## and one warning when it drops under 25%.
func _update_stamina(run: RunState) -> void:
	_st_text.text = tr("ui.hud.stamina").format({"stamina": NumberFormat.fmt(ceilf(run.stamina)),
		"max_stamina": NumberFormat.fmt(run.max_stamina)})
	var draining := RunManager.stamina_draining()
	_st_drain.text = tr("ui.hud.stamina_drain").format({"value": NumberFormat.fmt(RunManager.stamina_drain_per_s())}) \
		if draining else tr("ui.hud.stamina_free")
	_st_drain.add_theme_color_override("font_color", UiTheme.GOLD if draining else UiTheme.READY)
	var f := clampf(run.stamina / maxf(1.0, run.max_stamina), 0.0, 1.0)
	_st_fill.size = Vector2(_st_back.size.x * f, _st_back.size.y)
	_st_fill.visible = f > 0.01
	_st_fill.modulate = Color("#FF8A5C") if f < 0.25 else Color.WHITE
	if f >= 0.25:
		_st_warned = false
	elif not _st_warned and RunManager.state != RunManager.State.END and run.time > 12.0:
		_st_warned = true
		_notify(tr("ui.hud.stamina_low"), true)


## FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time.
func _ftue(run: RunState, st: int) -> void:
	if st == RunManager.State.END or _tip.showing() or _panel_tip.showing():
		return
	if not Profile.hints_seen.has("click"):
		_tip.show_once("click")
		return
	if not Profile.hints_seen.has("stamina") and run.time > 9.0:
		_tip.show_once("stamina")
		return
	if not Profile.hints_seen.has("stamina_region") and Formulas.region_number(run.floor_num) >= 2 \
			and RunManager.zone == RunManager.Zone.NEW_GROUND:
		_tip.show_once("stamina_region")
		return
	if RunManager.zone == RunManager.Zone.BLITZ and st == RunManager.State.BLITZ:
		_tip.show_once("blitz")
		return
	for c: String in run.base:
		if Spending.evolve_ready(run, c):
			_panel_tip.show_once("evolve")
			return
	if FusionTable.unlocked() and not Profile.hints_seen.has("fusion") and FusionTable.auto_choice(run) != "":
		_panel_tip.show_once("fusion")   # NovajiMon and two Evolved elements are ready (GDD 12.4)
		return
	if not Profile.hints_seen.has("buy_majimon"):
		if Profile.class_unlocked("naji") and Formulas.can_afford(run.moncoin, Spending.unit_price(run, "naji")):
			_panel_tip.show_once("buy_majimon")
		return
	if run.army_size() > 0 and Formulas.can_afford(run.moncoin, Spending.price(run, "mouse_attack", 1)):
		_panel_tip.show_once("upgrades")


## Last Blitz floor of this run.
func _blitz_to() -> int:
	return Formulas.blitz_last_floor(RunManager.run.record_boss, int(StatSystem.add("blitz_level")),
		Profile.has_rb("rb_swift_return"))


## Zone badge: BLITZ / CRUISE / New Ground, only once a Record Boss exists.
func _update_zone() -> void:
	var show := RunManager.run.record_boss > 0
	_zone.visible = show
	if not show:
		return
	var key := "ui.climb.frontier"
	var col := UiTheme.READY
	match RunManager.zone:
		RunManager.Zone.BLITZ:
			key = "ui.climb.blitz"
			col = UiTheme.BLITZ
		RunManager.Zone.CRUISE:
			key = "ui.climb.cruise"
			col = UiTheme.PROGRESS
	(_zone.get_node("Text") as Label).text = tr(key)
	(_zone.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = col


## Wave (or Blitz floor) progress segments.
func _draw_segments() -> void:
	var run := RunManager.run
	if run == null:
		return
	var n := 10
	var filled := 0
	var col := UiTheme.PROGRESS
	if RunManager.state == RunManager.State.BLITZ:
		filled = int(round(float(run.floor_num) / float(maxi(1, _blitz_to())) * n))
		col = UiTheme.BLITZ
	else:
		n = maxi(1, RunManager.waves_this_floor)
		filled = RunManager.wave + 1
	var gap := 5.0
	var w := (_segments.size.x - gap * (n - 1)) / n
	for i in n:
		var sb := UiTheme.box(col if i < filled else UiTheme.INSET, 4)
		_segments.draw_style_box(sb, Rect2(Vector2(i * (w + gap), 0), Vector2(w, _segments.size.y)))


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


## Blitz guard notice.
func _on_blitz_ended(_f: int) -> void:
	_notify(tr("ui.climb.blitz_ended"))


## Evolve notice with the class's total stars.
func _on_class_evolved(cid: String, _stars: int) -> void:
	var run := RunManager.run
	var total := 0 if run == null else int(run.evo_stars[cid])
	_notify(tr("ui.majimon.evolved").format({"form": tr("class.%s.evo" % cid), "stars": total}))
