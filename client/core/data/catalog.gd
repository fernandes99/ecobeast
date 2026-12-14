class_name Catalog
extends RefCounted

var _tables: Dictionary = {}          # tabela -> Array[Dictionary] (normalizadas)
var _rows_by_id: Dictionary = {}      # tabela -> {id: linha}
var _stat_ids: Dictionary = {}        # slug -> id
var _stat_slugs: Dictionary = {}      # id -> slug
var _elements: Dictionary = {}        # id -> Element
var _element_list: Array[Element] = []
var _element_count: int = 0
var _efficacy := PackedFloat32Array()
var _growth_rates: Dictionary = {}    # id -> GrowthRate
var _traits: Dictionary = {}          # id -> CreatureTrait
var _temperaments: Dictionary = {}    # id -> Temperament
var _temperament_list: Array[Temperament] = []
var _species: Dictionary = {}         # id -> CreatureSpecies
var _species_list: Array[CreatureSpecies] = []
var _skills: Dictionary = {}          # id -> Skill
var _learnsets: Dictionary = {}       # species_id -> Array[LearnsetEntry]
var _evolutions: Dictionary = {}      # species_id -> Array[EvolutionRule]
var _species_traits: Dictionary = {}  # species_id -> Array[Dictionary]
var _starters: Array[CreatureSpecies] = []
var _items: Dictionary = {}           # id -> Item
var _ground_effects: Dictionary = {}  # id -> GroundEffect
var _item_list: Array[Item] = []
var _item_categories: Array[ItemCategory] = []
var _day_phases: Array[DayPhase] = []
var _weathers: Dictionary = {}          # id -> Weather
var _roles: Dictionary = {}             # id -> Role
var _sub_roles: Dictionary = {}         # id -> SubRole
var _weather_variants: Dictionary = {}  # "id:bioma" -> id do tempo que aparece
var _counter_ids: Dictionary[String, int] = {}


func load_from(source: DataSource) -> Array[String]:
	_clear()
	var names := CatalogSchema.table_names()
	var tables := source.load_tables(names)
	var errors: Array[String] = []
	errors.append_array(source.get_errors())
	errors.append_array(CatalogValidator.validate(tables))
	if not errors.is_empty():
		return errors

	for table_name: String in names:
		var normalized: Array[Dictionary] = []
		for row: Dictionary in tables[table_name]:
			normalized.append(CatalogSchema.normalize_row(table_name, row))
		_tables[table_name] = normalized
	_build()
	return errors


func table_count() -> int:
	return _tables.size()


func row_count() -> int:
	var total := 0
	for table_name: String in _tables:
		total += _rows(table_name).size()
	return total


func get_element(id: int) -> Element:
	return _lookup(_elements, id, "elemento")


func get_elements() -> Array[Element]:
	return _element_list


func get_efficacy(attacker_element_id: int, defender_element_ids: Array[int]) -> float:
	var result := 1.0
	for defender_id: int in defender_element_ids:
		if not _elements.has(attacker_element_id) or not _elements.has(defender_id):
			push_error("Catálogo: elemento inexistente em get_efficacy(%d, %s)" % [attacker_element_id, defender_element_ids])
			return 1.0
		result *= _efficacy[(attacker_element_id - 1) * _element_count + (defender_id - 1)]
	return result


func get_species(id: int) -> CreatureSpecies:
	return _lookup(_species, id, "espécie")


func get_all_species() -> Array[CreatureSpecies]:
	return _species_list


func get_starters() -> Array[CreatureSpecies]:
	return _starters


func get_learnset(species_id: int) -> Array[LearnsetEntry]:
	var empty: Array[LearnsetEntry] = []
	return _learnsets.get(species_id, empty)


func get_evolutions(species_id: int) -> Array[EvolutionRule]:
	var empty: Array[EvolutionRule] = []
	return _evolutions.get(species_id, empty)


func get_evolution_line(species_id: int) -> Array[Dictionary]:
	var root := species_id
	# A guarda impede um laço sem fim num catálogo errado.
	for _step: int in _species.size():
		var species: CreatureSpecies = _species.get(root)
		if species == null or species.evolves_from_species_id <= 0:
			break
		root = species.evolves_from_species_id
	var line: Array[Dictionary] = [{"species_id": root, "rule": null}]
	var known: Dictionary[int, bool] = {root: true}
	var index := 0
	while index < line.size():
		for rule: EvolutionRule in get_evolutions(line[index]["species_id"]):
			if not known.has(rule.evolved_species_id):
				known[rule.evolved_species_id] = true
				line.append({"species_id": rule.evolved_species_id, "rule": rule})
		index += 1
	return line


func get_habitat_names(species_id: int) -> Array[String]:
	var found: Array[Dictionary] = []
	for row: Dictionary in _rows("species_biomes"):
		if row["species_id"] == species_id and row["rate"] > 0:
			found.append(row)
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["rate"] != b["rate"]:
			return a["rate"] > b["rate"]
		return a["biome_id"] < b["biome_id"])
	var names: Array[String] = []
	for row: Dictionary in found:
		names.append(String(get_row("biomes", row["biome_id"]).get("name", "")))
	return names


func get_skill(id: int) -> Skill:
	return _lookup(_skills, id, "técnica")


func get_ground_effect(id: int) -> GroundEffect:
	return _lookup(_ground_effects, id, "marca no chão")


func get_trait(id: int) -> CreatureTrait:
	return _lookup(_traits, id, "traço")


func get_species_traits(species_id: int) -> Array[Dictionary]:
	var empty: Array[Dictionary] = []
	return _species_traits.get(species_id, empty)


func get_temperament(id: int) -> Temperament:
	return _lookup(_temperaments, id, "temperamento")


func get_temperaments() -> Array[Temperament]:
	return _temperament_list


func get_item(id: int) -> Item:
	return _lookup(_items, id, "item")


func get_items() -> Array[Item]:
	return _item_list


func get_item_categories() -> Array[ItemCategory]:
	return _item_categories


func get_day_phases() -> Array[DayPhase]:
	return _day_phases


## O subpapel da espécie (creature-roles/02), ou null se a espécie não existe.
func get_species_sub_role(species_id: int) -> SubRole:
	var species: CreatureSpecies = _species.get(species_id)
	return _sub_roles.get(species.sub_role_id) if species != null else null


## A família do papel da espécie, que vem do subpapel.
func get_species_role(species_id: int) -> Role:
	var sub_role := get_species_sub_role(species_id)
	return _roles.get(sub_role.role_id) if sub_role != null else null


## O tempo pelo id, ou null (weather/01).
func get_weather(id: int) -> Weather:
	return _weathers.get(id)


## O tempo que aparece no bioma de `biomes` no lugar de `weather_id`, ou o próprio.
func weather_variant(weather_id: int, biome_slug: String) -> int:
	return _weather_variants.get("%d:%s" % [weather_id, biome_slug], weather_id)


func get_counter_id(slug: String) -> int:
	return _counter_ids.get(slug, 0)


func get_growth_rate(id: int) -> GrowthRate:
	return _lookup(_growth_rates, id, "curva de XP")


func get_stat_id(slug: String) -> int:
	if not _stat_ids.has(slug):
		push_error("Catálogo: stat '%s' não existe" % slug)
		return -1
	return _stat_ids[slug]


func get_status_name(slug: String) -> String:
	return _name_by_slug("status_conditions", slug)


func get_npc_tamer_name(id: int) -> String:
	return _text_by_id("npc_tamer_names", id, "name")


func get_npc_tamer_greeting(id: int) -> String:
	return _text_by_id("npc_tamer_greetings", id, "text")


func get_stat_name(slug: String) -> String:
	return _name_by_slug("stats", slug)


func get_row(table_name: String, id: int) -> Dictionary:
	var by_id: Dictionary = _rows_by_id.get(table_name, {})
	if not by_id.has(id):
		push_error("Catálogo: %s.json não tem id %d" % [table_name, id])
		return {}
	return by_id[id]


## As divisões do competitivo, da primeira à última (ranked-ladder/01).
func ranked_divisions() -> Array[Dictionary]:
	return _sorted(_rows("ranked_divisions"), "min_glory")


func ranked_division(id: int) -> Dictionary:
	return _rows_by_id.get("ranked_divisions", {}).get(id, {})


## Os pacotes de Pérolas da Google Play, na ordem da loja (premium-currency/04).
func pearl_packs() -> Array[Dictionary]:
	return _sorted(_rows("pearl_packs"), "sort_order")


## Os números da energia, a linha 1 de `energy_rules` (energy/01).
func energy_rules() -> Dictionary:
	return _rows_by_id.get("energy_rules", {}).get(1, {})


## As músicas das áreas, na ordem dos ids (area-music/01).
func music_tracks() -> Array[Dictionary]:
	return _rows("music_tracks")


func music_track(id: int) -> Dictionary:
	return _rows_by_id.get("music_tracks", {}).get(id, {})


## A linha da voz, ou vazia (dialogue-voices/01).
func get_voice(id: int) -> Dictionary:
	return _rows_by_id.get("voices", {}).get(id, {})


func voice_by_slug(slug: String) -> Dictionary:
	for row: Dictionary in _rows("voices"):
		if row["slug"] == slug:
			return row
	return {}


## Troca a voz de um NPC depois que o editor a salvou (dialogue-voices/03).
func set_npc_voice(npc_id: int, voice_id: int) -> void:
	var row: Dictionary = _rows_by_id.get("npcs", {}).get(npc_id, {})
	if not row.is_empty():
		row["voice_id"] = voice_id


## Troca o busto de um NPC depois que o editor o salvou (npc-busts/01).
func set_npc_bust(npc_id: int, bust: Variant) -> void:
	var row: Dictionary = _rows_by_id.get("npcs", {}).get(npc_id, {})
	if not row.is_empty():
		row["bust"] = bust


func _text_by_id(table_name: String, id: int, column: String) -> String:
	var row: Dictionary = _rows_by_id.get(table_name, {}).get(id, {})
	return row.get(column, "")


func get_rows(table_name: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row: Dictionary in _rows(table_name):
		rows.append(row.duplicate(true))
	if not rows.is_empty() and rows[0].has("id"):
		return _sorted(rows, "id")
	return rows


func _name_by_slug(table_name: String, slug: String) -> String:
	for row: Dictionary in _rows(table_name):
		if row["slug"] == slug:
			return row["name"]
	return slug


func _clear() -> void:
	_tables.clear()
	_rows_by_id.clear()
	_stat_ids.clear()
	_stat_slugs.clear()
	_elements.clear()
	_element_list.clear()
	_element_count = 0
	_efficacy.clear()
	_growth_rates.clear()
	_traits.clear()
	_temperaments.clear()
	_temperament_list.clear()
	_species.clear()
	_species_list.clear()
	_skills.clear()
	_learnsets.clear()
	_evolutions.clear()
	_species_traits.clear()
	_starters.clear()
	_items.clear()
	_ground_effects.clear()
	_item_list.clear()
	_item_categories.clear()
	_day_phases.clear()
	_weathers.clear()
	_weather_variants.clear()
	_roles.clear()
	_sub_roles.clear()
	_counter_ids.clear()


func _build() -> void:
	for table_name: String in _tables:
		var by_id: Dictionary = {}
		for row: Dictionary in _rows(table_name):
			if row.has("id"):
				by_id[row["id"]] = row
		_rows_by_id[table_name] = by_id

	for row: Dictionary in _rows("stats"):
		_stat_ids[row["slug"]] = row["id"]
		_stat_slugs[row["id"]] = row["slug"]

	_build_elements()

	for row: Dictionary in _rows("growth_rates"):
		_growth_rates[row["id"]] = GrowthRate.from_row(row)
	for row: Dictionary in _rows("traits"):
		_traits[row["id"]] = CreatureTrait.from_row(row)
	for row: Dictionary in _sorted(_rows("temperaments"), "id"):
		var temperament := Temperament.from_row(row)
		temperament.increased_stat_slug = _stat_slugs[temperament.increased_stat_id]
		temperament.decreased_stat_slug = _stat_slugs[temperament.decreased_stat_id]
		_temperaments[temperament.id] = temperament
		_temperament_list.append(temperament)

	_build_species()
	_build_skills()
	_build_learnsets()

	for row: Dictionary in _rows("evolutions"):
		var trigger_slug: String = _rows_by_id["evolution_triggers"][row["evolution_trigger_id"]]["slug"]
		_append_to(_evolutions, row["species_id"], EvolutionRule.from_row(row, trigger_slug), [] as Array[EvolutionRule])

	for row: Dictionary in _sorted(_rows("species_traits"), "slot"):
		_append_to(_species_traits, row["species_id"], row, [] as Array[Dictionary])

	for row: Dictionary in _sorted(_rows("starter_options"), "sort_order"):
		_starters.append(_species[row["species_id"]])

	for row: Dictionary in _sorted(_rows("item_categories"), "sort_order"):
		_item_categories.append(ItemCategory.from_row(row))
	for row: Dictionary in _sorted(_rows("day_phases"), "start_minute"):
		_day_phases.append(DayPhase.from_row(row))
	for row: Dictionary in _rows("weathers"):
		_weathers[row["id"]] = Weather.from_row(row)
	for row: Dictionary in _rows("roles"):
		_roles[row["id"]] = Role.from_row(row)
	for row: Dictionary in _rows("sub_roles"):
		_sub_roles[row["id"]] = SubRole.from_row(row)
	for row: Dictionary in _rows("weather_biome_variants"):
		var biome: Dictionary = _rows_by_id["biomes"].get(row["biome_id"], {})
		_weather_variants["%d:%s" % [row["weather_id"], biome.get("slug", "")]] = row["shown_weather_id"]
	for row: Dictionary in _rows("counters"):
		var counter := Counter.from_row(row)
		_counter_ids[counter.slug] = counter.id
	for row: Dictionary in _sorted(_rows("items"), "sort_order"):
		var item := Item.from_row(row)
		_items[item.id] = item
		_item_list.append(item)
	for row: Dictionary in _rows("item_stat_modifiers"):
		var holder: Item = _items.get(row["item_id"])
		if holder != null:
			holder.stat_modifiers[int(row["stat_id"])] = int(row["percent"])
	for row: Dictionary in _rows("evolutions"):
		var stone: Item = _items.get(row["item_id"]) if row["item_id"] != null else null
		if stone != null:
			stone.evolves = true


func _build_elements() -> void:
	for row: Dictionary in _sorted(_rows("elements"), "id"):
		var element := Element.from_row(row)
		_elements[element.id] = element
		_element_list.append(element)
		_element_count = maxi(_element_count, element.id)
	_efficacy.resize(_element_count * _element_count)
	_efficacy.fill(1.0)
	for row: Dictionary in _rows("element_efficacy"):
		var index: int = (row["attacker_element_id"] - 1) * _element_count + (row["defender_element_id"] - 1)
		_efficacy[index] = row["multiplier"]


func _build_species() -> void:
	for row: Dictionary in _sorted(_rows("species"), "id"):
		var species := CreatureSpecies.from_row(row)
		_species[species.id] = species
		_species_list.append(species)
	for row: Dictionary in _sorted(_rows("species_elements"), "slot"):
		var species: CreatureSpecies = _species[row["species_id"]]
		species.element_ids.append(row["element_id"])
	for row: Dictionary in _rows("species_stats"):
		var species: CreatureSpecies = _species[row["species_id"]]
		var slug: String = _stat_slugs[row["stat_id"]]
		species.base_stats.set_value(slug, row["base_value"])
		species.training_yield.set_value(slug, row["training_yield"])


func _build_skills() -> void:
	for row: Dictionary in _rows("ground_effects"):
		_ground_effects[row["id"]] = GroundEffect.from_row(row)
	for row: Dictionary in _rows("skills"):
		var skill := Skill.from_row(row)
		skill.area_shape = _rows_by_id["area_shapes"][row["area_shape_id"]]["slug"]
		_skills[skill.id] = skill
	for row: Dictionary in _sorted(_rows("skill_effects"), "sort_order"):
		var effect_slug: String = _rows_by_id["effect_types"][row["effect_type_id"]]["slug"]
		var skill: Skill = _skills[row["skill_id"]]
		skill.effects.append(SkillEffect.from_row(row, effect_slug))


func _build_learnsets() -> void:
	var file_order: Dictionary = {}  # LearnsetEntry -> posição no arquivo, para desempate
	var rows := _rows("species_skills")
	for i: int in rows.size():
		var row := rows[i]
		var method_slug: String = _rows_by_id["skill_learn_methods"][row["skill_learn_method_id"]]["slug"]
		if method_slug != "level_up" and method_slug != "evolution":
			continue
		var entry := LearnsetEntry.create(row["skill_id"], row["level"], method_slug)
		file_order[entry] = i
		_append_to(_learnsets, row["species_id"], entry, [] as Array[LearnsetEntry])
	for species_id: int in _learnsets:
		var entries: Array[LearnsetEntry] = _learnsets[species_id]
		entries.sort_custom(func(a: LearnsetEntry, b: LearnsetEntry) -> bool:
			if a.level != b.level:
				return a.level < b.level
			return file_order[a] < file_order[b])


## Troca as linhas de bloqueio de uma variante de um tipo de peça depois que o editor as
## salvou no servidor (free-objects/02, prop-depth-blocks/02), sem baixar o catálogo de novo.
func replace_prop_blocks(prop_type_id: int, variant: int, lines: Array[Dictionary]) -> void:
	var rows: Array[Dictionary] = []
	rows.assign(_rows("prop_type_blocks").filter(func(row: Dictionary) -> bool: return int(row["prop_type_id"]) != prop_type_id or int(row.get("variant", 0)) != variant))
	for position: int in lines.size():
		rows.append({"id": 0, "prop_type_id": prop_type_id, "variant": variant, "position": position, "closed": lines[position]["closed"], "points": lines[position]["points"]})
	_tables["prop_type_blocks"] = rows


func _rows(table_name: String) -> Array[Dictionary]:
	var empty: Array[Dictionary] = []
	return _tables.get(table_name, empty)


func _sorted(rows: Array[Dictionary], column: String) -> Array[Dictionary]:
	var result := rows.duplicate()
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a[column] < b[column])
	return result


func _append_to(groups: Dictionary, key: Variant, item: Variant, empty: Array) -> void:
	if not groups.has(key):
		groups[key] = empty
	groups[key].append(item)


func _lookup(index: Dictionary, id: int, label: String) -> Variant:
	if not index.has(id):
		push_error("Catálogo: %s %d não existe" % [label, id])
		return null
	return index[id]
