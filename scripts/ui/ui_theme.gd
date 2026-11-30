class_name UITheme
extends RefCounted

const BG := Color("#000000")
const BG_ALT := Color("#0a0807")
const PANEL := Color("#120d0a")
const PANEL_RAISED := Color("#1c1410")
const BORDER := Color("#4f2718")
const BORDER_BRIGHT := Color("#d53900")
const TEXT := Color("#fff5eb")
const MUTED := Color("#dfcbbd")
const DIM := Color("#9e8677")
const ACCENT := Color("#d53900")
const ACCENT_DARK := Color("#731e00")
const TERTIARY := Color("#ff8a3d")
const CYAN := Color("#6fe3ff")
const DANGER := Color("#ff4733")
const SUCCESS := Color("#6fe89b")
const INK_DARK := Color("#1c100b")
const INK_HOVER := Color("#b32900")
const CUSTOM_FONT_PATH := "res://assets/fonts/theme_font.ttf"
const PAPER_PANEL_TEX := preload("res://assets/ui/paper/Sprites/Paper UI Pack/Plain/6 Player HUD/1.png")
const PAPER_BANNER_TEX := preload("res://assets/ui/paper/Sprites/Paper UI Pack/Plain/4 Notification/1.png")
const BTN_NORMAL_TEX := preload("res://assets/ui/paper/Sprites/Content/4 Buttons/0.png")
const BTN_HOVER_TEX := preload("res://assets/ui/paper/Sprites/Content/4 Buttons/1.png")

static var _cached_font: Font

static func get_font() -> Font:
	if _cached_font != null:
		return _cached_font
	if ResourceLoader.exists(CUSTOM_FONT_PATH):
		var loaded := load(CUSTOM_FONT_PATH) as Font
		if loaded != null:
			_cached_font = loaded
			return _cached_font
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Book Antiqua", "Consolas"])
	sys.font_weight = 700
	_cached_font = sys
	return _cached_font

static func base_theme() -> Theme:
	var result := Theme.new()
	result.default_font = get_font()
	result.default_font_size = 17
	return result

static func style_box(
	bg_color: Color,
	border_color: Color = Color.TRANSPARENT,
	border_width: int = 1,
	corner_radius: int = 10
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = corner_radius
	style.corner_radius_top_right = corner_radius
	style.corner_radius_bottom_left = corner_radius
	style.corner_radius_bottom_right = corner_radius
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style

static func style_texture(
	tex: Texture2D,
	margin_l: float,
	margin_t: float,
	margin_r: float,
	margin_b: float,
	modulate_color: Color = Color.WHITE
) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = margin_l
	sb.texture_margin_top = margin_t
	sb.texture_margin_right = margin_r
	sb.texture_margin_bottom = margin_b
	sb.modulate_color = modulate_color
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	return sb

static func make_label(text_value: String, font_size: int = 17, color_value: Color = TEXT) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_override("font", get_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_value)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.025, 0.015, 0.96))
	label.add_theme_constant_override("outline_size", 5)
	return label

static func make_header(text_value: String, font_size: int = 24, color_value: Color = ACCENT) -> Label:
	var label := make_label(text_value, font_size, color_value)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	label.add_theme_constant_override("outline_size", 6)
	return label

static func make_button(
	text_value: String,
	min_width: float = 280.0,
	accent_color: Color = ACCENT
) -> Button:
	var button := Button.new()
	button.text = text_value
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.custom_minimum_size = Vector2(min_width, 52.0)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", get_font())
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", INK_DARK)
	button.add_theme_color_override("font_hover_color", INK_HOVER)
	button.add_theme_color_override("font_pressed_color", Color("#140d09"))
	button.add_theme_color_override("font_focus_color", INK_HOVER)
	button.add_theme_color_override("font_disabled_color", Color(0.35, 0.28, 0.24, 0.7))

	var normal := style_texture(BTN_NORMAL_TEX, 18.0, 8.0, 24.0, 8.0, Color(0.95, 0.90, 0.85))
	normal.content_margin_left = 34.0
	normal.content_margin_right = 34.0
	var hover := style_texture(BTN_HOVER_TEX, 18.0, 8.0, 24.0, 8.0, Color(1.22, 0.88, 0.62))
	hover.content_margin_left = 34.0
	hover.content_margin_right = 34.0
	hover.expand_margin_left = 6.0
	hover.expand_margin_right = 6.0
	hover.expand_margin_top = 2.0
	hover.expand_margin_bottom = 2.0
	var pressed := style_texture(BTN_HOVER_TEX, 18.0, 8.0, 24.0, 8.0, Color(0.88, 0.45, 0.22))
	pressed.content_margin_left = 34.0
	pressed.content_margin_right = 34.0
	var focus := style_texture(BTN_HOVER_TEX, 18.0, 8.0, 24.0, 8.0, Color(1.18, 0.84, 0.56))
	focus.content_margin_left = 34.0
	focus.content_margin_right = 34.0
	focus.expand_margin_left = 6.0
	focus.expand_margin_right = 6.0
	focus.expand_margin_top = 2.0
	focus.expand_margin_bottom = 2.0
	var disabled := style_texture(BTN_NORMAL_TEX, 18.0, 8.0, 24.0, 8.0, Color(0.62, 0.58, 0.54, 0.75))
	disabled.content_margin_left = 34.0
	disabled.content_margin_right = 34.0

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_stylebox_override("disabled", disabled)
	return button

static func make_small_button(text_value: String, min_width: float = 130.0) -> Button:
	var button := make_button(text_value, min_width)
	button.custom_minimum_size.y = 38.0
	button.add_theme_font_size_override("font_size", 15)
	return button

static func make_panel(color_value: Color = PANEL, _border_color: Color = BORDER, _corner_radius: int = 14) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tint := Color(0.22, 0.18, 0.16, clampf(color_value.a, 0.88, 0.98))
	var sb := style_texture(PAPER_PANEL_TEX, 38.0, 34.0, 38.0, 34.0, tint)
	sb.content_margin_left = 24.0
	sb.content_margin_right = 24.0
	sb.content_margin_top = 18.0
	sb.content_margin_bottom = 18.0
	panel.add_theme_stylebox_override("panel", sb)
	return panel

static func make_overlay(color_value: Color = Color(0.0, 0.0, 0.0, 0.76)) -> ColorRect:
	var overlay := ColorRect.new()
	overlay.color = color_value
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return overlay

static func make_separator(color_value: Color = BORDER, thickness: float = 1.0) -> ColorRect:
	var separator := ColorRect.new()
	separator.color = color_value
	separator.custom_minimum_size = Vector2(0.0, thickness)
	separator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return separator

static func make_spacer(min_height: float = 0.0) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, min_height)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return spacer

static func add_full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
