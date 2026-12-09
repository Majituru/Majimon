## Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark
## band crosses the screen with the hero's ending clip and one word; a click or a key skips it.
extends Control

## The pause is over (time ran out or the player skipped it).
signal finished

## Band height in px, and the height of the standing hero figure drawn in it.
const BAND_H := 184.0
const HERO_H := 142.0
## Seconds the ending is first watched in the world before the band opens over it; the band then replays the clip
## from its start, larger, beside the word.
const BAND_DELAY := 0.35
## Seconds the band takes to open and the text to fade in.
const OPEN_S := 0.16
const TEXT_IN_S := 0.24
const TITLE_SIZE := 68
const SUB_SIZE := 20
## Word colour per ending.
const COLORS := {
	"death": Color("#FF5C6C"), "exhausted": Color("#F7B955"), "retreat": Color("#8FD3FF"),
	"cap": Color("#F2C94C"), "victory": Color("#F2C94C"),
}

var reason: StringName = &"death"
var floor_num := 1
var _t := 0.0
var _done := false


## Text key suffix and colour key of an ending: gate, crown and f999 are victories.
static func kind_of(why: StringName) -> String:
	return str(why) if COLORS.has(str(why)) else "victory"


## Covers the whole screen so nothing under it is clicked during the pause.
func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP


## Counts the pause down and redraws.
func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= float(GameData.P["run_end_pause_s"]):
		_finish()


## A click skips the pause (after a short guard, so the click that was meant for the fight does not).
func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		skip()


## Any key skips the pause too.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo:
		skip()


## Ends the pause early once the guard time has passed.
func skip() -> void:
	if _t >= float(GameData.P["run_end_skip_after_s"]):
		_finish()


## Emits "finished" once.
func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## Dim, band, the hero's ending clip and the word with the floor under it.
func _draw() -> void:
	var tb := _t - BAND_DELAY
	if tb <= 0.0:
		return
	var kind := kind_of(reason)
	var col: Color = COLORS[kind]
	var open := ease(clampf(tb / OPEN_S, 0.0, 1.0), 0.4)
	var a := clampf((tb - OPEN_S * 0.5) / TEXT_IN_S, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.42 * open))
	var mid := size.y * 0.5
	var band := Rect2(0, mid - BAND_H * 0.5 * open, size.x, BAND_H * open)
	draw_rect(band, Color(UiTheme.BG_DEEP, 0.9))
	draw_rect(Rect2(band.position, Vector2(size.x, 2)), Color(col, 0.85))
	draw_rect(Rect2(0, band.end.y - 2, size.x, 2), Color(col, 0.85))
	if a <= 0.0:
		return
	var font := UiTheme.font("title")
	var title := tr("ui.runend." + kind)
	var sub := tr("ui.runend.floor").format({"floor": floor_num})
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
	var hero_w := HERO_H * 0.72   # room the figure takes left of the word
	var gap := 26.0
	var x0 := (size.x - (hero_w + gap + tw)) * 0.5
	var slide := (1.0 - ease(a, 0.4)) * 18.0
	Visuals.draw_hero(self, HeroAnim.end_clip(reason), tb, Vector2(x0 + hero_w * 0.5, mid - 2.0), HERO_H, Color(1, 1, 1, a))
	var tx := x0 + hero_w + gap + slide
	var base_y := mid + 14.0
	draw_string_outline(font, Vector2(tx, base_y), title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, 10, Color(0, 0, 0, 0.55 * a))
	draw_string(font, Vector2(tx, base_y), title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, Color(col, a))
	draw_string(UiTheme.font("body"), Vector2(tx + 3.0, base_y + 30.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, SUB_SIZE,
		Color(UiTheme.TEXT_DIM, a))
