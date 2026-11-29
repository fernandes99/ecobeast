class_name RankedMatchRecord
extends RefCounted

## Uma luta do histórico competitivo (competitive/03), do ponto de vista de quem pede.

var id := ""
var is_attack := true
var opponent_name := ""
var is_shadow := false
var won := false
var glory_delta := 0
## [{species_id, level}], os 3 na ordem.
var my_team: Array[Dictionary] = []
var opponent_team: Array[Dictionary] = []
## Segundos Unix.
var finished_at := 0


static func from_dict(data: Dictionary) -> RankedMatchRecord:
	var record := RankedMatchRecord.new()
	record.id = DictFields.get_string(data, "id")
	record.is_attack = DictFields.get_string(data, "side") != "defense"
	record.opponent_name = DictFields.get_string(data, "opponent_name")
	record.is_shadow = DictFields.get_bool(data, "is_shadow")
	record.won = DictFields.get_bool(data, "won")
	record.glory_delta = DictFields.get_int(data, "glory_delta")
	record.my_team = team_from(DictFields.get_array(data, "my_team"))
	record.opponent_team = team_from(DictFields.get_array(data, "opponent_team"))
	var stamp := DictFields.get_string(data, "finished_at").left(19)
	record.finished_at = int(Time.get_unix_time_from_datetime_string(stamp)) if stamp.length() == 19 else 0
	return record


static func list_from(items: Array) -> Array[RankedMatchRecord]:
	var records: Array[RankedMatchRecord] = []
	for item: Variant in items:
		if item is Dictionary:
			records.append(from_dict(item))
	return records


## [{species_id, level}] de uma lista do servidor.
static func team_from(items: Array) -> Array[Dictionary]:
	var team: Array[Dictionary] = []
	for item: Variant in items:
		if item is Dictionary:
			team.append({
				"species_id": DictFields.get_int(item, "species_id"),
				"level": DictFields.get_int(item, "level"),
			})
	return team
