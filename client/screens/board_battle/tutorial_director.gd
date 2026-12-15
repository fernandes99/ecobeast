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

const STEADY_FRAMES := 60
const TAMER_NAME := "{nome}"
const FAREWELL: Array[Dictionary] = [
	{"expression": &"happy", "text": "Que luta! Você leva jeito, {nome}!"},
	{"expression": &"explaining", "text": "Vou levar esse Budflit para o laboratório estudar. O Glimshell e o Hopling voltam comigo também."},
	{"expression": &"happy", "text": "Agora é com você: explore as ilhas, capture Ecobeasts e me conta tudo! A gente se vê!"},
]
const MODES: Dictionary[State, TutorialOverlay.Mode] = {
	State.IDLE: TutorialOverlay.Mode.OFF,
	State.BUSY: TutorialOverlay.Mode.BLOCK,
	State.SAYING: TutorialOverlay.Mode.SAYING,
	State.TARGET: TutorialOverlay.Mode.TARGET,
	State.NEXT: TutorialOverlay.Mode.NEXT,
	State.DONE: TutorialOverlay.Mode.OFF,
}

var _screen: BoardBattleScreen = null
var _source: RecordedBattleSource = null
var _steps: Array[Dictionary] = []
var _overlay := TutorialOverlay.new()
var _state := State.IDLE:
	set(value):
		_state = value
		_overlay.mode = MODES[value]
var _expect_turn := true
var _turn_seen := false
var _wants_hold := false
var _held := false
var _started := false


func _init(screen: BoardBattleScreen, source: RecordedBattleSource, steps: Array[Dictionary]) -> void:
	_screen = screen
	_source = source
	_steps = steps
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_overlay.host = screen
	_overlay.next_tapped.connect(next_tapped.emit)
	_overlay.skipped.connect(skipped.emit)
	add_child(_overlay)


func _ready() -> void:
	_screen.turn_shown.connect(_on_turn_shown)
	_run()


## Da primeira vez do jogador até o fim do roteiro.
func is_running() -> bool:
	return _started and _state != State.DONE


## O estado e o alvo de agora, para quem confere o roteiro sem janela.
func state_name() -> String:
	return State.keys()[_state]


func target() -> String:
	return _overlay.target()


## O voltar do aparelho fecha a pergunta do Pular e não sai da luta enquanto o roteiro roda.
func handle_back() -> bool:
	return _overlay.handle_back() or is_running()


func is_skip_open() -> bool:
	return _overlay.is_skip_open()


## A despedida da Lupa depois do Continuar da vitória, uma fala por toque.
func farewell(tamer_name: String) -> void:
	var lines: Array[Dictionary] = []
	for line: Dictionary in FAREWELL:
		lines.append({"text": str(line["text"]).replace(TAMER_NAME, tamer_name), "expression": line["expression"]})
	await _say(lines, "", false)
	_overlay.close_box()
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
	_overlay.clear()
	_state = State.DONE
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
			_overlay.close_box()
			_overlay.light("")
		_release_hold()
		_state = State.BUSY
		return
	await _settle()
	if not target_name.is_empty():
		@warning_ignore("redundant_await")
		await _screen.tutorial_reveal(target_name)
		await _overlay.steady(target_name, STEADY_FRAMES)
	if not lines.is_empty():
		await _say(lines, target_name, not target_name.is_empty())
	match wait:
		"auto":
			_overlay.close_box()
			_light("")
			_state = State.BUSY
			_mark_sent()
			_screen.tutorial_send(_source.next_body())
		"next":
			_light(target_name)
			_state = State.NEXT
			await next_tapped
			_state = State.BUSY
			_overlay.release_target()
			_overlay.close_box()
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
				_overlay.close_box()
			else:
				_overlay.release_target()


## As falas; com `keep_last`, a última fica na tela (sem esperar o toque) junto com o alvo.
func _say(lines: Array, target_name: String, keep_last: bool) -> void:
	_state = State.SAYING
	await _overlay.say(lines, target_name, keep_last)


func _light(target_name: String) -> void:
	_overlay.light(target_name)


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
