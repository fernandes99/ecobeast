class_name RankedLeaderboard
extends RefCounted

## O ranking (ranked-ladder/04), de `GET /v1/me/ranked/leaderboard`.

## Os 50 primeiros: `position`, `name`, `glory`, `division_id`, `step`, `team` e `is_me`.
var entries: Array[Dictionary] = []
## A sua linha: `position`, `glory`, `division_id`, `step` e `ahead` (`{name, glory}` ou vazio);
## vazia sem o time completo.
var me: Dictionary = {}


static func from_dict(data: Dictionary) -> RankedLeaderboard:
	var board := RankedLeaderboard.new()
	for item: Variant in DictFields.get_array(data, "entries"):
		if item is Dictionary:
			board.entries.append({
				"position": DictFields.get_int(item, "position"),
				"name": DictFields.get_string(item, "name"),
				"glory": DictFields.get_int(item, "glory"),
				"division_id": DictFields.get_int(item, "division_id"),
				"step": DictFields.get_int(item, "step"),
				"team": RankedMatchRecord.team_from(DictFields.get_array(item, "team")),
				"is_me": DictFields.get_bool(item, "is_me"),
			})
	var mine := DictFields.get_dict(data, "me")
	if not mine.is_empty():
		var ahead := DictFields.get_dict(mine, "ahead")
		board.me = {
			"position": DictFields.get_int(mine, "position"),
			"glory": DictFields.get_int(mine, "glory"),
			"division_id": DictFields.get_int(mine, "division_id"),
			"step": DictFields.get_int(mine, "step"),
			"ahead": {} if ahead.is_empty() else {
				"name": DictFields.get_string(ahead, "name"),
				"glory": DictFields.get_int(ahead, "glory"),
			},
		}
	return board
