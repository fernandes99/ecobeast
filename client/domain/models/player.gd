class_name Player
extends RefCounted

const NAME_PATTERN := "^[\\p{L}\\p{N} ]{2,16}$"
const PARTY_SIZE := 6

var id: String
var name: String
var level: int = 1
## O XP total do Domador e os limites do nível atual; -1 no próximo é o nível máximo (tamer-level/02).
var xp: int = 0
var level_xp: int = 0
var next_level_xp: int = -1
var coins: int = 0
var pearls: int = 0
## A energia de quando o servidor respondeu (energy/01), e a hora Unix do próximo ponto; 0 sem próximo.
var energy: int = 0
var energy_next_at: float = 0.0
## As insígnias de Arena (arenas-league/01).
var badges: int = 0
## A luta da vez da tentativa na Liga, ou 0 sem tentativa (arenas-league/04).
var league_run: int = 0
var created_at: String
var party: Array[CreatureInstance] = []
var inventory: Array[InventorySlot] = []
var appearance := TamerAppearance.new()
## Os Marcos da história, em ordem alfabética (story/01).
var story_marks: Array[String] = []
## Os efeitos do Domador ligados (new-items/06): {tamer_effect_id, value, ends_at} com ends_at em segundos Unix.
var tamer_effects: Array[Dictionary] = []


func has_starter() -> bool:
	return not party.is_empty()


## O Domador nasce sem nome (`""`) e ganha o nome na introdução (liora-intro/01).
func has_name() -> bool:
	return not name.is_empty()


func is_max_level() -> bool:
	return next_level_xp < 0


func level_ratio() -> float:
	if is_max_level():
		return 1.0
	return clampf(float(xp - level_xp) / maxi(next_level_xp - level_xp, 1), 0.0, 1.0)


func quantity_of(item_id: int) -> int:
	for slot: InventorySlot in inventory:
		if slot.item_id == item_id:
			return slot.quantity
	return 0


## Os segundos até o próximo ponto de energia, contados pelo relógio do aparelho; -1 sem próximo.
func energy_seconds_left() -> int:
	if energy_next_at <= 0.0:
		return -1
	return maxi(0, ceili(energy_next_at - Time.get_unix_time_from_system()))


## A hora Unix de um ISO 8601 em UTC, ou 0 vazia.
static func unix_of(iso: String) -> float:
	if iso.is_empty():
		return 0.0
	var seconds := float(Time.get_unix_time_from_datetime_string(iso.left(19)))
	var dot := iso.find(".")
	if dot >= 0:
		seconds += float("0" + iso.substr(dot, 4))
	return seconds


static func normalize_name(raw_name: String) -> String:
	var spaces := RegEx.create_from_string("\\s+")
	return spaces.sub(raw_name.strip_edges(), " ", true)


static func is_valid_name(normalized_name: String) -> bool:
	return RegEx.create_from_string(NAME_PATTERN).search(normalized_name) != null


static func from_dict(d: Dictionary) -> Player:
	var player := Player.new()
	player.id = DictFields.get_string(d, "id")
	player.name = DictFields.get_string(d, "name")
	player.level = DictFields.get_int(d, "level", 1)
	player.xp = DictFields.get_int(d, "xp")
	player.level_xp = DictFields.get_int(d, "level_xp")
	player.next_level_xp = DictFields.get_id(d, "next_level_xp")
	player.coins = DictFields.get_int(d, "coins")
	player.pearls = DictFields.get_int(d, "pearls")
	player.energy = DictFields.get_int(d, "energy")
	player.energy_next_at = Player.unix_of(DictFields.get_string(d, "energy_next_at"))
	player.badges = DictFields.get_int(d, "badges")
	player.league_run = DictFields.get_int(d, "league_run")
	player.created_at = DictFields.get_string(d, "created_at")
	for creature_dict: Variant in DictFields.get_array(d, "party"):
		if creature_dict is Dictionary:
			player.party.append(CreatureInstance.from_dict(creature_dict))
	for slot_dict: Variant in DictFields.get_array(d, "inventory"):
		if slot_dict is Dictionary:
			player.inventory.append(InventorySlot.from_dict(slot_dict))
	player.appearance = TamerAppearance.from_dict(DictFields.get_dict(d, "appearance"))
	player.story_marks = _strings(DictFields.get_array(d, "story_marks"))
	for effect: Variant in DictFields.get_array(d, "tamer_effects"):
		if effect is Dictionary:
			player.tamer_effects.append({
				"tamer_effect_id": DictFields.get_int(effect, "tamer_effect_id"),
				"value": float(effect.get("value", 1.0)),
				"ends_at": Time.get_unix_time_from_datetime_string(DictFields.get_string(effect, "ends_at")),
			})
	return player


static func _strings(items: Array) -> Array[String]:
	var result: Array[String] = []
	for item: Variant in items:
		if item is String:
			result.append(item)
	return result
