## DPS meter (GDD 12.2): a button on the left edge of the field opens a small list of who deals the damage in this run
## (Mouse, every Majimon form, card effects), strongest first, with the current damage per second and the run share.
extends Control

## Where the toggle button sits on the HUD, and the list under it (kept left of the hero).
const BUTTON_POS := Vector2(16, 164)
const BUTTON_SIZE := Vector2(40, 40)
const LIST_POS := Vector2(16, 210)
const LIST_W := 204.0
const HEAD_H := 30.0
const ROW_H := 23.0
## Most rows shown (the strongest sources) and seconds between two refreshes of the list.
const ROWS_MAX := 10
const REFRESH_S := 0.25

var _button: Button
var _rows: Array[Dictionary] = []
var _wait := 0.0
var _font: Font = UiTheme.font("body")
var _title_font: Font = UiTheme.font("button")


## Builds the toggle button; the list itself is drawn in _draw.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button = Button.new()
	_button.position = BUTTON_POS
	_button.size = BUTTON_SIZE
	_button.focus_mode = Control.FOCUS_NONE
	_button.tooltip_text = tr("ui.dps.tip")
	var ic := UiIcon.make("bars", UiTheme.TEXT, 20)
	ic.position = (BUTTON_SIZE - Vector2(20, 20)) * 0.5
	_button.add_child(ic)
	_button.pressed.connect(toggle)
	add_child(_button)
	_style()


## True while the list is open (kept in the profile settings).
static func is_open() -> bool:
	return bool(Profile.settings.get("dps_meter", false))


## Opens or closes the list.
func toggle() -> void:
	Profile.settings["dps_meter"] = not is_open()
	_wait = 0.0
	_style()
	queue_redraw()


## The button looks pressed in while the list is open.
func _style() -> void:
	UiTheme.make_icon_button(_button, UiTheme.TILE_ACTIVE if is_open() else Color("#24335A"),
		UiTheme.PROGRESS if is_open() else Color(1, 1, 1, 0.14))


## Refreshes the open list a few times per second.
func _process(delta: float) -> void:
	if not is_open():
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = REFRESH_S
		_rows = RunManager.meter.rows().slice(0, ROWS_MAX) if RunManager.run != null else []
		queue_redraw()


## Display name of a meter source.
static func source_name(src: String) -> String:
	match src:
		DamageMeter.MOUSE:
			return TranslationServer.translate("ui.dps.mouse")
		DamageMeter.CARDS:
			return TranslationServer.translate("ui.dps.cards")
		DamageMeter.EXECUTE:
			return TranslationServer.translate("ui.dps.execute")
		DamageMeter.NOVA:
			return TranslationServer.translate("ui.skill.nova.name")
	if src.ends_with("+"):
		return TranslationServer.translate("class.%s.evo" % src.trim_suffix("+"))
	if src.contains("+"):
		return TranslationServer.translate("fusion.%s.name" % src)
	return TranslationServer.translate("class.%s.base" % src)


## Colour of a meter source: its (first) element; gold for the Mouse and card effects.
static func source_color(src: String) -> Color:
	if src == DamageMeter.NOVA:
		return HeroSkills.LOOK["nova"][1]
	if src == DamageMeter.MOUSE:
		return Visuals.STRIKE_COLOR
	if src == DamageMeter.CARDS or src == DamageMeter.EXECUTE:
		return UiTheme.GOLD
	return Visuals.class_color(src.get_slice("+", 0))


## Draws the open list: header, then one row per source with a share bar, its name, damage per second and run share.
func _draw() -> void:
	if not is_open():
		return
	var n := maxi(1, _rows.size())
	var rect := Rect2(LIST_POS, Vector2(LIST_W, HEAD_H + n * ROW_H + 8.0))
	draw_style_box(UiTheme.box(Color(UiTheme.CARD, 0.9), 14, Color(1, 1, 1, 0.1), 1), rect)
	var x := rect.position.x + 10.0
	var right := rect.end.x - 10.0
	draw_string(_title_font, Vector2(x, rect.position.y + 20.0), tr("ui.dps.title"), HORIZONTAL_ALIGNMENT_LEFT, 96, 13, UiTheme.TEXT)
	draw_string(_font, Vector2(right - 92.0, rect.position.y + 20.0), tr("ui.dps.col_rate"), HORIZONTAL_ALIGNMENT_RIGHT, 52, 11, UiTheme.TEXT_DIM)
	draw_string(_font, Vector2(right - 36.0, rect.position.y + 20.0), tr("ui.dps.col_share"), HORIZONTAL_ALIGNMENT_RIGHT, 36, 11, UiTheme.TEXT_DIM)
	if _rows.is_empty():
		draw_string(_font, Vector2(x, rect.position.y + HEAD_H + 15.0), tr("ui.dps.empty"), HORIZONTAL_ALIGNMENT_LEFT, LIST_W - 20.0, 12, UiTheme.TEXT_DIM)
		return
	var top := float(_rows[0]["share"])
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		var y := rect.position.y + HEAD_H + i * ROW_H
		var col := source_color(str(r["src"]))
		var bar_w := (LIST_W - 12.0) * (float(r["share"]) / top if top > 0.0 else 0.0)
		draw_style_box(UiTheme.box(Color(col, 0.22), 6), Rect2(rect.position.x + 6.0, y + 1.0, maxf(4.0, bar_w), ROW_H - 3.0))
		draw_circle(Vector2(x + 4.0, y + ROW_H * 0.5 - 0.5), 4.0, col)
		draw_string(_font, Vector2(x + 13.0, y + 15.0), source_name(str(r["src"])), HORIZONTAL_ALIGNMENT_LEFT, LIST_W - 124.0, 12, UiTheme.TEXT)
		draw_string(_font, Vector2(right - 92.0, y + 15.0), NumberFormat.fmt(float(r["dps"])), HORIZONTAL_ALIGNMENT_RIGHT, 52, 12, UiTheme.TEXT)
		draw_string(_font, Vector2(right - 36.0, y + 15.0), "%d%%" % roundi(float(r["share"]) * 100.0), HORIZONTAL_ALIGNMENT_RIGHT, 36, 12, UiTheme.TEXT_DIM)
