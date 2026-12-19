class_name CatalogSchema
extends RefCounted
## Espelho em código das tabelas do catálogo (.specs/game-data/architecture.md).
## Quando uma tabela muda, os dois mudam no mesmo commit.
##
## Cada coluna tem "type" ("int", "float", "string", "bool") e, quando se aplica:
## "nullable", "unique", "fk" (tabela referenciada pelo id), "fk_future" (tabela
## que ainda não existe; o valor precisa ser null), "min", "max", "values"
## (valores permitidos) e "pattern" (expressão regular para strings).

const ID := {"type": "int", "min": 1}
const SLUG := {"type": "string", "unique": true, "pattern": "^[a-z0-9_]+$"}
const TEXT := {"type": "string"}
const PALETTE_KINDS: Array[String] = ["skin", "hair", "cloth"]
const PALETTE_COLOR := {"type": "string", "pattern": "^#[0-9a-f]{6}$"}

## Colunas de skill_effects que cada tipo de efeito usa. "required" precisa estar
## preenchida; "optional" pode estar; as demais colunas de parâmetro ficam null.
const EFFECT_PARAM_COLUMNS: Array[String] = SkillEffect.PARAM_COLUMNS
const EFFECT_PARAMS := {
	"apply_status": {"required": ["status_condition_id"], "optional": []},
	"modify_stat": {"required": ["skill_target_id", "stat_id", "stages"], "optional": []},
	"heal": {"required": ["percent"], "optional": []},
	"drain": {"required": ["percent"], "optional": []},
	"recoil": {"required": ["percent"], "optional": []},
	"flinch": {"required": [], "optional": []},
	"multi_turn": {"required": [], "optional": []},
	"fixed_damage": {"required": [], "optional": ["value"]},
	"set_weather": {"required": ["weather_id", "min_turns"], "optional": []},
	"protect": {"required": [], "optional": []},
	"switch": {"required": [], "optional": []},
	"teleport": {"required": [], "optional": ["skill_target_id"]},
	"dash": {"required": [], "optional": ["skill_target_id"]},
	"revive": {"required": ["percent"], "optional": []},
	"cleanse": {"required": [], "optional": []},
	"push": {"required": ["value", "percent"], "optional": []},
	"pull": {"required": ["value", "percent"], "optional": []},
	"shield": {"required": ["percent"], "optional": []},
	"extra_vez": {"required": [], "optional": []},
}

## As formas de área que o jogo sabe desenhar (board-battle/01). Uma forma nova
## no banco precisa de código no jogo antes.
const AREA_SHAPES: Array[String] = ["single", "line", "triangle", "around"]
## O que uma ação faz e os tipos de chão que o jogo sabe desenhar (island-villages/01).
const ACTION_KINDS: Array[String] = ["open_screen"]
const GROUND_KINDS: Array[String] = ["trail", "floor"]
const COUNTER_SUBJECTS: Array[String] = ["none", "element", "day_phase", "biome"]

const TABLES := {
	"elements": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"color_hex": {"type": "string", "pattern": "^#[0-9A-Fa-f]{6}$"},
			"is_rare": {"type": "bool"},
		},
	},
	"element_efficacy": {
		"key": ["attacker_element_id", "defender_element_id"],
		"columns": {
			"attacker_element_id": {"type": "int", "fk": "elements"},
			"defender_element_id": {"type": "int", "fk": "elements"},
			"multiplier": {"type": "float", "values": [0.0, 0.5, 2.0]},
		},
	},
	"stats": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"short_name": TEXT,
			"is_battle_only": {"type": "bool"},
		},
	},
	"growth_rates": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"xp_multiplier": {"type": "float", "min": 0.1, "max": 10.0},
		},
	},
	"rarities": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"sort_order": {"type": "int", "unique": true},
			"max_herd": {"type": "int", "min": 1},
		},
	},
	"roles": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"sort_order": {"type": "int", "unique": true},
		},
	},
	"sub_roles": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"role_id": {"type": "int", "fk": "roles"},
			"sort_order": {"type": "int", "unique": true},
		},
	},
	"biomes": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "description": TEXT},
	},
	"biome_zones": {
		"key": ["id"],
		"columns": {
			"id": ID, "slug": SLUG, "biome_id": {"type": "int", "fk": "biomes"}, "name": TEXT,
			"share": {"type": "int", "min": 0, "max": 100}, "sort_order": {"type": "int"},
		},
	},
	"day_phases": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "start_minute": {"type": "int", "unique": true, "min": 0, "max": 1439}},
	},
	"weathers": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"element_id": {"type": "int", "nullable": true, "fk": "elements"},
			"bonus_percent": {"type": "int", "min": 0, "max": 100},
			"night_weather_id": {"type": "int", "nullable": true, "fk": "weathers"},
			"min_seconds": {"type": "int", "min": 120},
			"max_seconds": {"type": "int", "min": 120},
		},
	},
	"weather_transitions": {
		"key": ["from_weather_id", "to_weather_id"],
		"columns": {
			"from_weather_id": {"type": "int", "fk": "weathers"},
			"to_weather_id": {"type": "int", "fk": "weathers"},
			"weight": {"type": "int", "min": 1},
		},
	},
	"weather_biome_variants": {
		"key": ["weather_id", "biome_id"],
		"columns": {
			"weather_id": {"type": "int", "fk": "weathers"},
			"biome_id": {"type": "int", "fk": "biomes"},
			"shown_weather_id": {"type": "int", "fk": "weathers"},
		},
	},
	"counters": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "subject": {"type": "string", "values": COUNTER_SUBJECTS}},
	},
	"temperaments": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"increased_stat_id": {"type": "int", "fk": "stats"},
			"decreased_stat_id": {"type": "int", "fk": "stats"},
		},
	},
	"skill_categories": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"skill_targets": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"area_shapes": {
		"key": ["id"],
		"columns": {"id": ID, "slug": {"type": "string", "unique": true, "values": AREA_SHAPES}, "name": TEXT},
	},
	"skill_learn_methods": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"status_conditions": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"is_volatile": {"type": "bool"},
			"description": TEXT,
		},
	},
	"ground_effects": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"damage_percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"heal_percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"status_condition_id": {"type": "int", "nullable": true, "fk": "status_conditions"},
			"color_hex": {"type": "string", "pattern": "^#[0-9A-Fa-f]{6}$"},
			"blocks": {"type": "bool"},
		},
	},
	"ground_effect_stats": {
		"key": ["ground_effect_id", "stat_id"],
		"columns": {
			"ground_effect_id": {"type": "int", "fk": "ground_effects"},
			"stat_id": {"type": "int", "fk": "stats"},
			"stages": {"type": "int", "min": -6, "max": 6},
		},
	},
	"status_condition_immunities": {
		"key": ["status_condition_id", "element_id"],
		"columns": {
			"status_condition_id": {"type": "int", "fk": "status_conditions"},
			"element_id": {"type": "int", "fk": "elements"},
		},
	},
	"effect_types": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"evolution_triggers": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"npc_tamer_names": {
		"key": ["id"],
		"columns": {"id": ID, "name": TEXT},
	},
	"npc_tamer_greetings": {
		"key": ["id"],
		"columns": {"id": ID, "text": TEXT},
	},
	"action_types": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"color_hex": {"type": "string", "pattern": "^#[0-9A-Fa-f]{6}$"},
			"kind": {"type": "string", "values": ACTION_KINDS},
		},
	},
	"ground_types": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "kind": {"type": "string", "values": GROUND_KINDS}, "hardness": {"type": "int", "min": 1, "max": 3}},
	},
	"music_tracks": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"voices": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"chars_per_second": {"type": "int", "min": 20, "max": 90},
			"letters_per_blip": {"type": "int", "min": 1, "max": 4},
			"pitch_variation": {"type": "int", "min": 0, "max": 25},
		},
	},
	"npcs": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"description": TEXT,
			"sprite": {"type": "string", "nullable": true, "pattern": "^[a-z0-9_]+$"},
			"body_type_id": {"type": "int", "nullable": true, "fk": "body_types"},
			"skin_palette_id": {"type": "int", "nullable": true, "fk": "palettes"},
			"voice_id": {"type": "int", "fk": "voices"},
			"default_dialogue": TEXT,
			"bust": {"type": "string", "nullable": true, "pattern": "^[a-z0-9_]+$"},
		},
	},
	"npc_appearance_parts": {
		"key": ["npc_id", "appearance_slot_id"],
		"columns": {
			"npc_id": {"type": "int", "fk": "npcs"},
			"appearance_slot_id": {"type": "int", "fk": "appearance_slots"},
			"appearance_part_id": {"type": "int", "fk": "appearance_parts"},
			"palette_id": {"type": "int", "nullable": true, "fk": "palettes"},
		},
	},
	"prop_categories": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"prop_types": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"variants": {"type": "int", "min": 1},
			"prop_category_id": {"type": "int", "fk": "prop_categories"},
		},
	},
	"prop_type_blocks": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"prop_type_id": {"type": "int", "fk": "prop_types"},
			"variant": {"type": "int", "min": 0, "max": 99},
			"position": {"type": "int", "min": 0},
			"closed": {"type": "bool"},
			"points": {"type": "int_array"},
		},
	},
	"prop_type_lights": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"prop_type_id": {"type": "int", "fk": "prop_types"},
			"variant": {"type": "int", "min": 0, "max": 99},
			"position": {"type": "int", "min": 0},
			"x": {"type": "int"},
			"y": {"type": "int"},
			"radius": {"type": "int", "min": 2, "max": 96},
			"color": {"type": "string", "pattern": "^[0-9a-f]{6}$"},
		},
	},
	"wall_types": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "visible": {"type": "bool"}},
	},
	"bridge_types": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT},
	},
	"body_types": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"adult_body_type_id": {"type": "int", "nullable": true, "fk": "body_types"},
		},
	},
	"appearance_slots": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"layer": {"type": "int", "unique": true, "min": 1},
			"palette_kind": {"type": "string", "nullable": true, "values": PALETTE_KINDS},
			"required": {"type": "bool"},
		},
	},
	"palettes": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"kind": {"type": "string", "values": PALETTE_KINDS},
			"color1_hex": PALETTE_COLOR,
			"color2_hex": PALETTE_COLOR,
			"color3_hex": PALETTE_COLOR,
			"color4_hex": PALETTE_COLOR,
		},
	},
	"appearance_parts": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"appearance_slot_id": {"type": "int", "fk": "appearance_slots"},
			"body_type_id": {"type": "int", "nullable": true, "fk": "body_types"},
			"hair_cut": {"type": "string", "values": ["none", "top", "all"]},
		},
	},
	"species": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"description": TEXT,
			"growth_rate_id": {"type": "int", "fk": "growth_rates"},
			"rarity_id": {"type": "int", "fk": "rarities"},
			"base_xp_yield": {"type": "int", "min": 1},
			"capture_rate": {"type": "int", "min": 0, "max": 100},
			"gender_ratio": {"type": "float", "min": -1.0, "max": 1.0},
			"height_m": {"type": "float", "min": 0.0},
			"weight_kg": {"type": "float", "min": 0.0},
			"evolves_from_species_id": {"type": "int", "nullable": true, "fk": "species"},
			"sub_role_id": {"type": "int", "fk": "sub_roles"},
			"hostile": {"type": "bool"},
			"herd_min": {"type": "int", "min": 1},
			"herd_max": {"type": "int", "min": 1},
		},
	},
	"species_elements": {
		"key": ["species_id", "slot"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"slot": {"type": "int", "values": [1, 2]},
			"element_id": {"type": "int", "fk": "elements"},
		},
	},
	"species_stats": {
		"key": ["species_id", "stat_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"stat_id": {"type": "int", "fk": "stats"},
			"base_value": {"type": "int", "min": 1, "max": 255},
			"training_yield": {"type": "int", "min": 0, "max": 3},
		},
	},
	"traits": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "description": TEXT},
	},
	"species_traits": {
		"key": ["species_id", "slot"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"trait_id": {"type": "int", "fk": "traits"},
			"slot": {"type": "int", "values": [1, 2, 3]},
			"is_hidden": {"type": "bool"},
		},
	},
	"species_biomes": {
		"key": ["species_id", "biome_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"biome_id": {"type": "int", "fk": "biomes"},
			"rate": {"type": "int", "min": 0, "max": 100},
		},
	},
	"species_biome_zones": {
		"key": ["species_id", "biome_zone_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"biome_zone_id": {"type": "int", "fk": "biome_zones"},
			"rate_percent": {"type": "int", "min": 0, "max": 1000},
		},
	},
	"species_day_phases": {
		"key": ["species_id", "day_phase_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"day_phase_id": {"type": "int", "fk": "day_phases"},
		},
	},
	"skills": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"description": TEXT,
			"element_id": {"type": "int", "fk": "elements"},
			"skill_category_id": {"type": "int", "fk": "skill_categories"},
			"power": {"type": "int", "min": 0, "max": 250},
			"accuracy": {"type": "int", "min": 0, "max": 100},
			"max_pp": {"type": "int", "min": 5, "max": 40},
			"priority": {"type": "int", "min": -7, "max": 5},
			"crit_stage": {"type": "int", "min": 0, "max": 3},
			"skill_target_id": {"type": "int", "fk": "skill_targets"},
			"makes_contact": {"type": "bool"},
			"min_hits": {"type": "int", "min": 1, "max": 10},
			"max_hits": {"type": "int", "min": 1, "max": 10},
			"area_shape_id": {"type": "int", "fk": "area_shapes"},
			"range": {"type": "int", "min": 1, "max": 6},
			"pierces": {"type": "bool"},
			"ground_effect_id": {"type": "int", "nullable": true, "fk": "ground_effects"},
			"ground_turns": {"type": "int", "nullable": true, "min": 1, "max": 20},
			"cooldown": {"type": "int", "min": 0, "max": 5},
		},
	},
	"skill_effects": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"skill_id": {"type": "int", "fk": "skills"},
			"effect_type_id": {"type": "int", "fk": "effect_types"},
			"sort_order": {"type": "int", "min": 1},
			"chance": {"type": "int", "min": 1, "max": 100},
			"skill_target_id": {"type": "int", "nullable": true, "fk": "skill_targets"},
			"status_condition_id": {"type": "int", "nullable": true, "fk": "status_conditions"},
			"stat_id": {"type": "int", "nullable": true, "fk": "stats"},
			"stages": {"type": "int", "nullable": true, "min": -6, "max": 6},
			"percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"value": {"type": "int", "nullable": true, "min": 1},
			"weather_id": {"type": "int", "nullable": true, "fk": "weathers"},
			"min_turns": {"type": "int", "nullable": true, "min": 1},
		},
	},
	"species_skills": {
		"key": ["species_id", "skill_id", "skill_learn_method_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"skill_id": {"type": "int", "fk": "skills"},
			"skill_learn_method_id": {"type": "int", "fk": "skill_learn_methods"},
			"level": {"type": "int", "nullable": true, "min": 0, "max": 100},
		},
	},
	"evolutions": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"species_id": {"type": "int", "fk": "species"},
			"evolved_species_id": {"type": "int", "fk": "species"},
			"evolution_trigger_id": {"type": "int", "fk": "evolution_triggers"},
			"min_level": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"item_id": {"type": "int", "nullable": true, "fk": "items"},
			"min_bond": {"type": "int", "nullable": true, "min": 0, "max": 255},
			"time_of_day": {"type": "string", "nullable": true, "values": ["day", "night"]},
			"zone_id": {"type": "int", "nullable": true, "fk_future": "zones"},
		},
	},
	"item_categories": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"sort_order": {"type": "int", "unique": true},
		},
	},
	"items": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"description": TEXT,
			"item_category_id": {"type": "int", "fk": "item_categories"},
			"price": {"type": "int", "nullable": true, "min": 1},
			"pearl_price": {"type": "int", "nullable": true, "min": 1},
			"sort_order": {"type": "int", "unique": true},
			"capture_bonus": {"type": "float", "nullable": true, "min": 0.01},
			"capture_boost": {"type": "float", "nullable": true, "min": 0.01},
			"xp_boost": {"type": "float", "nullable": true, "min": 0.01},
			"end_turn_heal": {"type": "int", "nullable": true, "min": 1},
			"bond_boost": {"type": "int", "nullable": true, "min": 1},
			"heal_amount": {"type": "int", "nullable": true, "min": 1},
			"cures_status": {"type": "bool"},
			"required_badges": {"type": "int", "nullable": true, "min": 1},
			"heal_percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"revive_percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"restores_pp": {"type": "bool"},
			"battle_stat_id": {"type": "int", "nullable": true, "fk": "stats"},
			"battle_stat_percent": {"type": "int", "nullable": true, "min": 1, "max": 100},
			"battle_stat_max": {"type": "int", "nullable": true, "min": 1, "max": 10},
			"sure_flee": {"type": "bool"},
			"calm_turns": {"type": "int", "nullable": true, "min": 1, "max": 5},
			"status_chance_factor": {"type": "float", "nullable": true, "min": 0.01, "max": 1.0},
			"endure_once": {"type": "bool"},
			"moves_first": {"type": "bool"},
			"immovable": {"type": "bool"},
			"xp_amount": {"type": "int", "nullable": true, "min": 1},
			"training_points": {"type": "int", "nullable": true, "min": 1, "max": 252},
			"rerolls_temperament": {"type": "bool"},
			"relearns_skill": {"type": "bool"},
			"teaches_skill_id": {"type": "int", "nullable": true, "fk": "skills"},
			"tamer_effect_id": {"type": "int", "nullable": true, "fk": "tamer_effects"},
			"effect_minutes": {"type": "int", "nullable": true, "min": 1, "max": 600},
			"effect_value": {"type": "float", "nullable": true, "min": 0.01},
		},
	},
	"tamer_effects": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"description": TEXT,
		},
	},
	"item_stat_modifiers": {
		"key": ["item_id", "stat_id"],
		"columns": {
			"item_id": {"type": "int", "fk": "items"},
			"stat_id": {"type": "int", "fk": "stats"},
			"percent": {"type": "int", "min": -50, "max": 50},
		},
	},
	"tamer_levels": {
		"key": ["level"],
		"columns": {
			"level": {"type": "int", "min": 1},
			"xp_total": {"type": "int", "min": 0},
			"reward_coins": {"type": "int", "min": 0},
			"reward_item_id": {"type": "int", "nullable": true, "fk": "items"},
			"reward_item_quantity": {"type": "int", "nullable": true, "min": 1},
		},
	},
	"tamer_xp_sources": {
		"key": ["id"],
		"columns": {"id": ID, "slug": SLUG, "name": TEXT, "amount": {"type": "int", "min": 0}},
	},
	"pearl_packs": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"product_id": {"type": "string", "unique": true, "pattern": "^[a-z0-9][a-z0-9_.]*$"},
			"pearls": {"type": "int", "min": 1},
			"bonus_pearls": {"type": "int", "min": 0},
			"sort_order": {"type": "int"},
		},
	},
	"ranked_divisions": {
		"key": ["id"],
		"columns": {
			"id": ID,
			"slug": SLUG,
			"name": TEXT,
			"min_glory": {"type": "int", "unique": true, "min": 0},
			"step_glory": {"type": "int", "min": 1},
			"loss_percent": {"type": "int", "min": 1, "max": 300},
			"color_hex": {"type": "string", "pattern": "^#[0-9A-Fa-f]{6}$"},
		},
	},
	"energy_rules": {
		"key": ["id"],
		"columns": {
			"id": {"type": "int", "min": 1, "max": 1},
			"max_energy": {"type": "int", "min": 1},
			"regen_seconds": {"type": "int", "min": 1},
			"battle_cost": {"type": "int", "min": 1},
			"level_up_energy": {"type": "int", "min": 0},
			"refill_energy": {"type": "int", "min": 1},
			"refill_pearl_price": {"type": "int", "min": 1},
			"energy_cap": {"type": "int", "min": 1},
		},
	},
	"starter_options": {
		"key": ["species_id"],
		"columns": {
			"species_id": {"type": "int", "fk": "species"},
			"sort_order": {"type": "int", "unique": true},
		},
	},
}


static func table_names() -> PackedStringArray:
	return PackedStringArray(TABLES.keys())


static func normalize_row(table_name: String, row: Dictionary) -> Dictionary:
	var columns: Dictionary = TABLES[table_name]["columns"]
	var result: Dictionary = {}
	for column: String in columns:
		var value: Variant = row[column]
		if value != null:
			match String(columns[column]["type"]):
				"int":
					value = int(value)
				"float":
					value = float(value)
				"int_array":
					var ints: Array[int] = []
					for item: Variant in value:
						ints.append(int(item))
					value = ints
		result[column] = value
	return result
