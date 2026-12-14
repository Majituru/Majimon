## Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive.
extends Control

## Player chose Revive.
signal revive_pressed
## Player chose Upgrade (open the Node Tree).
signal upgrade_pressed


## Builds the summary from RunManager.run.
func _ready() -> void:
	var run := RunManager.run
	add_child(UiTheme.backdrop())
	var card := PanelContainer.new()
	card.position = Vector2(260, 115)
	card.custom_minimum_size = Vector2(760, 0)
	var cs := UiTheme.card(32)
	cs.content_margin_left = 34
	cs.content_margin_right = 34
	cs.content_margin_top = 28
	cs.content_margin_bottom = 30
	card.add_theme_stylebox_override("panel", cs)
	add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title := UiTheme.title_label(tr("ui.summary.title"), 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var cause := "ui.summary.cause_death"
	if run.death_reason == &"retreat":
		cause = "ui.summary.cause_retreat"
	elif run.death_reason == &"exhausted":
		cause = "ui.summary.cause_boss_spent" if run.kills_at_boss_win == run.kills else "ui.summary.cause_exhausted"
	elif run.death_reason == &"cap":
		cause = "ui.summary.cause_cap"
	var cp := UiTheme.pill(tr("ui.summary.cause").format({"cause": tr(cause)}), Color("#FF8FA0"), 15)
	cp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cp)
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 12)
	v.add_child(tiles)
	_tile(tiles, "ui.summary.floor_reached", str(run.death_floor), true)
	_tile(tiles, "ui.summary.kills", NumberFormat.grouped(run.kills), false)
	var played := int(maxf(0.0, run.time - run.prep_time))   # the Revive stop waits for the player: not play time (MC Round 29)
	_tile(tiles, "ui.summary.time", "%d:%02d" % [played / 60, played % 60], false)
	_coin_row(v, "nodecoin", "ui.summary.nodecoin", "+" + NumberFormat.fmt(run.nc_earned), UiTheme.NODECOIN)
	_coin_row(v, "mutatecoin", "ui.summary.mutatecoin", "+%d" % run.mc_earned, UiTheme.MUTATECOIN)
	if run.rc_earned > 0:   # Endless thresholds (GDD 8.1)
		_coin_row(v, "rebirthcoin", "ui.summary.rebirthcoin", "+%d" % run.rc_earned, UiTheme.REBIRTHCOIN)
	if Profile.crown and run.asc_charges > 0:   # Eternal Ascension grows at run end (GDD 8.2)
		_coin_row(v, "star", "ui.summary.ascension", "+%d" % run.asc_charges, UiTheme.PROGRESS)
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 10)
	v.add_child(chips)
	var afford := _affordable_nodes()
	if afford > 0:
		chips.add_child(UiTheme.pill((tr("ui.summary.affordable_one") if afford == 1 else tr("ui.summary.affordable").format({"count": afford})), UiTheme.READY, 15, true))
	if Profile.rebirth_ready():   # Act 2: rights banked by this cycle's step bosses (GDD 7.1)
		chips.add_child(UiTheme.pill(tr("ui.summary.rebirth_rights").format({"count": Profile.rebirth_rights()}), UiTheme.REBIRTHCOIN, 15))
	if run.cards_unpicked > 0:
		chips.add_child(UiTheme.pill(tr("ui.summary.cards_unpicked").format({"count": run.cards_unpicked}), UiTheme.GOLD, 15))
	if run.death_reason == &"exhausted" or run.death_reason == &"death":   # what to buy next (GDD 12.4)
		var tip := Label.new()
		tip.text = tr("ui.summary.tip_exhausted" if run.death_reason == &"exhausted" else "ui.summary.tip_death")
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.add_theme_font_size_override("font_size", 15)
		tip.add_theme_color_override("font_color", UiTheme.TEXT_DIM)
		v.add_child(tip)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var up := _button(h, "ui.summary.upgrade", "tree", false)
	up.pressed.connect(func() -> void: upgrade_pressed.emit())
	var rv := _button(h, "ui.summary.revive", "play", true)
	rv.pressed.connect(func() -> void: revive_pressed.emit())
	up.grab_focus.call_deferred()
	for b: Button in [up, rv]:   # clicks meant for the field just before the end must not press these (MC Round 34)
		b.disabled = true
	get_tree().create_timer(float(GameData.P["summary_click_guard_s"])).timeout.connect(func() -> void:
		for b: Button in [up, rv]:
			if is_instance_valid(b):
				b.disabled = false)
	card.position.y = maxf(24.0, (720.0 - card.get_combined_minimum_size().y) * 0.5)   # extra Endless rows fit


## Big stat tile; the first one is highlighted.
func _tile(parent: Node, key: String, value: String, hot: bool) -> void:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := UiTheme.box(Color("#35509A") if hot else UiTheme.INSET, 20, Color(1, 1, 1, 0.14) if hot else Color(0, 0, 0, 0), 1 if hot else 0)
	sb.content_margin_left = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	pc.add_child(v)
	v.add_child(UiTheme.label(tr(key), 14, Color("#C9D3F0") if hot else UiTheme.TEXT_DIM, "body_heavy"))
	v.add_child(UiTheme.title_label(value, 40))


## Inset row: coin icon, label, gain on the right.
func _coin_row(parent: Node, icon: String, key: String, value: String, col: Color) -> void:
	var pc := PanelContainer.new()
	var sb := UiTheme.box(UiTheme.INSET, 16)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	pc.add_child(h)
	var ic := UiIcon.make(icon, col, 18)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var a := UiTheme.label(tr(key), 16, UiTheme.TEXT, "body_heavy")
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	h.add_child(UiTheme.title_label(value, 20, col))


## Wide action button with an icon.
func _button(parent: Node, key: String, icon: String, gold: bool) -> Button:
	var b := Button.new()
	b.text = tr(key)
	b.custom_minimum_size = Vector2(0, 60)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 24)
	if gold:
		UiTheme.make_gold(b, 18)
	b.icon = null
	var ic := UiIcon.make(icon, UiTheme.TEXT_ON_GOLD if gold else UiTheme.TEXT, 20)
	b.add_child(ic)
	b.resized.connect(func() -> void: ic.position = Vector2(b.size.x * 0.5 - 84, 20))
	parent.add_child(b)
	return b


## Number of Nodes the player can buy right now (encourages the Upgrade path, GDD 2.5).
func _affordable_nodes() -> int:
	var n := 0
	for node: Dictionary in GameData.nodes:
		if Profile.can_buy_node(str(node["id"])):
			n += 1
	return n


## The Revive key (default R) = quick Revive on the Summary (GDD 12.3 shortcut).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if GameSettings.pressed(event, "revive"):
		revive_pressed.emit()
