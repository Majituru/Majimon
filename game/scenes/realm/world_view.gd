## Draws the world (fills the Realm field) with placeholder shapes and forwards mouse input to RunManager.
extends Node2D

## Checker tile size of the placeholder ground in world px.
const TILE := 32.0
## Floating number lifetime in seconds.
const NUMBER_LIFE := 0.7
## Strike ring lifetime in seconds.
const RING_LIFE := 0.18
## Majimon shot travel time in seconds.
const SHOT_LIFE := 0.16
## Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150).
const FORMATION_X := [134.0, 100.0, 66.0, 32.0]
const FORMATION_Y := [0.0, -38.0, 38.0]

var _numbers: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _shots: Array[Dictionary] = []
var _font: Font = UiTheme.font("title")
var _scroll := 0.0
var _clock := 0.0
## Dark base mixed with the region colour for the ground.
const BG_BASE := Color("#141C2C")


## Subscribes to combat feedback signals.
func _ready() -> void:
	EventBus.damage_dealt.connect(_on_damage)
	EventBus.mouse_struck.connect(_on_strike)
	EventBus.majimon_attacked.connect(_on_shot)
	EventBus.projectile_destroyed.connect(func(p: Vector2) -> void: _on_strike(p, BossAI.PROJECTILE_RADIUS * 2.0))
	EventBus.card_effect.connect(_on_card_effect)


## Updates cursor, effects and redraws every frame.
func _process(delta: float) -> void:
	var origin := Visuals.world_origin()
	var m := get_local_mouse_position() - origin
	RunManager.cursor = m
	RunManager.cursor_inside = Rect2(-origin, Vector2(Visuals.world_view_size())).has_point(m)
	if RunManager.state != RunManager.State.IDLE and RunManager.state != RunManager.State.END and not RunManager.paused:
		var walking := RunManager.state == RunManager.State.FLOOR_TRANSITION
		_scroll = fmod(_scroll + delta * (90.0 if walking else 12.0) * RunManager.speed, TILE * 2.0)
	_clock += delta
	for n in _numbers:
		n["t"] = float(n["t"]) + delta
		n["p"] = (n["p"] as Vector2) + Vector2(0, -24) * delta
	_numbers = _numbers.filter(func(n: Dictionary) -> bool: return float(n["t"]) < NUMBER_LIFE)
	for r in _rings:
		r["t"] = float(r["t"]) + delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return float(r["t"]) < RING_LIFE)
	for sh in _shots:
		sh["t"] = float(sh["t"]) + delta
	_shots = _shots.filter(func(sh: Dictionary) -> bool: return float(sh["t"]) < SHOT_LIFE * (2.0 if sh["skill"] else 1.0))
	queue_redraw()


## A click inside the world queues one manual mouse strike.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and RunManager.cursor_inside:
			RunManager.click_queued = true


## Draws ground, hero, army, enemies, shots, rings and numbers.
func _draw() -> void:
	var run := RunManager.run
	var col := Visuals.element_color("normal")
	if run != null:
		col = Visuals.region_color(run.floor_num)
	_draw_ground(col)
	draw_set_transform(Visuals.world_origin())
	if run == null:
		return
	Visuals.draw_shape(self, "hero", CombatSim.HERO_POS, Visuals.HERO_COLOR)
	_draw_army()
	for e in RunManager.combat.active():
		var p := CombatSim.pos_of(e)
		var c := col
		if bool(e["harmless"]):
			c = c.lerp(UiTheme.BLITZ, 0.35)
		if float(e["flash"]) > 0.0:
			c = Color.WHITE
		Visuals.draw_shape(self, str(e["role"]), p, c)
		var hpf := clampf(float(e["hp"]) / float(e["max_hp"]), 0.0, 1.0)
		var r := Visuals.body_radius(str(e["role"]))
		if hpf < 1.0 or bool(e["boss"]):
			var w := maxf(14.0, r * 2.0)
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w, 3)), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w * hpf, 3)), Visuals.HP_COLOR)
	_draw_boss_kit()
	var chill := RunManager.combat.mods
	if float(chill.get("chill", 0.0)) > 0.0:   # Chilling Field zone in front of the hero
		var cr := float(chill["chill_radius"])
		draw_arc(CombatSim.HERO_POS, cr, -PI * 0.5, PI * 0.5, 32, Color(Visuals.CHILL_COLOR, 0.35), 1.5)
		draw_circle(CombatSim.HERO_POS, cr, Color(Visuals.CHILL_COLOR, 0.05))
	if RunManager.cursor_inside:
		var rad := float(GameData.P["mouse_base_radius_px"]) * StatSystem.mult("mouse_area_pct")
		draw_arc(RunManager.cursor, rad, 0.0, TAU, 24, Color(1, 1, 1, 0.35), 1.0)
	for rg in _rings:
		var k := float(rg["t"]) / RING_LIFE
		draw_arc(rg["p"], float(rg["r"]) * (0.6 + 0.4 * k), 0.0, TAU, 24, Color(rg.get("c", Visuals.STRIKE_COLOR), 1.0 - k), 2.0)
	for sh in _shots:
		var k := clampf(float(sh["t"]) / SHOT_LIFE, 0.0, 1.0)
		var c: Color = sh["col"]
		if sh["skill"]:
			draw_arc(sh["to"], 10.0 + 14.0 * k, 0.0, TAU, 20, Color(c, 1.0 - k * 0.5), 2.5)
		else:
			_draw_bolt(sh, k, c)
	for n in _numbers:
		var a := 1.0 - float(n["t"]) / NUMBER_LIFE
		var nc := Color(UiTheme.GOLD if bool(n["crit"]) else Color.WHITE, a)
		draw_string(_font, n["p"], str(n["s"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 10 if not bool(n["crit"]) else 12, nc)


## Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable),
## Armor Stance shield and the Phase 2 aura.
func _draw_boss_kit() -> void:
	var ai := RunManager.combat.boss_ai
	if ai == null or float(ai.boss["hp"]) <= 0.0:
		return
	var bp := CombatSim.pos_of(ai.boss)
	var br := Visuals.body_radius("boss")
	if ai.phase2:
		var pulse := 0.5 + 0.5 * sin(_clock * 8.0)
		draw_arc(bp, br + 6.0, 0.0, TAU, 32, Color(UiTheme.HP, 0.45 + 0.35 * pulse), 3.0)
	if ai.stance_left > 0.0:
		draw_arc(bp, br + 3.0, 0.0, TAU, 32, Visuals.SHIELD_COLOR, 2.5)
	if ai.warn_left > 0.0:
		var k := clampf(ai.warn_left / ai.warn_total, 0.0, 1.0)
		draw_arc(CombatSim.HERO_POS, 14.0 + 26.0 * k, 0.0, TAU, 32, Color(UiTheme.HP, 0.9), 2.5)
		draw_circle(CombatSim.HERO_POS, 14.0, Color(UiTheme.HP, 0.18 * (1.0 - k)))
	if ai.breath_left > 0.0:
		var dir := (CombatSim.HERO_POS - bp).normalized()
		var side := dir.orthogonal() * 26.0
		var tip := CombatSim.HERO_POS + dir * 10.0
		draw_colored_polygon(PackedVector2Array([bp + dir * br, tip + side, tip - side]), Color(Visuals.BREATH_COLOR, 0.30))
	for p in ai.projectiles:
		var pos: Vector2 = p["pos"]
		draw_circle(pos, BossAI.PROJECTILE_RADIUS, Visuals.PROJECTILE_COLOR)
		draw_arc(pos, BossAI.PROJECTILE_RADIUS + 2.0, -PI * 0.5, -PI * 0.5 + TAU * float(p["hp"]) / float(p["max_hp"]), 16,
			Color.WHITE, 1.0)


## One sprite per form on the field (xN counter or ★), at most visible_army_max, then a "+N" badge (GDD 13.2).
func _draw_army() -> void:
	var forms := RunManager.army.forms
	var shown := mini(forms.size(), int(GameData.P["visible_army_max"]))
	var run := RunManager.run
	for i in shown:
		var f: Dictionary = forms[i]
		var p := _slot_pos(i)
		var cid := str(f["cid"])
		var evo := bool(f["evo"])
		if bool(f["fusion"]):
			Visuals.draw_fusion(self, cid, p)
			_draw_tag(p + Vector2(0, 3), "★%d" % run.fusion_stars(cid), true)
			continue
		if not evo and Visuals.stack_tier(int(run.base[cid])) >= 2 and GameSettings.vfx_level() >= 2:
			draw_circle(p, 13.0, Color(Visuals.element_color(str(GameData.class_by_id[cid]["element"])).lightened(0.3), 0.35))
		if not evo and Spending.evolve_ready(run, cid):
			var pulse := 0.6 + 0.4 * sin(_clock * 6.0)
			draw_arc(p, 14.0, 0.0, TAU, 28, Color(UiTheme.GOLD, pulse), 2.0)
		Visuals.draw_majimon(self, cid, evo, p)
		_draw_tag(p, ("★%d" % int(run.evo_stars[cid])) if evo else ("x%d" % int(run.base[cid])), evo)
	if forms.size() > shown:
		var bp := _slot_pos(shown - 1) + Vector2(-30, 0)
		var sb := UiTheme.box(Color(0, 0, 0, 0.55), 6)
		draw_style_box(sb, Rect2(bp - Vector2(13, 7), Vector2(26, 14)))
		draw_string(_font, bp + Vector2(-13, 4), "+%d" % (forms.size() - shown), HORIZONTAL_ALIGNMENT_CENTER, 26, 9, UiTheme.TEXT)


## The xN / ★N counter under a form.
func _draw_tag(p: Vector2, tag: String, gold: bool) -> void:
	var tw := _font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 8.0
	var tp := p + Vector2(-tw * 0.5, 11)
	draw_style_box(UiTheme.box(Color(0, 0, 0, 0.6), 6), Rect2(tp, Vector2(tw, 14)))
	draw_string(_font, tp + Vector2(4, 11), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.GOLD if gold else UiTheme.TEXT)


## Bolts in flight to one target; x3 volley = several bolts (Focus: all to one enemy, Spread: one per enemy),
## x6 = bigger bolts with a long trail (GDD 4.2).
func _draw_bolt(sh: Dictionary, k: float, c: Color) -> void:
	var from: Vector2 = sh["from"]
	var to: Vector2 = sh["to"]
	var big := bool(sh["big"])
	var side := (to - from).orthogonal().normalized()
	var vfx := GameSettings.vfx_level()   # Minimal: one bolt, no trail; Balanced: half trail
	var nb := maxi(1, int(sh["bolts"])) if vfx > 0 else 1
	var offsets: Array[float] = []
	for i in nb:
		offsets.append((float(i) - (nb - 1) * 0.5) * 6.0)
	var r := 3.5 if big else 2.5
	var tail := (0.5 if big else 0.25) * (0.5 if vfx == 1 else 1.0)
	for o in offsets:
		var bend := side * float(o) * sin(k * PI)
		var p := from.lerp(to, k) + bend
		var q := from.lerp(to, maxf(0.0, k - tail)) + side * float(o) * sin(maxf(0.0, k - tail) * PI)
		if vfx > 0:
			draw_line(p, q, Color(c, 0.55), r * (0.9 if big else 0.6))
		draw_circle(p, r, c)


## Formation slot i: columns from the hero outward, rows centre / up / down.
func _slot_pos(i: int) -> Vector2:
	var col := i / FORMATION_Y.size()
	var row := i % FORMATION_Y.size()
	return Vector2(FORMATION_X[mini(col, FORMATION_X.size() - 1)], CombatSim.HERO_POS.y + FORMATION_Y[row])


## Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking.
func _draw_ground(col: Color) -> void:
	var view := Vector2(Visuals.world_view_size())
	var a := BG_BASE.lerp(col, 0.12)
	var b := a.lightened(0.035)
	draw_rect(Rect2(Vector2.ZERO, view), a)
	var cols := int(view.x / TILE) + 3
	var rows := int(view.y / TILE) + 1
	for y in rows:
		for x in cols:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(Vector2(x * TILE - _scroll, y * TILE), Vector2(TILE, TILE)), b)
	var shade := Color(0, 0, 0, 0.0)
	for i in 6:
		shade.a = 0.05 * (6 - i)
		draw_rect(Rect2(Vector2(0, view.y - (i + 1) * 12.0), Vector2(view.x, 12.0)), shade)


## Adds a floating damage number.
func _on_damage(pos: Vector2, amount: float, crit: bool) -> void:
	var mode := GameSettings.dmg_numbers()   # Damage Numbers setting: all / crits / off
	if mode == "off" or (mode == "crits" and not crit):
		return
	if _numbers.size() > 40:
		_numbers.pop_front()
	_numbers.append({"p": pos + Vector2(-8, -12), "s": NumberFormat.fmt(amount), "crit": crit, "t": 0.0})


## A Majimon form fired at one target: bolts from its formation slot (or a ring for skills).
func _on_shot(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int) -> void:
	var forms := RunManager.army.forms
	var idx := 0
	for i in forms.size():
		if forms[i]["cid"] == cid and bool(forms[i]["evo"]) == evolved:
			idx = mini(i, int(GameData.P["visible_army_max"]) - 1)
			break
	if _shots.size() > 60:
		_shots.pop_front()
	var fusion := not GameData.class_by_id.has(cid)   # a Fusion fires in its first element's colour
	var col := Visuals.class_color(cid.get_slice("+", 0) if fusion else cid)
	var run := RunManager.run
	var tier := 2 if evolved else (0 if run == null else Visuals.stack_tier(int(run.base[cid])))
	_shots.append({"from": _slot_pos(idx), "to": target, "t": 0.0, "col": col, "skill": skill, "big": tier >= 2,
		"bolts": bolts})


## Adds a strike ring.
func _on_strike(pos: Vector2, radius: float) -> void:
	_rings.append({"p": pos, "r": radius, "t": 0.0})


## A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size).
func _on_card_effect(kind: StringName, pos: Vector2, radius: float) -> void:
	if GameSettings.vfx_level() == 0:   # Minimal VFX: no card effect rings
		return
	var spec: Array = Visuals.CARD_FX.get(kind, [Visuals.STRIKE_COLOR, 12.0])
	var r := radius if radius > 0.0 else float(spec[1])
	_rings.append({"p": pos, "r": r, "t": 0.0, "c": spec[0]})
