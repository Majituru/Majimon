## One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds.
class_name HintBubble
extends PanelContainer

## Seconds a hint stays on screen.
const SHOW_SECONDS := 8.0

var _label: Label
var _t := 0.0


## Builds a hidden bubble of the given width at a position.
static func make(pos: Vector2, width: float) -> HintBubble:
	var b := HintBubble.new()
	b.position = pos
	b.size = Vector2(width, 0)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hs := UiTheme.box(UiTheme.GOLD, 16)
	hs.content_margin_left = 14
	hs.content_margin_right = 14
	hs.content_margin_top = 10
	hs.content_margin_bottom = 10
	hs.shadow_color = Color(0, 0, 0, 0.35)
	hs.shadow_size = 6
	b.add_theme_stylebox_override("panel", hs)
	b._label = UiTheme.label("", 14, Color("#2E2104"), "body_heavy")
	b._label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b._label.custom_minimum_size = Vector2(width - 28, 0)
	b.add_child(b._label)
	b.visible = false
	return b


## Shows the hint id once per profile (Profile.hint_once); returns true when it was shown.
func show_once(id: String) -> bool:
	if not Profile.hint_once(id):
		return false
	_label.text = tr("ui.hint." + id)
	_t = SHOW_SECONDS
	visible = true
	return true


## Shows the hint id now, even when it was seen before (the caller limits how often).
func show_again(id: String) -> void:
	_label.text = tr("ui.hint." + id)
	_t = SHOW_SECONDS
	visible = true


## Hides the bubble now.
func dismiss() -> void:
	_t = 0.0
	visible = false


## True while the bubble is on screen.
func showing() -> bool:
	return _t > 0.0


## Counts down and hides.
func _process(delta: float) -> void:
	if _t > 0.0:
		_t -= delta
		visible = _t > 0.0
