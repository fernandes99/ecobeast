class_name ArenaBadges
extends RefCounted

## O Estojo de Insígnias (arenas-league/01): as insígnias do Domador e as Arenas do
## Arquipélago em ordem. As de ilha fechada vêm sem nome nem ilha.

var badges := 0
var league_badges := 12
var secret_slots := 0
var arenas: Array[Dictionary] = []
var milestones: Array[Dictionary] = []
## A Liga (arenas-league/05), vazia enquanto o dono não a criou.
var league: Dictionary = {}


static func from_dict(d: Dictionary) -> ArenaBadges:
	var case := ArenaBadges.new()
	case.badges = DictFields.get_int(d, "badges")
	case.league_badges = DictFields.get_int(d, "league_badges", 12)
	case.secret_slots = DictFields.get_int(d, "secret_slots")
	for row: Variant in d.get("arenas", []):
		if row is Dictionary:
			case.arenas.append(row)
	var league_row: Variant = d.get("league")
	if league_row is Dictionary:
		case.league = league_row
	for row: Variant in d.get("milestones", []):
		if row is Dictionary:
			case.milestones.append(row)
	return case


static func color_of(arena: Dictionary) -> Color:
	var text := str(arena.get("badge_color", ""))
	return Color.html(text) if Color.html_is_valid(text) else UiPalette.SURFACE_RAISED
