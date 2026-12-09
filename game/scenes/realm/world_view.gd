## Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse
## input to RunManager.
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
const FORMATION_X := [106.0, 64.0, 22.0]
const FORMATION_Y := [-48.0, 16.0, -112.0, 80.0]
## The hero sprite stands a little left of the combat point so melee enemies meet it instead of covering it.
const HERO_SPRITE_OFFSET := Vector2(0, -8)
## Width of the hero's ground shadow as a share of the figure height (the animation cell is wider than the figure).
const HERO_SHADOW_W := 0.52
## Walking pace of the hero in world px per second; the region layers scroll left by it. The hero stands while it
## fights (the ground holds still), walks on between waves and runs to the next floor (and through an overrun Blitz).
const PACE_WALK := 34.0
const PACE_RUN := 90.0
## Share of the remaining way to the wanted pace covered per second (a short gap between waves is only a few steps).
const PACE_RATE := 6.0
## Hit feedback on the hero sprite: tint and its fade time in seconds.
const HURT_TINT := Color(1.6, 0.62, 0.62)
const HURT_FLASH := 0.16
## Camera (GDD 13.1): the view pulls back when enemies use more lanes than fit, and returns slowly. Speeds are the
## share of the remaining way covered per second; the widest framing is kept ZOOM_HOLD seconds so the camera does not
## pump between waves.
const ZOOM_OUT_RATE := 3.0
const ZOOM_IN_RATE := 0.9
const ZOOM_HOLD := 5.0
## World px kept between the outermost lane and the edge of the framed band (about one body).
const ZOOM_MARGIN := 34.0
## Enemies enter this far inside the right edge of the view (world px at normal zoom).
const SPAWN_INSET := 40.0
## The hand of the hero sprite that casts the Mouse spell, from the sprite centre (world px).
const HERO_HAND := Vector2(17, -6)
## Mouse spell look: sideways bend of its path as a share of the distance (random side, random amount), tail length
## as a share of the flight, and head radius in world px.
const SPELL_BEND := Vector2(0.14, 0.42)
const SPELL_TAIL := 0.45
const SPELL_HEAD := 3.2
## Impact spark lifetime in seconds.
const SPARK_LIFE := 0.22
## Most death clips shown at once (a Blitz floor fells a crowd in one moment; the oldest clip goes first).
const CORPSE_MAX := 48
## Most hit and skill effects playing at once (the oldest drops first), the pause between the effects of a Fusion's
## two elements, and how far below a body's centre its feet are (share of the sprite height; ground effects sit there).
const FX_MAX := 56
const FX_STAGGER := 0.12
const FX_FEET := 0.4

var _numbers: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _shots: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []   # Mouse spell impacts: {p, t, a (start angle)}
var _zoom := 1.0        # camera zoom: 1 = normal view, smaller = pulled back
var _held_ext := 0.0    # widest lane extent seen lately (the camera frames it)
var _hold_t := 0.0      # seconds the held extent still stands
var _font: Font = UiTheme.font("title")
var _scroll := 0.0
var _pace := 0.0        # current walking pace (world px per second)
var _hero := HeroAnim.new()
var _units: Dictionary = {}     # army form id ("fire", "fire_evo") -> UnitAnim
var _luna := UnitAnim.new("companion", "lunamon")
var _corpses: Array[Dictionary] = []   # death clips of fallen monsters: {id, role, p, t}
var _fx: Array[Dictionary] = []        # hit and skill effects: {key, e (enemy followed, or {}), p, t (negative = waits), s}
var _fx_layer: Node2D   # hit and skill effects: over the bodies, under the foreground strip, sharp pixels
var _boss_skill := -1.0   # seconds into the boss's skill clip (-1 = not playing)
var _unit_clock := 0.0    # game-time clock of the looping monster clips
var _sheet_region := 0    # region whose monster sheets are kept in memory
var _atmo := Atmosphere.new()   # region atmosphere particles (far layer in _back, near layer in _front)
var _hero_hp := -1.0    # last hero HP seen (a drop is a hit)
var _hero_flash := 0.0  # seconds of hit tint left
var _clock := 0.0
var _back: Node2D    # region ground and scenery strip, drawn behind everything with sharp pixels
var _front: Node2D   # region foreground strip, drawn over the sprites
## Dark base mixed with the region colour for the ground.
const BG_BASE := Color("#141C2C")


## Subscribes to combat feedback signals.
func _ready() -> void:
	_back = Node2D.new()
	_back.show_behind_parent = true
	_back.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_back.draw.connect(_draw_back)
	add_child(_back)
	_fx_layer = Node2D.new()
	_fx_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fx_layer.draw.connect(_draw_fx)
	add_child(_fx_layer)
	_front = Node2D.new()
	_front.z_index = 1
	_front.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_front.draw.connect(_draw_front)
	add_child(_front)
	EventBus.damage_dealt.connect(_on_damage)
	EventBus.mouse_struck.connect(_on_strike)
	EventBus.majimon_attacked.connect(_on_shot)
	EventBus.majimon_hit.connect(_on_hit_fx)
	EventBus.projectile_destroyed.connect(func(p: Vector2) -> void: _on_strike(p, BossAI.PROJECTILE_RADIUS * 2.0))
	EventBus.card_effect.connect(_on_card_effect)
	EventBus.mouse_cast.connect(func(_target: Vector2) -> void: _hero.cast())
	EventBus.hero_hp_changed.connect(_on_hero_hp)
	EventBus.run_intro.connect(func(kind: StringName, _seconds: float) -> void: _hero.play_intro(kind))
	EventBus.run_ended.connect(func(reason: StringName, _floor_num: int) -> void: _hero.end(reason))
	EventBus.enemy_fell.connect(_on_enemy_fell)
	EventBus.boss_ability.connect(func(_id: String) -> void: _boss_skill = 0.0)


## Updates camera, cursor and effects, and redraws every frame.
func _process(delta: float) -> void:
	_update_camera(delta)
	var origin := Visuals.world_origin()
	var m := get_local_mouse_position() - origin
	if RunManager.dev_cursor.is_finite():
		m = RunManager.dev_cursor
	RunManager.cursor = m
	RunManager.cursor_inside = view_rect().has_point(m + origin)
	if not (RunManager.paused or RunManager.card_open):   # a paused game freezes the hero and the ground too
		var live := RunManager.state != RunManager.State.IDLE and RunManager.state != RunManager.State.END
		var step := delta * (float(RunManager.speed) if live else 1.0)
		_pace = lerpf(_pace, pace_target(), 1.0 - exp(-PACE_RATE * step))
		_scroll = fmod(_scroll + step * _pace, 1048576.0)
		if RunManager.run != null:
			_atmo.set_region(Formulas.region_index(RunManager.run.floor_num), GameSettings.vfx_level())
			_atmo.tick(delta, step * _pace, view_rect().size)
		_hero.tick(step, _pace)
		_tick_units(step)
		_tick_fx(step)
		_hero_flash = maxf(0.0, _hero_flash - delta)
	_clock += delta
	for n in _numbers:
		n["t"] = float(n["t"]) + delta
		n["p"] = (n["p"] as Vector2) + Vector2(0, -24) * delta
	_numbers = _numbers.filter(func(n: Dictionary) -> bool: return float(n["t"]) < NUMBER_LIFE)
	for r in _rings:
		r["t"] = float(r["t"]) + delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return float(r["t"]) < RING_LIFE)
	for sp in _sparks:
		sp["t"] = float(sp["t"]) + delta
	_sparks = _sparks.filter(func(sp: Dictionary) -> bool: return float(sp["t"]) < SPARK_LIFE)
	for sh in _shots:
		sh["t"] = float(sh["t"]) + delta
	_shots = _shots.filter(func(sh: Dictionary) -> bool: return float(sh["t"]) < SHOT_LIFE * (2.0 if sh["skill"] else 1.0))
	queue_redraw()
	_back.queue_redraw()
	_fx_layer.queue_redraw()
	_front.queue_redraw()


## Advances the clips of the army, LunaMon, the boss skill and the fallen monsters (they stay on the ground the hero
## walks over), and gives back the monster sheets of a region left behind.
func _tick_units(step: float) -> void:
	_unit_clock += step
	_luna.tick(step, _pace)
	var run := RunManager.run
	if run == null:
		return
	var on_field: Dictionary = {}
	for f: Dictionary in RunManager.army.forms:
		if bool(f["fusion"]):
			continue
		var key := Visuals.form_id(str(f["cid"]), bool(f["evo"]))
		on_field[key] = true
		if not _units.has(key):
			_units[key] = UnitAnim.new("majimon", key)
		(_units[key] as UnitAnim).tick(step, _pace)
	for key: String in _units.keys():
		if not on_field.has(key):
			_units.erase(key)
	if _boss_skill >= 0.0:
		_boss_skill += step
		if _boss_skill >= float(Visuals.UNIT_CLIP_S["skill"]):
			_boss_skill = -1.0
	for c in _corpses:
		c["t"] = float(c["t"]) + step
		c["p"] = (c["p"] as Vector2) - Vector2(step * _pace, 0.0)
	_corpses = _corpses.filter(func(c: Dictionary) -> bool: return float(c["t"]) < float(Visuals.UNIT_CLIP_S["death"]))
	var region := Formulas.region_index(run.floor_num)
	if region != _sheet_region and _corpses.is_empty():
		_sheet_region = region
		Visuals.drop_unit_sheets("enemy", Visuals.region_enemy_ids(run.floor_num))


## A monster fell: its death clip plays where it stood (monsters without a clip just vanish).
func _on_enemy_fell(pos: Vector2, role: StringName, is_boss: bool) -> void:
	var run := RunManager.run
	if run == null:
		return
	var kind := "boss" if is_boss else str(role)
	var id := Visuals.enemy_id(run.floor_num, kind)
	if id == "" or Visuals.unit_frames("enemy", id, "death") == 0:
		return
	if _corpses.size() >= CORPSE_MAX:
		_corpses.pop_front()
	_corpses.append({"id": id, "role": kind, "p": pos, "t": 0.0})


## Zoom that frames `ext` lanes on each side of the hero line (1 = normal view).
static func zoom_for(ext: float) -> float:
	var base := CombatSim.LANE_BASE_SIDE * CombatSim.LANE_SPREAD + ZOOM_MARGIN
	var lowest := base / (CombatSim.LANE_MAX_SIDE * CombatSim.LANE_SPREAD + ZOOM_MARGIN)
	return clampf(base / (ext * CombatSim.LANE_SPREAD + ZOOM_MARGIN), lowest, 1.0)


## The part of the world the camera shows, in view coordinates (before world_origin). The view scales around the left
## end of the hero line, so the army stays at the left edge and the field opens to the right, up and down.
func view_rect() -> Rect2:
	var view := Vector2(Visuals.world_view_size())
	var pivot_y := Visuals.world_origin().y + CombatSim.HERO_POS.y
	return Rect2(Vector2(0.0, pivot_y - pivot_y / _zoom), view / _zoom)


## Camera (GDD 13.1): follows the lanes in use, sets the SubViewport transform and the approach stretch that keeps
## the spawn point at the right edge of the view.
func _update_camera(delta: float) -> void:
	var ext := 0.0
	if RunManager.run != null and RunManager.state != RunManager.State.IDLE and RunManager.state != RunManager.State.END:
		ext = RunManager.combat.lane_extent()
		if RunManager.state == RunManager.State.BLITZ and RunManager.blitz_overrun:
			ext = 0.0   # an overrun Blitz floor falls before its crowd is seen: no need to pull back
	if ext >= _held_ext:
		_held_ext = ext
		_hold_t = ZOOM_HOLD
	elif not RunManager.paused:
		_hold_t -= delta
		if _hold_t <= 0.0:
			_held_ext = ext
	var target := zoom_for(_held_ext)
	var rate := ZOOM_OUT_RATE if target < _zoom else ZOOM_IN_RATE
	_zoom += (target - _zoom) * (1.0 - exp(-rate * delta))
	if absf(target - _zoom) < 0.0005:
		_zoom = target
	var spawn := float(GameData.P["spawn_distance_px"])
	var view := Vector2(Visuals.world_view_size())
	CombatSim.far_stretch = (((view.x - SPAWN_INSET) / _zoom - CombatSim.HERO_POS.x) / spawn - 1.0) / spawn
	var vp := get_viewport() as SubViewport
	if vp != null:
		var k := Visuals.RENDER_SCALE * _zoom
		var pivot := Vector2(0.0, Visuals.world_origin().y + CombatSim.HERO_POS.y)
		vp.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, pivot * Visuals.RENDER_SCALE * (1.0 - _zoom))


## A left click inside the world is one manual Mouse strike at that point.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var p := (make_input_local(mb) as InputEventMouseButton).position   # the point of the click itself
			if view_rect().has_point(p):
				RunManager.click(p - Visuals.world_origin())


## Walking pace the hero wants now: 0 while it fights or waits, a walk between waves, a run between floors and through
## a Blitz floor the army overruns.
static func pace_target() -> float:
	var RM := RunManager
	if RM.run == null or RM.intro_left > 0.0:
		return 0.0
	match RM.state:
		RunManager.State.FLOOR_TRANSITION:
			return PACE_RUN
		RunManager.State.BLITZ:
			return PACE_RUN if RM.blitz_overrun else 0.0
		RunManager.State.WAVE_GAP:
			return PACE_WALK
	return 0.0


## Hero HP changed: a drop flashes the sprite and may play the hurt clip.
func _on_hero_hp(hp: float, _max_hp: float) -> void:
	if _hero_hp >= 0.0 and hp < _hero_hp - 0.5:
		_hero_flash = HURT_FLASH
		_hero.hurt()
	_hero_hp = hp


## Draws hero, army, enemies, shots, rings and numbers (the region layers are drawn by _draw_back / _draw_front).
func _draw() -> void:
	var run := RunManager.run
	var col := Visuals.element_color("normal")
	if run != null:
		col = Visuals.region_color(run.floor_num)
	if _ground_tex() == null:
		_draw_ground(col)
	draw_set_transform(Visuals.world_origin())
	if run == null:
		return
	var hero_tint := Color.WHITE.lerp(HURT_TINT, _hero_flash / HURT_FLASH)
	var hero_at := CombatSim.HERO_POS + HERO_SPRITE_OFFSET
	var hero_h := float(Visuals.SPRITE_H["hero"])
	var foes: Array = [] if RunManager.intro_left > 0.0 else RunManager.combat.active()   # the first wave shows after the Revive intro
	foes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))   # lower lanes in front
	_draw_shadows(foes, hero_at, hero_h)   # every shadow first: a shadow never covers a body
	_draw_army()
	if not Visuals.draw_hero(self, _hero.clip(), _hero.time(), hero_at, hero_h, hero_tint):
		var hero_tex := Visuals.texture("hero", "hero")
		if hero_tex != null:
			Visuals.draw_sprite(self, hero_tex, hero_at, hero_h, hero_tint)
		else:
			Visuals.draw_shape(self, "hero", CombatSim.HERO_POS, Visuals.HERO_COLOR)
	if Visuals.draw_unit(self, "companion", "lunamon", _luna.clip(), _luna.frame(), CombatSim.HERO_POS + Visuals.LUNAMON_HEEL,
			float(Visuals.SPRITE_H["lunamon"])) == Vector2.ZERO:
		Visuals.draw_lunamon(self, CombatSim.HERO_POS, _clock)
	for c in _corpses:   # fallen monsters lie under the living ones
		var cid := str(c["id"])
		var cf := Visuals.unit_frame("death", float(c["t"]), Visuals.unit_frames("enemy", cid, "death"), false)
		Visuals.draw_unit(self, "enemy", cid, "death", cf, c["p"], float(Visuals.SPRITE_H[str(c["role"])]))
	for e: Dictionary in foes:
		var p := CombatSim.pos_of(e)
		var role := str(e["role"])
		var kind := "boss" if bool(e["boss"]) else role
		var tex := Visuals.enemy_texture(run.floor_num, kind)
		var r := Visuals.body_radius(role)
		if tex != null:
			var tint := Color.WHITE
			if bool(e["harmless"]):
				tint = Color(0.72, 0.88, 1.0, 0.82)
			if float(e["flash"]) > 0.0:
				tint = Color(1.4, 1.25, 1.25, tint.a)
			var eid := Visuals.enemy_id(run.floor_num, kind)
			var pose := UnitAnim.enemy_pose(e, eid, _unit_clock, _boss_skill if bool(e["boss"]) else -1.0)
			var sz := Vector2.ZERO
			if str(pose[0]) != "":
				sz = Visuals.draw_unit(self, "enemy", eid, str(pose[0]), int(pose[1]), p, float(Visuals.SPRITE_H[kind]), tint)
			if sz == Vector2.ZERO:
				sz = Visuals.draw_sprite(self, tex, p, float(Visuals.SPRITE_H[kind]), tint)
			r = sz.y * 0.5
		else:
			var c := col
			if bool(e["harmless"]):
				c = c.lerp(UiTheme.BLITZ, 0.35)
			if float(e["flash"]) > 0.0:
				c = Color.WHITE
			Visuals.draw_shape(self, role, p, c)
		var hpf := clampf(float(e["hp"]) / float(e["max_hp"]), 0.0, 1.0)
		if hpf < 1.0 or bool(e["boss"]):
			var w := maxf(14.0, r * 1.4)
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w, 3)), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w * hpf, 3)), Visuals.HP_COLOR)
	_draw_boss_kit()
	var chill := RunManager.combat.mods
	if float(chill.get("chill", 0.0)) > 0.0:   # Chilling Field zone in front of the hero
		var cr := float(chill["chill_radius"])
		draw_arc(CombatSim.HERO_POS, cr, -PI * 0.5, PI * 0.5, 32, Color(Visuals.CHILL_COLOR, 0.35), 1.5)
		draw_circle(CombatSim.HERO_POS, cr, Color(Visuals.CHILL_COLOR, 0.05))
	_draw_cursor()
	_draw_spells()
	for rg in _rings:
		var k := float(rg["t"]) / RING_LIFE
		draw_arc(rg["p"], float(rg["r"]) * (0.6 + 0.4 * k), 0.0, TAU, 24, Color(rg.get("c", Visuals.STRIKE_COLOR), 1.0 - k), 2.0)
	for sh in _shots:
		var k := clampf(float(sh["t"]) / SHOT_LIFE, 0.0, 1.0)
		var c: Color = sh["col"]
		if sh["skill"]:
			if sh["ring"]:   # no skill effect art: the drawn ring stands in
				draw_arc(sh["to"], 10.0 + 14.0 * k, 0.0, TAU, 20, Color(c, 1.0 - k * 0.5), 2.5)
		else:
			_draw_bolt(sh, k, c)
	for n in _numbers:
		var a := 1.0 - float(n["t"]) / NUMBER_LIFE
		var nc := Color(UiTheme.GOLD if bool(n["crit"]) else Color.WHITE, a)
		draw_string(_font, n["p"], str(n["s"]), HORIZONTAL_ALIGNMENT_CENTER, -1,
			roundi((12.0 if bool(n["crit"]) else 10.0) / _zoom), nc)   # numbers keep their size on screen


## Ground shadows of the army, the hero, LunaMon and the enemies (GDD 13.1), drawn before any body.
func _draw_shadows(foes: Array, hero_at: Vector2, hero_h: float) -> void:
	var run := RunManager.run
	var forms := RunManager.army.forms
	for i in mini(forms.size(), int(GameData.P["visible_army_max"])):
		var f: Dictionary = forms[i]
		var fusion := bool(f["fusion"])
		var tex := Visuals.form_texture(str(f["cid"]), bool(f["evo"]), fusion)
		var h := float(Visuals.SPRITE_H["fusion" if fusion else ("evo" if bool(f["evo"]) else "base")])
		if tex != null:
			Visuals.draw_shadow(self, _slot_pos(i) + Vector2(0, h * 0.5), Visuals.sprite_size(tex, h).x)
		else:
			Visuals.draw_shadow(self, _slot_pos(i) + Vector2(0, 9.0), 18.0)
	Visuals.draw_shadow(self, hero_at + Vector2(0, hero_h * 0.5), hero_h * HERO_SHADOW_W)
	var luna := Visuals.texture("companion", "lunamon")
	if luna != null:
		var lh := float(Visuals.SPRITE_H["lunamon"])
		Visuals.draw_shadow(self, CombatSim.HERO_POS + Visuals.LUNAMON_HEEL + Vector2(0, lh * 0.5), Visuals.sprite_size(luna, lh).x)
	for e: Dictionary in foes:
		var role := "boss" if bool(e["boss"]) else str(e["role"])
		var tex := Visuals.enemy_texture(run.floor_num, role)
		var p := CombatSim.pos_of(e)
		if tex != null:
			var h := float(Visuals.SPRITE_H[role])
			Visuals.draw_shadow(self, p + Vector2(0, h * 0.5), Visuals.sprite_size(tex, h).x)
		else:
			var r := Visuals.body_radius(str(e["role"]))
			Visuals.draw_shadow(self, p + Vector2(0, r), r * 2.0)


## Cursor feedback in the world: the strike circle once the Mouse hits an area, a bracket on the enemy a single-target
## strike would hit, and the cooldown arc.
func _draw_cursor() -> void:
	if not RunManager.cursor_inside or RunManager.run == null:
		return
	var c := RunManager.cursor
	if RunManager.mouse_single():
		var e := RunManager.combat.pick(c)
		if not e.is_empty():
			var r := CombatSim.hit_radius(e) + 2.0
			var p := CombatSim.pos_of(e)
			for q in 4:
				draw_arc(p, r, q * PI * 0.5 + 0.35, q * PI * 0.5 + PI * 0.5 - 0.35, 8, Color(Visuals.SPELL_COLOR.lightened(0.4), 0.8), 1.5 / _zoom)
	else:
		var rad := float(GameData.P["mouse_base_radius_px"]) * StatSystem.mult("mouse_area_pct")
		draw_arc(c, rad, 0.0, TAU, 32, Color(Visuals.SPELL_COLOR.lightened(0.4), 0.55), 1.2 / _zoom)
	var wait := RunManager.mouse_cd / RunManager.mouse_interval()
	if wait > 0.0:
		draw_arc(c, 11.0 / _zoom, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - wait), 24, Color(Visuals.SPELL_CORE, 0.85), 2.0 / _zoom)


## Mouse spells in flight (GDD 3.7): each leaves the hero's hand and bends to a random side on its way to the target.
func _draw_spells() -> void:
	var hand := CombatSim.HERO_POS + HERO_SPRITE_OFFSET + HERO_HAND
	var trail := GameSettings.vfx_level() > 0
	for b in RunManager.bolts:
		if not b.has("bend"):
			b["bend"] = (1.0 if randf() < 0.5 else -1.0) * randf_range(SPELL_BEND.x, SPELL_BEND.y)
		var to: Vector2 = b["at"]
		var mid := hand.lerp(to, 0.5) + (to - hand).orthogonal() * float(b["bend"])
		var k := clampf(1.0 - float(b["left"]) / float(b["total"]), 0.0, 1.0)
		var head := hand.bezier_interpolate(hand.lerp(mid, 2.0 / 3.0), to.lerp(mid, 2.0 / 3.0), to, k)
		if trail:
			var k0 := maxf(0.0, k - SPELL_TAIL)
			var prev := hand.bezier_interpolate(hand.lerp(mid, 2.0 / 3.0), to.lerp(mid, 2.0 / 3.0), to, k0)
			for i in range(1, 11):
				var f := float(i) / 10.0
				var q := hand.bezier_interpolate(hand.lerp(mid, 2.0 / 3.0), to.lerp(mid, 2.0 / 3.0), to, lerpf(k0, k, f))
				draw_line(prev, q, Color(Visuals.SPELL_COLOR, 0.08 + 0.72 * f), (0.6 + 2.0 * f) * SPELL_HEAD)
				if f > 0.5:
					draw_line(prev, q, Color(Visuals.SPELL_CORE, 0.9 * (f - 0.5) * 2.0), 0.7 * f * SPELL_HEAD)
				prev = q
			draw_circle(head, SPELL_HEAD * 2.6, Color(Visuals.SPELL_COLOR, 0.28))
			draw_circle(head, SPELL_HEAD * 1.7, Color(Visuals.SPELL_COLOR, 0.75))
		draw_circle(head, SPELL_HEAD, Visuals.SPELL_CORE)
	for sp in _sparks:
		var k := float(sp["t"]) / SPARK_LIFE
		var p: Vector2 = sp["p"]
		draw_circle(p, 3.0 + 5.0 * k, Color(Visuals.SPELL_CORE, 0.5 * (1.0 - k)))
		for i in 6:
			var dir := Vector2.from_angle(float(sp["a"]) + i * TAU / 6.0)
			draw_line(p + dir * (4.0 + 12.0 * k), p + dir * (8.0 + 18.0 * k), Color(Visuals.SPELL_COLOR.lightened(0.3), 1.0 - k), 1.6)


## Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable),
## Armor Stance shield and the Phase 2 aura.
func _draw_boss_kit() -> void:
	var ai := RunManager.combat.boss_ai
	if ai == null or float(ai.boss["hp"]) <= 0.0:
		return
	var bp := CombatSim.pos_of(ai.boss)
	var br := Visuals.body_radius("boss")
	if RunManager.run != null and Visuals.enemy_texture(RunManager.run.floor_num, "boss") != null:
		br = float(Visuals.SPRITE_H["boss"]) * 0.5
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
	var order: Array = range(shown)
	order.sort_custom(func(a: int, b: int) -> bool: return _slot_pos(a).y < _slot_pos(b).y)   # lower rows in front
	var tags: Array = []   # [position, text, gold]; drawn after the bodies so a lower row never covers a counter
	for i: int in order:
		var f: Dictionary = forms[i]
		var p := _slot_pos(i)
		var cid := str(f["cid"])
		var evo := bool(f["evo"])
		var fusion := bool(f["fusion"])
		var tex := Visuals.form_texture(cid, evo, fusion)
		var h := float(Visuals.SPRITE_H["fusion" if fusion else ("evo" if evo else "base")])
		var half := h * 0.5 if tex != null else 9.0   # placeholder bodies are about 18 px
		if fusion:
			if tex != null:
				Visuals.draw_sprite(self, tex, p, h)
			else:
				Visuals.draw_fusion(self, cid, p)
			tags.append([p + Vector2(0, half - 6.0), "★%d" % run.fusion_stars(cid), true])
			continue
		if not evo and Visuals.stack_tier(int(run.base[cid])) >= 2 and GameSettings.vfx_level() >= 2:
			draw_circle(p, half + 4.0, Color(Visuals.element_color(str(GameData.class_by_id[cid]["element"])).lightened(0.3), 0.35))
		if not evo and Spending.evolve_ready(run, cid):
			var pulse := 0.6 + 0.4 * sin(_clock * 6.0)
			draw_arc(p, half + 5.0, 0.0, TAU, 28, Color(UiTheme.GOLD, pulse), 2.0)
		if tex != null:
			var ua: UnitAnim = _units.get(Visuals.form_id(cid, evo))
			if ua == null or Visuals.draw_unit(self, "majimon", ua.id, ua.clip(), ua.frame(), p, h) == Vector2.ZERO:
				Visuals.draw_sprite(self, tex, p, h)
		else:
			Visuals.draw_majimon(self, cid, evo, p)
		tags.append([p + Vector2(0, half - 9.0), ("★%d" % int(run.evo_stars[cid])) if evo else ("x%d" % int(run.base[cid])), evo])
	for t: Array in tags:
		_draw_tag(t[0], str(t[1]), bool(t[2]))
	if forms.size() > shown:
		var bp := _slot_pos(shown - 1) + Vector2(0, 40)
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


## Ground layer of the current region, or null (no run, or the art does not exist yet).
func _ground_tex() -> Texture2D:
	var run := RunManager.run
	return null if run == null else Visuals.region_layer(run.floor_num, "ground")


## One horizontally repeating strip of a region layer at world y, scrolled left by the walk distance.
func _draw_strip(ci: CanvasItem, tex: Texture2D, y: float, view_w: float) -> void:
	var sz := tex.get_size() * Visuals.MAP_SCALE
	var x := -fmod(_scroll, sz.x)
	while x < view_w:
		ci.draw_texture_rect(tex, Rect2(Vector2(x, y), sz), false)
		x += sz.x


## Back layers (GDD 13.1): the scenery strip along the top edge of the view, then the ground tile repeated below it
## (the tile's first row continues the strip's last row; the three layers share one horizontal period, see
## tools/art_maps.py). When the camera pulls back the strip stays at the top edge and more ground shows.
func _draw_back() -> void:
	var ground := _ground_tex()
	if ground == null:
		return
	var view := view_rect()
	var y := view.position.y
	var top := Visuals.region_layer(RunManager.run.floor_num, "top")
	if top != null:
		_draw_strip(_back, top, y, view.size.x)
		y += top.get_size().y * Visuals.MAP_SCALE
	var gh := ground.get_size().y * Visuals.MAP_SCALE
	while y < view.end.y:
		_draw_strip(_back, ground, y, view.size.x)
		y += gh
	_atmo.draw(_back, view, false)


## Front layer (GDD 13.1): the foreground strip along the bottom edge of the view, over the sprites (its ground part
## is transparent).
func _draw_front() -> void:
	var run := RunManager.run
	if run == null:
		return
	var tex := Visuals.region_layer(run.floor_num, "front")
	var view := view_rect()
	_atmo.draw(_front, view, true)   # near particles: over the bodies, under the foreground strip
	if tex != null:
		_draw_strip(_front, tex, view.end.y - (float(Visuals.world_view_size().y) - Visuals.MAP_FRONT_TOP), view.size.x)


## Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking.
func _draw_ground(col: Color) -> void:
	var view := view_rect()
	var shift := fmod(_scroll, TILE * 2.0)
	var a := BG_BASE.lerp(col, 0.12)
	var b := a.lightened(0.035)
	draw_rect(view, a)
	var cols := int(view.size.x / TILE) + 3
	var rows := int(view.size.y / TILE) + 2
	var row0 := int(floorf(view.position.y / TILE))
	for y in range(row0, row0 + rows):
		for x in cols:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(Vector2(x * TILE - shift, y * TILE), Vector2(TILE, TILE)), b)
	var shade := Color(0, 0, 0, 0.0)
	for i in 6:
		shade.a = 0.05 * (6 - i)
		draw_rect(Rect2(Vector2(0, view.end.y - (i + 1) * 12.0), Vector2(view.size.x, 12.0)), shade)


## Adds a floating damage number.
func _on_damage(pos: Vector2, amount: float, crit: bool) -> void:
	var mode := GameSettings.dmg_numbers()   # Damage Numbers setting: all / crits / off
	if mode == "off" or (mode == "crits" and not crit):
		return
	if _numbers.size() > 40:
		_numbers.pop_front()
	_numbers.append({"p": pos + Vector2(-8, -12), "s": NumberFormat.fmt(amount), "crit": crit, "t": 0.0})


## A Majimon form fired at one target: bolts from its formation slot (or a ring for skills); the form plays its
## attack or skill clip.
func _on_shot(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int) -> void:
	var forms := RunManager.army.forms
	var idx := 0
	for i in forms.size():
		if forms[i]["cid"] == cid and bool(forms[i]["evo"]) == evolved:
			idx = mini(i, int(GameData.P["visible_army_max"]) - 1)
			break
	if _shots.size() > 60:
		_shots.pop_front()
	var ua: UnitAnim = _units.get(Visuals.form_id(cid, evolved))
	if ua != null:
		ua.play("skill" if skill else "attack")
	var fusion := not GameData.class_by_id.has(cid)   # a Fusion fires in its first element's colour
	var col := Visuals.class_color(cid.get_slice("+", 0) if fusion else cid)
	var run := RunManager.run
	var tier := 2 if evolved else (0 if run == null else Visuals.stack_tier(int(run.base[cid])))
	_shots.append({"from": _slot_pos(idx), "to": target, "t": 0.0, "col": col, "skill": skill, "big": tier >= 2,
		"bolts": bolts, "ring": skill and Visuals.fx_spec(Visuals.fx_key(cid.get_slice("+", 0), true)).is_empty()})


## A Majimon attack struck an enemy (GDD 13.1). A basic attack plays its element's hit effect on the monster once the
## bolt lands, and the effect follows the monster. A skill plays its own effect on the struck area (at its main
## target; a Fusion plays both elements' skills) and the hit effect on its other targets. VFX setting: Minimal shows
## skill effects only, Balanced leaves out the hits on secondary targets.
func _on_hit_fx(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool) -> void:
	var vfx := GameSettings.vfx_level()
	var area := skill and primary
	if not area and (vfx == 0 or (vfx == 1 and not primary)):
		return
	var elems := cid.split("+")
	var kind := "boss" if bool(enemy.get("boss", false)) else str(enemy.get("role", "front"))
	var scale := Visuals.fx_scale(area, evolved or elems.size() > 1, kind == "boss")
	for i in (elems.size() if area else 1):
		var key := Visuals.fx_key(elems[i], area)
		var spec := Visuals.fx_spec(key)
		if spec.is_empty():
			continue
		if _fx.size() >= FX_MAX:
			_fx.pop_front()
		var feet := Vector2(0.0, float(Visuals.SPRITE_H[kind]) * FX_FEET) if bool(spec["ground"]) else Vector2.ZERO
		_fx.append({"key": key, "e": {} if area else enemy, "p": CombatSim.pos_of(enemy), "off": feet,
			"t": -(0.0 if skill else SHOT_LIFE) - i * FX_STAGGER, "s": scale})


## Advances the hit and skill effects in game time; a hit effect stays on its monster while the monster lives.
func _tick_fx(step: float) -> void:
	for fx in _fx:
		fx["t"] = float(fx["t"]) + step
		var e: Dictionary = fx["e"]
		if not e.is_empty() and float(e["hp"]) > 0.0:
			fx["p"] = CombatSim.pos_of(e)
	_fx = _fx.filter(func(fx: Dictionary) -> bool: return float(fx["t"]) < Visuals.fx_life(str(fx["key"])))


## Draws the hit and skill effects (their own layer: over the bodies, sharp pixels).
func _draw_fx() -> void:
	_fx_layer.draw_set_transform(Visuals.world_origin())
	if RunManager.run == null or RunManager.intro_left > 0.0:
		return
	for fx in _fx:
		Visuals.draw_fx(_fx_layer, str(fx["key"]), float(fx["t"]), (fx["p"] as Vector2) + (fx["off"] as Vector2), float(fx["s"]))


## A Mouse spell landed: a ring of its radius and an impact spark.
func _on_strike(pos: Vector2, radius: float) -> void:
	_rings.append({"p": pos, "r": radius, "t": 0.0, "c": Visuals.SPELL_COLOR.lightened(0.45)})
	if GameSettings.vfx_level() > 0:
		if _sparks.size() > 24:
			_sparks.pop_front()
		_sparks.append({"p": pos, "t": 0.0, "a": randf() * TAU})


## A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size).
func _on_card_effect(kind: StringName, pos: Vector2, radius: float) -> void:
	if GameSettings.vfx_level() == 0:   # Minimal VFX: no card effect rings
		return
	var spec: Array = Visuals.CARD_FX.get(kind, [Visuals.STRIKE_COLOR, 12.0])
	var r := radius if radius > 0.0 else float(spec[1])
	_rings.append({"p": pos, "r": r, "t": 0.0, "c": spec[0]})
