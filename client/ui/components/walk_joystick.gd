class_name WalkJoystick
extends Control
## O joystick de andar (joystick-movement/01, explore-ui/01): cobre a parte de baixo da
## tela e nasce onde o dedo toca nela; solto, fica apagado no lugar de descanso. O
## `vector()` vai de 0, na folga do meio, a 1, na borda.

## Onde a região começa, na altura do controle.
const REGION_TOP := 0.45
## O centro de descanso, acima do pé da região.
const REST_ABOVE := 280.0
const BASE_RADIUS := 86.0
const KNOB_RADIUS := 36.0
## A parte do raio, no meio, que ainda não anda.
const DEAD_ZONE := 0.15
const REST_ALPHA := 0.4
const GRAB_SCALE := 0.85
const GRAB_SECONDS := 0.1
const RELEASE_SECONDS := 0.15
## Um segundo dedo até aqui depois do primeiro vira pinça (explore-ui/01 RF-07).
const PINCH_WINDOW_MS := 250
const BASE_FILL_ALPHA := 0.45
const BASE_EDGE := 5.0
const BASE_LINE_ALPHA := 0.18
const KNOB_EDGE := 4.0
const KNOB_SHADOW := Vector2(0.0, 4.0)
const KNOB_SHADOW_ALPHA := 0.5
const KNOB_SHINE := Vector2(-9.0, -10.0)
const KNOB_SHINE_RADIUS := 10.0
const KNOB_SHINE_ALPHA := 0.6
## O dedo do mouse, que não tem índice de toque.
const MOUSE := -2
const NONE := -1
## As teclas que andam no computador e as que apertam o botão de ação (joystick-movement/01 e 02).
const STEER_KEYS: Dictionary[Key, Vector2] = {
	KEY_LEFT: Vector2.LEFT, KEY_A: Vector2.LEFT,
	KEY_RIGHT: Vector2.RIGHT, KEY_D: Vector2.RIGHT,
	KEY_UP: Vector2.UP, KEY_W: Vector2.UP,
	KEY_DOWN: Vector2.DOWN, KEY_S: Vector2.DOWN,
}
const ACTION_KEYS: Array[Key] = [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E]
## O botão de ação (explore-ui/03): o disco azul da Home com o texto branco.
const ACTION_SIDE := 112
const ACTION_EDGE := 4.0
const ACTION_FONT := 28
const ACTION_OUTLINE := 6
const ACTION_PRESSED := 0.94
const POP_SCALE := 0.6
const POP_IN_SECONDS := 0.18
const POP_OUT_SECONDS := 0.12
const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")

var _held := NONE
var _held_since := 0
var _center := Vector2.ZERO
var _knob := Vector2.ZERO
var _alpha := REST_ALPHA
var _scale := 1.0
var _tween: Tween = null


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(func() -> void:
		if _held == NONE:
			_center = _rest()
		queue_redraw())


func vector() -> Vector2:
	if _held == NONE:
		return Vector2.ZERO
	var length := _knob.length() / _reach()
	if length <= DEAD_ZONE:
		return Vector2.ZERO
	return _knob.normalized() * minf(1.0, (length - DEAD_ZONE) / (1.0 - DEAD_ZONE))


func is_held() -> bool:
	return _held != NONE


func touch_index() -> int:
	return _held


## O dedo preso agora há pouco: um segundo dedo ainda vira pinça (explore-ui/01 RF-07).
func just_grabbed() -> bool:
	return _held >= 0 and Time.get_ticks_msec() - _held_since <= PINCH_WINDOW_MS


## O ponto da tela do dedo preso.
func touch_position() -> Vector2:
	return get_global_transform_with_canvas() * (_center + _knob)


## O vetor do joystick ou, solto, o das setas e do WASD, de comprimento até 1.
func steer_vector() -> Vector2:
	if _held != NONE:
		return vector()
	var keys := Vector2.ZERO
	for key: Key in STEER_KEYS:
		if Input.is_physical_key_pressed(key):
			keys += STEER_KEYS[key]
	return keys.limit_length(1.0)


static func is_action_key(event: InputEvent) -> bool:
	var key := event as InputEventKey
	return key != null and key.pressed and not key.echo and ACTION_KEYS.has(key.physical_keycode)


## O botão de ação, escondido, para pôr num lugar de `ACTION_SIDE` px.
static func make_action_button() -> Button:
	var button := Button.new()
	button.visible = false
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_FULL_RECT)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.add_theme_font_override(&"font", BLACK)
	button.add_theme_font_size_override(&"font_size", ACTION_FONT)
	button.add_theme_constant_override(&"outline_size", ACTION_OUTLINE)
	button.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
	for color: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		button.add_theme_color_override(color, Color.WHITE)
	var disc := HudShape.disc(Rect2(0.0, 0.0, ACTION_SIDE, ACTION_SIDE), UiPalette.HUD_BLUE_BRIGHT, ACTION_EDGE, UiPalette.HUD_NAVY_DEEP)
	disc.show_behind_parent = true
	button.add_child(disc)
	button.resized.connect(func() -> void:
		button.pivot_offset = button.size / 2.0
		disc.position = ((button.size - disc.size) / 2.0).round())
	button.button_down.connect(func() -> void: button.scale = Vector2.ONE * ACTION_PRESSED)
	button.button_up.connect(func() -> void: button.scale = Vector2.ONE)
	return button


## Mostra ou esconde o botão de ação crescendo ou encolhendo (explore-ui/03 RF-05); no
## mesmo estado, não faz nada.
static func pop(button: Button, shown: bool) -> void:
	if bool(button.get_meta(&"shown", false)) == shown:
		return
	button.set_meta(&"shown", shown)
	var old: Variant = button.get_meta(&"pop", null)
	if old is Tween:
		(old as Tween).kill()
	if not button.is_inside_tree():
		button.visible = shown
		return
	var tween := button.create_tween().set_parallel()
	button.set_meta(&"pop", tween)
	if shown:
		button.visible = true
		button.modulate.a = 1.0
		button.scale = Vector2.ONE * POP_SCALE
		tween.tween_property(button, "scale", Vector2.ONE, POP_IN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		tween.tween_property(button, "scale", Vector2.ONE * POP_SCALE, POP_OUT_SECONDS)
		tween.tween_property(button, "modulate:a", 0.0, POP_OUT_SECONDS)
		tween.chain().tween_callback(func() -> void:
			button.visible = false
			button.scale = Vector2.ONE
			button.modulate.a = 1.0)


## Se o botão de ação está valendo (à vista e não saindo).
static func is_popped(button: Button) -> bool:
	return bool(button.get_meta(&"shown", false)) and button.is_visible_in_tree()


## Se o toque em `point` (da tela) começaria no joystick.
func covers(point: Vector2) -> bool:
	if not is_visible_in_tree() or not get_global_rect().has_point(point):
		return false
	return _has_point(get_global_transform_with_canvas().affine_inverse() * point)


## Solta o dedo; o dedo que estava preso não volta a mexer, só um toque novo.
func release() -> void:
	var was_held := _held != NONE
	_held = NONE
	_knob = Vector2.ZERO
	if not was_held or not is_inside_tree():
		_center = _rest()
		_alpha = REST_ALPHA
		_scale = 1.0
		queue_redraw()
		return
	_animate(_rest(), REST_ALPHA, 1.0, RELEASE_SECONDS)


func _has_point(point: Vector2) -> bool:
	return point.x >= 0.0 and point.x <= size.x and point.y >= size.y * REGION_TOP and point.y <= size.y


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
	_held_since = Time.get_ticks_msec()
	_knob = Vector2.ZERO
	_animate(_inside(local), 1.0, 1.0, GRAB_SECONDS, GRAB_SCALE)


func _local(screen: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen


## A bolinha segue o dedo até a borda; passando dela, a base vem atrás.
func _move_to(local: Vector2) -> void:
	var offset := local - _center
	var reach := _reach()
	if offset.length() > reach:
		_center = _inside(local - offset.normalized() * reach)
		offset = (local - _center).limit_length(reach)
	_knob = offset
	queue_redraw()


## O centro mais perto de `point` com a base inteira na região.
func _inside(point: Vector2) -> Vector2:
	var top := size.y * REGION_TOP + BASE_RADIUS
	return Vector2(
		clampf(point.x, BASE_RADIUS, maxf(BASE_RADIUS, size.x - BASE_RADIUS)),
		clampf(point.y, minf(top, size.y - BASE_RADIUS), maxf(top, size.y - BASE_RADIUS)))


func _rest() -> Vector2:
	return _inside(Vector2(size.x / 2.0, size.y - REST_ABOVE))


func _reach() -> float:
	return BASE_RADIUS - KNOB_RADIUS / 2.0


func _animate(center: Vector2, alpha: float, to_scale: float, seconds: float, from_scale := -1.0) -> void:
	if _tween != null:
		_tween.kill()
	if from_scale > 0.0:
		_scale = from_scale
		_center = center
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_set_alpha, _alpha, alpha, seconds)
	_tween.tween_method(_set_scale, _scale, to_scale, seconds)
	if from_scale <= 0.0:
		_tween.tween_method(_set_center, _center, center, seconds)


func _set_alpha(value: float) -> void:
	_alpha = value
	queue_redraw()


func _set_scale(value: float) -> void:
	_scale = value
	queue_redraw()


func _set_center(value: Vector2) -> void:
	if _held == NONE:
		_center = value
	queue_redraw()


func _draw() -> void:
	var base := BASE_RADIUS * _scale
	draw_circle(_center, base, Color(UiPalette.HUD_NAVY_DEEP, BASE_FILL_ALPHA * _alpha), true, -1.0, true)
	draw_circle(_center, base - BASE_EDGE / 2.0, Color(UiPalette.HUD_BLUE_DISC, _alpha), false, BASE_EDGE, true)
	draw_circle(_center, base - BASE_EDGE - 2.0, Color(UiPalette.HUD_ICE, BASE_LINE_ALPHA * _alpha), false, 2.0, true)
	var knob := _center + _knob
	var radius := KNOB_RADIUS * _scale
	draw_circle(knob + KNOB_SHADOW, radius, Color(UiPalette.HUD_NAVY_DEEP, KNOB_SHADOW_ALPHA * _alpha), true, -1.0, true)
	draw_circle(knob, radius, Color(UiPalette.HUD_ICE, _alpha), true, -1.0, true)
	draw_circle(knob, radius - KNOB_EDGE / 2.0, Color(UiPalette.HUD_BLUE, _alpha), false, KNOB_EDGE, true)
	draw_circle(knob + KNOB_SHINE * _scale, KNOB_SHINE_RADIUS * _scale, Color(Color.WHITE, KNOB_SHINE_ALPHA * _alpha), true, -1.0, true)
