class_name BattleCreature
extends RefCounted

var uid: String = ""
var species_id: int = 0
var level: int = 1
var hp: int = 0
var max_hp: int = 0
var status: String = ""
var confused: bool = false
var dazed: bool = false
var trapped: bool = false
var soaked: bool = false
var invigorated: bool = false
var provoked: bool = false
var guarded: bool = false
## O escudo que segura todo dano antes do HP (creature-roles/07); 0 sem escudo.
var shield: int = 0
## A Fruta que o selvagem comeu nesta luta (berries/02); 0 sem fruta.
var berry_item_id: int = 0
## O item equipado (held-items/02); 0 sem item.
var held_item_id: int = 0
## As vezes que perde pelo Apito Manso (new-items/02); 0 sem o efeito.
var calm_turns: int = 0
## Os usos de cada Pó nele nesta luta, pelo id do item (new-items/02).
var item_uses: Dictionary[int, int] = {}
var stages: Dictionary[String, int] = {}
var skills: Array[SkillSlot] = []


func copy() -> BattleCreature:
	var creature := BattleCreature.new()
	creature.uid = uid
	creature.species_id = species_id
	creature.level = level
	creature.hp = hp
	creature.max_hp = max_hp
	creature.status = status
	creature.confused = confused
	creature.dazed = dazed
	creature.trapped = trapped
	creature.soaked = soaked
	creature.invigorated = invigorated
	creature.provoked = provoked
	creature.guarded = guarded
	creature.shield = shield
	creature.berry_item_id = berry_item_id
	creature.held_item_id = held_item_id
	creature.calm_turns = calm_turns
	creature.item_uses = item_uses.duplicate()
	creature.stages = stages.duplicate()
	creature.skills = skills.duplicate()
	return creature


static func from_dict(d: Dictionary) -> BattleCreature:
	var creature := BattleCreature.new()
	creature.uid = DictFields.get_string(d, "uid")
	creature.species_id = DictFields.get_int(d, "species_id")
	creature.level = DictFields.get_int(d, "level", 1)
	creature.hp = DictFields.get_int(d, "hp")
	creature.max_hp = DictFields.get_int(d, "max_hp")
	creature.status = DictFields.get_string(d, "status")
	creature.confused = DictFields.get_bool(d, "confused")
	creature.dazed = DictFields.get_bool(d, "dazed")
	creature.trapped = DictFields.get_bool(d, "trapped")
	creature.soaked = DictFields.get_bool(d, "soaked")
	creature.invigorated = DictFields.get_bool(d, "invigorated")
	creature.provoked = DictFields.get_bool(d, "provoked")
	creature.guarded = DictFields.get_bool(d, "guarded")
	creature.shield = DictFields.get_int(d, "shield")
	creature.berry_item_id = DictFields.get_int(d, "berry_item_id")
	creature.held_item_id = DictFields.get_int(d, "held_item_id")
	creature.calm_turns = DictFields.get_int(d, "calm_turns")
	var uses := DictFields.get_dict(d, "item_uses")
	for item_id: Variant in uses:
		creature.item_uses[int(str(item_id))] = DictFields.get_int(uses, str(item_id))
	var stages_dict := DictFields.get_dict(d, "stages")
	for slug: Variant in stages_dict:
		creature.stages[str(slug)] = DictFields.get_int(stages_dict, str(slug))
	for skill_dict: Variant in DictFields.get_array(d, "skills"):
		if skill_dict is Dictionary:
			creature.skills.append(SkillSlot.from_dict(skill_dict))
	return creature
