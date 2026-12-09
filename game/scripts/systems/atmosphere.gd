class_name Atmosphere
extends RefCounted
## Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the
## view (leaves, embers, rain, star dust ...). A far layer is drawn behind the bodies, a near one over them.

## Particle set of each region, by region index 1-20 (regions.json order). Only things that would really drift in the
## air of that place (user rule): leaves over earth, water over the coast, ash and embers over fire ...
const REGION_KINDS: Array[String] = [
	"leaves", "forest", "spray", "wind", "embers", "petals", "ash", "motes", "stardust", "smoke",
	"dust", "forest", "rain", "wind", "forge", "petals", "ash", "motes", "stardust", "blossoms",
]
## Particle sets: sprite ids (res://art/fx/<id>.png, picked evenly), count at Full VFX, drift in world px per second
## and its random spread, sway width (world px), spin (radians per second), size range (world px, longer side) and
## opacity.
const KINDS := {
	"leaves": {"sprites": ["leaf_green_a", "leaf_green_b", "leaf_yellow", "pollen", "seed"], "count": 19,
		"vel": Vector2(-12, 13), "spread": Vector2(7, 5), "sway": 12.0, "spin": 1.3, "size": Vector2(14, 20), "alpha": 0.9},
	"forest": {"sprites": ["leaf_dark", "leaf_brown", "leaf_maple", "leaf_green_b", "seed"], "count": 21,
		"vel": Vector2(-9, 11), "spread": Vector2(6, 5), "sway": 14.0, "spin": 1.1, "size": Vector2(14, 20), "alpha": 0.9},
	"spray": {"sprites": ["drop", "splash", "drop"], "count": 21,
		"vel": Vector2(-22, 16), "spread": Vector2(10, 8), "sway": 4.0, "spin": 0.0, "size": Vector2(8, 13), "alpha": 0.7},
	"wind": {"sprites": ["gust_a", "gust_b", "feather_a", "feather_b", "cloud"], "count": 14,
		"vel": Vector2(-58, 3), "spread": Vector2(22, 4), "sway": 7.0, "spin": 0.5, "size": Vector2(19, 29), "alpha": 0.7},
	"embers": {"sprites": ["ash_a", "ember", "ash_b", "ember", "ash_a"], "count": 26,
		"vel": Vector2(-6, 9), "spread": Vector2(6, 6), "sway": 8.0, "spin": 0.6, "size": Vector2(9, 14), "alpha": 0.9},
	"petals": {"sprites": ["petal_a", "petal_b", "petal_c", "pollen", "leaf_green_a"], "count": 22,
		"vel": Vector2(-11, 11), "spread": Vector2(7, 5), "sway": 15.0, "spin": 1.6, "size": Vector2(10, 16), "alpha": 0.9},
	"ash": {"sprites": ["ash_a", "ash_b", "ash_a", "leaf_brown"], "count": 24,
		"vel": Vector2(-5, 10), "spread": Vector2(5, 5), "sway": 7.0, "spin": 0.7, "size": Vector2(9, 14), "alpha": 0.8},
	"motes": {"sprites": ["mote_gold", "twinkle", "mote_gold", "sparkle_gold"], "count": 22,
		"vel": Vector2(-3, 6), "spread": Vector2(4, 4), "sway": 6.0, "spin": 0.0, "size": Vector2(9, 16), "alpha": 0.9},
	"stardust": {"sprites": ["sparkle_void", "twinkle_white", "sparkle_pink", "mote_void", "sparkle_void"], "count": 24,
		"vel": Vector2(-5, 4), "spread": Vector2(5, 5), "sway": 6.0, "spin": 0.0, "size": Vector2(9, 16), "alpha": 0.9},
	"smoke": {"sprites": ["ash_a", "ash_b", "ember", "smoke_light", "smoke_dark"], "count": 22,
		"vel": Vector2(-8, 9), "spread": Vector2(6, 5), "sway": 8.0, "spin": 0.4, "size": Vector2(10, 19), "alpha": 0.7},
	"dust": {"sprites": ["dust_a", "dust_b", "dust_a", "leaf_brown"], "count": 16,
		"vel": Vector2(-18, 3), "spread": Vector2(9, 4), "sway": 6.0, "spin": 0.3, "size": Vector2(10, 19), "alpha": 0.6},
	"rain": {"sprites": ["rain_a", "rain_b"], "count": 42,
		"vel": Vector2(-160, 220), "spread": Vector2(14, 30), "sway": 0.0, "spin": 0.0, "size": Vector2(19, 26), "alpha": 0.6},
	"forge": {"sprites": ["spark_streak", "ember", "ash_a", "spark_crackle", "smoke_dark"], "count": 24,
		"vel": Vector2(-9, 12), "spread": Vector2(7, 7), "sway": 6.0, "spin": 0.5, "size": Vector2(9, 16), "alpha": 0.9},
	"blossoms": {"sprites": ["petal_gold", "petal_a", "leaf_green_a", "petal_gold", "pollen"], "count": 19,
		"vel": Vector2(-8, 15), "spread": Vector2(7, 5), "sway": 12.0, "spin": 2.2, "size": Vector2(10, 16), "alpha": 0.9},
}
## Sprites that glow: they pulse and do not spin.
const GLOW: Array[String] = ["mote_gold", "sparkle_gold", "twinkle", "sparkle_void", "mote_void", "sparkle_pink",
	"twinkle_white", "ember", "spark_crackle"]
## Sprites that rise instead of falling (heat and light go up).
const RISING: Array[String] = ["ember", "spark_streak", "spark_crackle", "smoke_light", "smoke_dark", "mote_gold",
	"sparkle_gold", "twinkle"]
## Sprites drawn as they are, never turned (drawn upright or along the fall).
const UPRIGHT: Array[String] = ["rain_a", "rain_b", "gust_a", "gust_b", "cloud", "smoke_light", "smoke_dark", "drop", "splash"]
## Share of the particles in the near layer (over the bodies); the rest is far (behind them, smaller and fainter).
const NEAR_SHARE := 0.35
const FAR_SCALE := 0.8
const FAR_ALPHA := 0.85
const NEAR_SCALE := 1.15
## Particles leave and re-enter this far outside the view (share of the view), so they never pop at an edge.
const MARGIN := 0.06
## Count multiplier by VFX setting (Minimal, Balanced, Full).
const VFX_COUNT: Array[float] = [0.0, 0.6, 1.0]
const SWAY_RATE := 1.1
const PULSE_RATE := 3.2

var kind := ""
var parts: Array[Dictionary] = []   # {tex, p (0-1 in the view), v, phase, size, rot, spin, near, glow}
var _vfx := -1
var _clock := 0.0


## Particle set of a region index (1-20; "" outside the table).
static func kind_of(region: int) -> String:
	return REGION_KINDS[region - 1] if region >= 1 and region <= REGION_KINDS.size() else ""


## Switches to the set of a region and VFX level; the particles are rebuilt only when one of them changed.
func set_region(region: int, vfx: int) -> void:
	var k := kind_of(region)
	if k == kind and vfx == _vfx:
		return
	kind = k
	_vfx = vfx
	parts.clear()
	if not KINDS.has(k):
		return
	var d: Dictionary = KINDS[k]
	var ids: Array = d["sprites"]
	var size_range: Vector2 = d["size"]
	var n := roundi(float(d["count"]) * VFX_COUNT[clampi(vfx, 0, VFX_COUNT.size() - 1)])
	for i in n:
		var id := str(ids[i % ids.size()])
		var tex := Visuals.texture("fx", id)
		if tex == null:
			continue
		var v := (d["vel"] as Vector2) + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * (d["spread"] as Vector2)
		if RISING.has(id):
			v.y = -absf(v.y)
		var turns := not (UPRIGHT.has(id) or GLOW.has(id))
		parts.append({
			"tex": tex, "p": Vector2(randf(), randf()), "v": v, "phase": randf() * TAU,
			"size": randf_range(size_range.x, size_range.y), "rot": randf() * TAU if turns else 0.0,
			"spin": float(d["spin"]) * randf_range(0.5, 1.0) * (1.0 if randf() < 0.5 else -1.0) if turns else 0.0,
			"near": float(i) < float(n) * NEAR_SHARE, "glow": GLOW.has(id),
		})


## Moves the particles: their own drift plus the ground that slid left by `scroll_dx` world px; they wrap around
## the view (size in world px).
func tick(delta: float, scroll_dx: float, view_size: Vector2) -> void:
	_clock += delta
	var span := 1.0 + 2.0 * MARGIN
	for q in parts:
		var p: Vector2 = q["p"]
		var v: Vector2 = q["v"]
		p.x = fposmod(p.x + (v.x * delta - scroll_dx) / view_size.x + MARGIN, span) - MARGIN
		p.y = fposmod(p.y + v.y * delta / view_size.y + MARGIN, span) - MARGIN
		q["p"] = p
		q["rot"] = float(q["rot"]) + float(q["spin"]) * delta


## Draws one layer (near or far) into the view rectangle of a CanvasItem; leaves its transform reset.
func draw(ci: CanvasItem, view: Rect2, near: bool) -> void:
	if parts.is_empty():
		return
	var d: Dictionary = KINDS[kind]
	var sway := float(d["sway"])
	var alpha := float(d["alpha"]) * (1.0 if near else FAR_ALPHA)
	var scale := NEAR_SCALE if near else FAR_SCALE
	for q in parts:
		if bool(q["near"]) != near:
			continue
		var tex: Texture2D = q["tex"]
		var ts := tex.get_size()
		var sz := ts * (float(q["size"]) * scale / maxf(ts.x, ts.y))
		var phase := float(q["phase"])
		var at := view.position + (q["p"] as Vector2) * view.size + Vector2(sin(_clock * SWAY_RATE + phase) * sway, 0.0)
		var a := alpha
		if bool(q["glow"]):
			a *= 0.68 + 0.32 * sin(_clock * PULSE_RATE + phase)
		ci.draw_set_transform(at, float(q["rot"]))
		ci.draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, Color(1, 1, 1, a))
	ci.draw_set_transform(Vector2.ZERO)
