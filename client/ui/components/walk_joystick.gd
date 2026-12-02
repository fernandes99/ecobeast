class_name WalkJoystick
extends Control
## O joystick de andar (joystick-movement/01): a base fixa e a bolinha que segue o dedo
## preso nela. O `vector()` vai de 0, na folga do meio, a 1, na borda.

const SIDE := 176.0
const KNOB_RADIUS := 36.0
## A parte do raio, no meio, que ainda não anda.
const DEAD_ZONE := 0.15
const BASE_ALPHA := 0.6
const EDGE := 3.0
const LIGHTEN := 0.3
const HELD_LIGHTEN := 0.15
## O dedo do mouse, que não tem índice de toque.
const MOUSE := -2
const NONE := -1

var _held := NONE
var _knob := Vector2.ZERO


func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	mouse_filter = MOUSE_FILTER_STOP


func vector() -> Vector2:
	if _held == NONE:
		return Vector2.ZERO
	var length := _knob.length() / _radius()
	if length <= DEAD_ZONE:
		return Vector2.ZERO
	return _knob.normalized() * minf(1.0, (length - DEAD_ZONE) / (1.0 - DEAD_ZONE))


func is_held() -> bool:
	return _held != NONE


## Se o toque em `point` (da tela) começaria no joystick.
func covers(point: Vector2) -> bool:
	return is_visible_in_tree() and get_global_rect().has_point(point)


## Solta o dedo; o dedo que estava preso não volta a mexer, só um toque novo.
func release() -> void:
	_held = NONE
	_knob = Vector2.ZERO
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		release()


func _gui_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null and touch.pressed and _held == NONE:
		accept_event()
		_grab(touch.index, touch.position)
		return
	var mouse := event as InputEventMouseButton
	if mouse != null and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.device != InputEvent.DEVICE_ID_EMULATION:
		accept_event()
		if mouse.pressed and _held == NONE:
			_grab(MOUSE, mouse.position)


func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null:
		if not touch.pressed and touch.index == _held:
			release()
		return
	var drag := event as InputEventScreenDrag
	if drag != null:
		if drag.index == _held:
			_move_to(_local(drag.position))
		return
	var mouse := event as InputEventMouse
	if mouse == null or mouse.device == InputEvent.DEVICE_ID_EMULATION or _held != MOUSE:
		return
	if mouse is InputEventMouseMotion:
		_move_to(_local(mouse.position))
	elif mouse is InputEventMouseButton and (mouse as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not (mouse as InputEventMouseButton).pressed:
		release()


func _grab(index: int, local: Vector2) -> void:
	_held = index
	_move_to(local)


func _local(screen: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen


func _move_to(local: Vector2) -> void:
	_knob = (local - size / 2.0).limit_length(_radius())
	queue_redraw()


func _radius() -> float:
	return minf(size.x, size.y) / 2.0 - KNOB_RADIUS / 2.0


func _draw() -> void:
	var center := size / 2.0
	var base_radius := minf(size.x, size.y) / 2.0
	draw_circle(center, base_radius, Color(UiPalette.BACKGROUND_DEEP, BASE_ALPHA))
	draw_circle(center, base_radius - EDGE / 2.0, UiPalette.BORDER, false, EDGE, true)
	var knob := UiPalette.SURFACE_RAISED.lightened(HELD_LIGHTEN) if _held != NONE else UiPalette.SURFACE_RAISED
	draw_circle(center + _knob, KNOB_RADIUS, knob, true, -1.0, true)
	draw_circle(center + _knob, KNOB_RADIUS - EDGE / 2.0, knob.lightened(LIGHTEN), false, EDGE, true)
