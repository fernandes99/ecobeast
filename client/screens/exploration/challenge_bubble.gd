class_name ChallengeBubble
extends Control
## O balão "?" sobre a cabeça do Domador quando há um Ecobeast para enfrentar
## (explore-ui/03): na camada da interface, do mesmo tamanho em qualquer zoom, balançando
## de leve. O toque emite `pressed`.

signal pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const BODY := Vector2(44.0, 42.0)
const TAIL := Vector2(16.0, 10.0)
const RADIUS := 14
const FILL_ALPHA := 0.85
const FONT := 30
const BOB := 3.0
const BOB_SECONDS := 1.2
const IN_SECONDS := 0.2
const OUT_SECONDS := 0.12
const TAP_SLOP := 24.0

var _style := StyleBoxFlat.new()
var _shown := false
var _tween: Tween = null
var _anchor := Vector2.ZERO
var _press := Vector2.INF


func _init() -> void:
	visible = false
	size = Vector2(BODY.x, BODY.y + TAIL.y)
	pivot_offset = Vector2(BODY.x / 2.0, size.y)
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	_style.set_corner_radius_all(RADIUS)
	_style.anti_aliasing = true
	var mark := Label.new()
	mark.text = "?"
	mark.add_theme_font_override(&"font", BLACK)
	mark.add_theme_font_size_override(&"font_size", FONT)
	mark.add_theme_color_override(&"font_color", Color.WHITE)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.size = BODY
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(mark)


func is_shown() -> bool:
	return _shown


## A ponta do bico, em pontos da tela, a cada quadro.
func point_at(tip: Vector2) -> void:
	_anchor = tip
	var bob := sin(Time.get_ticks_msec() / 1000.0 * TAU / BOB_SECONDS) * BOB
	global_position = (tip - Vector2(BODY.x / 2.0, size.y + bob)).round()


func appear() -> void:
	if _shown:
		return
	_shown = true
	show()
	_restart()
	scale = Vector2.ZERO
	modulate.a = 1.0
	_tween.tween_property(self, "scale", Vector2.ONE, IN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func vanish() -> void:
	if not _shown:
		return
	_shown = false
	_restart()
	_tween.tween_property(self, "scale", Vector2.ONE * 0.6, OUT_SECONDS)
	_tween.tween_property(self, "modulate:a", 0.0, OUT_SECONDS)
	_tween.chain().tween_callback(hide)


func hide_now() -> void:
	_shown = false
	if _tween != null:
		_tween.kill()
	hide()


func _restart() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_parallel()


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(8.0).has_point(point)


func _gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse == null or mouse.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if mouse.pressed:
		_press = mouse.position
	elif mouse.position.distance_to(_press) <= TAP_SLOP:
		_press = Vector2.INF
		pressed.emit()


func _draw() -> void:
	draw_style_box(_style, Rect2(Vector2.ZERO, BODY))
	var middle := BODY.x / 2.0
	var tail := PackedVector2Array([
		Vector2(middle - TAIL.x / 2.0, BODY.y - 1.0),
		Vector2(middle + TAIL.x / 2.0, BODY.y - 1.0),
		Vector2(middle, BODY.y + TAIL.y)])
	draw_colored_polygon(tail, _style.bg_color)
