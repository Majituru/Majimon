## Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several
## unlocks queue up and show one after another.
extends CanvasLayer

## Seconds each toast stays fully visible.
const SHOW_S := 3.2
## Slide / fade time.
const FADE_S := 0.25

var _queue: Array[String] = []
var _card: PanelContainer
var _name: Label
var _desc: Label
var _busy := false
var _tween: Tween


## Builds the hidden card and listens for unlocks.
func _ready() -> void:
	layer = 8
	_card = PanelContainer.new()
	var sb := UiTheme.card(18, Color("#2F2A22"))
	sb.border_color = UiTheme.GOLD
	sb.set_border_width_all(2)
	_card.add_theme_stylebox_override("panel", sb)
	_card.custom_minimum_size = Vector2(380, 0)
	_card.visible = false
	add_child(_card)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	_card.add_child(h)
	var box := Panel.new()
	box.custom_minimum_size = Vector2(44, 44)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_stylebox_override("panel", UiTheme.box(Color("#FFE58A"), 14))
	h.add_child(box)
	var ic := UiIcon.make("trophy", Color("#3B2A06"), 26)
	ic.position = Vector2(9, 9)
	box.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UiTheme.label(tr("ui.achievement.unlocked"), 13, Color("#E8D6A6"), "body_heavy"))
	_name = UiTheme.label("", 19, UiTheme.TEXT, "button")
	v.add_child(_name)
	_desc = UiTheme.label("", 13, UiTheme.TEXT_DIM, "body_heavy")
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(300, 0)
	v.add_child(_desc)
	UiTheme.click_to_close(_card, _dismiss)
	EventBus.achievement_unlocked.connect(_on_unlocked)


## Queues an unlock and starts showing if idle.
func _on_unlocked(id: String) -> void:
	_queue.append(id)
	if not _busy:
		_next()


## Shows the next queued achievement: slide down, wait, fade out.
func _next() -> void:
	if _queue.is_empty():
		_busy = false
		_card.visible = false
		return
	_busy = true
	var id: String = _queue.pop_front()
	_name.text = tr("ach.%s.name" % id)
	_desc.text = tr("ach.%s.desc" % id)
	_card.reset_size()
	var x := (1280.0 - _card.size.x) * 0.5
	_card.position = Vector2(x, -_card.size.y)
	_card.modulate.a = 1.0
	_card.visible = true
	_tween = create_tween()
	_tween.tween_property(_card, "position:y", 18.0, FADE_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(SHOW_S if _queue.size() < 3 else SHOW_S * 0.35)   # a burst (old save) moves faster
	_tween.tween_property(_card, "modulate:a", 0.0, FADE_S)
	_tween.tween_callback(_next)


## A click on the card closes it at once; the next queued achievement follows.
func _dismiss() -> void:
	if _tween != null:
		_tween.kill()
	_next()
