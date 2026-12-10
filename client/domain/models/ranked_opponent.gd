class_name RankedOpponent
extends RefCounted

## O adversário que a busca achou (competitive/04), de `POST /v1/me/ranked/match`.

var match_id := ""
var name := ""
var glory := 0
var is_shadow := false
## [{species_id, level}], os 3 na ordem.
var team: Array[Dictionary] = []
## O que a luta vale para quem buscou: a Glória ganha na vitória e a perdida na derrota.
var stake_win := 0
var stake_loss := 0


static func from_dict(data: Dictionary) -> RankedOpponent:
	var opponent := RankedOpponent.new()
	opponent.match_id = DictFields.get_string(data, "match_id")
	var info := DictFields.get_dict(data, "opponent")
	opponent.name = DictFields.get_string(info, "name")
	opponent.glory = DictFields.get_int(info, "glory")
	opponent.is_shadow = DictFields.get_bool(info, "is_shadow")
	opponent.team = RankedMatchRecord.team_from(DictFields.get_array(info, "team"))
	var stake := DictFields.get_dict(data, "stake")
	opponent.stake_win = DictFields.get_int(stake, "win")
	opponent.stake_loss = DictFields.get_int(stake, "loss")
	return opponent
