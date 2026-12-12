## Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph.
class_name UiIcon
extends Control

## Glyph id: moncoin, nodecoin, mutatecoin, rebirthcoin, fusion, heart, shield, flag, pause, cycle, cursor, lock, check, play, star, chevrons, bolt, waves, card, tree, person, sliders, exit, back, down, infinity, trophy, bars, trash.
var kind := "moncoin"
## Main colour.
var color := Color.WHITE
## Icon art drawn instead of the glyph when set (res://art/icons, or a form's sprite); null draws the glyph.
var texture: Texture2D = null
## Art up to this size is pixel art: it is drawn at a whole multiple of its size; bigger pictures are fitted.
const PIXEL_ART_MAX := 64.0
## Side of the glyph when the control is bigger than the glyph should be (0 = fill the control).
var glyph_size := 0.0


## Creates an icon of a kind, colour and size.
static func make(k: String, col: Color, s: float = 20.0) -> UiIcon:
	var i := UiIcon.new()
	i.kind = k
	i.color = col
	i.custom_minimum_size = Vector2(s, s)
	i.size = Vector2(s, s)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


## Draws the glyph inside the control rect.
func _draw() -> void:
	if texture != null:
		_draw_art()
		return
	var s := minf(size.x, size.y) if glyph_size <= 0.0 else minf(glyph_size, minf(size.x, size.y))
	var c := size * 0.5
	var r := s * 0.5
	var w := maxf(1.5, s * 0.11)
	match kind:
		"moncoin":
			draw_circle(c, r * 0.9, color.darkened(0.25))
			draw_circle(c, r * 0.62, color)
			draw_arc(c, r * 0.4, 0, TAU, 20, color.darkened(0.3), w * 0.7, true)
		"nodecoin":
			_poly([c + Vector2(0, -r * 0.9), c + Vector2(r * 0.9, 0), c + Vector2(0, r * 0.9), c + Vector2(-r * 0.9, 0)], color)
			_poly([c + Vector2(0, -r * 0.4), c + Vector2(r * 0.4, 0), c + Vector2(0, r * 0.4), c + Vector2(-r * 0.4, 0)], color.lightened(0.45))
		"mutatecoin":
			var pts: PackedVector2Array = []
			for i in 6:
				pts.append(c + Vector2.from_angle(TAU * i / 6.0 - PI / 2.0) * r * 0.9)
			_poly(pts, color)
			draw_circle(c, r * 0.35, color.lightened(0.35))
		"rebirthcoin":
			draw_circle(c, r * 0.9, color)
			_poly([c + Vector2(0, -r * 0.55), c + Vector2(r * 0.32, r * 0.05), c + Vector2(0, r * 0.45),
				c + Vector2(-r * 0.32, r * 0.05)], color.lightened(0.7))
		"fusion":
			draw_arc(c + Vector2(-r * 0.28, 0), r * 0.5, 0, TAU, 20, color, w, true)
			draw_arc(c + Vector2(r * 0.28, 0), r * 0.5, 0, TAU, 20, color, w, true)
		"heart":
			draw_circle(c + Vector2(-r * 0.36, -r * 0.2), r * 0.42, color)
			draw_circle(c + Vector2(r * 0.36, -r * 0.2), r * 0.42, color)
			_poly([c + Vector2(-r * 0.78, -r * 0.05), c + Vector2(r * 0.78, -r * 0.05), c + Vector2(0, r * 0.8)], color)
		"shield":
			_line([c + Vector2(0, -r * 0.85), c + Vector2(r * 0.7, -r * 0.55), c + Vector2(r * 0.6, r * 0.3), c + Vector2(0, r * 0.85),
				c + Vector2(-r * 0.6, r * 0.3), c + Vector2(-r * 0.7, -r * 0.55), c + Vector2(0, -r * 0.85)], w)
		"flag":
			draw_line(c + Vector2(-r * 0.55, -r * 0.8), c + Vector2(-r * 0.55, r * 0.85), color, w, true)
			_poly([c + Vector2(-r * 0.5, -r * 0.8), c + Vector2(r * 0.65, -r * 0.45), c + Vector2(-r * 0.5, r * 0.1)], color)
		"pause":
			draw_rect(Rect2(c + Vector2(-r * 0.5, -r * 0.6), Vector2(r * 0.32, r * 1.2)), color)
			draw_rect(Rect2(c + Vector2(r * 0.18, -r * 0.6), Vector2(r * 0.32, r * 1.2)), color)
		"cycle":
			draw_arc(c, r * 0.6, -PI * 0.15, PI * 0.85, 16, color, w, true)
			draw_arc(c, r * 0.6, PI * 0.85, PI * 1.85, 16, color, w, true)
			_poly([c + Vector2(r * 0.85, -r * 0.35), c + Vector2(r * 0.3, -r * 0.35), c + Vector2(r * 0.6, r * 0.05)], color)
			_poly([c + Vector2(-r * 0.85, r * 0.35), c + Vector2(-r * 0.3, r * 0.35), c + Vector2(-r * 0.6, -r * 0.05)], color)
		"cursor":
			_poly([c + Vector2(-r * 0.5, -r * 0.75), c + Vector2(r * 0.6, r * 0.1), c + Vector2(0.0, r * 0.2), c + Vector2(-r * 0.25, r * 0.8)], color)
		"lock":
			draw_arc(c + Vector2(0, -r * 0.15), r * 0.38, PI, TAU, 12, color, w, true)
			draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.15), Vector2(r * 1.1, r * 0.9)), color)
		"check":
			_line([c + Vector2(-r * 0.55, 0), c + Vector2(-r * 0.15, r * 0.4), c + Vector2(r * 0.6, -r * 0.45)], w * 1.3)
		"play":
			_poly([c + Vector2(-r * 0.45, -r * 0.6), c + Vector2(r * 0.6, 0), c + Vector2(-r * 0.45, r * 0.6)], color)
		"star":
			var sp: PackedVector2Array = []
			for i in 10:
				var rr := r * (0.9 if i % 2 == 0 else 0.4)
				sp.append(c + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * rr)
			_poly(sp, color)
		"trophy":
			_poly([c + Vector2(-r * 0.55, -r * 0.75), c + Vector2(r * 0.55, -r * 0.75), c + Vector2(r * 0.42, -r * 0.05),
				c + Vector2(r * 0.12, r * 0.22), c + Vector2(-r * 0.12, r * 0.22), c + Vector2(-r * 0.42, -r * 0.05)], color)
			draw_arc(c + Vector2(-r * 0.55, -r * 0.4), r * 0.28, PI * 0.5, PI * 1.5, 10, color, w * 0.8, true)
			draw_arc(c + Vector2(r * 0.55, -r * 0.4), r * 0.28, -PI * 0.5, PI * 0.5, 10, color, w * 0.8, true)
			_poly([c + Vector2(-r * 0.1, r * 0.2), c + Vector2(r * 0.1, r * 0.2), c + Vector2(r * 0.14, r * 0.55),
				c + Vector2(-r * 0.14, r * 0.55)], color)
			_poly([c + Vector2(-r * 0.45, r * 0.55), c + Vector2(r * 0.45, r * 0.55), c + Vector2(r * 0.45, r * 0.8),
				c + Vector2(-r * 0.45, r * 0.8)], color)
		"down":
			_line([c + Vector2(0, -r * 0.75), c + Vector2(0, r * 0.7)], w * 1.2)
			_line([c + Vector2(-r * 0.5, r * 0.2), c + Vector2(0, r * 0.7), c + Vector2(r * 0.5, r * 0.2)], w * 1.2)
		"infinity":
			var pts: PackedVector2Array = []
			for i in 33:
				var t := TAU * i / 32.0
				pts.append(c + Vector2(r * 0.85 * cos(t), r * 0.45 * sin(2.0 * t)))
			draw_polyline(pts, color, w * 1.1, true)
		"chevrons":
			_line([c + Vector2(-r * 0.5, -r * 0.05), c + Vector2(0, -r * 0.5), c + Vector2(r * 0.5, -r * 0.05)], w * 1.2)
			_line([c + Vector2(-r * 0.5, r * 0.45), c + Vector2(0, 0), c + Vector2(r * 0.5, r * 0.45)], w * 1.2)
		"bars":
			for k in 3:
				var bh := r * float([0.7, 1.5, 1.1][k])
				draw_rect(Rect2(c + Vector2((k - 1) * r * 0.62 - r * 0.2, r * 0.8 - bh), Vector2(r * 0.4, bh)), color)
		"bolt":
			_poly([c + Vector2(r * 0.15, -r * 0.9), c + Vector2(-r * 0.5, r * 0.1), c + Vector2(-r * 0.02, r * 0.1),
				c + Vector2(-r * 0.15, r * 0.9), c + Vector2(r * 0.5, -r * 0.1), c + Vector2(r * 0.02, -r * 0.1)], color)
		"waves":
			for k in 2:
				var y := (k - 0.5) * r * 0.55
				var pts: PackedVector2Array = []
				for i in 9:
					var x := -r * 0.7 + i * r * 1.4 / 8.0
					pts.append(c + Vector2(x, y + sin(i * PI / 2.0) * r * 0.15))
				_line(pts, w)
		"card":
			draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.8), Vector2(r * 1.1, r * 1.6)), color.darkened(0.3))
			draw_rect(Rect2(c + Vector2(-r * 0.4, -r * 0.62), Vector2(r * 0.8, r * 1.24)), color)
		"tree":
			draw_rect(Rect2(c + Vector2(-r * 0.25, -r * 0.85), Vector2(r * 0.5, r * 0.45)), color, false, w)
			draw_rect(Rect2(c + Vector2(-r * 0.85, r * 0.35), Vector2(r * 0.5, r * 0.45)), color, false, w)
			draw_rect(Rect2(c + Vector2(r * 0.35, r * 0.35), Vector2(r * 0.5, r * 0.45)), color, false, w)
			_line([c + Vector2(0, -r * 0.4), c + Vector2(0, 0), c + Vector2(-r * 0.6, 0), c + Vector2(-r * 0.6, r * 0.35)], w)
			_line([c + Vector2(0, 0), c + Vector2(r * 0.6, 0), c + Vector2(r * 0.6, r * 0.35)], w)
		"person":
			draw_arc(c + Vector2(0, -r * 0.35), r * 0.32, 0, TAU, 16, color, w, true)
			draw_arc(c + Vector2(0, r * 0.75), r * 0.65, PI * 1.15, PI * 1.85, 16, color, w, true)
		"gear":
			for i in 8:
				var d := Vector2.from_angle(TAU * float(i) / 8.0)
				draw_line(c + d * r * 0.5, c + d * r * 0.95, color, w * 1.7)
			draw_arc(c, r * 0.5, 0.0, TAU, 28, color, w * 1.5, true)
		"sliders":
			for k in 2:
				var y := (k - 0.5) * r * 0.8
				draw_line(c + Vector2(-r * 0.75, y), c + Vector2(r * 0.75, y), color, w, true)
				draw_circle(c + Vector2((0.35 if k == 0 else -0.3) * r, y), r * 0.2, color)
		"menu":
			for dy: float in [-0.55, 0.0, 0.55]:
				draw_line(c + Vector2(-r * 0.75, r * dy), c + Vector2(r * 0.75, r * dy), color, w * 1.3, true)
		"back":
			_line([c + Vector2(r * 0.25, -r * 0.6), c + Vector2(-r * 0.35, 0), c + Vector2(r * 0.25, r * 0.6)], w * 1.3)
		"trash":
			draw_line(c + Vector2(-r * 0.8, -r * 0.55), c + Vector2(r * 0.8, -r * 0.55), color, w, true)
			_line([c + Vector2(-r * 0.25, -r * 0.55), c + Vector2(-r * 0.25, -r * 0.85), c + Vector2(r * 0.25, -r * 0.85), c + Vector2(r * 0.25, -r * 0.55)], w)
			_line([c + Vector2(-r * 0.6, -r * 0.4), c + Vector2(-r * 0.45, r * 0.85), c + Vector2(r * 0.45, r * 0.85), c + Vector2(r * 0.6, -r * 0.4)], w)
			for dx: float in [-0.2, 0.2]:
				draw_line(c + Vector2(r * dx, -r * 0.2), c + Vector2(r * dx, r * 0.6), color, w * 0.8, true)
		"exit":
			_line([c + Vector2(r * 0.1, -r * 0.75), c + Vector2(r * 0.7, -r * 0.75), c + Vector2(r * 0.7, r * 0.75), c + Vector2(r * 0.1, r * 0.75)], w)
			draw_line(c + Vector2(-r * 0.75, 0), c + Vector2(r * 0.25, 0), color, w, true)
			_line([c + Vector2(-r * 0.4, -r * 0.35), c + Vector2(-r * 0.75, 0), c + Vector2(-r * 0.4, r * 0.35)], w)


## Filled polygon in the icon colour.
func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)


## Open polyline in the icon colour.
func _line(pts: Array, w: float) -> void:
	draw_polyline(PackedVector2Array(pts), color, w, true)


## Draws the icon art centred in the control: pixel icons at a whole multiple (sharp), bigger sprites fitted smoothly.
func _draw_art() -> void:
	var ts := texture.get_size()
	var big := maxf(ts.x, ts.y)
	var k := minf(size.x / ts.x, size.y / ts.y)
	if big <= PIXEL_ART_MAX:
		k = maxf(1.0, floorf(minf(size.x, size.y) / 28.0))   # icon art is drawn on a 32 px canvas and trimmed: one step for all
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ds := ts * k
	draw_texture_rect(texture, Rect2(((size - ds) * 0.5).round(), ds), false)
