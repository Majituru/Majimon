## Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse
## input to RunManager.
extends Node2D

## Checker tile size of the placeholder ground in world px.
const TILE := 32.0
## Floating number lifetime in seconds.
const NUMBER_LIFE := 0.7
## Damage numbers: hits within this time and distance of a number add to it; at most this many on screen.
const NUMBER_MERGE_S := 0.3
const NUMBER_MERGE_PX := 18.0
const NUMBER_MAX := 24
## Strike ring lifetime in seconds.
const RING_LIFE := 0.18
## Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150).
const FORMATION_X := [106.0, 64.0, 22.0]
const FORMATION_Y := [-48.0, 16.0, -112.0, 80.0]
## ★ tag of an army body: it sits on the body's own feet (its bottom edge is TAG_DROP + TAG_H - TAG_RISE = 2 px below
## the sprite), so it never reaches the unit standing one row lower (MC Round 53: it covered FajiMon).
const TAG_RISE := 23.0
## Offset from the tag anchor down to the tag box.
const TAG_DROP := 11.0
## Height of the tag box.
const TAG_H := 14.0
## The hero sprite stands a little left of the combat point so melee enemies meet it instead of covering it.
const HERO_SPRITE_OFFSET := Vector2(0, -8)
## Width of the hero's ground shadow as a share of the figure height (the animation cell is wider than the figure).
const HERO_SHADOW_W := 0.52
## Running pace of the hero in world px per second; the region layers scroll left by it. The hero stands while it
## fights (the ground holds still) and runs to the next floor (and through Overrun floors).
const PACE_RUN := 90.0
## Share of the remaining way to the wanted pace covered per second.
const PACE_RATE := 6.0
## Hit feedback on the hero sprite: tint and its fade time in seconds.
const HURT_TINT := Color(1.6, 0.62, 0.62)
const HURT_FLASH := 0.16
## Camera (GDD 13.1): the zoom is fixed per map (region) and eases to a new map's zoom at this share of the remaining
## way per second; it never follows the crowd, so it does not pump in and out.
const ZOOM_RATE := 1.2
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
## Most Majimon skill spells drawn in flight at once.
const CAST_MAX := 40
## Most enemy strikes drawn at once; a back-row shot's flight and a melee burst's life in seconds.
const STRIKE_MAX := 30
const STRIKE_BURST_S := 0.22
## Burst size of a boss blow against a monster's (Round 56 A).
const STRIKE_BOSS_SCALE := 1.5
## Seconds a Laser Rain beam stays lit after it hits, and its height above the hero.
const BEAM_S := 0.14
const BEAM_H := 150.0
## Seconds within which the hero's damage numbers add up into one (hits of the same moment read as one number).
const HERO_NUMBER_MERGE_S := 0.12
## Impact spark lifetime in seconds.
const SPARK_LIFE := 0.22
## Most death clips shown at once (a Blitz floor fells a crowd in one moment; the oldest clip goes first).
const CORPSE_MAX := 48
## Most hit and skill effects playing at once (the oldest drops first), the pause between the effects of a Fusion's
## two elements, and how far below a body's centre its feet are (share of the sprite height; ground effects sit there).
const FX_MAX := 28
const FX_STAGGER := 0.12
const FX_FEET := 0.4
## Readable monsters (GDD 13.1): a monster carries one hit effect at a time and stays clear for FX_REST seconds after
## it; at most FX_SKILL_MAX skill effects play at once, never two of the same kind; hit effects are drawn see-through.
const FX_REST := 0.3
const FX_SKILL_MAX := 3
const FX_HIT_ALPHA := 0.72

var _numbers: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _areas: Array[Dictionary] = []   # Majimon skill areas flashing on the ground: {areas, pts, t, c}
## Most skill areas on the ground at once (older ones go first).
const AREA_MAX := 8
## Peak opacity of a skill area's fill (its edge is drawn twice as strong).
const AREA_ALPHA := 0.16
## Half height of a fissure: it cuts across every lane of the widest map.
const FISSURE_HALF_H := 200.0
## How far a lane wave runs past its main target (world px).
const LANE_RUN := 260.0
var _opened: Array[Dictionary] = []   # chests just opened: {p, t (seconds left), coins: [{v, d, gem}]}
var _chest_born: Dictionary = {}      # chest position -> clock time it dropped (the drop-in animation)
## World height of a chest, its drop-in time, how long an opened one plays and how many coins fly out of it.
const CHEST_H := 30.0
const CHEST_DROP_S := 0.6
const CHEST_OPEN_S := 1.5
const CHEST_COINS := 14
var _army: Array[Dictionary] = []   # army on the field, one entry per class or Fusion: {id, cid, evo, fusion, base, stars, dps, slot}
var _slots: Dictionary = {}         # entry id -> formation slot, kept while the entry stays on the field
var _strikes: Array[Dictionary] = []   # enemy blows on the hero (MC Round 27): {kind "burst" | "beam", p, a, t, life, c, s, min}
var _hero_number := {}                 # the hero's newest damage number (hits within HERO_NUMBER_MERGE_S add up in it)
var _beam_n := 0                       # Laser Rain beams landed since the ability began (the next beam's lane)
var _casts: Array[Dictionary] = []   # Majimon skill spells in flight (MC Round 27): {from, at, e, left, total, c, bend, big}
var _sparks: Array[Dictionary] = []   # Mouse spell impacts: {p, t, a (start angle)}
var _zoom := 1.0        # camera zoom: 1 = normal view, smaller = pulled back
## Screen area of the field clear of the HUD cards (top cards and notices end at y 156, the bottom card starts at 584):
## the Boss weak point is placed inside it so a click on it never lands on a card.
const WEAK_SAFE := Rect2(56, 176, 780, 392)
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
var _charge_since := INF  # seconds since a missed charge landed (its attack clip follows through)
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
	add_to_group(&"world_view")   # the TEST-ONLY click simulator finds the field here (TestClicker)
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
	EventBus.majimon_skill_area.connect(_on_skill_area)
	EventBus.majimon_skill_cast.connect(_on_skill_cast)
	EventBus.enemy_struck.connect(_on_enemy_struck)
	EventBus.projectile_destroyed.connect(func(p: Vector2) -> void: _on_strike(p, BossAI.PROJECTILE_RADIUS * 2.0))
	EventBus.card_effect.connect(_on_card_effect)
	EventBus.boss_charge.connect(_on_boss_charge)
	EventBus.chest_opened.connect(_on_chest_opened)
	EventBus.chest_dropped.connect(_on_chest_dropped)
	EventBus.mouse_cast.connect(func(_target: Vector2, _manual: bool) -> void: _hero.cast())
	EventBus.hero_hp_changed.connect(_on_hero_hp)
	EventBus.hero_hit.connect(_on_hero_hit)
	EventBus.run_intro.connect(func(kind: StringName, _seconds: float) -> void: _hero.play_intro(kind))
	EventBus.run_ended.connect(func(reason: StringName, _floor_num: int) -> void: _hero.end(reason))
	EventBus.enemy_fell.connect(_on_enemy_fell)
	# a damaging ability plays the attack clip timed to its hits (UnitAnim.enemy_pose); the others the skill clip
	EventBus.boss_ability.connect(_on_boss_ability)
	EventBus.boss_rage.connect(_on_boss_rage)


## Updates camera, cursor and effects, and redraws every frame.
func _process(delta: float) -> void:
	_update_camera(delta)
	_sync_army()
	var origin := Visuals.world_origin()
	var m := get_local_mouse_position() - origin
	if RunManager.dev_cursor.is_finite():
		m = RunManager.dev_cursor
	RunManager.cursor = m
	RunManager.cursor_inside = view_rect().has_point(m + origin)
	var vr := view_rect()
	var k := vr.size.x / Visuals.FIELD_SIZE.x   # view px per screen px
	RunManager.weak_bounds = Rect2(vr.position + WEAK_SAFE.position * k - origin, WEAK_SAFE.size * k)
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
	var area_life := float(GameData.P["skill_area_flash_s"])
	for ar in _areas:
		ar["t"] = float(ar["t"]) + delta
	_areas = _areas.filter(func(ar: Dictionary) -> bool: return float(ar["t"]) < area_life)
	for o: Dictionary in _opened:
		o["t"] = float(o["t"]) - delta
	_opened = _opened.filter(func(o: Dictionary) -> bool: return float(o["t"]) > 0.0)
	for sp in _sparks:
		sp["t"] = float(sp["t"]) + delta
	_sparks = _sparks.filter(func(sp: Dictionary) -> bool: return float(sp["t"]) < SPARK_LIFE)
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
	for a in _army:
		if bool(a["fusion"]):
			continue
		var key := Visuals.form_id(str(a["cid"]), bool(a["evo"]))
		on_field[key] = true
		if not _units.has(key):
			_units[key] = UnitAnim.new("majimon", key)
		(_units[key] as UnitAnim).tick(step, _pace)
	for key: String in _units.keys():
		if not on_field.has(key):
			_units.erase(key)
	_charge_since += step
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
	return clampf(_zoom_base() / (ext * CombatSim.LANE_SPREAD + ZOOM_MARGIN), lowest_zoom(), 1.0)


## World px from the hero line to the edge of the framed band at normal zoom.
static func _zoom_base() -> float:
	return CombatSim.LANE_BASE_SIDE * CombatSim.LANE_SPREAD + ZOOM_MARGIN


## Farthest the camera pulls back: every lane of the largest map in view.
static func lowest_zoom() -> float:
	return _zoom_base() / (CombatSim.LANE_MAX_SIDE * CombatSim.LANE_SPREAD + ZOOM_MARGIN)


## Fixed zoom of floor F's map (GDD 13.1): it frames every lane of the map (CombatSim.lanes_for) and its spawn distance
## at the right edge, whichever needs more room; the same for every floor and the boss of a region.
static func map_zoom(F: int) -> float:
	@warning_ignore("integer_division")
	var side := CombatSim.lanes_for(F) / 2
	var view := Vector2(Visuals.world_view_size())
	var by_dist := (view.x - SPAWN_INSET) / (CombatSim.HERO_POS.x + Formulas.map_spawn_distance(F))
	return minf(zoom_for(float(side)), clampf(by_dist, lowest_zoom(), 1.0))


## The part of the world the camera shows, in view coordinates (before world_origin). The view scales around the left
## end of the hero line, so the army stays at the left edge and the field opens to the right, up and down.
func view_rect() -> Rect2:
	var view := Vector2(Visuals.world_view_size())
	var pivot_y := Visuals.world_origin().y + CombatSim.HERO_POS.y
	return Rect2(Vector2(0.0, pivot_y - pivot_y / _zoom), view / _zoom)


## Camera (GDD 13.1): holds the current map's fixed zoom (easing once when the region changes), sets the SubViewport
## transform and the approach stretch that keeps the map's spawn point at the right edge of the view.
func _update_camera(delta: float) -> void:
	var F := RunManager.run.floor_num if RunManager.run != null else 1
	if RunManager.run != null and RunManager.state != RunManager.State.IDLE and RunManager.state != RunManager.State.END:
		var target := map_zoom(F)
		_zoom += (target - _zoom) * (1.0 - exp(-ZOOM_RATE * delta))
		if absf(target - _zoom) < 0.0005:
			_zoom = target
	var spawn := Formulas.map_spawn_distance(F)
	var view := Vector2(Visuals.world_view_size())
	CombatSim.far_stretch = (((view.x - SPAWN_INSET) / _zoom - CombatSim.HERO_POS.x) / spawn - 1.0) / spawn
	var vp := get_viewport() as SubViewport
	if vp != null:
		var k := Visuals.RENDER_SCALE * _zoom
		var pivot := Vector2(0.0, Visuals.world_origin().y + CombatSim.HERO_POS.y)
		vp.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, pivot * Visuals.RENDER_SCALE * (1.0 - _zoom))


## Where a world point is on the screen (guides point at chests and weak points; GDD 12.4).
func screen_point(p: Vector2) -> Vector2:
	var vp := get_viewport()
	var cont := vp.get_parent() as Control
	return cont.get_global_transform() * (vp.canvas_transform * (p + Visuals.world_origin()))


## A left click inside the world is one manual Mouse strike at that point; a right click turns Auto-Strike on / off.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed or (mb.button_index != MOUSE_BUTTON_LEFT and mb.button_index != MOUSE_BUTTON_RIGHT):
			return
		var p := (make_input_local(mb) as InputEventMouseButton).position   # the point of the click itself
		if not view_rect().has_point(p):
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			RunManager.click(p - Visuals.world_origin())
		elif RunManager.run != null and not RunManager.paused and not RunManager.card_open and not RunManager.guide_open:
			RunManager.toggle_auto_strike()


## Walking pace the hero wants now: 0 while it fights or waits, a run between floors and through a floor the army
## overruns (it walks while it speeds up and slows down).
static func pace_target() -> float:
	var RM := RunManager
	if RM.run == null or RM.intro_left > 0.0:
		return 0.0
	match RM.state:
		RunManager.State.FLOOR_TRANSITION:
			return PACE_RUN
		RunManager.State.OVERRUN:
			return PACE_RUN
	return 0.0


## Hero HP changed (kept for the next comparison).
func _on_hero_hp(hp: float, _max_hp: float) -> void:
	_hero_hp = hp


## The hero lost HP in this step (Round 56 A): the sprite flashes at every VFX level, the hurt clip may play (it
## interrupts a cast) and a red "-N" rises over the head (hits of the same moment add up; Damage Numbers "off" hides it).
func _on_hero_hit(amount: float) -> void:
	_hero_flash = HURT_FLASH
	_hero.hurt()
	if GameSettings.dmg_numbers() == "off":
		return
	if not _hero_number.is_empty() and float(_hero_number["t"]) < HERO_NUMBER_MERGE_S and _numbers.has(_hero_number):
		_hero_number["v"] = float(_hero_number["v"]) + amount
		_hero_number["s"] = "-" + NumberFormat.fmt(float(_hero_number["v"]))
		return
	if _numbers.size() >= NUMBER_MAX:
		_numbers.pop_front()
	_hero_number = {"p": CombatSim.HERO_POS + Vector2(-6, -float(Visuals.SPRITE_H["hero"]) - 4.0), "v": amount,
		"s": "-" + NumberFormat.fmt(amount), "crit": false, "t": 0.0, "c": UiTheme.HP}
	_numbers.append(_hero_number)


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
	var foes: Array = [] if RunManager.intro_left > 0.0 else RunManager.combat.active()   # the stream shows after the Revive intro
	foes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))   # lower lanes in front
	_draw_shadows(foes, hero_at, hero_h)   # every shadow first: a shadow never covers a body
	_draw_skill_areas()   # on the ground, under every body
	_draw_army()
	_draw_hero(hero_at, hero_h, hero_tint)
	for c in _corpses:   # fallen monsters lie under the living ones
		var cid := str(c["id"])
		var cf := Visuals.unit_frame("death", float(c["t"]), Visuals.unit_frames("enemy", cid, "death"), false)
		Visuals.draw_unit(self, "enemy", cid, "death", cf, c["p"], float(Visuals.SPRITE_H[str(c["role"])]))
	var bodies: Array = []   # every standing body: [y, enemy, position, member phase]; packs draw each member
	for e: Dictionary in foes:
		var pts := CombatSim.member_points(e)
		for k in pts.size():
			bodies.append([pts[k].y, e, pts[k], 0.0 if k == 0 else fposmod(float(k) * 0.37, 1.0)])
	bodies.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))   # lower bodies in front
	var bars: Array = []
	for b: Array in bodies:
		var e: Dictionary = b[1]
		var p: Vector2 = b[2]
		var role := str(e["role"])
		var kind := "boss" if bool(e["boss"]) else role
		var tex := Visuals.enemy_texture(run.floor_num, kind)
		var r := Visuals.body_radius(role)
		if tex != null:
			var tint := Color.WHITE
			if bool(e["harmless"]):
				tint = Color(0.72, 0.88, 1.0, 0.82)
			if float(e["flash"]) > 0.0 and float(b[3]) == 0.0:
				tint = Color(1.4, 1.25, 1.25, tint.a)
			var eid := Visuals.enemy_id(run.floor_num, kind)
			var strike := _boss_strike() if bool(e["boss"]) else [INF, INF]
			var pose := UnitAnim.enemy_pose(e, eid, _unit_clock, _boss_skill if bool(e["boss"]) else -1.0, float(b[3]),
				float(strike[0]), float(strike[1]))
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
		if float(b[3]) == 0.0:   # one bar per enemy, over its front body
			bars.append([e, p, r])
	if foes.any(func(e: Dictionary) -> bool: return bool(e["boss"])):
		_draw_hero(hero_at, hero_h, hero_tint)   # a wide Boss stands close: the hero stays in front of it (MC Round 29)
	for bar: Array in bars:
		var e: Dictionary = bar[0]
		var p: Vector2 = bar[1]
		var r := float(bar[2])
		var hpf := clampf(float(e["hp"]) / float(e["max_hp"]), 0.0, 1.0)
		if hpf < 1.0 or bool(e["boss"]):
			var w := maxf(14.0, r * 1.4)
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w, 3)), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(p + Vector2(-w * 0.5, -r - 6), Vector2(w * hpf, 3)), Visuals.HP_COLOR)
	_draw_boss_kit()
	_draw_hands()
	var chill := RunManager.combat.mods
	if float(chill.get("chill", 0.0)) > 0.0:   # Chilling Field zone in front of the hero
		var cr := float(chill["chill_radius"])
		draw_arc(CombatSim.HERO_POS, cr, -PI * 0.5, PI * 0.5, 32, Color(Visuals.CHILL_COLOR, 0.35), 1.5)
		draw_circle(CombatSim.HERO_POS, cr, Color(Visuals.CHILL_COLOR, 0.05))
		# say what the circle is (user bug list #5: "a big circle in front of the hero")
		draw_string(_font, CombatSim.HERO_POS + Vector2(cr * 0.35, -cr * 0.92), tr("card.chilling_field.name"),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(Visuals.CHILL_COLOR, 0.75))
	_draw_spells()
	_draw_casts()
	_draw_strikes()
	for rg in _rings:
		var k := float(rg["t"]) / RING_LIFE
		draw_arc(rg["p"], float(rg["r"]) * (0.6 + 0.4 * k), 0.0, TAU, 24, Color(rg.get("c", Visuals.STRIKE_COLOR), 1.0 - k), 2.0)
	for n in _numbers:
		var a := 1.0 - float(n["t"]) / NUMBER_LIFE
		var nc := Color(n.get("c", UiTheme.GOLD if bool(n["crit"]) else Color.WHITE), a)
		draw_string(_font, n["p"], str(n["s"]), HORIZONTAL_ALIGNMENT_CENTER, -1,
			roundi((12.0 if bool(n["crit"]) or n.has("c") else 10.0) / _zoom), nc)   # numbers keep their size on screen


## Ground shadows of the army, the hero, LunaMon and the enemies (GDD 13.1), drawn before any body.
func _draw_shadows(foes: Array, hero_at: Vector2, hero_h: float) -> void:
	var run := RunManager.run
	for a in _army:
		var slot := int(a["slot"])
		if slot < 0:
			continue
		var fusion := bool(a["fusion"])
		var tex := Visuals.form_texture(str(a["cid"]), bool(a["evo"]), fusion)
		var h := float(Visuals.SPRITE_H["fusion" if fusion else ("evo" if bool(a["evo"]) else "base")])
		if tex != null:
			Visuals.draw_shadow(self, _slot_pos(slot) + Vector2(0, h * 0.5), Visuals.sprite_size(tex, h).x)
		else:
			Visuals.draw_shadow(self, _slot_pos(slot) + Vector2(0, 9.0), 18.0)
	Visuals.draw_shadow(self, hero_at + Vector2(0, hero_h * 0.5), hero_h * HERO_SHADOW_W)
	var luna := Visuals.texture("companion", "lunamon")
	if luna != null:
		var lh := float(Visuals.SPRITE_H["lunamon"])
		Visuals.draw_shadow(self, CombatSim.HERO_POS + Visuals.LUNAMON_HEEL + Vector2(0, lh * 0.5), Visuals.sprite_size(luna, lh).x)
	for e: Dictionary in foes:
		var role := "boss" if bool(e["boss"]) else str(e["role"])
		var tex := Visuals.enemy_texture(run.floor_num, role)
		for p: Vector2 in CombatSim.member_points(e):   # a pack: one shadow per member
			if tex != null:
				var h := float(Visuals.SPRITE_H[role])
				Visuals.draw_shadow(self, p + Vector2(0, h * 0.5), Visuals.sprite_size(tex, h).x)
			else:
				var r := Visuals.body_radius(str(e["role"]))
				Visuals.draw_shadow(self, p + Vector2(0, r), r * 2.0)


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


## What the player acts on by hand (GDD 3.4, 3.10): the Boss's weak point while it charges (a target mark and
## a ring that closes in as the time runs out), the stagger mark over a Boss whose charge was broken and chests waiting
## for a click.
func _draw_hands() -> void:
	var RM := RunManager
	if RM.run == null or RM.state == RunManager.State.END:
		return
	var P := GameData.P
	var pulse := 0.5 + 0.5 * sin(_clock * 10.0)
	var ai := RM.combat.boss_ai
	if ai != null and float(ai.boss.get("stagger_t", 0.0)) > 0.0 and float(ai.boss["hp"]) > 0.0:
		var top := CombatSim.pos_of(ai.boss) + Vector2(0, -float(Visuals.SPRITE_H["boss"]) * 0.5 - 6.0)
		for i in 3:   # three stars circling over the staggered Boss
			var a := _clock * 5.0 + TAU * i / 3.0
			draw_circle(top + Vector2(cos(a) * 10.0, sin(a) * 3.5), 2.2, UiTheme.GOLD)
	if RM.charge_left > 0.0:
		var k := clampf(RM.charge_left / float(P["boss_charge_s"]), 0.0, 1.0)
		var wr := float(P["boss_weak_radius_px"])
		var core := wr * 0.42
		draw_circle(RM.weak_at, core, Color(UiTheme.GOLD, 0.35 + 0.4 * pulse))
		var mark := Visuals.texture("ui", "weak_point")
		if mark != null:
			var ms := Vector2.ONE * core * (2.6 + 0.25 * pulse)
			draw_texture_rect(mark, Rect2(RM.weak_at - ms * 0.5, ms), false)
		else:
			draw_arc(RM.weak_at, core, 0.0, TAU, 24, Color.WHITE, 1.5)
			for i in 4:   # target ticks
				var d := Vector2.from_angle(TAU * i / 4.0)
				draw_line(RM.weak_at + d * (core + 2.0), RM.weak_at + d * (core + 7.0), Color.WHITE, 1.5)
		draw_arc(RM.weak_at, core + (wr * 1.1) * k, 0.0, TAU, 36, Color(UiTheme.HP, 0.95), 2.0)
	for c: Dictionary in RM.chests:
		_draw_chest(c["pos"], float(c["left"]))
	for o: Dictionary in _opened:
		_draw_chest_open(o)
	draw_set_transform(Visuals.world_origin())


## A chest waiting for a click (GDD 3.10). It drops in from above, lands with a squash and a puff, then sits in a
## turning halo with twinkles and gives a little hop now and then; in its last seconds it shakes and flickers.
func _draw_chest(pos: Vector2, left: float) -> void:
	var age := _clock - float(_chest_born.get(pos, -99.0))
	var p := pos
	var sq := Vector2.ONE
	var rot := 0.0
	var alpha := 1.0
	var landed := age >= CHEST_DROP_S * 0.55
	if age < CHEST_DROP_S:
		var k := age / CHEST_DROP_S
		if not landed:   # the fall: stretched, fading in
			var f := k / 0.55
			p.y -= 54.0 * (1.0 - f * f)
			sq = Vector2(0.86, 1.16)
			alpha = clampf(f * 3.0, 0.0, 1.0)
		else:            # the landing: squash, then one small bounce
			var b := (k - 0.55) / 0.45
			p.y -= 7.0 * sin(b * PI)
			var q := maxf(0.0, 1.0 - b * 2.5)
			sq = Vector2(1.0 + 0.26 * q, 1.0 - 0.24 * q)
	else:
		p.y += sin(_clock * 3.0 + pos.x) * 1.2
		var hop := fmod(age, 2.4)
		if hop < 0.28:   # a little hop every few seconds: "I am still here"
			var h := hop / 0.28
			p.y -= 5.0 * sin(h * PI)
			rot = 0.14 * sin(h * TAU)
	if left < 3.0:        # about to fade: shake and flicker instead of vanishing
		rot += 0.13 * sin(_clock * 38.0)
		alpha *= 0.55 + 0.45 * absf(sin(_clock * 9.0))
	draw_set_transform(Visuals.world_origin())
	if landed:
		# halo: slow turning rays and a soft pulse behind the chest
		var pulse := 0.5 + 0.5 * sin(_clock * 4.0)
		for i in 8:
			var a0 := _clock * 0.9 + TAU * i / 8.0
			draw_colored_polygon(PackedVector2Array([pos, pos + Vector2.from_angle(a0 - 0.13) * 30.0, pos + Vector2.from_angle(a0 + 0.13) * 30.0]),
				Color(1.0, 0.93, 0.55, (0.20 + 0.12 * pulse) * alpha))
		draw_circle(pos, 16.0 + 2.0 * pulse, Color(1.0, 0.93, 0.55, (0.22 + 0.10 * pulse) * alpha))
		for i in 4:   # twinkles
			var tw := fmod(_clock * 0.9 + i * 0.37, 1.0)
			var tp := pos + Vector2.from_angle(TAU * i / 4.0 + 0.6 + pos.x) * (17.0 + 4.0 * i) + Vector2(0, -6.0 * tw)
			_draw_twinkle(tp, 3.2 * sin(tw * PI), Color(1.0, 0.97, 0.75, sin(tw * PI) * alpha))
	if age < CHEST_DROP_S and landed:   # landing puff: a low dust ring
		var d := (age - CHEST_DROP_S * 0.55) / (CHEST_DROP_S * 0.45)
		draw_arc(pos + Vector2(0, CHEST_H * 0.42), 8.0 + 16.0 * d, PI * 1.05, PI * 1.95, 14, Color(1, 1, 1, 0.55 * (1.0 - d)), 2.0)
		draw_arc(pos + Vector2(0, CHEST_H * 0.42), 8.0 + 16.0 * d, PI * 0.05, PI * 0.95, 14, Color(1, 1, 1, 0.35 * (1.0 - d)), 2.0)
	draw_set_transform(Visuals.world_origin() + p, rot, sq)
	var tex := Visuals.texture("ui", "chest")
	if tex != null:
		var ts := Visuals.sprite_size(tex, CHEST_H)
		draw_texture_rect(tex, Rect2(-ts * 0.5, ts), false, Color(1, 1, 1, alpha))
		return
	var wood := Color("#8A5A2B", alpha)
	draw_rect(Rect2(Vector2(-9, -3), Vector2(18, 10)), wood)
	draw_rect(Rect2(Vector2(-9, -8), Vector2(18, 6)), wood.lightened(0.18))
	draw_rect(Rect2(Vector2(-9, -3), Vector2(18, 2)), Color(UiTheme.GOLD, alpha))
	draw_rect(Rect2(Vector2(-2, -4), Vector2(4, 5)), Color(UiTheme.GOLD.lightened(0.3), alpha))
	draw_rect(Rect2(Vector2(-9, -8), Vector2(18, 15)), Color("#2B1A0A", alpha), false, 1.0)


## A chest that was just opened: the lid pops (the open chest overshoots and settles), a beam of gold light rises,
## coins and gems fly out in arcs, then everything fades.
func _draw_chest_open(o: Dictionary) -> void:
	var pos: Vector2 = o["p"]
	var age := CHEST_OPEN_S - float(o["t"])
	var fade := clampf(float(o["t"]) / 0.35, 0.0, 1.0)
	draw_set_transform(Visuals.world_origin())
	# flash at the moment of opening
	if age < 0.18:
		draw_circle(pos, 10.0 + 150.0 * age, Color(1.0, 0.96, 0.7, 0.75 * (1.0 - age / 0.18)))
	# the beam of light out of the chest
	var beam := clampf(1.0 - age / 0.9, 0.0, 1.0)
	if beam > 0.0:
		var w0 := 7.0
		var w1 := 20.0 + 6.0 * sin(_clock * 12.0)
		var top := pos + Vector2(0, -64.0)
		draw_polygon(PackedVector2Array([pos + Vector2(-w0, -4), pos + Vector2(w0, -4), top + Vector2(w1, 0), top + Vector2(-w1, 0)]),
			PackedColorArray([Color(1.0, 0.9, 0.45, 0.55 * beam), Color(1.0, 0.9, 0.45, 0.55 * beam), Color(1.0, 0.9, 0.45, 0.0), Color(1.0, 0.9, 0.45, 0.0)]))
	# the chest itself: a pop that overshoots, then settles
	var pop := 1.0 + 0.45 * exp(-age * 9.0) * cos(age * 22.0)
	draw_set_transform(Visuals.world_origin() + pos + Vector2(0, -3.0 * exp(-age * 6.0)), 0.0, Vector2(pop, 2.0 - pop))
	var tex := Visuals.texture("ui", "chest_open")
	if tex != null:
		var ts := Visuals.sprite_size(tex, CHEST_H)
		draw_texture_rect(tex, Rect2(-ts * 0.5, ts), false, Color(1, 1, 1, fade))
	else:
		draw_rect(Rect2(Vector2(-9, -3), Vector2(18, 10)), Color("#8A5A2B", fade))
		draw_rect(Rect2(Vector2(-9, -12), Vector2(18, 4)), Color("#A5763E", fade))
	draw_set_transform(Visuals.world_origin())
	# coins and gems: thrown up and out, pulled down by gravity, spinning (a coin seen edge-on gets thin)
	var coin := Visuals.icon("coin")
	var gem := Visuals.icon("nodecoin")
	for c: Dictionary in o.get("coins", []):
		var t := age - float(c["d"])
		if t <= 0.0:
			continue
		var v: Vector2 = c["v"]
		var cp := pos + Vector2(0, -6) + v * t + Vector2(0, 150.0) * t * t
		var spin := absf(cos(t * 14.0 + float(c["d"]) * 40.0))
		var ca := fade * clampf(t / 0.08, 0.0, 1.0)
		var ctex: Texture2D = gem if bool(c["gem"]) else coin
		if ctex != null:
			var cs := Vector2(9.0 * maxf(0.25, spin), 9.0)
			draw_texture_rect(ctex, Rect2(cp - cs * 0.5, cs), false, Color(1, 1, 1, ca))
		else:
			draw_circle(cp, 2.6, Color(UiTheme.NODECOIN if bool(c["gem"]) else UiTheme.GOLD, ca))
		if spin > 0.92:
			_draw_twinkle(cp + Vector2(2, -2), 2.4, Color(1, 1, 0.85, ca))


## A four-point twinkle.
func _draw_twinkle(p: Vector2, r: float, col: Color) -> void:
	if r <= 0.2 or col.a <= 0.02:
		return
	draw_line(p + Vector2(-r, 0), p + Vector2(r, 0), col, 1.0)
	draw_line(p + Vector2(0, -r), p + Vector2(0, r), col, 1.0)
	draw_circle(p, r * 0.3, col)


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
	if ai.calm_left <= 0.0:   # in Rage since its calm opening ended (Round 56 B)
		draw_arc(bp, br + 10.0, 0.0, TAU, 32, Color(UiTheme.HP, 0.22 + 0.16 * sin(_clock * 5.0)), 2.0)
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
	for q in ai.queue:
		var left := float(q["t"])
		if str(q["id"]) == "wave_blast" and left <= float(q["fly"]):
			# Wave Blast rolls from the Boss: an arc that grows until it reaches the hero, where the damage lands
			var to := CombatSim.HERO_POS - bp
			var wr := to.length() * (1.0 - left / float(q["fly"]))
			var mid := to.angle()
			draw_arc(bp, wr, mid - 0.9, mid + 0.9, 28, Color(_region_color(), 0.85), 4.0)
			draw_arc(bp, maxf(0.0, wr - 6.0), mid - 0.8, mid + 0.8, 24, Color(_region_color().lightened(0.5), 0.45), 2.0)
		elif str(q["id"]) == "laser_rain":
			# Laser Rain: every beam marks its spot first (a thin line that brightens), then strikes
			var bx := beam_x(int(q["k"]))
			var foot := Vector2(bx, CombatSim.HERO_POS.y + HERO_SPRITE_OFFSET.y)
			var near := 1.0 - clampf(left / maxf(0.001, float(q["total"])), 0.0, 1.0)
			draw_line(foot - Vector2(0, BEAM_H), foot, Color(UiTheme.HP, 0.25 + 0.6 * near), 1.5)
			draw_circle(foot, 2.0 + 2.0 * near, Color(UiTheme.HP, 0.3 + 0.5 * near))
	for p in ai.projectiles:
		var pos: Vector2 = p["pos"]
		draw_circle(pos, BossAI.PROJECTILE_RADIUS, Visuals.PROJECTILE_COLOR)
		draw_arc(pos, BossAI.PROJECTILE_RADIUS + 2.0, -PI * 0.5, -PI * 0.5 + TAU * float(p["hp"]) / float(p["max_hp"]), 16,
			Color.WHITE, 1.0)


## Army on the field (GDD 13.2): one entry per class (its Evolved form once it has one, the base units counted under
## it) and one per Fusion, so every Majimon the player owns has a body. An entry keeps its formation slot for as
## long as it lives (nobody shifts when another form joins); with more entries than slots a stronger newcomer takes
## the slot of the weakest one and the rest wait behind the "+N" badge.
func _sync_army() -> void:
	_army.clear()
	var run := RunManager.run
	if run == null:
		_slots.clear()
		return
	var by_id: Dictionary = {}
	for f: Dictionary in RunManager.army.forms:
		var fusion := bool(f["fusion"])
		var id := str(f["cid"])
		if not by_id.has(id):
			by_id[id] = {"id": id, "cid": id, "evo": false, "fusion": fusion, "base": 0, "stars": 0, "dps": 0.0, "slot": -1}
			_army.append(by_id[id])
		var a: Dictionary = by_id[id]
		a["dps"] = float(a["dps"]) + Army.form_dps(f)
		if fusion:
			a["stars"] = run.fusion_stars(id)
		elif bool(f["evo"]):
			a["evo"] = true
			a["stars"] = int(run.evo_stars[id])
		else:
			a["base"] = roundi(Formulas.class_units(run.level("cp:" + id)))   # power counter xN (Round 47 A)
	for id: String in _slots.keys():
		if not by_id.has(id):
			_slots.erase(id)
	var cap := int(GameData.P["visible_army_max"])
	for a in _army:
		if _slots.has(a["id"]):
			continue
		var used: Dictionary = {}
		for id: String in _slots:
			used[_slots[id]] = id
		var free := -1
		for i in cap:
			if not used.has(i):
				free = i
				break
		if free < 0:   # full: the newcomer may take the place of the weakest body
			var weakest := ""
			for id: String in _slots:
				if weakest == "" or float(by_id[id]["dps"]) < float(by_id[weakest]["dps"]):
					weakest = id
			if weakest == "" or float(by_id[weakest]["dps"]) >= float(a["dps"]):
				continue
			free = int(_slots[weakest])
			_slots.erase(weakest)
		_slots[a["id"]] = free
	for a in _army:
		a["slot"] = int(_slots.get(a["id"], -1))


## The body of every army entry in its slot, with its counters (xN power, ★ stars), then the "+N" badge for
## entries without a slot (GDD 13.2).
func _draw_army() -> void:
	var run := RunManager.run
	var shown := _army.filter(func(a: Dictionary) -> bool: return int(a["slot"]) >= 0)
	shown.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _slot_pos(int(a["slot"])).y < _slot_pos(int(b["slot"])).y)   # lower rows in front
	var tags: Array = []   # [position, text, gold]; drawn after the bodies so a lower row never covers a counter
	for a: Dictionary in shown:
		var p := _slot_pos(int(a["slot"]))
		var cid := str(a["cid"])
		var evo := bool(a["evo"])
		var fusion := bool(a["fusion"])
		var tex := Visuals.form_texture(cid, evo, fusion)
		var h := float(Visuals.SPRITE_H["fusion" if fusion else ("evo" if evo else "base")])
		var half := h * 0.5 if tex != null else 9.0   # placeholder bodies are about 18 px
		if fusion:
			if tex != null:
				Visuals.draw_sprite(self, tex, p, h)
			else:
				Visuals.draw_fusion(self, cid, p)
			tags.append([p + Vector2(0, half - TAG_RISE), "★%d" % int(a["stars"]), true])
			continue
		var n := int(a["base"])
		if not evo and Visuals.stack_tier(n) >= 2 and GameSettings.vfx_level() >= 2:
			draw_circle(p, half + 4.0, Color(Visuals.element_color(str(GameData.class_by_id[cid]["element"])).lightened(0.3), 0.35))
		if Spending.can_evolve(run, cid) and Formulas.can_afford(run.moncoin, Spending.evolve_price(run, cid)):
			var pulse := 0.6 + 0.4 * sin(_clock * 6.0)
			draw_arc(p, half + 5.0, 0.0, TAU, 28, Color(UiTheme.GOLD, pulse), 2.0)
		if tex != null:
			var ua: UnitAnim = _units.get(Visuals.form_id(cid, evo))
			if ua == null or Visuals.draw_unit(self, "majimon", ua.id, ua.clip(), ua.frame(), p, h) == Vector2.ZERO:
				Visuals.draw_sprite(self, tex, p, h)
		else:
			Visuals.draw_majimon(self, cid, evo, p)
		if evo:   # base forms carry no counter (Round 49: no xN or Lv tag on the field)
			tags.append([p + Vector2(0, half - TAG_RISE), "★%d" % int(a["stars"]), true])
	for t: Array in tags:
		_draw_tag(t[0], str(t[1]), bool(t[2]))
	if _army.size() > shown.size():
		var bp := Vector2(FORMATION_X[FORMATION_X.size() - 1], CombatSim.HERO_POS.y + FORMATION_Y[FORMATION_Y.size() - 1] + 40.0)
		var sb := UiTheme.box(Color(0, 0, 0, 0.55), 6)
		draw_style_box(sb, Rect2(bp - Vector2(13, 7), Vector2(26, 14)))
		draw_string(_font, bp + Vector2(-13, 4), "+%d" % (_army.size() - shown.size()), HORIZONTAL_ALIGNMENT_CENTER, 26, 9, UiTheme.TEXT)


## The ★N counter at the feet of an Evolved form or a Fusion (p = body centre + half height - TAG_RISE).
func _draw_tag(p: Vector2, tag: String, gold: bool) -> void:
	var tw := _font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 8.0
	var tp := p + Vector2(-tw * 0.5, TAG_DROP)
	draw_style_box(UiTheme.box(Color(0, 0, 0, 0.6), 6), Rect2(tp, Vector2(tw, TAG_H)))
	_crisp_text(tp + Vector2(4, 11), tag, 11, UiTheme.GOLD if gold else UiTheme.TEXT)


## Text drawn at the world texture's own pixel size (user bug list #6): the glyphs are rasterised at size x the
## camera scale and drawn scaled back, so labels stay sharp at any zoom instead of a small bitmap stretched up.
func _crisp_text(p: Vector2, text: String, size: int, col: Color) -> void:
	var k := maxf(1.0, Visuals.RENDER_SCALE * _zoom)
	draw_set_transform(Visuals.world_origin() + p, 0.0, Vector2.ONE / k)   # draw_set_transform replaces, not stacks
	draw_string(_font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size * k), col)
	draw_set_transform(Visuals.world_origin())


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
	for i in range(_numbers.size() - 1, maxi(-1, _numbers.size() - 12), -1):   # hits on the same spot add up
		var n: Dictionary = _numbers[i]
		if not n.has("o"):
			continue   # a chest's +MonCoin number never merges (it has no origin; its key error flooded the log, MC Round 3)
		if float(n["t"]) < NUMBER_MERGE_S and (n["o"] as Vector2).distance_to(pos) < NUMBER_MERGE_PX:
			n["v"] = float(n["v"]) + amount
			n["s"] = NumberFormat.fmt(float(n["v"]))
			n["crit"] = bool(n["crit"]) or crit
			return
	if _numbers.size() >= NUMBER_MAX:
		_numbers.pop_front()
	_numbers.append({"p": pos + Vector2(-8, -12), "o": pos, "v": amount, "s": NumberFormat.fmt(amount), "crit": crit, "t": 0.0})


## A Majimon form attacked one target: its body plays the attack or skill clip (a class shows one body for its base
## and Evolved forms). Nothing flies across the field (GDD 13.2); a skill without effect art gets a ring on its target.
func _on_shot(cid: String, _evolved: bool, target: Vector2, skill: bool, _bolts: int) -> void:
	for a in _army:
		if a["id"] == cid and not bool(a["fusion"]):
			var ua: UnitAnim = _units.get(Visuals.form_id(cid, bool(a["evo"])))
			if ua != null and not skill:   # a skill's clip plays when its spell leaves (_on_skill_cast)
				ua.play("attack")
			break
	var first := cid.get_slice("+", 0)   # a Fusion uses its first element's colour
	if skill and Visuals.fx_spec(Visuals.fx_key(first, true)).is_empty():
		if _rings.size() > 40:
			_rings.pop_front()
		_rings.append({"p": target, "r": 24.0, "t": 0.0, "c": Visuals.class_color(first)})


## A Majimon form cast its skill (MC Round 27): its body plays the skill clip and a spell in the class colour flies
## from it to the target (bending like the hero's spell); the damage lands with it.
func _on_skill_cast(cid: String, evolved: bool, enemy: Dictionary, seconds: float) -> void:
	var from := CombatSim.HERO_POS
	for a in _army:
		if a["id"] == cid:
			if int(a["slot"]) >= 0:
				from = _slot_pos(int(a["slot"]))
			if not bool(a["fusion"]):
				var ua: UnitAnim = _units.get(Visuals.form_id(cid, bool(a["evo"])))
				if ua != null:
					ua.play("skill")
			break
	if _casts.size() >= CAST_MAX:
		_casts.pop_front()
	_casts.append({"from": from + Vector2(10, -10), "at": CombatSim.pos_of(enemy), "e": enemy, "left": seconds,
		"total": seconds, "c": Visuals.class_color(cid.get_slice("+", 0)), "big": evolved or cid.contains("+"),
		"bend": (1.0 if randf() < 0.5 else -1.0) * randf_range(SPELL_BEND.x, SPELL_BEND.y)})


## The Boss enters Rage (Round 56 B): red rings burst from its body; a faint red aura stays (_draw_boss_kit).
func _on_boss_rage() -> void:
	var ai := RunManager.combat.boss_ai
	if ai == null:
		return
	var bp := CombatSim.pos_of(ai.boss)
	for r: float in [30.0, 54.0, 80.0]:
		_rings.append({"p": bp, "r": r, "t": 0.0, "c": UiTheme.HP})


## The boss began an ability: a non-damaging one plays the skill clip (a damaging one plays the attack clip on its
## strike); Laser Rain starts its beams from the first lane.
func _on_boss_ability(id: String) -> void:
	_boss_skill = -1.0 if BossAI._damaging(id) else 0.0
	if id == "laser_rain":
		_beam_n = 0


## The region's element colour (enemy strikes and boss abilities are drawn in it).
func _region_color() -> Color:
	var reg: Dictionary = GameData.regions[Formulas.region_index(RunManager.run.floor_num) - 1]
	return Visuals.element_color(str(reg["element"]))


## Lane x of Laser Rain beam k around the hero.
static func beam_x(k: int) -> float:
	return CombatSim.HERO_POS.x + float((k * 2) % 5 - 2) * 7.0


## An enemy's attack landed, in the step the HP drops (MC Round 27, Round 56 A): a burst in front of the hero in the
## region's element colour (the sprites carry no baked-in effect); a boss blow is STRIKE_BOSS_SCALE larger, Wave Blast
## adds a ring on the hero and Laser Rain lights its beam. With effects off the burst is a plain flash, never nothing.
func _on_enemy_struck(enemy: Dictionary) -> void:
	if RunManager.run == null:
		return
	if _strikes.size() >= STRIKE_MAX:
		_strikes.pop_front()
	var col := _region_color()
	var chest := CombatSim.HERO_POS + HERO_SPRITE_OFFSET
	var p := chest + Vector2(14.0, randf_range(-10.0, 6.0))
	var ability := str(enemy.get("ability", ""))
	if ability == "laser_rain":
		p = Vector2(beam_x(_beam_n), chest.y)
		_strikes.append({"kind": "beam", "p": p, "t": 0.0, "life": BEAM_S, "c": col})
		_beam_n += 1
	elif ability == "wave_blast":
		_rings.append({"p": CombatSim.HERO_POS, "r": 40.0, "t": 0.0, "c": col})
	_strikes.append({"kind": "burst", "p": p, "a": randf() * TAU, "t": 0.0, "life": STRIKE_BURST_S, "c": col,
		"s": STRIKE_BOSS_SCALE if bool(enemy.get("boss", false)) else 1.0, "min": GameSettings.vfx_level() == 0})


## Draws the enemy strikes: Back-row shots in flight (a glowing dart with a tail; CombatSim.shots, so the dart
## arrives in the step the HP drops), blows as a star burst that fades out, Laser Rain beams as a bright column.
func _draw_strikes() -> void:
	if RunManager.run != null:
		var chest := CombatSim.HERO_POS + HERO_SPRITE_OFFSET
		var col := _region_color()
		for sh: Dictionary in RunManager.combat.shots:
			var k := clampf(1.0 - float(sh["left"]) / CombatSim.SHOT_S, 0.0, 1.0)
			var a: Vector2 = (sh["from"] as Vector2) + Vector2(-8, -6)
			var head := a.lerp(chest, k)
			var tail := a.lerp(chest, maxf(0.0, k - 0.25))
			draw_line(tail, head, Color(col, 0.55), 3.0)
			draw_circle(head, 3.2, Color(col.lightened(0.25), 0.9))
			draw_circle(head, 1.6, col.lightened(0.75))
	for s in _strikes:
		var k := float(s["t"]) / float(s["life"])
		var col: Color = s["c"]
		var p: Vector2 = s["p"]
		if str(s["kind"]) == "beam":
			var top := p - Vector2(0, BEAM_H)
			draw_line(top, p, Color(col, 0.55 * (1.0 - k)), 9.0)
			draw_line(top, p, Color(col.lightened(0.7), 1.0 - k), 3.0)
			continue
		var sc := float(s["s"])
		draw_circle(p, (3.0 + 6.0 * k) * sc, Color(col.lightened(0.4), 0.55 * (1.0 - k)))
		if bool(s["min"]):
			continue
		for i in 5:
			var dir := Vector2.from_angle(float(s["a"]) + i * TAU / 5.0)
			draw_line(p + dir * (3.0 + 8.0 * k) * sc, p + dir * (6.0 + 12.0 * k) * sc, Color(col, 1.0 - k), 1.6 * sc)


## Draws the hero (its clip, or the still sprite, or the shape) and LunaMon at its heel.
func _draw_hero(hero_at: Vector2, hero_h: float, hero_tint: Color) -> void:
	if not Visuals.draw_hero(self, _hero.clip(), _hero.time(), hero_at, hero_h, hero_tint):
		var hero_tex := Visuals.texture("hero", "hero")
		if hero_tex != null:
			Visuals.draw_sprite(self, hero_tex, hero_at, hero_h, hero_tint)
		else:
			Visuals.draw_shape(self, "hero", CombatSim.HERO_POS, Visuals.HERO_COLOR)
	if Visuals.draw_unit(self, "companion", "lunamon", _luna.clip(), _luna.frame(), CombatSim.HERO_POS + Visuals.LUNAMON_HEEL,
			float(Visuals.SPRITE_H["lunamon"])) == Vector2.ZERO:
		Visuals.draw_lunamon(self, CombatSim.HERO_POS, _clock)


## Majimon skill spells in flight: a glowing orb in the class colour with a fading trail on a bent path.
func _draw_casts() -> void:
	var trail := GameSettings.vfx_level() > 0
	for c in _casts:
		var a: Vector2 = c["from"]
		var to: Vector2 = c["at"]
		var mid := a.lerp(to, 0.5) + (to - a).orthogonal() * float(c["bend"])
		var c1 := a.lerp(mid, 2.0 / 3.0)
		var c2 := to.lerp(mid, 2.0 / 3.0)
		var k := clampf(1.0 - float(c["left"]) / float(c["total"]), 0.0, 1.0)
		var head := a.bezier_interpolate(c1, c2, to, k)
		var col: Color = c["c"]
		var r := SPELL_HEAD * (1.5 if bool(c["big"]) else 1.15)
		if trail:
			var k0 := maxf(0.0, k - SPELL_TAIL)
			var prev := a.bezier_interpolate(c1, c2, to, k0)
			for i in range(1, 9):
				var f := float(i) / 8.0
				var q := a.bezier_interpolate(c1, c2, to, lerpf(k0, k, f))
				draw_line(prev, q, Color(col, 0.08 + 0.7 * f), (0.6 + 2.2 * f) * r)
				prev = q
			draw_circle(head, r * 2.6, Color(col, 0.25))
		draw_circle(head, r * 1.6, Color(col.lightened(0.2), 0.85))
		draw_circle(head, r * 0.8, col.lightened(0.7))


## A Majimon skill struck its area (GDD 4.1): the area flashes on the ground for skill_area_flash_s in the class colour.
func _on_skill_area(cid: String, _evolved: bool, areas: Array, points: Array[Vector2]) -> void:
	if points.is_empty():
		return
	if _areas.size() >= AREA_MAX:
		_areas.pop_front()
	_areas.append({"areas": areas, "pts": points.duplicate(), "t": 0.0, "c": Visuals.class_color(cid.get_slice("+", 0))})


## Draws the skill areas (GDD 4.1): cone from the hero, lane wave, fissure across the lanes, circles and the hero ring
## as soft ground shapes; a chain as lines from body to body. They fade out over skill_area_flash_s.
func _draw_skill_areas() -> void:
	var life := float(GameData.P["skill_area_flash_s"])
	var h := CombatSim.HERO_POS
	for ar in _areas:
		var k := 1.0 - float(ar["t"]) / life
		var fill := Color(ar["c"], AREA_ALPHA * k)
		var edge := Color(ar["c"], AREA_ALPHA * 2.0 * k)
		var pts: Array = ar["pts"]
		var p0: Vector2 = pts[0]
		for a: Array in ar["areas"]:
			var size := float(a[1])
			match str(a[0]):
				"chain":
					if pts.size() > 1:
						draw_polyline(PackedVector2Array(pts), edge, 3.0)
				"cone":
					var dir := (p0 - h).normalized() if p0.distance_to(h) > 1.0 else Vector2.RIGHT
					var reach := p0.distance_to(h) + float(GameData.P["skill_cone_reach_px"]) * (float(a[2]) if a.size() > 2 else 1.0)
					var poly := PackedVector2Array([h])
					for i in 9:
						poly.append(h + dir.rotated(deg_to_rad(lerpf(-size, size, i / 8.0))) * reach)
					draw_colored_polygon(poly, fill)
					poly.append(h)
					draw_polyline(poly, edge, 1.5)
				"lane":
					var r := Rect2(h.x, p0.y - size, p0.x - h.x + LANE_RUN, size * 2.0)
					draw_rect(r, fill)
					draw_rect(r, edge, false, 1.5)
				"fissure":
					var r := Rect2(p0.x - size, h.y - FISSURE_HALF_H, size * 2.0, FISSURE_HALF_H * 2.0)
					draw_rect(r, fill)
					draw_rect(r, edge, false, 1.5)
				"hero":
					draw_circle(h, size, fill)
					draw_arc(h, size, 0.0, TAU, 48, edge, 1.5)
				_:
					draw_circle(p0, size, fill)
					draw_arc(p0, size, 0.0, TAU, 40, edge, 1.5)


## A Majimon attack struck an enemy (GDD 13.1). A basic attack plays its element's hit effect on the monster, and the
## effect follows the monster. A skill plays its own effect on the struck area (at its main target; a Fusion plays
## both elements' skills) and the hit effect on its other targets. The monsters stay readable: one hit effect per
## monster with a short rest after it, a few skill effects at once and never two of a kind. VFX setting: Minimal
## shows skill effects only, Balanced leaves out the hits on secondary targets.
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
		if spec.is_empty() or _fx_busy(key, enemy, area):
			continue
		if _fx.size() >= FX_MAX:
			_fx.pop_front()
		var feet := Vector2(0.0, float(Visuals.SPRITE_H[kind]) * FX_FEET) if bool(spec["ground"]) else Vector2.ZERO
		_fx.append({"key": key, "e": {} if area else enemy, "p": CombatSim.pos_of(enemy), "off": feet,
			"t": -i * FX_STAGGER, "s": scale, "area": area})


## True when a new effect would only pile up: the monster still carries a hit effect (or rests after one), or the
## same skill effect is already playing, or FX_SKILL_MAX skill effects are.
func _fx_busy(key: String, enemy: Dictionary, area: bool) -> bool:
	var skills := 0
	for fx in _fx:
		if bool(fx["area"]):
			skills += 1
			if area and str(fx["key"]) == key:
				return true
		elif not area and is_same(fx["e"], enemy):
			return true
	return area and skills >= FX_SKILL_MAX


## Advances the hit and skill effects in game time; a hit effect stays on its monster while the monster lives and
## holds its place for FX_REST more seconds (nothing is drawn then).
func _tick_fx(step: float) -> void:
	for c in _casts:
		var ce: Dictionary = c["e"]
		if not ce.is_empty() and float(ce["hp"]) > 0.0:
			c["at"] = CombatSim.pos_of(ce)
		c["left"] = float(c["left"]) - step
	_casts = _casts.filter(func(c: Dictionary) -> bool: return float(c["left"]) > 0.0)
	for s in _strikes:
		s["t"] = float(s["t"]) + step
	_strikes = _strikes.filter(func(s: Dictionary) -> bool: return float(s["t"]) < float(s["life"]))
	for fx in _fx:
		fx["t"] = float(fx["t"]) + step
		var e: Dictionary = fx["e"]
		if not e.is_empty() and float(e["hp"]) > 0.0:
			fx["p"] = CombatSim.pos_of(e)
	_fx = _fx.filter(func(fx: Dictionary) -> bool:
		return float(fx["t"]) < Visuals.fx_life(str(fx["key"])) + (0.0 if bool(fx["area"]) else FX_REST))


## Draws the hit and skill effects (their own layer: over the bodies, sharp pixels; hits see-through).
func _draw_fx() -> void:
	_fx_layer.draw_set_transform(Visuals.world_origin())
	if RunManager.run == null or RunManager.intro_left > 0.0:
		return
	for fx in _fx:
		Visuals.draw_fx(_fx_layer, str(fx["key"]), float(fx["t"]), (fx["p"] as Vector2) + (fx["off"] as Vector2), float(fx["s"]),
			1.0 if bool(fx["area"]) else FX_HIT_ALPHA)


## A Mouse spell landed: an area strike flashes its circle (MC Round 3b), a single strike shows an impact spark (with
## effects off a small ring marks the hit instead).
func _on_strike(pos: Vector2, radius: float) -> void:
	if radius > float(GameData.P["mouse_base_radius_px"]) + 0.5:   # an area strike shows its circle (MC Round 3b)
		_rings.append({"p": pos, "r": radius, "t": 0.0, "c": Visuals.SPELL_COLOR.lightened(0.45)})
	elif GameSettings.vfx_level() <= 0:
		_rings.append({"p": pos, "r": minf(radius, 10.0), "t": 0.0, "c": Visuals.SPELL_COLOR.lightened(0.45)})
	if GameSettings.vfx_level() > 0:
		if _sparks.size() > 24:
			_sparks.pop_front()
		_sparks.append({"p": pos, "t": 0.0, "a": randf() * TAU})


## Boss charge events: a gold burst where the charge was broken, a red ring on the hero when it lands.
func _on_boss_charge(what: StringName, pos: Vector2, _value: float) -> void:
	if what == &"broken":
		_rings.append({"p": pos, "r": 36.0, "t": 0.0, "c": UiTheme.GOLD})
		_rings.append({"p": pos, "r": 18.0, "t": 0.0, "c": Color.WHITE})
	elif what == &"hit":
		_rings.append({"p": CombatSim.HERO_POS, "r": 46.0, "t": 0.0, "c": UiTheme.HP})
		_hero_flash = HURT_FLASH
		_charge_since = 0.0


## The boss's next strike and the time since its last one: ability hits (BossAI) and a charge that is about to land.
func _boss_strike() -> Array:
	var ai := RunManager.combat.boss_ai
	var nxt := INF
	var since := _charge_since
	if ai != null:
		nxt = ai.next_strike()
		since = minf(since, ai.since_strike)
	if RunManager.charge_left > 0.0:
		nxt = minf(nxt, RunManager.charge_left)
	return [nxt, since]


## A chest dropped: its drop-in animation starts now.
func _on_chest_dropped(pos: Vector2, _seconds: float) -> void:
	_chest_born[pos] = _clock
	if _chest_born.size() > 16:   # old entries of chests long gone
		_chest_born.erase(_chest_born.keys()[0])


## A chest was opened: the open chest with its burst of coins, gold rings and the MonCoin it paid as a floating number.
func _on_chest_opened(pos: Vector2, moncoin: float, _nodecoin: float) -> void:
	var coins: Array[Dictionary] = []
	for i in CHEST_COINS if GameSettings.vfx_level() > 0 else 5:
		var ang := -PI * 0.5 + randf_range(-1.05, 1.05)
		coins.append({"v": Vector2.from_angle(ang) * randf_range(70.0, 135.0), "d": randf() * 0.22, "gem": i % 5 == 4})
	_opened.append({"p": pos, "t": CHEST_OPEN_S, "coins": coins})
	_chest_born.erase(pos)
	_rings.append({"p": pos, "r": 22.0, "t": 0.0, "c": UiTheme.GOLD})
	_rings.append({"p": pos, "r": 34.0, "t": 0.0, "c": Color.WHITE})
	_numbers.append({"p": pos + Vector2(-8, -14), "s": "+" + NumberFormat.fmt(moncoin), "crit": true, "t": 0.0})


## A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size).
func _on_card_effect(kind: StringName, pos: Vector2, radius: float) -> void:
	if GameSettings.vfx_level() == 0:   # Minimal VFX: no card effect rings
		return
	var spec: Array = Visuals.CARD_FX.get(kind, [Visuals.STRIKE_COLOR, 12.0])
	var r := radius if radius > 0.0 else float(spec[1])
	_rings.append({"p": pos, "r": r, "t": 0.0, "c": spec[0]})
