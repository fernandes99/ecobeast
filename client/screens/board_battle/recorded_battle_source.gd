class_name RecordedBattleSource
extends BattleSource

## A luta gravada do tutorial (tutorial/02): as respostas saem de res://tutorial/battle_<linha>.json,
## gravado pelo server/scripts/record-tutorial.ts, e nada vai ao servidor.

const RECORDING_PATH := "res://tutorial/battle_%s.json"
const OFF_SCRIPT := "Passo fora do roteiro do tutorial."
const NO_RECORDING := "A luta do tutorial não foi encontrada."

var _start: Dictionary = {}
var _turns: Array[Dictionary] = []
var _index := 0


func _init(starter_species_id: int) -> void:
	var path := recording_path(starter_species_id)
	if path.is_empty():
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary and parsed.get("start") is Dictionary and parsed.get("turns") is Array):
		return
	_start = parsed["start"]
	for turn: Variant in parsed["turns"]:
		if turn is Dictionary and turn.get("body") is Dictionary and turn.get("response") is Dictionary:
			_turns.append(turn)


## A gravação da linha do inicial (a 1ª forma pela cadeia de Evolução), ou vazio se não há.
static func recording_path(species_id: int) -> String:
	var line := line_slug(species_id)
	if line.is_empty():
		return ""
	var path := RECORDING_PATH % line
	return path if FileAccess.file_exists(path) else ""


## A 1ª forma da linha, pela cadeia de Evolução, ou 0 se a espécie não existe.
static func line_species_id(species_id: int) -> int:
	var species := GameData.get_species(species_id)
	var seen := 0
	while species != null and species.evolves_from_species_id > 0 and seen < 10:
		species = GameData.get_species(species.evolves_from_species_id)
		seen += 1
	return species.id if species != null else 0


static func line_slug(species_id: int) -> String:
	var species := GameData.get_species(line_species_id(species_id))
	return species.slug if species != null else ""


## Quantas vezes do jogador a gravação da linha tem, ou -1 sem a gravação.
static func turn_count(line: String) -> int:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(RECORDING_PATH % line))
	if not (parsed is Dictionary and parsed.get("turns") is Array):
		return -1
	return (parsed["turns"] as Array).size()


func start() -> Result:
	_index = 0
	var turn := BoardTurn.from_dict(_start) if not _start.is_empty() else null
	await _next_frame()
	if turn == null:
		push_error(NO_RECORDING)
		return Result.failure(NO_RECORDING)
	return Result.success(turn)


func act(body: Dictionary) -> Result:
	var turn: BoardTurn = null
	var error := ""
	if finished() or not same(body, _turns[_index]["body"]):
		error = OFF_SCRIPT
		push_error("%s Esperado %s, recebido %s." % [OFF_SCRIPT, JSON.stringify(next_body()), JSON.stringify(body)])
	else:
		turn = BoardTurn.from_dict(_turns[_index]["response"])
		error = NO_RECORDING if turn == null else ""
		_index += 1
	await _next_frame()
	return Result.failure(error) if not error.is_empty() else Result.success(turn)


func next_body() -> Dictionary:
	return (_turns[_index]["body"] as Dictionary).duplicate(true) if not finished() else {}


func finished() -> bool:
	return _index >= _turns.size()


## Quantas vezes já foram mandadas.
func sent() -> int:
	return _index


## Como a rede, a resposta chega depois: quem manda a vez e espera o `turn_shown` da tela não o perde.
func _next_frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame


## O JSON lê todo número como float, e a tela manda int: a conferência compara o valor.
static func same(a: Variant, b: Variant) -> bool:
	var a_number := a is int or a is float
	var b_number := b is int or b is float
	if a_number or b_number:
		return a_number and b_number and is_equal_approx(float(a), float(b))
	if a is Dictionary and b is Dictionary:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for key: Variant in a:
			if not (b as Dictionary).has(key) or not same(a[key], b[key]):
				return false
		return true
	if a is Array and b is Array:
		if (a as Array).size() != (b as Array).size():
			return false
		for index: int in (a as Array).size():
			if not same(a[index], b[index]):
				return false
		return true
	return typeof(a) == typeof(b) and a == b
