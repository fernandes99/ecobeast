class_name TutorialOverlay
extends Control

## O que o tutorial mostra por cima de uma tela (hub-tour/01): o escurecer com o buraco no alvo,
## a mãozinha, a fala da Lupa e o Pular, com o toque travado pelo modo. O anfitrião (`host`) diz
## onde fica cada alvo; os métodos que faltarem nele usam o padrão.

signal next_tapped
signal target_tapped
signal skipped

enum Mode { OFF, BLOCK, SAYING, TARGET, NEXT }

const HAND := preload("res://assets/ui/tutorial/hand.png")
const HAND_SIDE := 72.0
## A ponta do dedo na arte, em fração do tamanho.
const HAND_TIP := Vector2(10.0 / 24.0, 0.5 / 24.0)
const HAND_BOB := Vector2(10.0, 12.0)
const HAND_BOB_SECONDS := 0.45
const BOX_MARGIN := 24.0
const BOX_GAP := 12.0

var host: Object = null
var mode := Mode.OFF
var _spotlight := TutorialSpotlight.new()
var _hand := PixelArtRect.new()
var _hand_bob := 0.0
var _greeting := TamerGreetingPanel.new()
var _skip := TutorialSkip.new()
var _target := ""
## Se o último aperto de cada tipo (toque ou mouse) passou para baixo, a soltura dele também passa.
var _pressed_inside: Dictionary[bool, bool] = {}
var _pressed_target: Dictionary[bool, bool] = {}


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_spotlight)
	_hand.texture = HAND
	_hand.side = HAND_SIDE
	_hand.hide()
	add_child(_hand)
	_greeting.hide()
	_greeting.tapped.connect(_on_greeting_tapped)
	add_child(_greeting)
	_skip.confirmed.connect(skipped.emit)
	add_child(_skip)


func _ready() -> void:
	var bob := create_tween().set_loops()
	bob.tween_property(self, ^"_hand_bob", 1.0, HAND_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(self, ^"_hand_bob", 0.0, HAND_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func target() -> String:
	return _target if mode in [Mode.TARGET, Mode.NEXT] else ""


func handle_back() -> bool:
	return _skip.handle_back()


func is_skip_open() -> bool:
	return _skip.is_open()


func open_skip() -> void:
	_skip.open()


func reset_skip() -> void:
	_skip.reset()


## As falas; com `keep_last`, a última fica na tela (sem esperar o toque) junto com o alvo.
func say(lines: Array, target_name: String, keep_last: bool) -> void:
	mode = Mode.SAYING
	_target = ""
	_hand.hide()
	_spotlight.darken(Rect2())
	_place_box(target_rect(target_name) if not target_name.is_empty() else Rect2())
	for index: int in lines.size():
		var line: Dictionary = lines[index]
		Lupa.say(_greeting, line["text"], line["expression"])
		if keep_last and index == lines.size() - 1:
			return
		await _greeting.tapped


## Acende o alvo; vazio apaga o escurecer e a mão. O modo é de quem chama.
func light(target_name: String) -> void:
	_target = target_name
	if target_name.is_empty():
		_spotlight.clear()
		_hand.hide()
		return
	_place_box(target_rect(target_name))
	_follow_target()


## Esquece o alvo e esconde a mão, com o escurecer ainda na tela.
func release_target() -> void:
	_target = ""
	_hand.hide()


func close_box() -> void:
	_greeting.close()


func clear() -> void:
	_target = ""
	mode = Mode.OFF
	_spotlight.clear()
	_hand.hide()
	_greeting.close()


## Escurece a tela inteira, sem buraco.
func darken() -> void:
	_spotlight.darken(Rect2())


## Espera o alvo existir e parar no lugar (o painel recém-aberto ainda não tem tamanho).
func steady(target_name: String, max_frames: int) -> bool:
	var last := Rect2()
	for frame: int in max_frames:
		var rect := target_rect(target_name)
		if rect.has_area() and rect == last:
			return true
		last = rect
		await get_tree().process_frame
	return false


func target_rect(target_name: String) -> Rect2:
	if host != null and host.has_method(&"tutorial_target_rect"):
		return host.call(&"tutorial_target_rect", target_name)
	return Rect2()


func _hits(target_name: String, point: Vector2) -> bool:
	if host != null and host.has_method(&"tutorial_hits"):
		return host.call(&"tutorial_hits", target_name, point)
	return target_rect(target_name).has_point(point)


func _host_y(method: StringName, fallback: float) -> float:
	if host != null and host.has_method(method):
		return host.call(method)
	return fallback


func _process(_delta: float) -> void:
	if mode in [Mode.TARGET, Mode.NEXT] and not _target.is_empty():
		_follow_target()


## O buraco e a mãozinha vão com o alvo quando o painel abre ou a câmera anda.
func _follow_target() -> void:
	var rect := target_rect(_target)
	_spotlight.darken(rect)
	_hand.visible = rect.has_area()
	if not _hand.visible:
		return
	_hand.size = _hand.custom_minimum_size
	var tip := get_global_transform().affine_inverse() * rect.get_center()
	_hand.position = (tip - HAND_TIP * _hand.size + HAND_BOB * _hand_bob).round()


func _on_greeting_tapped() -> void:
	if mode == Mode.NEXT:
		next_tapped.emit()


## Acima do pé do anfitrião; se ali cobrir o alvo, no pé dele e, por último, no alto da tela,
## onde cobrir menos.
func _place_box(target_global: Rect2) -> void:
	var to_local := get_global_transform().affine_inverse()
	var screen_bottom := get_viewport_rect().size.y - BOX_MARGIN
	var height := _greeting.get_combined_minimum_size().y
	var floor_y := (to_local * Vector2(0.0, _host_y(&"tutorial_dialog_floor", screen_bottom))).y - BOX_GAP
	var bottom_y := (to_local * Vector2(0.0, _host_y(&"tutorial_dialog_bottom", screen_bottom))).y
	var ceiling := _host_y(&"tutorial_dialog_ceiling", float(DisplayServer.get_display_safe_area().position.y))
	var top := (to_local * Vector2(0.0, ceiling)).y + _portrait_rise() + BOX_GAP
	var hole := to_local * target_global if target_global.has_area() else Rect2()
	var tops: Array[float] = [floor_y - height, bottom_y - height, top]
	var best := tops[0]
	for candidate: float in tops:
		if _covered(candidate, height, hole) < _covered(best, height, hole):
			best = candidate
	_greeting.anchor_left = 0.0
	_greeting.anchor_right = 1.0
	_greeting.anchor_top = 0.0
	_greeting.anchor_bottom = 0.0
	_greeting.offset_left = BOX_MARGIN
	_greeting.offset_right = -BOX_MARGIN
	_greeting.grow_vertical = GROW_DIRECTION_END
	_greeting.offset_top = best
	_greeting.offset_bottom = best


## Quanto do alvo a caixa com o topo em `box_top` cobriria, contando o busto que sobe à esquerda.
func _covered(box_top: float, height: float, hole: Rect2) -> float:
	if not hole.has_area():
		return 0.0
	var box := Rect2(BOX_MARGIN, box_top, size.x - 2.0 * BOX_MARGIN, height)
	var rise := _portrait_rise()
	var portrait := Rect2(BOX_MARGIN, box_top - rise, TamerGreetingPanel.PORTRAIT_LEFT + Lupa.portrait(&"neutral").get_width() * TamerGreetingPanel.PORTRAIT_ZOOM, rise)
	return box.intersection(hole).get_area() + portrait.intersection(hole).get_area()


## Quanto o busto da Lupa passa acima da caixa.
static func _portrait_rise() -> float:
	return Lupa.portrait(&"neutral").get_height() * TamerGreetingPanel.PORTRAIT_ZOOM - TamerGreetingPanel.PORTRAIT_SINK - BattleTheme.DIALOG_TAG_ROOM


func _input(event: InputEvent) -> void:
	if mode == Mode.OFF:
		return
	var click := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	if click != null and click.button_index != MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		return
	if click != null or touch != null:
		var point := click.position if click != null else touch.position
		var pressed := click.pressed if click != null else touch.pressed
		var kind := touch != null
		if not pressed and _pressed_inside.get(kind, false):
			_pressed_inside[kind] = false
			if _pressed_target.get(kind, false):
				_pressed_target[kind] = false
				target_tapped.emit()
			return
		if _passes(point):
			if pressed:
				_pressed_inside[kind] = true
				_pressed_target[kind] = mode == Mode.TARGET and not _on_box(point) and not _skip.covers(point)
			return
		get_viewport().set_input_as_handled()
		if mode == Mode.NEXT and click != null and not pressed:
			if _greeting.visible:
				_greeting.advance()
			else:
				next_tapped.emit()
		return
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		if not _pressed_inside.get(event is InputEventScreenDrag, false):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventGesture:
		get_viewport().set_input_as_handled()


func _on_box(point: Vector2) -> bool:
	return _greeting.visible and _greeting.get_global_rect().has_point(point)


func _passes(point: Vector2) -> bool:
	if _skip.covers(point):
		return true
	match mode:
		Mode.SAYING:
			return _on_box(point)
		Mode.TARGET:
			return _on_box(point) or _hits(_target, point)
	return false
