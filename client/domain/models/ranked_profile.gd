class_name RankedProfile
extends RefCounted

## A Glória e o time de batalha do Domador (competitive/03), de `GET /v1/me/ranked`.

var glory := 0
## Os 3 do time, na ordem: `creature_uid`, `species_id` e `level`.
var team: Array[Dictionary] = []
## A média de nível dos 3, ou negativa com o time incompleto.
var team_level_average := -1.0
var team_complete := false
var unseen_defenses := 0
var wins := 0
var defenses_held := 0
## A divisão (`ranked_divisions.id`) e o degrau (3 é o III, 1 é o I), da ranked-ladder.
var division_id := 0
var division_step := 0
## A Glória em que o degrau começa e a do próximo, ou -1 no último degrau.
var step_min := 0
var next_glory := -1


static func from_dict(data: Dictionary) -> RankedProfile:
	var profile := RankedProfile.new()
	profile.glory = DictFields.get_int(data, "glory")
	for item: Variant in DictFields.get_array(data, "team"):
		if item is Dictionary:
			profile.team.append({
				"creature_uid": DictFields.get_string(item, "creature_uid"),
				"species_id": DictFields.get_int(item, "species_id"),
				"level": DictFields.get_int(item, "level"),
			})
	var average: Variant = data.get("team_level_average")
	profile.team_level_average = float(average) if average != null else -1.0
	profile.team_complete = DictFields.get_bool(data, "team_complete")
	profile.unseen_defenses = DictFields.get_int(data, "unseen_defenses")
	profile.wins = DictFields.get_int(data, "wins")
	profile.defenses_held = DictFields.get_int(data, "defenses_held")
	var division := DictFields.get_dict(data, "division")
	profile.division_id = DictFields.get_int(division, "division_id")
	profile.division_step = DictFields.get_int(division, "step")
	profile.step_min = DictFields.get_int(division, "step_min")
	var next: Variant = division.get("next_glory")
	profile.next_glory = int(next) if next != null else -1
	return profile


func team_uids() -> Array[String]:
	var uids: Array[String] = []
	for entry: Dictionary in team:
		uids.append(entry["creature_uid"])
	return uids
