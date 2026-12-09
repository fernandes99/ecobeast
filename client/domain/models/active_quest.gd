class_name ActiveQuest
extends RefCounted

## Uma missão aceita e não entregue, para o quadro de Explorar (explore-hud/01) e a tela de
## Missões (hub-start/28), que também mostra as entregues (`claimed_at` preenchido).

var id := -1
var island_id := -1
var island_name := ""
var npc_id := -1
var npc_name := ""
var title := ""
## O `slug` do tipo (`quest_types`).
var type := &""
var progress := 0
var target := 1
## "2/3", "40%/60%" ou "3/5 min", pronto do servidor.
var progress_text := ""
var done := false
## A primeira fala do NPC na conversa de início; vazia sem conversa escrita.
var description := ""
var hint := ""
## A ordem entre as missões do NPC na ilha, de 1 em diante.
var part := 1
var parts := 1
var counts_for_unlock := false
var reward_coins := 0
var reward_item_id := -1
var reward_item_quantity := 0
var reward_xp := 0
## ISO 8601; vazio na não entregue.
var claimed_at := ""


static func from_dict(data: Dictionary) -> ActiveQuest:
	var quest := ActiveQuest.new()
	quest.id = DictFields.get_int(data, "id", -1)
	quest.island_id = DictFields.get_int(data, "island_id", -1)
	quest.island_name = DictFields.get_string(data, "island_name")
	quest.npc_id = DictFields.get_int(data, "npc_id", -1)
	quest.npc_name = DictFields.get_string(data, "npc_name")
	quest.title = DictFields.get_string(data, "title")
	quest.type = StringName(DictFields.get_string(data, "type"))
	quest.progress = DictFields.get_int(data, "progress")
	quest.target = maxi(1, DictFields.get_int(data, "target", 1))
	quest.progress_text = DictFields.get_string(data, "progress_text")
	quest.done = DictFields.get_bool(data, "done")
	quest.description = DictFields.get_string(data, "description")
	quest.hint = DictFields.get_string(data, "hint")
	quest.parts = maxi(1, DictFields.get_int(data, "parts", 1))
	quest.part = clampi(DictFields.get_int(data, "part", 1), 1, quest.parts)
	quest.counts_for_unlock = DictFields.get_bool(data, "counts_for_unlock")
	var reward: Dictionary = DictFields.get_dict(data, "reward")
	quest.reward_coins = DictFields.get_int(reward, "coins")
	quest.reward_item_id = DictFields.get_id(reward, "item_id")
	quest.reward_item_quantity = DictFields.get_int(reward, "item_quantity")
	quest.reward_xp = DictFields.get_int(reward, "xp")
	quest.claimed_at = DictFields.get_string(data, "claimed_at")
	return quest


static func list_from(items: Array) -> Array[ActiveQuest]:
	var quests: Array[ActiveQuest] = []
	for item: Variant in items:
		if item is Dictionary:
			quests.append(from_dict(item))
	return quests


func ratio() -> float:
	return clampf(float(progress) / float(target), 0.0, 1.0)


func is_claimed() -> bool:
	return not claimed_at.is_empty()


## O "DD/MM" da entrega, no fuso do aparelho.
func claimed_day() -> String:
	if claimed_at.is_empty():
		return ""
	var unix := Time.get_unix_time_from_datetime_string(claimed_at)
	var bias := Time.get_time_zone_from_system().get("bias", 0) as int
	var date := Time.get_date_dict_from_unix_time(unix + bias * 60)
	return "%02d/%02d" % [date["day"], date["month"]]


## As da ilha aberta primeiro, cada grupo na ordem da lista.
static func ordered(quests: Array[ActiveQuest], island_id: int) -> Array[ActiveQuest]:
	var here: Array[ActiveQuest] = []
	var others: Array[ActiveQuest] = []
	for quest in quests:
		if quest.island_id == island_id:
			here.append(quest)
		else:
			others.append(quest)
	here.append_array(others)
	return here
