class_name BattleStatuses
extends RefCounted

const ORDER: Array[String] = ["burn", "poison", "paralysis", "sleep", "freeze", "confusion", "fear", "trapped", "dazed", "soaked", "provoked", "invigorated", "protect", "guarded", "berry", "calm"]
const MAIN: Array[String] = ["burn", "poison", "paralysis", "sleep", "freeze"]
const VOLATILE: Array[String] = ["confusion", "fear", "trapped", "dazed", "soaked", "provoked", "invigorated", "protect", "guarded", "berry", "calm"]
## Os voláteis que o servidor manda na vista de cada Ecobeast (field-effects/02).
const SYNCED: Array[String] = ["confusion", "dazed", "trapped", "soaked", "invigorated", "berry", "calm", "provoked", "guarded"]

var _by_key: Dictionary[String, Array] = {}
var _actor := ""


func of(key: String) -> Array[String]:
	var slugs: Array[String] = []
	var have: Array = _by_key.get(key, [])
	for slug: String in ORDER:
		if have.has(slug):
			slugs.append(slug)
	for slug: String in have:
		if not slugs.has(slug):
			slugs.append(slug)
	return slugs


func apply(event: Dictionary, key: String) -> Array[String]:
	var changed: Array[String] = []
	match DictFields.get_string(event, "type"):
		"creature_entered":
			_by_key[key] = []
			var status := DictFields.get_string(event, "status")
			if not status.is_empty():
				_by_key[key].append(status)
			changed.append(key)
		"status_applied":
			if _add(key, DictFields.get_string(event, "status")):
				changed.append(key)
		"berry_eaten":
			if _add(key, "berry"):
				changed.append(key)
		"calmed_wait":
			if _remove(key, "calm"):
				changed.append(key)
		"woke_up":
			if _remove(key, "sleep"):
				changed.append(key)
		"thawed":
			if _remove(key, "freeze"):
				changed.append(key)
		"status_ended":
			if _remove(key, DictFields.get_string(event, "status")):
				changed.append(key)
		"status_cleansed":
			for slug: Variant in DictFields.get_array(event, "statuses"):
				if _remove(key, str(slug)) and not changed.has(key):
					changed.append(key)
		"cannot_act":
			if DictFields.get_string(event, "reason") == "fear" and _remove(key, "fear"):
				changed.append(key)
		"vez_started":
			# O servidor tira o medo no fim da vez de quem tinha.
			if not _actor.is_empty() and _actor != key and _remove(_actor, "fear"):
				changed.append(_actor)
			if _remove(key, "protect"):
				changed.append(key)
			_actor = key
		"fainted":
			if not of(key).is_empty():
				changed.append(key)
			_by_key[key] = []
		"creature_left":
			if not of(key).is_empty():
				changed.append(key)
			_by_key.erase(key)
		"battle_ended":
			for other: String in _by_key.keys():
				for slug: String in VOLATILE:
					if _remove(other, slug) and not changed.has(other):
						changed.append(other)
	return changed


func protect(key: String) -> bool:
	return _add(key, "protect")


## A depuração da luta (board-battle/23): liga ou desliga o efeito.
func toggle(key: String, slug: String) -> bool:
	if _remove(key, slug):
		return false
	_add(key, slug)
	return true


func clear_all() -> Array[String]:
	var changed: Array[String] = []
	for key: String in _by_key:
		if not _by_key[key].is_empty():
			changed.append(key)
		_by_key[key] = []
	return changed


func cure(key: String) -> void:
	for slug: String in MAIN:
		_remove(key, slug)


## O que o servidor diz no fim da resposta: o principal (vazio sem nenhum) e os voláteis
## que ele manda. O medo e o Protegido, que ele não manda, ficam como os eventos deixaram.
func sync(key: String, status: String, confused: bool, dazed: bool = false, trapped: bool = false, soaked: bool = false, invigorated: bool = false, berry: bool = false, calm: bool = false, provoked: bool = false, guarded: bool = false) -> void:
	var kept: Array = []
	for slug: String in _by_key.get(key, []):
		if not MAIN.has(slug) and not SYNCED.has(slug):
			kept.append(slug)
	if not status.is_empty():
		kept.append(status)
	var flags: Array[bool] = [confused, dazed, trapped, soaked, invigorated, berry, calm, provoked, guarded]
	for index: int in SYNCED.size():
		if flags[index]:
			kept.append(SYNCED[index])
	_by_key[key] = kept


func erase(key: String) -> void:
	_by_key.erase(key)


func _add(key: String, slug: String) -> bool:
	if slug.is_empty():
		return false
	var have: Array = _by_key.get_or_add(key, [])
	if have.has(slug):
		return false
	have.append(slug)
	return true


func _remove(key: String, slug: String) -> bool:
	var have: Array = _by_key.get(key, [])
	if not have.has(slug):
		return false
	have.erase(slug)
	return true
