## Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes.
class_name UiTheme
extends RefCounted

const BG := Color("#141C33")
const BG_DEEP := Color("#0B1020")
const PANEL_TOP := Color("#18223B")
const PANEL_BOTTOM := Color("#10172B")
const CARD := Color("#1F2B4A")
const TILE := Color("#26365A")
const TILE_DARK := Color("#1C2846")
const TILE_ACTIVE := Color("#3E5DA8")
const INSET := Color("#0F1628")
const GOLD := Color("#F2C94C")
const BUTTON_GOLD := Color("#F7C33C")
const BUTTON_GOLD_LIGHT := Color("#FFD966")
const BUTTON_SHADOW := Color("#C98A12")
const TEXT := Color("#EEF2FF")
const TEXT_DIM := Color("#A3B0CF")
const TEXT_ON_GOLD := Color("#3B2A06")
const PROGRESS := Color("#8FD3FF")
const BLITZ := Color("#FF9F43")
const READY := Color("#5EE08A")
const HP := Color("#FF5C6C")
const MONCOIN := Color("#F5C542")
const NODECOIN := Color("#4FC3F7")
const MUTATECOIN := Color("#C792FF")
const REBIRTHCOIN := Color("#FF7AA2")
const RETREAT := Color("#5A2234")
const TEAL := Color("#1F4A48")
const TEAL_BORDER := Color("#5ED6B8")

## Font roles: title (Fredoka 700), button (Fredoka 600), body (Nunito 700), body_heavy (Nunito 800).
const FONTS := {
	"title": ["res://ui/fonts/fredoka.woff2", 700],
	"button": ["res://ui/fonts/fredoka.woff2", 600],
	"body": ["res://ui/fonts/nunito.woff2", 700],
	"body_heavy": ["res://ui/fonts/nunito.woff2", 800],
}

static var _theme: Theme = null
static var _fonts: Dictionary = {}


## Returns the shared theme (built once).
static func get_theme() -> Theme:
	if _theme == null:
		_theme = _build()
	return _theme


## Returns a weighted variation of a bundled variable font by role.
static func font(role: String) -> Font:
	if not _fonts.has(role):
		var spec: Array = FONTS[role]
		var fv := FontVariation.new()
		fv.base_font = load(str(spec[0]))
		var ts := TextServerManager.get_primary_interface()
		fv.variation_opentype = {ts.name_to_tag("wght"): int(spec[1])}
		_fonts[role] = fv
	return _fonts[role]


## Full-screen backdrop: soft radial glow over the deep background (menus, summary, cutscene, Node Tree).
static func backdrop(center: Vector2 = Vector2(0.5, 0.25)) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color("#26366A"))
	g.set_color(1, BG_DEEP)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = center
	gt.fill_to = center + Vector2(0.75, 0.75)
	gt.width = 256
	gt.height = 144
	var tr := TextureRect.new()
	tr.texture = gt
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## Big Fredoka title with the gold drop shadow of the reference logo.
static func title_label(text: String, fs: int, col: Color = TEXT, shadow: Color = Color(0, 0, 0, 0.35)) -> Label:
	var l := label(text, fs, col, "title")
	l.add_theme_color_override("font_shadow_color", shadow)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(2, fs / 16))
	return l


## Rounded flat box helper.
static func box(col: Color, radius: int = 14, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.anti_aliasing = true
	return sb


## Floating card: rounded panel with a soft border and drop shadow (HUD cards, dialogs).
static func card(radius: int = 18, col: Color = CARD) -> StyleBoxFlat:
	var sb := box(col, radius, Color(1, 1, 1, 0.10), 1)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


## Creates a label with a font role, size and colour.
static func label(text: String, fs: int, col: Color = TEXT, role: String = "body") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(role))
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Small rounded pill (badge) with tinted background, border and text.
static func pill(text: String, col: Color, fs: int = 14, solid: bool = false) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := box(col if solid else Color(col, 0.16), 999, Color(col, 0.0 if solid else 0.55), 0 if solid else 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pc.add_theme_stylebox_override("panel", sb)
	var l := label(text, fs, BG_DEEP if solid else col, "button")
	l.name = "Text"
	pc.add_child(l)
	return pc


## Gold primary button style set on one button.
static func make_gold(b: Button, radius: int = 14) -> void:
	var n := box(BUTTON_GOLD, radius)
	n.border_width_bottom = 4
	n.border_color = BUTTON_SHADOW
	b.add_theme_stylebox_override("normal", n)
	var h := box(BUTTON_GOLD_LIGHT, radius)
	h.border_width_bottom = 4
	h.border_color = BUTTON_SHADOW
	b.add_theme_stylebox_override("hover", h)
	var p := box(BUTTON_GOLD, radius)
	p.border_width_top = 2
	p.border_color = BUTTON_SHADOW
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("disabled", box(Color("#283453"), radius, Color(1, 1, 1, 0.06), 1))
	b.add_theme_color_override("font_color", TEXT_ON_GOLD)
	b.add_theme_color_override("font_hover_color", TEXT_ON_GOLD)
	b.add_theme_color_override("font_pressed_color", TEXT_ON_GOLD)
	b.add_theme_color_override("font_focus_color", TEXT_ON_GOLD)
	b.add_theme_color_override("font_hover_pressed_color", TEXT_ON_GOLD)
	b.add_theme_color_override("font_disabled_color", Color("#8D9ABA"))
	b.add_theme_color_override("icon_normal_color", TEXT_ON_GOLD)


## Tinted square icon button (HUD: continuous wave, retreat, pause).
static func make_icon_button(b: Button, col: Color, border: Color) -> void:
	b.add_theme_stylebox_override("normal", box(col, 14, border, 2))
	b.add_theme_stylebox_override("hover", box(col.lightened(0.12), 14, border, 2))
	b.add_theme_stylebox_override("pressed", box(col.darkened(0.2), 14, border, 2))
	b.focus_mode = Control.FOCUS_NONE


## Builds the theme: dark rounded tiles, light text, Fredoka buttons, Nunito body.
static func _build() -> Theme:
	var t := Theme.new()
	t.default_font = font("body")
	t.default_font_size = 16
	t.set_color("font_color", "Label", TEXT)
	t.set_font("font", "Button", font("button"))
	t.set_font_size("font_size", "Button", 18)
	var nb := box(Color("#24335A"), 14, Color(1, 1, 1, 0.10), 1)
	t.set_stylebox("normal", "Button", nb)
	t.set_stylebox("hover", "Button", box(Color("#2E4170"), 14, Color(1, 1, 1, 0.16), 1))
	t.set_stylebox("pressed", "Button", box(TILE_DARK, 14, Color(1, 1, 1, 0.10), 1))
	t.set_stylebox("disabled", "Button", box(Color("#18213A"), 14, Color(1, 1, 1, 0.06), 1))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color("#6F7B9A"))
	t.set_stylebox("panel", "PanelContainer", card())
	t.set_stylebox("panel", "Panel", box(PANEL_TOP, 0))
	t.set_stylebox("background", "ProgressBar", box(INSET, 8))
	t.set_stylebox("fill", "ProgressBar", box(HP, 8))
	t.set_color("font_color", "ProgressBar", TEXT)
	t.set_stylebox("panel", "TooltipPanel", box(INSET, 10, GOLD, 1))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font("font", "TooltipLabel", font("body"))
	t.set_stylebox("panel", "AcceptDialog", card())
	return t


## The square gear button that opens the game menu (Settings, Main Menu); the tooltip names the key.
static func menu_button(side: float) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(side, side)
	b.size = Vector2(side, side)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = TranslationServer.translate("ui.menu.tip").format({"key": OS.get_keycode_string(KEY_ESCAPE)})
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var ic := UiIcon.make("menu", TEXT, side * 0.48)
	ic.position = Vector2(side, side) * 0.26
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	return b


## Makes a toast card close on a left click: the card takes the click (it never reaches the world), every child lets
## it through, and close runs once. Call after the card's children are built.
static func click_to_close(card: Control, close: Callable) -> void:
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var stack: Array[Node] = card.get_children()
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control:
			(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.append_array(n.get_children())
	card.gui_input.connect(func(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			card.accept_event()
			close.call())
