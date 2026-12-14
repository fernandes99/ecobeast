class_name NpcBust

## O busto de um NPC na caixa de fala (npc-busts/01): uma pasta em `ROOT` com as 3
## expressões, guardada pelo nome em `npcs.bust`.

const ROOT := "res://assets/characters/busts/"
const EXPRESSIONS: Array[StringName] = [&"neutral", &"doubt", &"happy"]
## Os sinais do fim da fala: a pontuação e o que fecha depois dela.
const TAIL := "?!.…\"'”’)» \t\n"


## As pastas com o parado, em ordem alfabética.
static func all() -> PackedStringArray:
	var found := PackedStringArray()
	for entry: String in ResourceLoader.list_directory(ROOT):
		var bust := entry.trim_suffix("/")
		if entry.ends_with("/") and ResourceLoader.exists(_path(bust, &"neutral")):
			found.append(bust)
	found.sort()
	return found


static func texture(bust: String, expression: StringName) -> Texture2D:
	if bust.is_empty():
		return null
	for wanted: StringName in [expression, &"neutral"]:
		var path := _path(bust, wanted)
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


## O fim da fala decide: "?" é dúvida, "!" é empolgado, o resto é o parado.
static func expression_for(text: String) -> StringName:
	var bang := false
	var i := text.length() - 1
	while i >= 0 and (TAIL.contains(text[i])):
		if text[i] == "?":
			return &"doubt"
		bang = bang or text[i] == "!"
		i -= 1
	return &"happy" if bang else &"neutral"


static func for_npc(npc_id: int, text: String) -> Texture2D:
	if npc_id <= 0:
		return null
	var bust: Variant = GameData.get_npc(npc_id).get("bust")
	return texture(str(bust), expression_for(text)) if bust is String else null


static func _path(bust: String, expression: StringName) -> String:
	return "%s%s/%s.png" % [ROOT, bust, expression]
