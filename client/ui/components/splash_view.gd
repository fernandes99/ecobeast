class_name SplashView
extends Control
## A splash da abertura (.specs/visual-theme/05-splash.md): a mesma imagem do boot splash,
## com a barra que anda a cada etapa do carregamento e o texto da etapa.

const ART := preload("res://assets/backgrounds/splash.png")
const FONT := preload("res://ui/theme/fonts/figtree_black.tres")
const BAR_SIZE := Vector2(460.0, 44.0)
const BAR_OUTLINE := 3.0
const BAR_RING := 4.0
const BAR_RING_LINE := 2.0
const BAR_Y := 0.925
const BAR_MIN_BOTTOM := 40.0
const LABEL_GAP := 10.0
const FONT_SIZE := 40
const FONT_OUTLINE := 10
const STEP_TIME := 0.35
const FADE_TIME := 0.35

var _bar := ProgressBar.new()
var _label := Label.new()
var _tween: Tween = null


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var art := TextureRect.new()
	art.texture = ART
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_preset(PRESET_FULL_RECT)
	art.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(art)
	_label.add_theme_font_override(&"font", FONT)
	_label.add_theme_font_size_override(&"font_size", FONT_SIZE)
	_label.add_theme_color_override(&"font_color", UiPalette.TEXT)
	_label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_OUTLINE)
	_label.add_theme_constant_override(&"outline_size", FONT_OUTLINE)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_label)
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	var radius := BAR_SIZE.y / 2.0
	var track := HudStyleBox.make([UiPalette.HUD_NAVY], radius, BAR_OUTLINE)
	track.ring = UiPalette.SPLASH_RING
	track.ring_width = BAR_RING
	track.ring_outline = BAR_RING_LINE
	track.ring_outline_color = UiPalette.HUD_NAVY_DEEP
	var depth := BAR_OUTLINE + BAR_RING + BAR_RING_LINE
	var fill := HudStyleBox.make(UiPalette.SPLASH_FILL, radius, 0.0)
	fill.inset = depth
	fill.highlight_color = Color(UiPalette.HUD_ICE, 0.55)
	fill.highlight_width = 3.0
	_bar.add_theme_stylebox_override(&"background", track)
	_bar.add_theme_stylebox_override(&"fill", fill)
	add_child(_bar)
	resized.connect(_layout)


func show_step(text: String, progress: float) -> void:
	_stop()
	visible = true
	modulate.a = 1.0
	_label.text = text
	_layout()
	if progress < _bar.value:
		_bar.value = progress
		return
	_tween = create_tween()
	_tween.tween_property(_bar, ^"value", progress, STEP_TIME)


## Completa a barra e some; sem efeito se a splash já saiu.
func finish() -> void:
	if not visible:
		return
	_stop()
	_tween = create_tween()
	_tween.tween_property(_bar, ^"value", 1.0, STEP_TIME / 2.0)
	_tween.tween_property(self, ^"modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(hide)


func hide_now() -> void:
	_stop()
	visible = false


func _stop() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


func _layout() -> void:
	var bottom_inset := 0.0
	if is_inside_tree():
		bottom_inset = SafeArea.screen_insets(get_viewport())[3]
	var center := minf(size.y * BAR_Y, size.y - bottom_inset - BAR_MIN_BOTTOM - BAR_SIZE.y / 2.0)
	var bar_top := roundf(center - BAR_SIZE.y / 2.0)
	_bar.position = Vector2(roundf((size.x - BAR_SIZE.x) / 2.0), bar_top)
	_bar.size = BAR_SIZE
	var label_height := _label.get_minimum_size().y
	_label.position = Vector2(0.0, bar_top - LABEL_GAP - label_height)
	_label.size = Vector2(size.x, label_height)
