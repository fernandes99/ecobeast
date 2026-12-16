class_name BattleNarrator
extends RefCounted

const EMERGENCY_SKILL_NAME := "Golpe de Esforço"
const COIN_ICON := "{moeda}"
const BIG_STAT_CHANGE := 2
const CANNOT_ACT: Dictionary[String, String] = {
	"fear": "%s ficou com medo e não agiu.",
	"freeze": "%s está congelado.",
	"sleep": "%s está dormindo.",
	"paralysis": "%s está paralisado e não agiu.",
}
const CAPTURED_TO: Dictionary[String, String] = {
	"party": "%s entrou na equipe.",
	"storage": "%s foi para o Santuário.",
}
## O fim de um estado que tem fala própria (field-effects/02); os outros usam "não está mais".
const ENDED_LINES: Dictionary[String, String] = {
	"soaked": "%s secou.",
	"trapped": "%s se soltou.",
	"provoked": "%s se acalmou.",
}
const SIMPLE_LINES: Dictionary[String, String] = {
	"woke_up": "%s acordou.",
	"thawed": "%s descongelou.",
	"missed": "%s errou.",
	"blocked": "%s se protegeu.",
	"no_effect": "Não afetou %s.",
	"fainted": "%s desmaiou.",
	"calmed_wait": "%s está calmo e perdeu a vez.",
}

var _names: Dictionary[String, String] = {"player": "", "enemy": ""}
var _team_names: Array[String] = []
var _is_opening := true
var _tamer_name := ""


func set_side_name(side: String, display_name: String) -> void:
	_names[side] = display_name


func set_tamer_name(tamer_name: String) -> void:
	_tamer_name = tamer_name


func set_team_names(names: Array[String]) -> void:
	_team_names = names


func begin_turns() -> void:
	_is_opening = false


func describe(event: Dictionary) -> String:
	var type := DictFields.get_string(event, "type")
	var side := DictFields.get_string(event, "side")
	var who: String = _names.get(side, "")
	if SIMPLE_LINES.has(type):
		return SIMPLE_LINES[type] % who
	match type:
		"creature_entered":
			return _entered(side, who)
		"skill_used":
			return "%s usou %s." % [who, _skill_name(event)]
		"cannot_act":
			var line: String = CANNOT_ACT.get(DictFields.get_string(event, "reason"), "")
			return line % who if not line.is_empty() else ""
		"confused_hit":
			return "%s está confuso e se atingiu: perdeu %d de HP." % [who, DictFields.get_int(event, "damage")]
		"multi_hit":
			var hits := DictFields.get_int(event, "hits")
			return "Acertou 1 vez!" if hits == 1 else "Acertou %d vezes!" % hits
		"effect_failed":
			return "Não funcionou."
		"damage":
			return _damage(event, who)
		"recoil":
			return "%s sofreu %d de contragolpe." % [who, DictFields.get_int(event, "damage")]
		"healed":
			return "%s recuperou %d de HP." % [who, DictFields.get_int(event, "amount")]
		"status_applied":
			return "%s ficou %s." % [who, _status_name(event)]
		"status_cleansed":
			return "%s não está mais %s." % [who, cleansed_list(DictFields.get_array(event, "statuses"))]
		"status_damage":
			return "%s perdeu %d de HP: %s." % [who, DictFields.get_int(event, "damage"), _status_name(event)]
		"status_ended":
			var ended: String = ENDED_LINES.get(DictFields.get_string(event, "status"), "")
			return ended % who if not ended.is_empty() else "%s não está mais %s." % [who, _status_name(event)]
		"status_heal":
			return "%s recuperou %d de HP: %s." % [who, DictFields.get_int(event, "amount"), _status_name(event)]
		"ground_heal":
			return "%s recuperou %d de HP no Jardim." % [who, DictFields.get_int(event, "amount")]
		"held_heal":
			var item := GameData.get_item(DictFields.get_id(event, "item_id"))
			return "%s recuperou %d de HP com %s." % [who, DictFields.get_int(event, "amount"), item.name if item else "o item"]
		"stat_changed":
			return _stat_changed(event, who)
		"flee_failed":
			return "Não conseguiu fugir!"
		"endured":
			return "%s aguentou firme com %s!" % [who, _item_name(event)]
		"held_firm":
			return "%s segurou %s no lugar!" % [_item_name(event), who]
		"item_used":
			return _item_used(event)
		"xp_gained":
			return _xp_gained(event)
		"coins_gained":
			return "Você recebeu %s %d por derrotar %s." % [COIN_ICON, DictFields.get_int(event, "amount"), _names["enemy"]]
		"coins_lost":
			return "Você perdeu %s %d para %s." % [COIN_ICON, DictFields.get_int(event, "amount"), _names["enemy"]]
		"capture_attempted":
			return _capture_attempted(event)
	return ""


func describe_captured_to(captured_to: String) -> String:
	var line: String = CAPTURED_TO.get(captured_to, "")
	return line % _names["enemy"] if not line.is_empty() else ""


func _entered(side: String, who: String) -> String:
	if side == "enemy" and not _tamer_name.is_empty():
		return "%s enviou %s!" % [_tamer_name, who]
	if not _is_opening:
		return "%s entrou na luta." % who
	return "Um %s selvagem apareceu!" % who if side == "enemy" else ""


func _skill_name(event: Dictionary) -> String:
	var skill_id := DictFields.get_id(event, "skill_id")
	return EMERGENCY_SKILL_NAME if skill_id < 0 else GameData.get_skill(skill_id).name


func _damage(event: Dictionary, who: String) -> String:
	var parts := PackedStringArray()
	if DictFields.get_bool(event, "is_critical"):
		parts.append("Crítico!")
	var multiplier: float = event.get("multiplier", 1.0)
	if multiplier > 1.0:
		parts.append("Muito eficaz!")
	elif multiplier < 1.0:
		parts.append("Pouco eficaz.")
	parts.append("%s perdeu %d de HP." % [who, DictFields.get_int(event, "damage")])
	return " ".join(parts)


func _stat_changed(event: Dictionary, who: String) -> String:
	var stages := DictFields.get_int(event, "stages")
	var verb := "subiu" if stages > 0 else "caiu"
	var strength := " muito" if absi(stages) >= BIG_STAT_CHANGE else ""
	return "%s de %s %s%s." % [GameData.get_stat_name(DictFields.get_string(event, "stat")), who, verb, strength]


func _item_used(event: Dictionary) -> String:
	var item_name := GameData.get_item(DictFields.get_id(event, "item_id")).name
	var target: String = _team_names[DictFields.get_int(event, "team_index")]
	if DictFields.get_bool(event, "fled"):
		return "Você usou %s e fugiu!" % item_name
	if event.has("calmed"):
		return "Você usou %s: %s se acalmou." % [item_name, _names["enemy"]]
	if event.has("stat_boost"):
		var boost := DictFields.get_dict(event, "stat_boost")
		var stat := GameData.get_stat_name(DictFields.get_string(boost, "stat"))
		return "Você usou %s em %s: %s +%d%%." % [item_name, target, stat, DictFields.get_int(boost, "percent")]
	if event.has("pp_restored"):
		return "Você usou %s em %s: o PP da Técnica encheu." % [item_name, target]
	var healed := DictFields.get_int(event, "healed")
	if DictFields.get_bool(event, "revived"):
		return "Você usou %s: %s voltou com %d de HP!" % [item_name, target, healed]
	if healed > 0:
		return "Você usou %s em %s: +%d de HP." % [item_name, target, healed]
	var status := GameData.get_status_name(DictFields.get_string(event, "cured_status")).to_lower()
	return "Você usou %s em %s: não está mais %s." % [item_name, target, status]


func _item_name(event: Dictionary) -> String:
	var item := GameData.get_item(DictFields.get_id(event, "item_id"))
	return item.name if item != null else "o item"


func _xp_gained(event: Dictionary) -> String:
	var index := DictFields.get_int(event, "team_index")
	if index < 0 or index >= _team_names.size():
		return ""
	return "%s recebeu %d de XP." % [_team_names[index], DictFields.get_int(event, "amount")]


func _capture_attempted(event: Dictionary) -> String:
	var item_name := GameData.get_item(DictFields.get_id(event, "item_id")).name
	var outcome := "foi capturado!" if DictFields.get_bool(event, "success") else "escapou!"
	return "Você usou %s: %s %s" % [item_name, _names["enemy"], outcome]


## "envenenado, confuso nem preso" (creature-roles/03).
static func cleansed_list(slugs: Array) -> String:
	var names: Array[String] = []
	for slug: Variant in slugs:
		names.append(GameData.get_status_name(str(slug)).to_lower())
	if names.size() <= 1:
		return "".join(names)
	return "%s nem %s" % [", ".join(names.slice(0, -1)), names[-1]]


func _status_name(event: Dictionary) -> String:
	return GameData.get_status_name(DictFields.get_string(event, "status")).to_lower()
