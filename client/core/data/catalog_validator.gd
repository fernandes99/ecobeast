class_name CatalogValidator
extends RefCounted

const TEMPERAMENT_COUNT := 25
const HIDDEN_TRAIT_SLOT := 3
const VOICES_REQUIRED: Array[String] = ["narration", "tamer", "medium"]
## A distância máxima do Empurrar e do Puxar, como no skill-draft do servidor (creature-roles/05).
const MAX_DISPLACEMENT := 3
## O raio máximo da área Em volta, como no skill-draft do servidor (creature-roles/06).
const MAX_AROUND_RANGE := 2

var _errors: Array[String] = []
var _rows: Dictionary = {}
var _lines: Dictionary = {}
var _id_index: Dictionary = {}
var _regex_cache: Dictionary = {}


static func validate(tables: Dictionary) -> Array[String]:
	var validator := CatalogValidator.new()
	return validator._run(tables)


func _run(tables: Dictionary) -> Array[String]:
	for table_name: String in CatalogSchema.TABLES:
		var rows: Array = tables.get(table_name, [])
		_check_structure(table_name, rows)
	for table_name: String in CatalogSchema.TABLES:
		_check_keys_and_unique(table_name)
		_check_foreign_keys(table_name)
	_check_species_elements()
	_check_species_stats()
	_check_temperaments()
	_check_species_traits()
	_check_species_skills()
	_check_skills()
	_check_skill_effects()
	_check_evolutions()
	_check_starter_options()
	_check_npc_tamer_texts()
	_check_day_phases()
	_check_prop_type_lights()
	_check_ground_effect_stats()
	_check_child_bodies()
	_check_npcs()
	_check_npc_appearance_parts()
	_check_voices()
	_check_music()
	_check_biome_zones()
	_check_tamer_levels()
	_check_energy_rules()
	return _errors


func _check_structure(table_name: String, rows: Array) -> void:
	var columns: Dictionary = CatalogSchema.TABLES[table_name]["columns"]
	var valid_rows: Array[Dictionary] = []
	var lines: Array[int] = []
	for i: int in rows.size():
		var line := i + 1
		if not rows[i] is Dictionary:
			_row_error(table_name, line, "a linha não é um objeto")
			continue
		var row: Dictionary = rows[i]
		var is_valid := true
		for column: String in row:
			if not columns.has(column):
				_row_error(table_name, line, "coluna desconhecida '%s'" % column)
				is_valid = false
		for column: String in columns:
			if not row.has(column):
				_row_error(table_name, line, "coluna '%s' faltando" % column)
				is_valid = false
			elif not _check_value(table_name, line, column, columns[column], row[column]):
				is_valid = false
		if is_valid:
			valid_rows.append(CatalogSchema.normalize_row(table_name, row))
			lines.append(line)
	_rows[table_name] = valid_rows
	_lines[table_name] = lines


func _check_value(table_name: String, line: int, column: String, spec: Dictionary, value: Variant) -> bool:
	if value == null:
		if spec.get("nullable", false):
			return true
		_row_error(table_name, line, "coluna '%s' não pode ser nula" % column)
		return false

	if spec.has("fk_future"):
		_row_error(table_name, line, "coluna '%s' deve ser null até a tabela %s existir"
				% [column, spec["fk_future"]])
		return false

	var type: String = spec["type"]
	if not _has_type(value, type):
		_row_error(table_name, line, "coluna '%s' deve ser %s (valor: %s)" % [column, type, JSON.stringify(value)])
		return false

	if spec.has("min") and float(value) < float(spec["min"]):
		_row_error(table_name, line, "coluna '%s' = %s abaixo do mínimo %s" % [column, _show(value, type), spec["min"]])
		return false
	if spec.has("max") and float(value) > float(spec["max"]):
		_row_error(table_name, line, "coluna '%s' = %s acima do máximo %s" % [column, _show(value, type), spec["max"]])
		return false
	if spec.has("values") and not _is_allowed(value, spec["values"]):
		_row_error(table_name, line, "coluna '%s' = %s fora dos valores permitidos %s"
				% [column, _show(value, type), JSON.stringify(spec["values"])])
		return false
	if spec.has("pattern") and not _get_regex(spec["pattern"]).search(value):
		_row_error(table_name, line, "coluna '%s' = \"%s\" fora do formato %s" % [column, value, spec["pattern"]])
		return false
	return true


func _has_type(value: Variant, type: String) -> bool:
	match type:
		"int":
			return value is int or (value is float and is_equal_approx(value, roundf(value)))
		"float":
			return value is float or value is int
		"string":
			return value is String
		"bool":
			return value is bool
		"int_array":
			if not value is Array:
				return false
			for item: Variant in value:
				if not _has_type(item, "int"):
					return false
			return true
	return false


func _is_allowed(value: Variant, allowed: Array) -> bool:
	for option: Variant in allowed:
		if value is String or option is String:
			if typeof(value) == typeof(option) and value == option:
				return true
		elif is_equal_approx(float(value), float(option)):
			return true
	return false


func _show(value: Variant, type: String) -> String:
	if type == "int":
		return str(int(value))
	return str(value)


func _get_regex(pattern: String) -> RegEx:
	if not _regex_cache.has(pattern):
		_regex_cache[pattern] = RegEx.create_from_string(pattern)
	return _regex_cache[pattern]


func _check_keys_and_unique(table_name: String) -> void:
	var schema: Dictionary = CatalogSchema.TABLES[table_name]
	var key_columns: Array = schema["key"]
	var columns: Dictionary = schema["columns"]
	var rows: Array[Dictionary] = _rows[table_name]
	var lines: Array[int] = _lines[table_name]

	var seen_keys: Dictionary = {}
	for i: int in rows.size():
		var key_values: Array = []
		for column: String in key_columns:
			key_values.append(rows[i][column])
		var key := str(key_values)
		if seen_keys.has(key):
			_row_error(table_name, lines[i], "chave %s = %s repetida (já usada na linha %d)"
					% [JSON.stringify(key_columns), key, seen_keys[key]])
		else:
			seen_keys[key] = lines[i]

	for column: String in columns:
		if not columns[column].get("unique", false):
			continue
		var seen: Dictionary = {}
		for i: int in rows.size():
			var value: Variant = rows[i][column]
			if value == null:
				continue
			if seen.has(value):
				_row_error(table_name, lines[i], "coluna '%s' = %s repetida (já usada na linha %d)"
						% [column, str(value), seen[value]])
			else:
				seen[value] = lines[i]


func _check_foreign_keys(table_name: String) -> void:
	var columns: Dictionary = CatalogSchema.TABLES[table_name]["columns"]
	var rows: Array[Dictionary] = _rows[table_name]
	var lines: Array[int] = _lines[table_name]
	for column: String in columns:
		if not columns[column].has("fk"):
			continue
		var target: String = columns[column]["fk"]
		for i: int in rows.size():
			var value: Variant = rows[i][column]
			if value != null and not _ids(target).has(value):
				_row_error(table_name, lines[i], "'%s' = %d não existe em %s.json" % [column, value, target])


func _ids(table_name: String) -> Dictionary:
	if not _id_index.has(table_name):
		var index: Dictionary = {}
		var rows: Array[Dictionary] = _rows.get(table_name, [] as Array[Dictionary])
		for i: int in rows.size():
			if rows[i].has("id"):
				index[rows[i]["id"]] = i
		_id_index[table_name] = index
	return _id_index[table_name]


func _row_by_id(table_name: String, id: Variant) -> Dictionary:
	var index: Dictionary = _ids(table_name)
	if id == null or not index.has(id):
		return {}
	var rows: Array[Dictionary] = _rows[table_name]
	return rows[index[id]]


func _slug_of(table_name: String, id: Variant) -> String:
	return String(_row_by_id(table_name, id).get("slug", ""))


func _group(table_name: String, column: String) -> Dictionary:
	var groups: Dictionary = {}
	var rows: Array[Dictionary] = _rows[table_name]
	for i: int in rows.size():
		var value: Variant = rows[i][column]
		if not groups.has(value):
			groups[value] = [] as Array[int]
		groups[value].append(i)
	return groups


func _check_species_elements() -> void:
	var by_species := _group("species_elements", "species_id")
	var element_rows: Array[Dictionary] = _rows["species_elements"]
	var element_lines: Array[int] = _lines["species_elements"]
	_for_each_species(func(species: Dictionary, line: int) -> void:
		var indexes: Array = by_species.get(species["id"], [])
		if indexes.is_empty():
			_row_error("species", line, "espécie %d sem elemento em species_elements.json" % species["id"])
			return
		var slots: Array[int] = []
		var elements: Array[int] = []
		for i: int in indexes:
			slots.append(element_rows[i]["slot"])
			elements.append(element_rows[i]["element_id"])
		if not slots.has(1):
			_row_error("species", line, "espécie %d sem elemento no slot 1" % species["id"])
		if elements.size() == 2 and elements[0] == elements[1]:
			_row_error("species_elements", element_lines[indexes[1]],
					"espécie %d com o mesmo elemento nos dois slots" % species["id"]))


func _check_species_stats() -> void:
	var stat_rows: Array[Dictionary] = _rows["species_stats"]
	var stat_lines: Array[int] = _lines["species_stats"]
	var required: Array[int] = []
	for stat: Dictionary in _rows["stats"]:
		if not stat["is_battle_only"]:
			required.append(stat["id"])

	for i: int in stat_rows.size():
		if not required.has(stat_rows[i]["stat_id"]):
			_row_error("species_stats", stat_lines[i], "stat %d é exclusivo de batalha e não tem valor base"
					% stat_rows[i]["stat_id"])

	var by_species := _group("species_stats", "species_id")
	_for_each_species(func(species: Dictionary, line: int) -> void:
		var present: Array[int] = []
		for i: int in by_species.get(species["id"], []):
			present.append(stat_rows[i]["stat_id"])
		var missing: Array[String] = []
		for stat_id: int in required:
			if not present.has(stat_id):
				missing.append(_slug_of("stats", stat_id))
		if not missing.is_empty():
			_row_error("species", line, "espécie %d sem species_stats para: %s"
					% [species["id"], ", ".join(missing)]))


func _check_temperaments() -> void:
	var rows: Array[Dictionary] = _rows["temperaments"]
	var lines: Array[int] = _lines["temperaments"]
	if rows.size() != TEMPERAMENT_COUNT:
		_table_error("temperaments", "deve ter %d linhas (tem %d)" % [TEMPERAMENT_COUNT, rows.size()])
	var seen: Dictionary = {}
	for i: int in rows.size():
		var pair := "%d,%d" % [rows[i]["increased_stat_id"], rows[i]["decreased_stat_id"]]
		if seen.has(pair):
			_row_error("temperaments", lines[i], "par de stats (%s) repetido (já usado na linha %d)" % [pair, seen[pair]])
		else:
			seen[pair] = lines[i]
		for column: String in ["increased_stat_id", "decreased_stat_id"]:
			var stat := _row_by_id("stats", rows[i][column])
			if stat.is_empty():
				continue
			if stat["slug"] == "hp" or stat["is_battle_only"]:
				_row_error("temperaments", lines[i], "'%s' não pode ser %s" % [column, stat["slug"]])


func _check_species_traits() -> void:
	var rows: Array[Dictionary] = _rows["species_traits"]
	var lines: Array[int] = _lines["species_traits"]
	for i: int in rows.size():
		var should_be_hidden: bool = rows[i]["slot"] == HIDDEN_TRAIT_SLOT
		if rows[i]["is_hidden"] != should_be_hidden:
			_row_error("species_traits", lines[i], "is_hidden deve ser %s no slot %d"
					% [should_be_hidden, rows[i]["slot"]])

	var by_species := _group("species_traits", "species_id")
	_for_each_species(func(species: Dictionary, line: int) -> void:
		var has_slot_one := false
		for i: int in by_species.get(species["id"], []):
			if rows[i]["slot"] == 1:
				has_slot_one = true
		if not has_slot_one:
			_row_error("species", line, "espécie %d sem traço no slot 1" % species["id"]))


func _check_species_skills() -> void:
	var rows: Array[Dictionary] = _rows["species_skills"]
	var lines: Array[int] = _lines["species_skills"]
	var has_level_one: Dictionary = {}
	for i: int in rows.size():
		var level: Variant = rows[i]["level"]
		match _slug_of("skill_learn_methods", rows[i]["skill_learn_method_id"]):
			"level_up":
				if level == null or level < 1:
					_row_error("species_skills", lines[i], "técnica por nível precisa de level ≥ 1")
				elif level == 1:
					has_level_one[rows[i]["species_id"]] = true
			"evolution":
				if level != 0:
					_row_error("species_skills", lines[i], "técnica ao evoluir precisa de level = 0")
			"teachable":
				if level != null:
					_row_error("species_skills", lines[i], "técnica ensinável precisa de level = null")

	_for_each_species(func(species: Dictionary, line: int) -> void:
		if not has_level_one.has(species["id"]):
			_row_error("species", line, "espécie %d sem técnica por nível no nível 1" % species["id"]))


func _check_skills() -> void:
	var rows: Array[Dictionary] = _rows["skills"]
	var lines: Array[int] = _lines["skills"]
	for i: int in rows.size():
		if rows[i]["max_hits"] < rows[i]["min_hits"]:
			_row_error("skills", lines[i], "max_hits menor que min_hits")
		if (rows[i]["ground_effect_id"] == null) != (rows[i]["ground_turns"] == null):
			_row_error("skills", lines[i], "ground_effect_id e ground_turns precisam vir juntos")
		if _slug_of("skill_targets", rows[i]["skill_target_id"]) == "ally":
			if rows[i]["power"] != 0:
				_row_error("skills", lines[i], "técnica para o time precisa de power = 0")
			var team_area := _slug_of("area_shapes", rows[i]["area_shape_id"])
			if team_area != "single" and team_area != "around":
				_row_error("skills", lines[i], "técnica para o time precisa da área single ou around")
		if _slug_of("skill_targets", rows[i]["skill_target_id"]) == "any":
			if rows[i]["power"] != 0:
				_row_error("skills", lines[i], "técnica para qualquer Ecobeast precisa de power = 0")
			if _slug_of("area_shapes", rows[i]["area_shape_id"]) != "single":
				_row_error("skills", lines[i], "técnica para qualquer Ecobeast precisa da área single")


func _check_skill_effects() -> void:
	var rows: Array[Dictionary] = _rows["skill_effects"]
	var lines: Array[int] = _lines["skill_effects"]
	var seen_order: Dictionary = {}
	var teleporters: Dictionary = {}
	var dashers: Dictionary = {}
	var revivers: Dictionary = {}
	var cleansers: Dictionary = {}
	var shields: Dictionary = {}
	var extra_vezes: Dictionary = {}
	var linked: Dictionary = {}
	var movers: Dictionary = {}
	var effect_counts: Dictionary = {}
	for i: int in rows.size():
		var row := rows[i]
		var order_key := "%d,%d" % [row["skill_id"], row["sort_order"]]
		if seen_order.has(order_key):
			_row_error("skill_effects", lines[i], "sort_order %d repetido na técnica %d (já usado na linha %d)"
					% [row["sort_order"], row["skill_id"], seen_order[order_key]])
		else:
			seen_order[order_key] = lines[i]

		if row["stages"] != null and row["stages"] == 0:
			_row_error("skill_effects", lines[i], "stages não pode ser 0")

		effect_counts[row["skill_id"]] = effect_counts.get(row["skill_id"], 0) + 1
		var effect_slug := _slug_of("effect_types", row["effect_type_id"])
		if effect_slug.is_empty():
			continue
		if effect_slug == "revive":
			revivers[row["skill_id"]] = true
		if effect_slug == "cleanse":
			cleansers[row["skill_id"]] = true
		if effect_slug == "shield":
			shields[row["skill_id"]] = int(shields.get(row["skill_id"], 0)) + 1
		if effect_slug == "extra_vez":
			extra_vezes[row["skill_id"]] = int(extra_vezes.get(row["skill_id"], 0)) + 1
		if effect_slug == "apply_status" and row["status_condition_id"] != null:
			var status := _slug_of("status_conditions", row["status_condition_id"])
			if status == "provoked" or status == "guarded":
				linked[row["skill_id"]] = status
		if effect_slug == "push" or effect_slug == "pull":
			var kinds: Array = movers.get(row["skill_id"], [])
			kinds.append(effect_slug)
			movers[row["skill_id"]] = kinds
			if row["value"] != null and (row["value"] < 1 or row["value"] > MAX_DISPLACEMENT):
				_row_error("skill_effects", lines[i], "efeito '%s' precisa de 'value' de 1 a %d" % [effect_slug, MAX_DISPLACEMENT])
		if effect_slug == "teleport":
			teleporters[row["skill_id"]] = true
		if effect_slug == "dash":
			dashers[row["skill_id"]] = true
		if not CatalogSchema.EFFECT_PARAMS.has(effect_slug):
			_row_error("skill_effects", lines[i], "tipo de efeito '%s' sem regra em CatalogSchema.EFFECT_PARAMS" % effect_slug)
			continue
		var params: Dictionary = CatalogSchema.EFFECT_PARAMS[effect_slug]
		for column: String in CatalogSchema.EFFECT_PARAM_COLUMNS:
			var required: bool = params["required"].has(column)
			var optional: bool = params["optional"].has(column)
			if required and row[column] == null:
				_row_error("skill_effects", lines[i], "efeito '%s' precisa de '%s'" % [effect_slug, column])
			elif not required and not optional and row[column] != null:
				_row_error("skill_effects", lines[i], "efeito '%s' não usa '%s' (deve ser null)" % [effect_slug, column])

	# O efeito Teleportar e o alvo "any" só andam juntos (veilmoth-line/03).
	var skills: Array[Dictionary] = _rows["skills"]
	for i: int in skills.size():
		var anyone := _slug_of("skill_targets", skills[i]["skill_target_id"]) == "any"
		if anyone != teleporters.has(skills[i]["id"]):
			_row_error("skills", _lines["skills"][i], "o alvo 'any' e o efeito 'teleport' precisam vir juntos")
		# O Avançar só numa Técnica no Inimigo, em linha reta (starter-skills/07).
		var straight := _slug_of("skill_targets", skills[i]["skill_target_id"]) == "enemy" \
				and _slug_of("area_shapes", skills[i]["area_shape_id"]) == "line"
		if dashers.has(skills[i]["id"]) and not straight:
			_row_error("skills", _lines["skills"][i], "o efeito 'dash' precisa do alvo 'enemy' e da área line")
		# O Reviver vai sozinho no Meu time, sem marca; o Limpar estados, só no próprio time (creature-roles/03).
		var target := _slug_of("skill_targets", skills[i]["skill_target_id"])
		if revivers.has(skills[i]["id"]) and (target != "ally" \
				or effect_counts[skills[i]["id"]] != 1 or skills[i]["ground_effect_id"] != null):
			_row_error("skills", _lines["skills"][i], "o efeito 'revive' vai sozinho, com o alvo 'ally' e sem marca no chão")
		if cleansers.has(skills[i]["id"]) and target != "ally" and target != "self":
			_row_error("skills", _lines["skills"][i], "o efeito 'cleanse' precisa do alvo 'ally' ou 'self'")
		# O Escudo: uma vez, no alvo Meu time ou Si mesmo (creature-roles/07).
		if shields.has(skills[i]["id"]):
			if int(shields[skills[i]["id"]]) > 1:
				_row_error("skills", _lines["skills"][i], "o efeito 'shield' vai uma vez só na técnica")
			if target != "ally" and target != "self":
				_row_error("skills", _lines["skills"][i], "o efeito 'shield' precisa do alvo 'ally' ou 'self'")
		# A Vez a mais: uma vez, no alvo Meu time e na área Um alvo (creature-roles/08).
		if extra_vezes.has(skills[i]["id"]):
			if int(extra_vezes[skills[i]["id"]]) > 1 or target != "ally" \
					or _slug_of("area_shapes", skills[i]["area_shape_id"]) != "single":
				_row_error("skills", _lines["skills"][i], "o efeito 'extra_vez' vai uma vez só, com o alvo 'ally' e a área 'single'")
		# O Provocado só no Inimigo e o Guardado só no Meu time (creature-roles/04).
		var linked_status: String = linked.get(skills[i]["id"], "")
		if linked_status == "provoked" and target != "enemy":
			_row_error("skills", _lines["skills"][i], "o estado 'provoked' precisa do alvo 'enemy'")
		if linked_status == "guarded" and target != "ally":
			_row_error("skills", _lines["skills"][i], "o estado 'guarded' precisa do alvo 'ally'")
		# A área Em volta: no Inimigo ou no Meu time, de raio 1 a 2, sem o Reviver nem o Guardado (creature-roles/06).
		if _slug_of("area_shapes", skills[i]["area_shape_id"]) == "around":
			if (target != "enemy" and target != "ally") or skills[i]["range"] < 1 or skills[i]["range"] > MAX_AROUND_RANGE:
				_row_error("skills", _lines["skills"][i], "a área 'around' precisa do alvo 'enemy' ou 'ally' e do alcance de 1 a %d" % MAX_AROUND_RANGE)
			if revivers.has(skills[i]["id"]) or linked_status == "guarded":
				_row_error("skills", _lines["skills"][i], "a área 'around' não vai com o efeito 'revive' nem com o estado 'guarded'")
		# O Empurrar e o Puxar: um só, num golpe de um alvo no Inimigo (creature-roles/05).
		var kinds: Array = movers.get(skills[i]["id"], [])
		if kinds.size() > 1:
			_row_error("skills", _lines["skills"][i], "uma Técnica leva um efeito 'push' ou 'pull' só")
		elif kinds.size() == 1 and (target != "enemy" \
				or _slug_of("area_shapes", skills[i]["area_shape_id"]) != "single" \
				or skills[i]["min_hits"] != 1 or skills[i]["max_hits"] != 1):
			_row_error("skills", _lines["skills"][i], "o efeito '%s' precisa do alvo 'enemy', da área single e de um golpe só" % kinds[0])


func _check_evolutions() -> void:
	var rows: Array[Dictionary] = _rows["evolutions"]
	var lines: Array[int] = _lines["evolutions"]
	for i: int in rows.size():
		var row := rows[i]
		if row["species_id"] == row["evolved_species_id"]:
			_row_error("evolutions", lines[i], "espécie não pode evoluir para ela mesma")
		if _slug_of("evolution_triggers", row["evolution_trigger_id"]) == "level" and row["min_level"] == null:
			_row_error("evolutions", lines[i], "gatilho 'level' precisa de min_level")
		if _slug_of("evolution_triggers", row["evolution_trigger_id"]) == "time_of_day" and row["time_of_day"] == null:
			_row_error("evolutions", lines[i], "gatilho 'time_of_day' precisa de time_of_day")
		var evolved := _row_by_id("species", row["evolved_species_id"])
		if not evolved.is_empty() and evolved["evolves_from_species_id"] != row["species_id"]:
			_row_error("evolutions", lines[i], "espécie %d deveria ter evolves_from_species_id = %d"
					% [row["evolved_species_id"], row["species_id"]])


func _check_starter_options() -> void:
	var rows: Array[Dictionary] = _rows["starter_options"]
	if rows.is_empty():
		_table_error("starter_options", "deve ter pelo menos 1 linha")


func _check_npc_tamer_texts() -> void:
	for table_name: String in ["npc_tamer_names", "npc_tamer_greetings"]:
		var rows: Array[Dictionary] = _rows[table_name]
		if rows.is_empty():
			_table_error(table_name, "deve ter pelo menos 1 linha")


func _check_day_phases() -> void:
	if _rows["day_phases"].is_empty():
		_table_error("day_phases", "deve ter pelo menos 1 linha")


func _check_prop_type_lights() -> void:
	var rows: Array[Dictionary] = _rows["prop_type_lights"]
	var lines: Array[int] = _lines["prop_type_lights"]
	for i: int in rows.size():
		var prop_type := _row_by_id("prop_types", rows[i]["prop_type_id"])
		if not prop_type.is_empty() and int(rows[i]["variant"]) > int(prop_type["variants"]):
			_row_error("prop_type_lights", lines[i], "variant %d acima das %d variantes do tipo" % [rows[i]["variant"], prop_type["variants"]])


func _check_ground_effect_stats() -> void:
	var rows: Array[Dictionary] = _rows["ground_effect_stats"]
	var lines: Array[int] = _lines["ground_effect_stats"]
	for i: int in rows.size():
		if rows[i]["stages"] == 0:
			_row_error("ground_effect_stats", lines[i], "stages não pode ser 0")
	# O Obstáculo (creature-roles/09): ninguém termina a vez numa marca que bloqueia.
	var with_stats: Dictionary = {}
	for row: Dictionary in rows:
		with_stats[row["ground_effect_id"]] = true
	var effects: Array[Dictionary] = _rows["ground_effects"]
	for i: int in effects.size():
		var effect := effects[i]
		if effect.get("blocks", false) == true and (effect["damage_percent"] != null \
				or effect["heal_percent"] != null or effect["status_condition_id"] != null \
				or with_stats.has(effect["id"])):
			_row_error("ground_effects", _lines["ground_effects"][i], "a marca que bloqueia não tem dano, cura, estado nem atributos")


## Um NPC é o desenho de um Ecobeast ou uma pessoa, com corpo e pele (liora-intro/02).
func _check_npcs() -> void:
	var rows: Array[Dictionary] = _rows["npcs"]
	var lines: Array[int] = _lines["npcs"]
	for i: int in rows.size():
		var npc := rows[i]
		var person: bool = npc["body_type_id"] != null
		if (npc["sprite"] == null) != person:
			_row_error("npcs", lines[i], "precisa de sprite ou de body_type_id, nunca os dois")
		elif (npc["skin_palette_id"] != null) != person:
			_row_error("npcs", lines[i], "skin_palette_id vai junto com body_type_id")
		elif person and str(_row_by_id("palettes", npc["skin_palette_id"]).get("kind", "")) != "skin":
			_row_error("npcs", lines[i], "skin_palette_id não é uma paleta de pele")


## O corpo de criança veste as peças de um corpo de adulto (village-crowd/02).
func _check_child_bodies() -> void:
	var rows: Array[Dictionary] = _rows["body_types"]
	var lines: Array[int] = _lines["body_types"]
	for i: int in rows.size():
		var adult: Variant = rows[i]["adult_body_type_id"]
		if adult != null and _row_by_id("body_types", adult).get("adult_body_type_id") != null:
			_row_error("body_types", lines[i], "adult_body_type_id precisa ser um corpo de adulto")


## As peças de um NPC pessoa seguem as regras das do Domador.
func _check_npc_appearance_parts() -> void:
	var rows: Array[Dictionary] = _rows["npc_appearance_parts"]
	var lines: Array[int] = _lines["npc_appearance_parts"]
	var worn: Dictionary[int, Array] = {}
	for i: int in rows.size():
		var row := rows[i]
		var npc := _row_by_id("npcs", row["npc_id"])
		var part := _row_by_id("appearance_parts", row["appearance_part_id"])
		var slot := _row_by_id("appearance_slots", row["appearance_slot_id"])
		if npc.is_empty() or part.is_empty() or slot.is_empty():
			continue
		if npc["body_type_id"] == null:
			_row_error("npc_appearance_parts", lines[i], "o NPC %d é um Ecobeast" % row["npc_id"])
			continue
		if part["appearance_slot_id"] != row["appearance_slot_id"]:
			_row_error("npc_appearance_parts", lines[i], "a peça %d não é do lugar %d" % [row["appearance_part_id"], row["appearance_slot_id"]])
		var adult: Variant = _row_by_id("body_types", npc["body_type_id"]).get("adult_body_type_id")
		if part["body_type_id"] != null and part["body_type_id"] != npc["body_type_id"] and part["body_type_id"] != adult:
			_row_error("npc_appearance_parts", lines[i], "a peça %d não serve no corpo do NPC" % row["appearance_part_id"])
		var kind: Variant = slot["palette_kind"]
		if kind == null and row["palette_id"] != null:
			_row_error("npc_appearance_parts", lines[i], "o lugar %d não aceita cor" % row["appearance_slot_id"])
		elif kind != null and (row["palette_id"] == null or _row_by_id("palettes", row["palette_id"]).get("kind", "") != kind):
			_row_error("npc_appearance_parts", lines[i], "precisa de uma paleta %s" % kind)
		var slots: Array = worn.get(int(row["npc_id"]), [])
		slots.append(int(row["appearance_slot_id"]))
		worn[int(row["npc_id"])] = slots
	for npc: Dictionary in _rows["npcs"]:
		if npc["body_type_id"] == null:
			continue
		for slot: Dictionary in _rows["appearance_slots"]:
			if slot["required"] and not worn.get(int(npc["id"]), []).has(int(slot["id"])):
				_table_error("npc_appearance_parts", "o NPC %d está sem %s" % [npc["id"], slot["name"]])


func _for_each_species(callback: Callable) -> void:
	var rows: Array[Dictionary] = _rows["species"]
	var lines: Array[int] = _lines["species"]
	for i: int in rows.size():
		callback.call(rows[i], lines[i])


func _row_error(table_name: String, line: int, message: String) -> void:
	_errors.append("%s.json linha %d: %s" % [table_name, line, message])


func _table_error(table_name: String, message: String) -> void:
	_errors.append("%s.json: %s" % [table_name, message])


## As falas sem NPC usam estas vozes pelo slug (dialogue-voices/01).
func _check_voices() -> void:
	for slug: String in VOICES_REQUIRED:
		if not _rows["voices"].any(func(row: Dictionary) -> bool: return row["slug"] == slug):
			_table_error("voices", "falta a voz '%s'" % slug)


## O hexágono sem lista toca a música de Explorar (area-music/01).
func _check_music() -> void:
	if not _rows["music_tracks"].any(func(row: Dictionary) -> bool: return row["slug"] == "explore"):
		_table_error("music_tracks", "falta a música 'explore'")


## A Comum de cada bioma é a zona com o slug dele (biome-zones/01).
func _check_biome_zones() -> void:
	var lines: Array[int] = _lines["biomes"]
	var rows: Array[Dictionary] = _rows["biomes"]
	for i: int in rows.size():
		var biome: Dictionary = rows[i]
		var common: bool = _rows["biome_zones"].any(func(zone: Dictionary) -> bool:
			return zone["slug"] == biome["slug"] and zone["biome_id"] == biome["id"])
		if not common:
			_row_error("biomes", lines[i], "bioma '%s' sem a zona Comum em biome_zones.json" % biome["slug"])


func _check_energy_rules() -> void:
	var rows: Array = _rows["energy_rules"]
	if rows.size() != 1:
		_table_error("energy_rules", "deve ter uma linha só, a de id 1")
		return
	if int(rows[0]["energy_cap"]) < int(rows[0]["max_energy"]):
		_table_error("energy_rules", "energy_cap deve ser pelo menos max_energy")


func _check_tamer_levels() -> void:
	var rows: Array[Dictionary] = _rows["tamer_levels"].duplicate()
	if rows.is_empty():
		_table_error("tamer_levels", "deve ter pelo menos o nível 1")
		return
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["level"]) < int(b["level"]))
	if int(rows[0]["level"]) != 1 or int(rows[0]["xp_total"]) != 0:
		_table_error("tamer_levels", "deve começar no nível 1 com xp_total 0")
	for index: int in rows.size():
		var row: Dictionary = rows[index]
		if (row["reward_item_id"] == null) != (row["reward_item_quantity"] == null):
			_table_error("tamer_levels", "nível %d: reward_item_id e reward_item_quantity vêm juntos" % int(row["level"]))
		if index == 0:
			continue
		var previous: Dictionary = rows[index - 1]
		if int(row["level"]) != int(previous["level"]) + 1:
			_table_error("tamer_levels", "falta o nível %d" % (int(previous["level"]) + 1))
		if int(row["xp_total"]) <= int(previous["xp_total"]):
			_table_error("tamer_levels", "nível %d: xp_total deve ser maior que o do nível anterior" % int(row["level"]))
