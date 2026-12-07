class_name BattlePopup
extends Control

## O número do dano (com as divisas e a estrela do crítico) ou a pílula do atributo e do estado (board-battle/50).
const FONT := preload("res://ui/theme/fonts/figtree_black.tres")
const OUTLINE := 5
const CHEVRON_PIXEL := 2.0
const CHEVRON_GAP := 3.0
const BURST_POINTS := 10
const BURST_OUTER := 26.0
const BURST_INNER := 13.0
const BURST_CORE := 0.8
const LINE_HEIGHT := 1.2

var _text := ""
var _font_size := 22
var _color := Color.WHITE
var _chevrons := 0
var _chevron_color := Color.WHITE
var _burst := false
var _chip := false
var _slug := ""
var _level := 0


static func number(text: String, font_size: int, color: Color, chevrons: int = 0, chevron_color: Color = Color.WHITE, burst: bool = false) -> BattlePopup:
	var popup := BattlePopup.new()
	popup._text = text
	popup._font_size = font_size
	popup._color = color
	popup._chevrons = chevrons
	popup._chevron_color = chevron_color
	popup._burst = burst
	popup._fit()
	return popup


static func chip(slug: String, text: String, level: int, color: Color) -> BattlePopup:
	var popup := BattlePopup.new()
	popup._chip = true
	popup._slug = slug
	popup._text = text
	popup._level = level
	popup._color = color
	popup._fit()
	return popup


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _fit() -> void:
	if _chip:
		custom_minimum_size = Vector2(StageChips.chip_width(_slug, _text, _level), StageChips.HEIGHT)
	else:
		var width := _text_width() + (CHEVRON_GAP + PixelGlyphs.chevron_width(CHEVRON_PIXEL) if _chevrons != 0 else 0.0)
		var height := _font_size * LINE_HEIGHT
		if _burst:
			width = maxf(width, BURST_OUTER * 2.0)
			height = maxf(height, BURST_OUTER * 2.0)
		custom_minimum_size = Vector2(width, height)
	size = custom_minimum_size


func _text_width() -> float:
	return FONT.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size).x


func _draw() -> void:
	if _chip:
		StageChips.draw_chip(self, Rect2(Vector2.ZERO, size), _slug, _text, _level, _color)
		return
	var middle := size / 2.0
	if _burst:
		_star(middle, BURST_OUTER, BURST_INNER, UiPalette.HUD_ALERT[0])
		_star(middle, BURST_OUTER * BURST_CORE, BURST_INNER * BURST_CORE, UiPalette.HUD_ALERT[1])
	var chevrons := CHEVRON_GAP + PixelGlyphs.chevron_width(CHEVRON_PIXEL) if _chevrons != 0 else 0.0
	var left := (size.x - _text_width() - chevrons) / 2.0
	var baseline := middle.y + (FONT.get_ascent(_font_size) - FONT.get_descent(_font_size)) / 2.0
	draw_string_outline(FONT, Vector2(left, baseline), _text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size, OUTLINE, UiPalette.BACKGROUND_DEEP)
	draw_string(FONT, Vector2(left, baseline), _text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size, _color)
	if _chevrons != 0:
		PixelGlyphs.draw_chevrons(self, Vector2(left + _text_width() + CHEVRON_GAP, middle.y), absi(_chevrons), _chevrons > 0, _chevron_color, CHEVRON_PIXEL)


func _star(center: Vector2, outer: float, inner: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index: int in BURST_POINTS * 2:
		var radius := outer if index % 2 == 0 else inner
		points.append(center + Vector2.from_angle(index * PI / BURST_POINTS - PI / 2.0) * radius)
	draw_colored_polygon(points, color)
