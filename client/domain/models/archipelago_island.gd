class_name ArchipelagoIsland
extends RefCounted

## Uma ilha do Arquipélago Auralis para o Domador (auralis/01): o servidor decide o estado.

const OPEN := &"open"
const NEXT := &"next"
const HIDDEN := &"hidden"

## 0 nas escondidas.
var id: int = 0
var order: int = 0
var state: StringName = HIDDEN
## Vazio nas escondidas.
var name: String = ""
## Só na ilha da vez (hub-tour/02): o que falta para abrir a próxima, em (feito, pedido); zero
## quando a ilha não tem a condição.
var has_progress := false
var tamers := Vector2i.ZERO
var arenas := Vector2i.ZERO
var quests := Vector2i.ZERO


static func from_dict(d: Dictionary) -> ArchipelagoIsland:
	var island := ArchipelagoIsland.new()
	island.id = DictFields.get_int(d, "id")
	island.order = DictFields.get_int(d, "order")
	island.state = StringName(DictFields.get_string(d, "state"))
	island.name = DictFields.get_string(d, "name")
	var progress: Variant = d.get("progress")
	if progress is Dictionary:
		island.has_progress = true
		island.tamers = _condition(progress, "tamers")
		island.arenas = _condition(progress, "arenas")
		island.quests = _condition(progress, "quests")
	if island.state not in [OPEN, NEXT, HIDDEN]:
		return null
	if island.state != HIDDEN and (island.id <= 0 or island.name.is_empty()):
		return null
	return island


static func _condition(progress: Dictionary, key: String) -> Vector2i:
	var value: Variant = progress.get(key)
	if not value is Dictionary:
		return Vector2i.ZERO
	var done := DictFields.get_int(value, "done")
	var required := DictFields.get_int(value, "required")
	if required < 1 or done < 0:
		return Vector2i.ZERO
	return Vector2i(mini(done, required), required)
