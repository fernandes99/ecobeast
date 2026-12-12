class_name TutorialDirector
extends Control

## O diretor da luta do tutorial (tutorial/03): segue o roteiro do `TutorialSteps`, a Lupa fala,
## a tela escurece menos o alvo, a mãozinha aponta e só o alvo aceita o toque. As vezes que o
## jogador não joga, ele manda sozinho pela gravação. O `turn` pausa a tela no começo da vez do
## bando (ou antes da vitória) para a Lupa comentar. O Pular fica por cima de tudo, e a despedida
## vem depois da vitória (tutorial/04).

signal finished
signal skipped
signal hold_reached
signal hold_released
signal next_tapped

enum State { IDLE, BUSY, SAYING, TARGET, NEXT, DONE }

const HAND := preload("res://assets/ui/tutorial/hand.png")
const HAND_SIDE := 72.0
## A ponta do dedo na arte, em fração do tamanho.
const HAND_TIP := Vector2(10.0 / 24.0, 0.5 / 24.0)
const HAND_BOB := Vector2(10.0, 12.0)
const HAND_BOB_SECONDS := 0.45
const BOX_MARGIN := 24.0
const BOX_GAP := 12.0
const STEADY_FRAMES := 60
const TAMER_NAME := "{nome}"
const FAREWELL: Array[Dictionary] = [
	{"expression": &"happy", "text": "Que luta! Você leva jeito, {nome}!"},
	{"expression": &"explaining", "text": "Vou levar esse Budflit para o laboratório estudar. O Glimshell e o Hopling voltam comigo também."},
	{"expression": &"happy", "text": "Agora é com você: explore as ilhas, capture Ecobeasts e me conta tudo! A gente se vê!"},
]

var _screen: BoardBattleScreen = null
var _source: RecordedBattleSource = null
var _steps: Array[Dictionary] = []
var _spotlight := TutorialSpotlight.new()
var _hand := PixelArtRect.new()
var _hand_bob := 0.0
var _greeting := TamerGreetingPanel.new()
var _skip := TutorialSkip.new()
var _state := State.IDLE
var _target := ""
var _expect_turn := true
var _turn_seen := false
var _wants_hold := false
var _held := false
var _started := false
## Se o último aperto de cada tipo (toque ou mouse) passou para baixo, a soltura dele também passa.
var _pressed_inside: Dictionary[bool, bool] = {}


func _init(screen: BoardBattleScreen, source: RecordedBattleSource, steps: Array[Dictionary]) -> void:
	_screen = screen
	_source = source
	_steps = steps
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
	_screen.turn_shown.connect(_on_turn_shown)
	var bob := create_tween().set_loops()
	bob.tween_property(self, ^"_hand_bob", 1.0, HAND_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(self, ^"_hand_bob", 0.0, HAND_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_run()


## Da primeira vez do jogador até o fim do roteiro.
func is_running() -> bool:
	return _started and _state != State.DONE


## O estado e o alvo de agora, para quem confere o roteiro sem janela.
func state_name() -> String:
	return State.keys()[_state]


func target() -> String:
	return _target if _state in [State.TARGET, State.NEXT] else ""


## O voltar do aparelho fecha a pergunta do Pular e não sai da luta enquanto o roteiro roda.
func handle_back() -> bool:
	return _skip.handle_back() or is_running()


func is_skip_open() -> bool:
	return _skip.is_open()


## A despedida da Lupa depois do Continuar da vitória, uma fala por toque.
func farewell(tamer_name: String) -> void:
	var lines: Array[Dictionary] = []
	for line: Dictionary in FAREWELL:
		lines.append({"text": str(line["text"]).replace(TAMER_NAME, tamer_name), "expression": line["expression"]})
	await _say(lines, "", false)
	_greeting.close()
	_state = State.DONE


## A tela chama no começo de cada vez do bando e antes da vitória; o passo `turn` segura ali.
func hold() -> void:
	if not _wants_hold:
		return
	_held = true
	hold_reached.emit()
	await hold_released


func _run() -> void:
	await _settle()
	_started = true
	for step: Dictionary in _steps:
		await _play(step)
	await _settle()
	_target = ""
	_state = State.DONE
	_spotlight.clear()
	_hand.hide()
	_greeting.close()
	finished.emit()


func _play(step: Dictionary) -> void:
	var wait: String = step["await"]
	var lines: Array = step["say"]
	var target_name: String = step["target"]
	if wait == "turn":
		_light("")
		await _reach_hold()
		if not lines.is_empty():
			await _say(lines, "", false)
			_greeting.close()
			_spotlight.clear()
		_release_hold()
		_state = State.BUSY
		return
	await _settle()
	if not target_name.is_empty():
		@warning_ignore("redundant_await")
		await _screen.tutorial_reveal(target_name)
		await _steady(target_name)
	if not lines.is_empty():
		await _say(lines, target_name, not target_name.is_empty())
	match wait:
		"auto":
			_greeting.close()
			_light("")
			_state = State.BUSY
			_mark_sent()
			_screen.tutorial_send(_source.next_body())
		"next":
			_light(target_name)
			_state = State.NEXT
			await next_tapped
			_state = State.BUSY
			_target = ""
			_hand.hide()
			_greeting.close()
		"tap":
			_light(target_name)
			_state = State.TARGET
			var sent := _source.sent()
			while not _screen.tutorial_target_reached(target_name) and _source.sent() == sent:
				await get_tree().process_frame
			_state = State.BUSY
			if _source.sent() != sent:
				_light("")
				_mark_sent()
				_greeting.close()
			else:
				_target = ""
				_hand.hide()


## As falas; com `keep_last`, a última fica na tela (sem esperar o toque) junto com o alvo.
func _say(lines: Array, target_name: String, keep_last: bool) -> void:
	_state = State.SAYING
	_target = ""
	_hand.hide()
	_spotlight.darken(Rect2())
	_place_box(_screen.tutorial_target_rect(target_name) if not target_name.is_empty() else Rect2())
	for index: int in lines.size():
		var line: Dictionary = lines[index]
		Lupa.say(_greeting, line["text"], line["expression"])
		if keep_last and index == lines.size() - 1:
			return
		await _greeting.tapped


## Espera o alvo existir e parar no lugar (o painel recém-aberto ainda não tem tamanho).
func _steady(target_name: String) -> void:
	var last := Rect2()
	for frame: int in STEADY_FRAMES:
		var rect := _screen.tutorial_target_rect(target_name)
		if rect.has_area() and rect == last:
			return
		last = rect
		await get_tree().process_frame


func _light(target_name: String) -> void:
	_target = target_name
	if target_name.is_empty():
		_spotlight.clear()
		_hand.hide()
		return
	_place_box(_screen.tutorial_target_rect(target_name))
	_follow_target()


func _process(_delta: float) -> void:
	if _state in [State.TARGET, State.NEXT] and not _target.is_empty():
		_follow_target()


## RF-04: o buraco e a mãozinha vão com o alvo quando o painel abre ou a câmera anda.
func _follow_target() -> void:
	var rect := _screen.tutorial_target_rect(_target)
	_spotlight.darken(rect)
	_hand.visible = rect.has_area()
	if not _hand.visible:
		return
	_hand.size = _hand.custom_minimum_size
	var tip := get_global_transform().affine_inverse() * rect.get_center()
	_hand.position = (tip - HAND_TIP * _hand.size + HAND_BOB * _hand_bob).round()


func _settle() -> void:
	while _expect_turn and not _turn_seen:
		_state = State.BUSY if _started else State.IDLE
		await get_tree().process_frame
	_expect_turn = false


func _mark_sent() -> void:
	_expect_turn = true
	_turn_seen = false


func _reach_hold() -> void:
	_state = State.BUSY
	_wants_hold = true
	# Se a tela chegar à próxima vez do jogador sem pausar, o passo segue mesmo assim.
	while not _held and not (_expect_turn and _turn_seen):
		await get_tree().process_frame
	_wants_hold = false


func _release_hold() -> void:
	if not _held:
		return
	_held = false
	hold_released.emit()


func _on_turn_shown() -> void:
	_turn_seen = true


func _on_greeting_tapped() -> void:
	if _state == State.NEXT:
		next_tapped.emit()


## RF-10: acima do painel do pé; se ali cobrir o alvo, por cima do painel do pé e, por último, no
## alto da tela, onde cobrir menos.
func _place_box(target_rect: Rect2) -> void:
	var to_local := get_global_transform().affine_inverse()
	var height := _greeting.get_combined_minimum_size().y
	var floor_y := (to_local * Vector2(0.0, _screen.tutorial_dialog_floor())).y - BOX_GAP
	var bottom_y := (to_local * Vector2(0.0, _screen.tutorial_dialog_bottom())).y
	var top := (to_local * Vector2(0.0, _screen.tutorial_dialog_ceiling())).y + _portrait_rise() + BOX_GAP
	var target := to_local * target_rect if target_rect.has_area() else Rect2()
	var tops: Array[float] = [floor_y - height, bottom_y - height, top]
	var best := tops[0]
	for candidate: float in tops:
		if _covered(candidate, height, target) < _covered(best, height, target):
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
func _covered(box_top: float, height: float, target: Rect2) -> float:
	if not target.has_area():
		return 0.0
	var box := Rect2(BOX_MARGIN, box_top, size.x - 2.0 * BOX_MARGIN, height)
	var rise := _portrait_rise()
	var portrait := Rect2(BOX_MARGIN, box_top - rise, TamerGreetingPanel.PORTRAIT_LEFT + Lupa.portrait(&"neutral").get_width() * TamerGreetingPanel.PORTRAIT_ZOOM, rise)
	return box.intersection(target).get_area() + portrait.intersection(target).get_area()


## Quanto o busto da Lupa passa acima da caixa.
static func _portrait_rise() -> float:
	return Lupa.portrait(&"neutral").get_height() * TamerGreetingPanel.PORTRAIT_ZOOM - TamerGreetingPanel.PORTRAIT_SINK - BattleTheme.DIALOG_TAG_ROOM


func _input(event: InputEvent) -> void:
	if _state == State.IDLE or _state == State.DONE:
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
			return
		if _passes(point):
			if pressed:
				_pressed_inside[kind] = true
			return
		get_viewport().set_input_as_handled()
		if _state == State.NEXT and click != null and not pressed:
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


func _passes(point: Vector2) -> bool:
	if _skip.covers(point):
		return true
	var on_box := _greeting.visible and _greeting.get_global_rect().has_point(point)
	match _state:
		State.SAYING:
			return on_box
		State.TARGET:
			return on_box or _screen.tutorial_hits(_target, point)
	return false
