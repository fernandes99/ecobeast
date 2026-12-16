class_name TourScript
extends RefCounted

## O roteiro do tour do Hub (hub-tour/01): res://tutorial/tour.json, conferido no boot. Um trecho
## por Marco, cada um com os passos de tela em tela.

const PATH := "res://tutorial/tour.json"
const MARKS: Array[StringName] = [&"tour_hub", &"tour_arquipelago", &"tour_liora"]
const GATE_MARK := &"tutorial_concluido"
const EVENTS: Array[String] = ["bought", "quest_accepted", "quest_declined"]
const SKIP_IFS: Array[String] = ["", "no_offer", "no_coins"]
const BUY_TARGET := "shop:buy"
const ITEM_PREFIX := "shop:item:"
const MAX_QUANTITY := 99
const TARGET_PATTERNS: Array[String] = [
	"^tile:shop$",
	"^button:(battle|explore|back)$",
	"^card:first_steps$",
	"^shop:item:[a-z0-9_]+$",
	"^shop:buy$",
	"^banner:(wild|archipelago)$",
	"^island:(open:first|progress|next)$",
	"^npc:offer$",
]


static func errors() -> Array[String]:
	return check(JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null)


## Confere um roteiro já lido do JSON.
static func check(parsed: Variant) -> Array[String]:
	var found: Array[String] = []
	if not parsed is Array:
		found.append("Tour: %s não é uma lista em JSON." % PATH)
		return found
	var item_slugs: Dictionary[String, bool] = {}
	for item: Item in GameData.get_items():
		item_slugs[item.slug] = true
	var marks: Array[StringName] = []
	for section_index: int in (parsed as Array).size():
		var raw_section: Variant = parsed[section_index]
		var section_label := "Tour, trecho %d" % (section_index + 1)
		if not raw_section is Dictionary:
			found.append("%s: não é um objeto." % section_label)
			continue
		marks.append(StringName(str(raw_section.get("mark", ""))))
		var steps: Variant = raw_section.get("steps", [])
		if not steps is Array or (steps as Array).is_empty():
			found.append("%s: sem passos." % section_label)
			continue
		for step_index: int in (steps as Array).size():
			_check_step(steps[step_index], "%s, passo %d" % [section_label, step_index + 1], item_slugs, found)
	if marks != MARKS:
		found.append("Tour: os Marcos têm que ser %s, nessa ordem." % ", ".join(MARKS))
	return found


## Os passos do trecho, normalizados; vazio se o Marco não está no roteiro.
static func section(mark: StringName) -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not parsed is Array:
		return steps
	for raw_section: Variant in parsed:
		if raw_section is Dictionary and StringName(str(raw_section.get("mark", ""))) == mark:
			for raw: Variant in raw_section.get("steps", []):
				if raw is Dictionary:
					steps.append(normalize(raw))
	return steps


static func normalize(raw: Dictionary) -> Dictionary:
	var lines: Array[Dictionary] = []
	for spoken: Variant in raw.get("say", []):
		if spoken is Dictionary:
			lines.append({
				"text": str(spoken.get("text", "")),
				"expression": StringName(str(spoken.get("expression", "neutral"))),
			})
	var wait := str(raw.get("await", ""))
	var event := StringName()
	if wait.begins_with("event:"):
		event = StringName(wait.trim_prefix("event:"))
		wait = "event"
	return {
		"screen": StringName(str(raw.get("screen", ""))),
		"say": lines,
		"target": str(raw.get("target", "")),
		"await": wait,
		"event": event,
		"free": bool(raw.get("free", false)),
		"quantity": int(raw.get("quantity", 0)),
		"skip_if": str(raw.get("skip_if", "")),
	}


## O primeiro trecho que falta; vazio sem o Marco do tutorial ou com os 3 trechos vistos.
static func pending_mark(marks: Array[String]) -> StringName:
	if not marks.has(String(GATE_MARK)):
		return &""
	for mark: StringName in MARKS:
		if not marks.has(String(mark)):
			return mark
	return &""


static func _check_step(step: Variant, label: String, item_slugs: Dictionary[String, bool], found: Array[String]) -> void:
	if not step is Dictionary:
		found.append("%s: não é um objeto." % label)
		return
	var screen := StringName(str(step.get("screen", "")))
	if not Router.SCREENS.has(screen):
		found.append("%s: tela desconhecida \"%s\"." % [label, screen])
	var wait := str(step.get("await", ""))
	var is_event := wait.begins_with("event:") and EVENTS.has(wait.trim_prefix("event:"))
	if not (wait in ["next", "tap"] or is_event):
		found.append("%s: await desconhecido \"%s\"." % [label, wait])
	var target := str(step.get("target", ""))
	if not target.is_empty() and not _valid_target(target, item_slugs):
		found.append("%s: alvo desconhecido \"%s\"." % [label, target])
	if wait == "tap" and target.is_empty():
		found.append("%s: o tap precisa de um alvo." % label)
	if bool(step.get("free", false)) and not is_event:
		found.append("%s: o free só vale com event." % label)
	if step.has("quantity"):
		var quantity: Variant = step["quantity"]
		if target != BUY_TARGET:
			found.append("%s: quantity só vale no %s." % [label, BUY_TARGET])
		elif not (quantity is float or quantity is int) or float(quantity) != floorf(float(quantity)) or int(quantity) < 1 or int(quantity) > MAX_QUANTITY:
			found.append("%s: quantity fora de 1 a %d." % [label, MAX_QUANTITY])
	if not SKIP_IFS.has(str(step.get("skip_if", ""))):
		found.append("%s: skip_if desconhecido \"%s\"." % [label, step.get("skip_if", "")])
	var say: Variant = step.get("say", [])
	if not say is Array:
		found.append("%s: say não é uma lista." % label)
		return
	for spoken: Variant in say:
		if not spoken is Dictionary or str(spoken.get("text", "")).strip_edges().is_empty():
			found.append("%s: fala sem texto." % label)
			continue
		if not Lupa.PORTRAITS.has(StringName(str(spoken.get("expression", "")))):
			found.append("%s: expressão desconhecida \"%s\"." % [label, spoken.get("expression", "")])


static func _valid_target(target: String, item_slugs: Dictionary[String, bool]) -> bool:
	for pattern: String in TARGET_PATTERNS:
		if RegEx.create_from_string(pattern).search(target) != null:
			return not target.begins_with(ITEM_PREFIX) or item_slugs.has(target.trim_prefix(ITEM_PREFIX))
	return false
