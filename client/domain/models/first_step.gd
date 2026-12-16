class_name FirstStep
extends RefCounted
## Um Primeiro passo (hub-tour/03 e 04): a meta, o quanto falta e o presente.

var id := 0
var title := ""
var amount := 1
var progress := 0
var coins := 0
var pearls := 0
var item_id := 0
var item_quantity := 0
var claimed := false
## A ordem na lista, de 1 em diante.
var position := 0


## Nulo com um campo que não faz sentido, para a lista ignorar o passo.
static func from_dict(data: Dictionary) -> FirstStep:
	var step := FirstStep.new()
	step.id = DictFields.get_int(data, "id")
	step.amount = DictFields.get_int(data, "amount")
	step.progress = DictFields.get_int(data, "progress")
	if step.id < 1 or step.amount < 1 or step.progress < 0:
		return null
	step.title = DictFields.get_string(data, "title")
	step.coins = DictFields.get_int(data, "coins")
	step.pearls = DictFields.get_int(data, "pearls")
	step.item_id = DictFields.get_int(data, "item_id")
	step.item_quantity = DictFields.get_int(data, "item_quantity")
	step.claimed = DictFields.get_bool(data, "claimed")
	return step


static func list_from(items: Array) -> Array[FirstStep]:
	var steps: Array[FirstStep] = []
	for item: Variant in items:
		var step := from_dict(item) if item is Dictionary else null
		if step != null:
			step.position = steps.size() + 1
			steps.append(step)
	return steps


func is_ready() -> bool:
	return not claimed and progress >= amount
