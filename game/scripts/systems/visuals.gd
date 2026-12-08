## Placeholder visuals (GDD 13): sprite path from data if present, else a coloured shape; sizes do not affect gameplay.
class_name Visuals
extends RefCounted

## Element colours for placeholders (UI palette family, TECHNICAL 4.11).
const ELEMENT_COLORS := {
	"normal": Color("#D6DCE8"), "neutral": Color("#D6DCE8"), "fire": Color("#FF6B3D"), "water": Color("#3D9BFF"),
	"earth": Color("#B08850"), "air": Color("#7EE0C3"), "light": Color("#FFE066"), "void": Color("#8A5CF6"),
	"life": Color("#5EE08A"), "death": Color("#9AA3B5"),
}
## Placeholder shape and half-size per enemy role (front square, tank big square, back triangle, swarm small circle).
const ROLE_SHAPES := {
	"front": ["square", 9.0], "tank": ["square", 14.0], "back": ["triangle", 10.0],
	"swarm": ["circle", 5.0], "boss": ["diamond", 26.0], "hero": ["circle", 10.0],
}
## Hero colour (UI gold).
const HERO_COLOR := Color("#F2C94C")
## HP bar colour.
const HP_COLOR := Color("#FF5C6C")
## Mouse strike ring colour.
const STRIKE_COLOR := Color(1, 0.95, 0.7)
## Chilling Field zone colour.
const CHILL_COLOR := Color("#BFE9FF")
## Card mechanic rings (EventBus.card_effect kind -> [colour, default radius px]).
const CARD_FX := {
	&"chain": [Color("#8FD3FF"), 10.0], &"kinetic": [Color("#E8ECF5"), 60.0], &"echo": [Color("#C792FF"), 14.0],
	&"nova": [Color("#F2C94C"), 320.0], &"astral": [Color("#7FC8FF"), 120.0], &"poison_wave": [Color("#7BD389"), 80.0],
	&"freeze": [Color("#BFE9FF"), 12.0], &"frenzy": [Color("#FF5C6C"), 22.0], &"vampiric": [Color("#FF7AA2"), 18.0],
}
## Armor Stance shield ring.
const SHIELD_COLOR := Color("#7FB8FF")
## Flame Breath cone.
const BREATH_COLOR := Color("#FF8A3D")
## Boss projectiles (shoot them down with the Mouse).
const PROJECTILE_COLOR := Color("#C77DFF")
## Realm field on the 1280x720 UI: left of the 380 px right panel; the world fills all of it (UI reference).
const FIELD_SIZE := Vector2(900, 720)
## World pixel scale in the field. One knob: 900/640 fills the field with a 640x512 world; 2.0 gives sharp
## integer pixels with a 450x360 world (enemies then walk in from off-screen). Change here only.
const WORLD_SCALE := 900.0 / 640.0
## Height of the combat lane band in world px (CombatSim coordinates); centred vertically in the world view.
const COMBAT_BAND_H := 360.0


## World SubViewport size in world pixels for the current scale.
static func world_view_size() -> Vector2i:
	return Vector2i(ceili(FIELD_SIZE.x / WORLD_SCALE), ceili(FIELD_SIZE.y / WORLD_SCALE))


## Offset from world-view pixels to CombatSim coordinates (combat band centred vertically).
static func world_origin() -> Vector2:
	return Vector2(0.0, floorf((world_view_size().y - COMBAT_BAND_H) * 0.5))

static var _tex_cache: Dictionary = {}


## Texture for res://art/<kind>/<id>.png, or null when no art exists yet.
static func texture(kind: String, id: String) -> Texture2D:
	var path := "res://art/%s/%s.png" % [kind, id]
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]


## Placeholder body radius of a role (also used for mouse hit tolerance).
static func body_radius(role: String) -> float:
	return float(ROLE_SHAPES.get(role, ["square", 8.0])[1])


## Colour of an element id.
static func element_color(el: String) -> Color:
	return ELEMENT_COLORS.get(el, Color.WHITE)


## Tint the "Eternal" palette mixes into Endless regions (GDD 8.1).
const ETERNAL_TINT := Color("#B48CFF")


## Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+).
static func region_color(F: int) -> Color:
	var col := element_color(str(GameData.region_for_floor(F)["element"]))
	if F > int(GameData.P["act2_last_floor"]):
		col = col.lerp(ETERNAL_TINT, 0.45)
	return col


## Draws one role shape centred at p on a CanvasItem.
static func draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color) -> void:
	var spec: Array = ROLE_SHAPES.get(role, ["square", 8.0])
	var s: float = spec[1]
	var outline := col.darkened(0.55)
	match str(spec[0]):
		"square":
			ci.draw_rect(Rect2(p - Vector2(s, s), Vector2(s, s) * 2.0), col)
			ci.draw_rect(Rect2(p - Vector2(s, s), Vector2(s, s) * 2.0), outline, false, 1.0)
		"triangle":
			var pts := PackedVector2Array([p + Vector2(-s, s), p + Vector2(s, s), p + Vector2(0, -s)])
			ci.draw_colored_polygon(pts, col)
			pts.append(pts[0])
			ci.draw_polyline(pts, outline, 1.0)
		"circle":
			ci.draw_circle(p, s, col)
			ci.draw_arc(p, s, 0.0, TAU, 16, outline, 1.0)
		"diamond":
			var d := PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)])
			ci.draw_colored_polygon(d, col)
			d.append(d[0])
			ci.draw_polyline(d, outline, 2.0)


## Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6).
static func stack_tier(n: int) -> int:
	if n >= int(GameData.P["stack_tier_trail"]):
		return 2
	return 1 if n >= int(GameData.P["stack_tier_volley"]) else 0


## Draws a placeholder Majimon (GDD 13: colour = element): a rounded body with eyes; Evolved forms are larger with a gold rim.
static func draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0) -> void:
	var c: Dictionary = GameData.class_by_id[cid]
	var col := element_color(str(c["element"]))
	var s := (10.0 if evo else 8.0) * scale
	var body := Rect2(p - Vector2(s, s * 0.9), Vector2(s * 2.0, s * 1.8))
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(s * 0.7))
	sb.border_color = UiTheme.GOLD if evo else col.darkened(0.55)
	sb.set_border_width_all(maxi(1, int(scale * (1.5 if evo else 1.0))))
	ci.draw_style_box(sb, body)
	var eye := col.darkened(0.75)
	ci.draw_rect(Rect2(p + Vector2(-s * 0.5, -s * 0.25), Vector2(s * 0.3, s * 0.45)), eye)
	ci.draw_rect(Rect2(p + Vector2(s * 0.2, -s * 0.25), Vector2(s * 0.3, s * 0.45)), eye)


## Colour of a class's element.
static func class_color(cid: String) -> Color:
	return element_color(str(GameData.class_by_id[cid]["element"]))


## Draws a placeholder Fusion (GDD 4.5: a big ★ form): a larger body split into its two element colours, gold rim,
## NajiMon-gold crest on top.
static func draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0) -> void:
	var ab := fid.split("+")
	var ca := class_color(ab[0])
	var cb := class_color(ab[1])
	var s := 12.0 * scale
	var body := Rect2(p - Vector2(s, s * 0.9), Vector2(s * 2.0, s * 1.8))
	var r := int(s * 0.7)
	var left := StyleBoxFlat.new()
	left.bg_color = ca
	left.corner_radius_top_left = r
	left.corner_radius_bottom_left = r
	ci.draw_style_box(left, Rect2(body.position, Vector2(s, body.size.y)))
	var right := StyleBoxFlat.new()
	right.bg_color = cb
	right.corner_radius_top_right = r
	right.corner_radius_bottom_right = r
	ci.draw_style_box(right, Rect2(body.position + Vector2(s, 0), Vector2(s, body.size.y)))
	var rim := StyleBoxFlat.new()
	rim.draw_center = false
	rim.set_corner_radius_all(r)
	rim.border_color = UiTheme.GOLD
	rim.set_border_width_all(maxi(1, int(scale * 2.0)))
	ci.draw_style_box(rim, body)
	var crest := class_color("naji")
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.35, -s * 0.85), p + Vector2(0, -s * 1.35),
		p + Vector2(s * 0.35, -s * 0.85)]), crest)
	ci.draw_rect(Rect2(p + Vector2(-s * 0.5, -s * 0.25), Vector2(s * 0.3, s * 0.45)), ca.darkened(0.75))
	ci.draw_rect(Rect2(p + Vector2(s * 0.2, -s * 0.25), Vector2(s * 0.3, s * 0.45)), cb.darkened(0.75))
