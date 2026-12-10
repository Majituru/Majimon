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
## Hot spot of the mouse cursor art (art/ui/cursor.png): the arrow tip, in art pixels.
const CURSOR_TIP := Vector2(3, 2)
## Mouse spell colours (the hero's blue-violet flame): glow / trail and bright core.
const SPELL_COLOR := Color("#7A7BFF")
const SPELL_CORE := Color("#EEF3FF")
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
## Hero animation clips (res://art/hero/anim/<clip>.png: square cells in a row, made by tools/art_import.py):
## frames per second and the frame the clip loops back to after its last one (-1 = plays once and holds).
const HERO_ANIMS := {
	"idle": [7.0, 0], "walk": [9.0, 0], "run": [12.0, 0], "cast": [30.0, -1], "hurt": [13.0, -1],
	"death": [10.0, -1], "exhausted": [9.0, 5], "retreat": [11.0, -1], "victory": [10.0, 3],
	"revive": [11.0, -1], "get_up": [11.0, -1],
}
## Cell side of a hero animation sheet in art px, and the height of the standing figure inside a cell (the cell
## centre is the figure's centre, so a cell is drawn at the same point as the still sprite).
const HERO_CELL := 256.0
const HERO_FIGURE_H := 218.0
## Unit animation clips (Majimon forms, LunaMon and monsters; GDD 13.2): seconds one pass of a clip takes. Sheets are
## res://art/<kind>/anim/<id>_<clip>.png, square UNIT_CELL cells in a row (tools/art_import.py unit_anims): idle, walk
## and run are clean loops, attack and skill play once, death plays once and ends on an empty frame.
const UNIT_CLIP_S := {"idle": 1.2, "walk": 0.9, "run": 0.55, "attack": 0.55, "skill": 0.8, "death": 0.6}
## Cell side of a unit sheet in art px, the gap under the figure's feet and the longest side a figure may have in a
## cell (larger sprites were scaled down to it); the same values as tools/art_import.py CHAR_CANVAS / FOOT / FIT.
const UNIT_CELL := 256.0
const UNIT_FOOT := 12.0
const UNIT_FIT := 232.0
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


## World px per art px of an effect (res://art/vfx, made by tools/art_import.py vfx): a hit on a monster and a skill
## on its area; FX_STEP more for an Evolved or Fusion form, and again for a hit on a Boss. With RENDER_SCALE every
## sum gives whole pixels.
const FX_HIT_SCALE := 1.5
const FX_SKILL_SCALE := 1.0
const FX_STEP := 0.5
static var _fx_index: Dictionary = {}
static var _fx_loaded := false


## Sheet record of an effect ("fire_hit", "air_skill"): {frames, w, h, px, py (pivot), fps, ground}; empty when the
## art is missing (the view then keeps its drawn ring).
static func fx_spec(key: String) -> Dictionary:
	if not _fx_loaded:
		_fx_loaded = true
		var path := "res://art/vfx/index.json"
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				_fx_index = d
	if not _fx_index.has(key) or texture("vfx", key) == null:
		return {}
	return _fx_index[key]


## Drawn scale of an effect: by kind, larger for an Evolved or Fusion form and for a hit on a Boss.
static func fx_scale(skill: bool, evolved: bool, on_boss: bool) -> float:
	return (FX_SKILL_SCALE if skill else FX_HIT_SCALE) + (FX_STEP if evolved else 0.0) + (FX_STEP if on_boss and not skill else 0.0)


## Effect key of a class's basic hit or skill ("water", true -> "water_skill").
static func fx_key(cid: String, skill: bool) -> String:
	return "%s_%s" % [cid, "skill" if skill else "hit"]


## Seconds an effect plays (0 when the art is missing).
static func fx_life(key: String) -> float:
	var spec := fx_spec(key)
	return 0.0 if spec.is_empty() else float(spec["frames"]) / float(spec["fps"])


## Draws the frame of an effect t seconds in, its pivot at p (world px), scale world px per art px. False when the
## art is missing or the effect is over.
static func draw_fx(ci: CanvasItem, key: String, t: float, p: Vector2, scale: float, alpha := 1.0) -> bool:
	var spec := fx_spec(key)
	if spec.is_empty() or t < 0.0:
		return false
	var fr := int(t * float(spec["fps"]))
	if fr >= int(spec["frames"]):
		return false
	var cell := Vector2(float(spec["w"]), float(spec["h"]))
	var at := (p - Vector2(float(spec["px"]), float(spec["py"])) * scale).round()
	ci.draw_texture_rect_region(texture("vfx", key), Rect2(at, cell * scale), Rect2(Vector2(fr * cell.x, 0.0), cell), Color(1, 1, 1, alpha))
	return true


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


static var _enemy_ids: Dictionary = {}


## Art id of the monster that plays a role in the region of floor F (regions.json monsters), "" when there is none.
static func enemy_id(F: int, role: String) -> String:
	var key := "%d:%s" % [Formulas.region_index(F), role]
	if not _enemy_ids.has(key):
		var id := ""
		for m: Dictionary in GameData.region_for_floor(F)["monsters"]:
			if str(m["role"]) == role:
				id = slug(str(m["name"]))
		_enemy_ids[key] = id
	return _enemy_ids[key]


## Art ids of every monster of the region of floor F.
static func region_enemy_ids(F: int) -> Array[String]:
	var out: Array[String] = []
	for m: Dictionary in GameData.region_for_floor(F)["monsters"]:
		out.append(slug(str(m["name"])))
	return out


## Sprite of the monster that plays a role in the region of floor F, or null.
static func enemy_texture(F: int, role: String) -> Texture2D:
	var id := enemy_id(F, role)
	return null if id == "" else texture("enemy", id)


## Art id of a base class or its Evolved form ("fire", "fire_evo").
static func form_id(cid: String, evo: bool) -> String:
	return cid + ("_evo" if evo else "")


## Icon art for an icon key (nodes.json "icon", GDD 13): "majimon:<class>" / "majimon_evo:<class>" is that form's
## sprite, any other key res://art/icons/<key>.png; null when no art exists (the caller draws its glyph).
static func icon(key: String) -> Texture2D:
	if key.begins_with("majimon_evo:"):
		return form_texture(key.get_slice(":", 1), true)
	if key.begins_with("majimon:"):
		return form_texture(key.get_slice(":", 1), false)
	return texture("icons", key)


## Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null.
static func form_texture(cid: String, evo: bool, fusion := false) -> Texture2D:
	if fusion:
		return texture("fusion", cid.replace("+", "_"))
	return texture("majimon", form_id(cid, evo))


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


## Size a sprite is drawn at for the height h (width capped by SPRITE_MAX_ASPECT).
static func sprite_size(tex: Texture2D, h: float) -> Vector2:
	var ts := tex.get_size()
	var k := h / ts.y
	if ts.x * k > h * SPRITE_MAX_ASPECT:
		k = h * SPRITE_MAX_ASPECT / ts.x
	return ts * k


## Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT);
## returns the drawn size.
static func draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE) -> Vector2:
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:   # sprites are drawn smaller than their art
		ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var sz := sprite_size(tex, h)
	ci.draw_texture_rect(tex, Rect2(p - sz * 0.5, sz), false, tint)
	return sz


## Ground shadow under every body (GDD 13.1): colour, width as a share of the body width, height as a share of the
## shadow width, and how far the feet sink into it (share of the shadow height).
const SHADOW_COLOR := Color(0.06, 0.04, 0.10, 0.24)
const SHADOW_WIDTH := 0.78
const SHADOW_FLAT := 0.30
const SHADOW_SINK := 0.30
const SHADOW_POINTS := 18


## Draws a soft flat ellipse on the ground for a body whose feet are at `foot` and whose drawn width is `body_w`
## (two layers: a wide faint one and a darker core). It ties the sprite to the ground.
static func draw_shadow(ci: CanvasItem, foot: Vector2, body_w: float) -> void:
	var w := body_w * SHADOW_WIDTH
	var c := foot - Vector2(0, w * SHADOW_FLAT * SHADOW_SINK)
	for layer in 2:
		var rx := w * (0.5 if layer == 0 else 0.36)
		var pts := PackedVector2Array()
		for i in SHADOW_POINTS:
			var a := TAU * float(i) / float(SHADOW_POINTS)
			pts.append(c + Vector2(cos(a) * rx, sin(a) * rx * SHADOW_FLAT))
		ci.draw_colored_polygon(pts, SHADOW_COLOR)


## Frames in a hero animation clip (0 = no sheet, the still sprite is drawn instead).
static func hero_frames(clip: String) -> int:
	var tex := texture("hero/anim", clip)
	return 0 if tex == null else int(tex.get_width() / HERO_CELL)


## Frames per second of a hero animation clip.
static func hero_clip_fps(clip: String) -> float:
	return float((HERO_ANIMS.get(clip, [10.0, -1]) as Array)[0])


## Seconds a hero animation clip takes to play once.
static func hero_clip_length(clip: String) -> float:
	return float(hero_frames(clip)) / hero_clip_fps(clip)


## Frame shown `t` seconds into a clip of `n` frames: a looping clip wraps to its loop frame, the others hold the last.
static func hero_frame(clip: String, t: float, n: int) -> int:
	var f := int(maxf(t, 0.0) * hero_clip_fps(clip))
	if f < n:
		return f
	var loop_from := int((HERO_ANIMS.get(clip, [10.0, -1]) as Array)[1])
	if loop_from < 0 or loop_from >= n:
		return n - 1
	return loop_from + (f - n) % (n - loop_from)


## Draws the hero's animation frame with the standing figure `h` world px tall, centred on p (the same point and size
## as the still sprite). Returns false when the clip has no sheet.
static func draw_hero(ci: CanvasItem, clip: String, t: float, p: Vector2, h: float, tint := Color.WHITE) -> bool:
	var n := hero_frames(clip)
	if n == 0:
		return false
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
		ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var side := h * HERO_CELL / HERO_FIGURE_H
	var src := Rect2(hero_frame(clip, t, n) * HERO_CELL, 0, HERO_CELL, HERO_CELL)
	ci.draw_texture_rect_region(texture("hero/anim", clip), Rect2(p - Vector2(side, side) * 0.5, Vector2(side, side)), src, tint)
	return true


static var _sheets: Dictionary = {}       # unit sheet path -> Texture2D, or null when the file does not exist
static var _sheet_wait: Dictionary = {}   # unit sheet paths being loaded in the background
## True = unit sheets load at once instead of in the background (tests).
static var sheets_now := false


## Animation sheet of a unit clip, or null: the clip does not exist, or the sheet is still loading. Sheets load in the
## background, so entering a region never stalls a frame; the still sprite is drawn until the sheet is there.
static func unit_sheet(kind: String, id: String, clip: String) -> Texture2D:
	var path := "res://art/%s/anim/%s_%s.png" % [kind, id, clip]
	if _sheets.has(path):
		return _sheets[path]
	if not _sheet_wait.has(path):
		if not ResourceLoader.exists(path):
			_sheets[path] = null
			return null
		if sheets_now:
			_sheets[path] = load(path)
			return _sheets[path]
		if ResourceLoader.load_threaded_request(path) != OK:
			_sheets[path] = null
			return null
		_sheet_wait[path] = true
		return null
	var status := ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return null
	_sheet_wait.erase(path)
	_sheets[path] = ResourceLoader.load_threaded_get(path) as Texture2D if status == ResourceLoader.THREAD_LOAD_LOADED else null
	return _sheets[path]


## Forgets the loaded unit sheets of a kind, except those of the ids to keep (the monsters of a region left behind
## give their memory back).
static func drop_unit_sheets(kind: String, keep: Array[String]) -> void:
	var prefix := "res://art/%s/anim/" % kind
	for path: String in _sheets.keys():
		if not path.begins_with(prefix):
			continue
		var kept := false
		for id in keep:
			kept = kept or path.begins_with(prefix + id + "_")
		if not kept:
			_sheets.erase(path)


## Frames in a unit clip (0 = no sheet yet: the still sprite is drawn instead).
static func unit_frames(kind: String, id: String, clip: String) -> int:
	var tex := unit_sheet(kind, id, clip)
	return 0 if tex == null else int(tex.get_width() / UNIT_CELL)


## Frame shown `t` seconds into a unit clip of `n` frames: a loop wraps, a one-shot holds its last frame.
static func unit_frame(clip: String, t: float, n: int, loop: bool) -> int:
	var f := int(maxf(t, 0.0) / float(UNIT_CLIP_S.get(clip, 1.0)) * n)
	return f % n if loop else mini(f, n - 1)


## Draws one frame of a unit clip so that the standing figure is `h` world px tall and centred on p: the same point
## and size as the still sprite res://art/<kind>/<id>.png (width capped by SPRITE_MAX_ASPECT). Returns the figure's
## drawn size, or Vector2.ZERO when the sheet is not there (the caller draws the still sprite).
static func draw_unit(ci: CanvasItem, kind: String, id: String, clip: String, frame: int, p: Vector2, h: float,
		tint := Color.WHITE) -> Vector2:
	var sheet := unit_sheet(kind, id, clip)
	var still := texture(kind, id)
	if sheet == null or still == null:
		return Vector2.ZERO
	if ci.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
		ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var sz := sprite_size(still, h)
	var ts := still.get_size()
	var fit := minf(1.0, UNIT_FIT / maxf(ts.x, ts.y))   # the figure in the cell is the still sprite, scaled to fit
	var k := sz.y / (ts.y * fit)                        # world px per cell px
	var fig_h := roundf(ts.y * fit)
	var corner := p - Vector2(UNIT_CELL * 0.5, UNIT_CELL - UNIT_FOOT - fig_h * 0.5) * k
	var n := int(sheet.get_width() / UNIT_CELL)
	var src := Rect2(clampi(frame, 0, n - 1) * UNIT_CELL, 0, UNIT_CELL, UNIT_CELL)
	ci.draw_texture_rect_region(sheet, Rect2(corner, Vector2(UNIT_CELL, UNIT_CELL) * k), src, tint)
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
