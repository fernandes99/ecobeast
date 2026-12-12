class_name TutorialSteps
extends RefCounted

## O roteiro da luta do tutorial (tutorial/03): res://tutorial/steps.json, conferido no boot.

const PATH := "res://tutorial/steps.json"
const AWAITS: Array[String] = ["tap", "next", "turn", "auto"]
const STARTER_NAME := "{inicial}"
const TARGET_PATTERNS: Array[String] = [
	"^card:player$",
	"^skill:[1-3]$",
	"^hex:-?\\d+,-?\\d+$",
	"^creature:(enemy|player):\\d+$",
	"^button:(bag|wait)$",
	"^item:[a-z0-9_]+$",
]
## Os alvos cujo toque manda a vez; os outros só preparam a jogada.
const SENDING_TARGETS: Array[String] = ["creature:", "button:wait"]


## Os passos da linha do inicial, com as falas dos outros iniciais tiradas e o nome no texto.
static func load(starter_species_id: int) -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	var line := RecordedBattleSource.line_slug(starter_species_id)
	var species := GameData.get_species(RecordedBattleSource.line_species_id(starter_species_id))
	var starter_name := species.name if species != null else ""
	for raw: Dictionary in _read():
		var step := raw.duplicate(true)
		var lines: Array[Dictionary] = []
		for spoken: Variant in raw.get("say", []):
			var said := spoken as Dictionary
			var only := str(said.get("starter", ""))
			if not only.is_empty() and only != line:
				continue
			lines.append({
				"text": str(said.get("text", "")).replace(STARTER_NAME, starter_name),
				"expression": StringName(str(said.get("expression", "neutral"))),
			})
		step["say"] = lines
		step["target"] = str(raw.get("target", ""))
		step["await"] = str(raw.get("await", ""))
		steps.append(step)
	return steps


static func errors() -> Array[String]:
	return check(JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null)


## Confere um roteiro já lido do JSON.
static func check(parsed: Variant) -> Array[String]:
	var found: Array[String] = []
	if not parsed is Array:
		found.append("Tutorial: %s não é uma lista em JSON." % PATH)
		return found
	var lines := _known_lines()
	var item_slugs: Dictionary[String, bool] = {}
	for item: Item in GameData.get_items():
		item_slugs[item.slug] = true
	var sending := 0
	for index: int in (parsed as Array).size():
		var step: Variant = parsed[index]
		var label := "Tutorial, passo %d" % (index + 1)
		if not step is Dictionary:
			found.append("%s: não é um objeto." % label)
			continue
		var wait := str(step.get("await", ""))
		var target := str(step.get("target", ""))
		if not AWAITS.has(wait):
			found.append("%s: await desconhecido \"%s\"." % [label, wait])
		if not target.is_empty() and not _valid_target(target, item_slugs):
			found.append("%s: alvo desconhecido \"%s\"." % [label, target])
		if wait == "tap" and target.is_empty():
			found.append("%s: o tap precisa de um alvo." % label)
		if wait in ["auto", "turn"] and not target.is_empty():
			found.append("%s: o %s não acende alvo." % [label, wait])
		if wait == "auto" or (wait == "tap" and sends(target)):
			sending += 1
		var say: Variant = step.get("say", [])
		if not say is Array:
			found.append("%s: say não é uma lista." % label)
			continue
		for spoken: Variant in say:
			if not spoken is Dictionary or str(spoken.get("text", "")).strip_edges().is_empty():
				found.append("%s: fala sem texto." % label)
				continue
			if not Lupa.PORTRAITS.has(StringName(str(spoken.get("expression", "")))):
				found.append("%s: expressão desconhecida \"%s\"." % [label, spoken.get("expression", "")])
			var only := str(spoken.get("starter", ""))
			if not only.is_empty() and not lines.has(only):
				found.append("%s: inicial desconhecido \"%s\"." % [label, only])
	for line: String in lines:
		var turns := RecordedBattleSource.turn_count(line)
		if turns != sending:
			found.append("Tutorial: o roteiro manda %d vezes, e a gravação de %s tem %d." % [sending, line, turns])
	return found


static func sends(target: String) -> bool:
	return SENDING_TARGETS.any(func(prefix: String) -> bool: return target.begins_with(prefix))


static func _valid_target(target: String, item_slugs: Dictionary[String, bool]) -> bool:
	for pattern: String in TARGET_PATTERNS:
		if RegEx.create_from_string(pattern).search(target) != null:
			return not target.begins_with("item:") or item_slugs.has(target.trim_prefix("item:"))
	return false


static func _known_lines() -> Array[String]:
	var lines: Array[String] = []
	for file: String in DirAccess.get_files_at(RecordedBattleSource.RECORDING_PATH.get_base_dir()):
		if file.begins_with("battle_") and file.get_extension() == "json":
			lines.append(file.get_basename().trim_prefix("battle_"))
	return lines


static func _read() -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if parsed is Array:
		for step: Variant in parsed:
			if step is Dictionary:
				steps.append(step)
	return steps
