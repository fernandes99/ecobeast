class_name MapCreature
extends RefCounted

var id: int = 0
var species_id: int = 0
var coord := Vector2i.ZERO
## Persegue o Domador que chega perto (hostile-creatures/03).
var hostile: bool = false


static func from_dict(d: Dictionary) -> MapCreature:
	if not (d.has("id") and d.has("species_id") and d.has("q") and d.has("r")):
		return null
	var creature := MapCreature.new()
	creature.id = DictFields.get_int(d, "id")
	creature.species_id = DictFields.get_int(d, "species_id")
	creature.coord = Vector2i(DictFields.get_int(d, "q"), DictFields.get_int(d, "r"))
	creature.hostile = DictFields.get_bool(d, "hostile")
	return creature
