## Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC
## thresholds, Eternal Power, the F201 -> F999 progress bar and the next boss thresholds. Opened from the Node Tree.
extends Control

## Player chose Revive.
signal revive_pressed
## Back to the Node Tree.
signal finished

## Screen padding and the width inside it.
const PAD := Vector2(56, 44)
const INNER_W := 1280.0 - 2.0 * 56.0
## Bar geometry inside the progress section.
const BAR_H := 18.0
## Rows of boss thresholds (two per row).
const ROWS := 3


## Builds the screen from the profile.
func _ready() -> void:
	add_child(UiTheme.backdrop(Vector2(0.5, 0.0)))
	_build_header()
	_build_tiles()
	_build_progress()


## Title "Eternal Ascension N", record pill, Eternity Complete badge, Back and Revive.
func _build_header() -> void:
	var h := HBoxContainer.new()
	h.position = PAD
	h.size = Vector2(INNER_W, 52)
	h.add_theme_constant_override("separation", 16)
	add_child(h)
	var t := UiTheme.title_label(tr("ui.endless.ascension").format({"level": Profile.asc}), 46)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	var rec := UiTheme.pill(tr("ui.endless.record").format({"floor": Profile.endless_record}), UiTheme.TEXT, 17)
	rec.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(rec)
	if Profile.eternity_complete:
		var done := UiTheme.pill(tr("ui.endless.complete"), UiTheme.GOLD, 17, true)
		done.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(done)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	var back := Button.new()
	back.text = tr("ui.common.back")
	back.custom_minimum_size = Vector2(120, 52)
	back.add_theme_font_size_override("font_size", 19)
	back.pressed.connect(func() -> void: finished.emit())
	h.add_child(back)
	var rv := Button.new()
	rv.text = tr("ui.summary.revive")
	rv.custom_minimum_size = Vector2(170, 52)
	rv.add_theme_font_size_override("font_size", 21)
	UiTheme.make_gold(rv, 16)
	rv.pressed.connect(func() -> void: revive_pressed.emit())
	h.add_child(rv)
	rv.grab_focus.call_deferred()


## Three info tiles: enemy shift, Endless RC thresholds, Eternal Power.
func _build_tiles() -> void:
	var P := GameData.P
	var g := HBoxContainer.new()
	g.position = Vector2(PAD.x, PAD.y + 52 + 22)
	g.size = Vector2(INNER_W, 92)
	g.add_theme_constant_override("separation", 16)
	add_child(g)
	var shift := int(P["endless_asc_floors"]) * Profile.asc
	g.add_child(_tile("down", Color("#8FD3FF"), Color("#0B2236"), tr("ui.endless.shift_title"),
		tr("ui.endless.shift").format({"floors": shift}), false))
	var a2 := int(P["act2_last_floor"])
	var thresholds := Formulas.endless_rc_gain(maxi(Profile.endless_rewarded, a2), a2) / int(P["endless_rc_per_threshold"])
	g.add_child(_tile("rebirthcoin", Color("#FF9DBA"), Color("#3A0C1E"), tr("ui.currency.rebirthcoin"),
		tr("ui.endless.thresholds").format({"count": thresholds}), false))
	var pct := roundi(float(P["eternal_power_per_rc"]) * Profile.eternal_power * 100.0)
	var sub := tr("ui.endless.eternal_bonus").format({"dmg": pct, "hp": pct})
	if Profile.eternal_power == 0 and not Profile.rc_tree_complete():
		sub = tr("ui.endless.eternal_none")
	g.add_child(_tile("star", Color("#FFE58A"), Color("#3B2A06"),
		tr("ui.endless.eternal_power").format({"level": Profile.eternal_power}), sub, true))


## One tile: coloured icon square, then caption + value (gold tile: title first, gold caption under it).
func _tile(icon: String, sq: Color, glyph: Color, caption: String, value: String, gold: bool) -> Control:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := UiTheme.box(Color("#2F2A22") if gold else UiTheme.TILE, 22,
		UiTheme.GOLD if gold else Color(1, 1, 1, 0.08), 3 if gold else 1)
	sb.content_margin_left = 20
	sb.content_margin_right = 16
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	pc.add_child(h)
	var box := Panel.new()
	box.custom_minimum_size = Vector2(52, 52)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_stylebox_override("panel", UiTheme.box(sq, 16))
	h.add_child(box)
	var ic := UiIcon.make(icon, glyph, 26)
	ic.position = Vector2(13, 13)
	box.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(v)
	var top := UiTheme.label(value if gold else caption, 19 if gold else 14,
		UiTheme.TEXT if gold else UiTheme.TEXT_DIM, "button" if gold else "body_heavy")
	var bottom := UiTheme.label(caption if gold else value, 14 if gold else 19,
		Color("#E8D6A6") if gold else UiTheme.TEXT, "body_heavy" if gold else "button")
	if gold:
		top.text = caption
		bottom.text = value
	for l: Label in [top, bottom]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	return pc


## Progress section: F201 -> F999 bar with record, next Milestone and Final Boss marks, the next boss thresholds and
## the Ascension band hint.
func _build_progress() -> void:
	var P := GameData.P
	var a2 := int(P["act2_last_floor"])
	var last := int(P["endless_last_floor"])
	var top := PAD.y + 52 + 22 + 92 + 22
	var sec := Panel.new()
	sec.position = Vector2(PAD.x, top)
	sec.size = Vector2(INNER_W, 720.0 - PAD.y - top)
	sec.add_theme_stylebox_override("panel", UiTheme.box(Color(10 / 255.0, 15 / 255.0, 30 / 255.0, 0.5), 24,
		Color(1, 1, 1, 0.06), 1))
	add_child(sec)
	var title := UiTheme.label(tr("ui.endless.progress").format({"from": a2 + 1, "to": last}), 18, UiTheme.TEXT, "button")
	title.position = Vector2(24, 20)
	sec.add_child(title)
	var bar_w := sec.size.x - 48.0
	var rec := clampi(Profile.endless_record, a2, last)
	var frac := float(rec - a2) / float(last - a2)
	var every := int(P["milestone_every"])
	var next_ms := mini(last, (rec / every + 1) * every)
	var ms_frac := float(next_ms - a2) / float(last - a2)
	var bar := Control.new()
	bar.position = Vector2(24, 62)
	bar.size = Vector2(bar_w, BAR_H)
	bar.draw.connect(func() -> void:
		bar.draw_style_box(UiTheme.box(UiTheme.INSET, 9), Rect2(Vector2.ZERO, bar.size))
		if frac > 0.0:
			bar.draw_style_box(UiTheme.box(UiTheme.PROGRESS, 9), Rect2(Vector2.ZERO, Vector2(maxf(18.0, bar_w * frac), BAR_H)))
		if next_ms < last:
			bar.draw_rect(Rect2(Vector2(bar_w * ms_frac - 2.0, -3.0), Vector2(4, BAR_H + 6.0)), UiTheme.GOLD)
		bar.draw_rect(Rect2(Vector2(bar_w - 4.0, -3.0), Vector2(4, BAR_H + 6.0)), UiTheme.HP)
		var knob := Rect2(Vector2(bar_w * frac - 9.0, -5.0), Vector2(18, BAR_H + 10.0))
		bar.draw_style_box(UiTheme.box(UiTheme.PROGRESS, 6, Color("#0D1322"), 3), knob))
	sec.add_child(bar)
	var marks := [[0.0, "F%d" % (a2 + 1), UiTheme.TEXT_DIM],
		[frac, tr("ui.endless.record_short").format({"floor": rec}), UiTheme.PROGRESS],
		[1.0, tr("ui.endless.final").format({"floor": last}), Color("#FF8A97")]]
	if next_ms < last:
		marks.insert(2, [ms_frac, tr("ui.endless.milestone").format({"floor": next_ms}), UiTheme.GOLD])
	var row_end := [-INF, -INF]   # right edge of the last label on each of the two label rows
	for m: Array in marks:
		var l := UiTheme.label(str(m[1]), 14, m[2], "body_heavy")
		sec.add_child(l)
		var w := l.get_combined_minimum_size().x
		var x := clampf(24.0 + bar_w * float(m[0]) - w * 0.5, 24.0, 24.0 + bar_w - w)
		var r := 0 if x >= float(row_end[0]) + 12.0 else 1   # a label that would overlap drops to the second row
		if r == 1 and x < float(row_end[1]) + 12.0:   # both rows taken: slide right on the row that frees up first
			r = 0 if float(row_end[0]) <= float(row_end[1]) else 1
			x = minf(float(row_end[r]) + 12.0, 24.0 + bar_w - w)
		row_end[r] = x + w
		l.position = Vector2(x, 92 + r * 20)
	_build_thresholds(sec, a2, last)
	var band := maxi(a2 + 1, Profile.endless_record - int(P["endless_asc_band"]))
	var hint := UiTheme.label(tr("ui.endless.band").format({"floor": band}), 14, Color("#8D9ABA"), "body_heavy")
	hint.position = Vector2(24, sec.size.y - 40)
	sec.add_child(hint)


## Boss thresholds around the paid one: earned ones show "RC earned", the next one is gold with "Next".
func _build_thresholds(sec: Control, a2: int, last: int) -> void:
	var every := int(GameData.P["boss_every"])
	var rew := maxi(Profile.endless_rewarded, a2)
	var first := clampi(rew - 2 * every, a2 + every, maxi(a2 + every, last - (ROWS * 2 - 1) * every))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(24, 146)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sec.add_child(grid)
	var next_set := false
	for i in ROWS * 2:
		var F := mini(first + i * every, last)
		var earned := F <= Profile.endless_rewarded
		var is_next := not earned and not next_set
		if is_next:
			next_set = true
		grid.add_child(_threshold_row(F, earned, is_next, (sec.size.x - 48.0 - 10.0) * 0.5))


## One threshold row: floor name (Boss / Milestone / Final Boss) and its state.
func _threshold_row(F: int, earned: bool, is_next: bool, w: float) -> Control:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(w, 54)
	var sb: StyleBoxFlat
	if is_next:
		sb = UiTheme.box(Color("#2F2A22"), 16, UiTheme.GOLD, 3)
	elif earned:
		sb = UiTheme.box(UiTheme.TILE, 16)
	else:
		sb = UiTheme.box(Color(22 / 255.0, 31 / 255.0, 54 / 255.0, 0.7), 16)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	pc.add_child(h)
	var key := "ui.endless.boss"
	if F == int(GameData.P["endless_last_floor"]):
		key = "ui.endless.final"
	elif Formulas.is_milestone_floor(F):
		key = "ui.endless.milestone"
	var nm := UiTheme.label(tr(key).format({"floor": F}), 17, UiTheme.TEXT if earned or is_next else UiTheme.TEXT_DIM,
		"button")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nm)
	if earned:
		var ic := UiIcon.make("check", Color("#FFB3CB"), 16)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var l := UiTheme.label(tr("ui.endless.rc_earned"), 14, Color("#FFB3CB"), "body_heavy")
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
	elif is_next:
		var p := UiTheme.pill(tr("ui.endless.next"), UiTheme.GOLD, 14, true)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(p)
	return pc
