class_name BiomeBanner
extends Control
## O aviso grande do bioma de Explorar (explore-ui/04): o ícone, o NOME e a linha da hora e
## do tempo sobre uma faixa escura que some para os lados. Entra descendo, fica um pouco e
## apaga; um bioma mostrado há pouco não volta a aparecer.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const ICON_SIDE := 56
const NAME_FONT := 46
const NAME_OUTLINE := 8
const LINE_FONT := 21
const LINE_OUTLINE := 5
const BAND_HEIGHT := 110.0
const BAND_ALPHA := 0.7
const DROP := 16.0
const IN_SECONDS := 0.3
const HOLD_SECONDS := 1.8
const OUT_SECONDS := 0.4
const REPEAT_MS := 20000
const HEIGHT := ICON_SIDE + BAND_HEIGHT

var _icon := PixelArtRect.new()
var _name := Label.new()
var _line := Label.new()
var _content := Control.new()
var _shown_at: Dictionary[String, int] = {}
var _tween: Tween = null


func _init() -> void:
	visible = false
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, HEIGHT)
	_content.mouse_filter = MOUSE_FILTER_IGNORE
	_content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_content)
	var band := TextureRect.new()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([
		Color(UiPalette.HUD_NAVY_DEEP, 0.0), Color(UiPalette.HUD_NAVY_DEEP, BAND_ALPHA), Color(UiPalette.HUD_NAVY_DEEP, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 1
	band.texture = texture
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.mouse_filter = MOUSE_FILTER_IGNORE
	band.anchor_right = 1.0
	band.offset_top = ICON_SIDE / 2.0
	band.offset_bottom = ICON_SIDE / 2.0 + BAND_HEIGHT
	_content.add_child(band)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_BEGIN
	column.add_theme_constant_override(&"separation", -6)
	column.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_content.add_child(column)
	_icon.side = ICON_SIDE
	_icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(_icon)
	_text(_name, BLACK, NAME_FONT, UiPalette.HUD_ICE, NAME_OUTLINE)
	column.add_child(_name)
	_text(_line, EXTRA_BOLD, LINE_FONT, UiPalette.HUD_GOLD, LINE_OUTLINE)
	column.add_child(_line)


## Mostra o bioma; um já mostrado nos últimos 20 s fica de fora (RF-03).
func show_biome(slug: String, title: String, icon: Texture2D, line: String) -> void:
	var now := Time.get_ticks_msec()
	if _shown_at.has(slug) and now - _shown_at[slug] < REPEAT_MS:
		return
	_shown_at[slug] = now
	_icon.texture = icon
	_icon.visible = icon != null
	_name.text = title.to_upper()
	_line.text = line
	var arriving := not visible or modulate.a < 1.0
	if _tween != null:
		_tween.kill()
	show()
	_tween = create_tween()
	if arriving:
		modulate.a = 0.0
		_content.position.y = -DROP
		_tween.set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "modulate:a", 1.0, IN_SECONDS)
		_tween.tween_property(_content, "position:y", 0.0, IN_SECONDS)
		_tween.chain()
	_tween.set_parallel(false)
	_tween.tween_interval(HOLD_SECONDS)
	_tween.tween_property(self, "modulate:a", 0.0, OUT_SECONDS)
	_tween.tween_callback(hide)


func hide_now() -> void:
	if _tween != null:
		_tween.kill()
	hide()


func _text(label: Label, font: Font, font_size: int, color: Color, outline: int) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", outline)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
