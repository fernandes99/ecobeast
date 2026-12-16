extends CanvasLayer

## O diretor do tour do Hub (hub-tour/01): toca um trecho do `TourScript` de tela em tela, com o
## `TutorialOverlay` por cima da tela da vez, e grava o Marco do trecho no fim.

signal section_finished(mark: StringName)
signal skipped
signal _event_seen(event: StringName)

const LAYER := 90
const ASSUMED_FPS := 60.0
const NAME_TOKEN := "{nome}"
const STARTER_TOKEN := "{inicial}"
const BOUGHT := &"bought"

var steady_timeout_seconds := 10.0
var _overlay := TutorialOverlay.new()
var _running := false
var _practice := false
## Sobe a cada trecho e a cada Pular: um passo que acorda com outro número já não vale.
var _run_id := 0
var _next := false
var _target_tap := false
var _events: Array[StringName] = []
var _step_target := ""
## Quem saiu de um trecho nesta abertura com o Marco recusado pela rede.
static var _left_ids: Dictionary[String, bool] = {}


func _init() -> void:
	layer = LAYER
	_overlay.hide()
	_overlay.next_tapped.connect(func() -> void: _next = true)
	_overlay.target_tapped.connect(func() -> void: _target_tap = true)
	_overlay.skipped.connect(_on_skipped)
	add_child(_overlay)


func _ready() -> void:
	Session.item_bought.connect(func(_item_id: int, _quantity: int) -> void: notify(BOUGHT))


func is_running() -> bool:
	return _running


## O primeiro trecho que falta ao jogador; vazio para quem saiu nesta abertura sem o Marco.
func pending() -> StringName:
	var player := Session.player
	if player == null or _left_ids.has(player.id):
		return &""
	return TourScript.pending_mark(player.story_marks)


## O voltar do aparelho: fecha o Pular aberto, passa quando o alvo é o Voltar e, com o tour
## na tela, abre o Pular.
func handle_back() -> bool:
	if not _running or not _overlay.visible:
		return false
	if _overlay.handle_back():
		return true
	if _step_target == "button:back":
		return false
	_overlay.open_skip()
	return true


func start(mark: StringName, practice: bool = false) -> void:
	await play(mark, TourScript.section(mark), practice)


## Toca passos já normalizados (`TourScript.normalize`).
func play(mark: StringName, steps: Array[Dictionary], practice: bool) -> void:
	if _running:
		push_warning("Tour: o trecho %s pediu para começar com outro rodando." % mark)
		return
	_running = true
	_practice = practice
	# O `_input` vai do último filho da raiz para o primeiro: o tour trava antes das telas.
	get_parent().move_child(self, -1)
	_run_id += 1
	var run := _run_id
	for step: Dictionary in steps:
		await _play_step(step, run)
		if run != _run_id:
			return
	_finish()
	if not practice:
		await _save_marks([String(mark)])
	section_finished.emit(mark)


## A porta dos eventos do jogo (a compra, a missão aceita ou recusada).
func notify(event: StringName) -> void:
	_events.append(event)
	_event_seen.emit(event)


func _play_step(step: Dictionary, run: int) -> void:
	var target: String = step["target"]
	_step_target = target
	while run == _run_id:
		await _wait_screen(step["screen"], run)
		if run != _run_id:
			return
		var screen := Router.current_screen()
		if _skips(screen, step["skip_if"]):
			_overlay.clear()
			return
		_overlay.host = screen
		_overlay.show()
		if step["quantity"] > 0 and screen.has_method(&"tutorial_set_quantity"):
			screen.call(&"tutorial_set_quantity", step["quantity"])
		if not target.is_empty():
			_overlay.mode = TutorialOverlay.Mode.BLOCK
			_overlay.darken()
			var found: bool = await _overlay.steady(target, int(steady_timeout_seconds * ASSUMED_FPS))
			if run != _run_id:
				return
			if Router.current_id() != step["screen"]:
				continue
			if not found:
				push_warning("Tour: o alvo %s não apareceu em %s." % [target, step["screen"]])
				_overlay.clear()
				return
		var lines := _lines(step["say"])
		if not lines.is_empty():
			await _overlay.say(lines, target, true)
			if run != _run_id:
				return
		if await _wait_end(step, run):
			_overlay.release_target()
			_overlay.close_box()
			return


## A tela da vez confirma a condição do `skip_if`; sem o método, o passo toca.
static func _skips(screen: Control, condition: String) -> bool:
	return not condition.is_empty() and screen != null and screen.has_method(&"tutorial_skip") and bool(screen.call(&"tutorial_skip", condition))


## Enquanto a tela da vez não é a do passo, o overlay some e o toque fica livre.
func _wait_screen(screen: StringName, run: int) -> void:
	while run == _run_id and Router.current_id() != screen:
		_overlay.clear()
		_overlay.hide()
		await get_tree().process_frame


## Verdadeiro quando o passo terminou; falso quando a tela mudou no meio. O passo livre mostra
## a fala com o alvo até um toque e depois solta a tela, sumindo enquanto outra está na frente.
func _wait_end(step: Dictionary, run: int) -> bool:
	var target: String = step["target"]
	var wait: String = step["await"]
	var free := bool(step["free"])
	_next = false
	_target_tap = false
	_events.clear()
	_overlay.light(target)
	_overlay.mode = TutorialOverlay.Mode.NEXT if wait == "next" or free else TutorialOverlay.Mode.TARGET
	var loose := false
	while run == _run_id:
		await get_tree().process_frame
		match wait:
			"next":
				if _next:
					return true
			"tap":
				if _target_tap:
					return true
			"event":
				if _events.has(step["event"]):
					return true
		if free:
			if not loose and _next:
				loose = true
				_overlay.clear()
			_overlay.visible = Router.current_id() == step["screen"]
			if not loose and Router.current_id() != step["screen"]:
				return false
		elif Router.current_id() != step["screen"]:
			return false
	return false


func _lines(said: Array) -> Array[Dictionary]:
	var player := Session.player
	var tamer_name := player.name if player != null else ""
	var starter_name := ""
	if player != null and not player.party.is_empty():
		var species := GameData.get_species(player.party[0].species_id)
		starter_name = species.name if species != null else ""
	var lines: Array[Dictionary] = []
	for line: Dictionary in said:
		lines.append({
			"text": str(line["text"]).replace(NAME_TOKEN, tamer_name).replace(STARTER_TOKEN, starter_name),
			"expression": line["expression"],
		})
	return lines


func _on_skipped() -> void:
	_run_id += 1
	var practice := _practice
	_finish()
	if not practice:
		var marks: Array[String] = []
		for mark: StringName in TourScript.MARKS:
			marks.append(String(mark))
		await _save_marks(marks)
	skipped.emit()


func _finish() -> void:
	_running = false
	_step_target = ""
	_overlay.reset_skip()
	_overlay.clear()
	_overlay.hide()


func _save_marks(marks: Array[String]) -> void:
	var player := Session.player
	if player == null:
		return
	@warning_ignore("redundant_await")
	var result: Result = await Session.add_story_marks(marks)
	if not result.ok:
		_left_ids[player.id] = true
		push_warning("Tour: os Marcos %s não foram gravados (%s)." % [marks, result.error])
