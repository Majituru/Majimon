## World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not affect gameplay.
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
## Supersampling of the world SubViewport: it renders RENDER_SCALE pixels per world px so the detailed sprites stay
## sharp when the window is larger than 1280x720 (GDD 13.1). World coordinates do not change.
const RENDER_SCALE := 2.0
## Drawn height of a sprite in world px by kind (GDD 13.1); the art itself is larger and is scaled down.
const SPRITE_H := {
	"hero": 70.0, "lunamon": 30.0, "base": 44.0, "evo": 54.0, "fusion": 62.0,
	"front": 48.0, "back": 48.0, "swarm": 34.0, "tank": 68.0, "boss": 124.0,
}
## A sprite may be this much wider than its height before it is scaled by width instead.
const SPRITE_MAX_ASPECT := 1.35
## World px per art px of the region layers (ground, top strip, front strip); with RENDER_SCALE it gives whole pixels.
const MAP_SCALE := 2.0
## World-view y of the front strip's top row: just under the lowest army row, so the strip never covers a sprite
## (tools/art_maps.py FRONT_TOP is the same value in art px; the strip may run past the bottom edge).
const MAP_FRONT_TOP := 384.0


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


## File name of a display name: "Timber Wolf" -> "timber_wolf" (tools/art_import.py uses the same rule).
static func slug(display_name: String) -> String:
	var out := ""
	var gap := false
	for ch in display_name.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			if gap and out != "":
				out += "_"
			out += ch
			gap = false
		else:
			gap = true
	return out


static var _enemy_cache: Dictionary = {}


## Sprite of the monster that plays a role in the region of floor F (regions.json monsters), or null.
static func enemy_texture(F: int, role: String) -> Texture2D:
	var key := "%d:%s" % [Formulas.region_index(F), role]
	if not _enemy_cache.has(key):
		var tex: Texture2D = null
		for m: Dictionary in GameData.region_for_floor(F)["monsters"]:
			if str(m["role"]) == role:
				tex = texture("enemy", slug(str(m["name"])))
		_enemy_cache[key] = tex
	return _enemy_cache[key]


## Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null.
static func form_texture(cid: String, evo: bool, fusion := false) -> Texture2D:
	if fusion:
		return texture("fusion", cid.replace("+", "_"))
	return texture("majimon", cid + ("_evo" if evo else ""))


## The three layers of a region (GDD 13.1): "ground" (tiles both ways), "top" (scenery strip) and "front" (foreground
## strip); a missing file gives null and the placeholder ground is drawn instead.
static func region_layer(F: int, layer: String) -> Texture2D:
	return texture("regions", "r%02d_%s" % [Formulas.region_index(F), layer])


static var _card_layout: Dictionary = {}


## Text boxes of a card picture as fractions of it: {"rarity", "name", "desc"} -> [x, y, w, h] (res://art/cards/
## layout.json, written by tools/art_cards.py); empty when the card has no picture.
static func card_layout(card_id: String) -> Dictionary:
	if _card_layout.is_empty():
		var txt := FileAccess.get_file_as_string("res://art/cards/layout.json")
		var data: Variant = JSON.parse_string(txt) if not txt.is_empty() else null
		_card_layout = data if data is Dictionary else {"_": {}}
	return _card_layout.get(card_id, {})


## Draws the sprite res://art/<kind>/<id>.png centred at p with height h and returns true, or returns false when it
## does not exist (the caller then draws its placeholder).
static func draw_art(ci: CanvasItem, kind: String, id: String, p: Vector2, h: float) -> bool:
	var tex := texture(kind, id)
	if tex == null:
		return false
	draw_sprite(ci, tex, p, h)
	return true


## Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT);
## returns the drawn size.
static func draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE) -> Vector2:
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:   # sprites are drawn smaller than their art
		ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var ts := tex.get_size()
	var k := h / ts.y
	if ts.x * k > h * SPRITE_MAX_ASPECT:
		k = h * SPRITE_MAX_ASPECT / ts.x
	var sz := ts * k
	ci.draw_texture_rect(tex, Rect2(p - sz * 0.5, sz), false, tint)
	return sz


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


## LunaMon's warm light (GDD 13.2).
const LUNAMON_COLOR := Color("#FFE9A8")
## LunaMon floats at the hero's shoulder (world px offset from the hero).
const LUNAMON_OFFSET := Vector2(13, -25)
## With its sprite LunaMon stands at the hero's heel instead (world px offset from the hero).
const LUNAMON_HEEL := Vector2(20, 30)


## Draws LunaMon, the hero's non-combat companion (GDD 3.1, 13.2): its sprite if the file exists, else a small
## glowing orb with two eyes that bobs gently. It is at the hero's side from the first second of the game.
static func draw_lunamon(ci: CanvasItem, hero: Vector2, clock: float) -> void:
	var tex := texture("companion", "lunamon")
	if tex != null:   # the art is a small fox at the hero's heel; it breathes instead of floating
		draw_sprite(ci, tex, hero + LUNAMON_HEEL + Vector2(0, sin(clock * 2.4) * 0.8), float(SPRITE_H["lunamon"]))
		return
	var p := hero + LUNAMON_OFFSET + Vector2(0, sin(clock * 2.4) * 2.5)
	ci.draw_circle(p, 11.0, Color(LUNAMON_COLOR, 0.10))
	ci.draw_circle(p, 8.0, Color(LUNAMON_COLOR, 0.18))
	ci.draw_circle(p, 5.0, LUNAMON_COLOR)
	ci.draw_circle(p + Vector2(-1.8, -0.6), 0.9, Color("#5A4416"))
	ci.draw_circle(p + Vector2(1.8, -0.6), 0.9, Color("#5A4416"))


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


## Draws a Majimon icon centred at p: its sprite, or the placeholder (colour = element, a rounded body with eyes;
## Evolved forms larger with a gold rim).
static func draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0) -> void:
	var c: Dictionary = GameData.class_by_id[cid]
	var col := element_color(str(c["element"]))
	var s := (10.0 if evo else 8.0) * scale
	var tex := form_texture(cid, evo)
	if tex != null:
		draw_sprite(ci, tex, p, s * 2.6)
		return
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


## Draws a Fusion icon centred at p: its sprite, or the placeholder (GDD 4.5: a larger body split into its two
## element colours, gold rim, NajiMon-gold crest on top).
static func draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0) -> void:
	var ab := fid.split("+")
	var ca := class_color(ab[0])
	var cb := class_color(ab[1])
	var s := 12.0 * scale
	var tex := form_texture(fid, false, true)
	if tex != null:
		draw_sprite(ci, tex, p - Vector2(0, s * 0.2), s * 2.6)
		return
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
