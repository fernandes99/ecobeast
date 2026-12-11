import { fileURLToPath } from 'node:url';

export interface CatalogTable {
  name: string;
  model: string;
  key: readonly string[];
}

const table = (
  name: string,
  model: string,
  key: readonly string[] = ['id'],
): CatalogTable => ({
  name,
  model,
  key,
});

/**
 * As 65 tabelas do catálogo em ordem de dependência: cada FK aponta para uma
 * tabela que vem antes (a autorreferência de species é tratada no seed).
 * Usada pelo seed e pelo catálogo inteiro (GET /v1/catalog).
 */
export const CATALOG_TABLES: readonly CatalogTable[] = [
  table('elements', 'element'),
  table('stats', 'stat'),
  table('growth_rates', 'growthRate'),
  table('rarities', 'rarity'),
  table('roles', 'role'),
  table('sub_roles', 'subRole'),
  table('biomes', 'biome'),
  table('biome_zones', 'biomeZone'),
  table('day_phases', 'dayPhase'),
  table('weathers', 'weather'),
  table('weather_transitions', 'weatherTransition', [
    'from_weather_id',
    'to_weather_id',
  ]),
  table('weather_biome_variants', 'weatherBiomeVariant', [
    'weather_id',
    'biome_id',
  ]),
  table('counters', 'counter'),
  table('skill_categories', 'skillCategory'),
  table('skill_targets', 'skillTarget'),
  table('area_shapes', 'areaShape'),
  table('skill_learn_methods', 'skillLearnMethod'),
  table('status_conditions', 'statusCondition'),
  table('ground_effects', 'groundEffect'),
  table('ground_effect_stats', 'groundEffectStat', [
    'ground_effect_id',
    'stat_id',
  ]),
  table('effect_types', 'effectType'),
  table('evolution_triggers', 'evolutionTrigger'),
  table('npc_tamer_names', 'npcTamerName'),
  table('npc_tamer_greetings', 'npcTamerGreeting'),
  table('action_types', 'actionType'),
  table('ground_types', 'groundType'),
  table('prop_categories', 'propCategory'),
  table('prop_types', 'propType'),
  table('prop_type_blocks', 'propTypeBlock'),
  table('prop_type_lights', 'propTypeLight'),
  table('wall_types', 'wallType'),
  table('bridge_types', 'bridgeType'),
  table('body_types', 'bodyType'),
  table('appearance_slots', 'appearanceSlot'),
  table('palettes', 'palette'),
  table('appearance_parts', 'appearancePart'),
  table('voices', 'voice'),
  table('music_tracks', 'musicTrack'),
  table('npcs', 'npc'),
  table('npc_appearance_parts', 'npcAppearancePart', [
    'npc_id',
    'appearance_slot_id',
  ]),
  table('element_efficacy', 'elementEfficacy', [
    'attacker_element_id',
    'defender_element_id',
  ]),
  table('temperaments', 'temperament'),
  table('status_condition_immunities', 'statusConditionImmunity', [
    'status_condition_id',
    'element_id',
  ]),
  table('traits', 'trait'),
  table('species', 'species'),
  table('species_elements', 'speciesElement', ['species_id', 'slot']),
  table('species_stats', 'speciesStat', ['species_id', 'stat_id']),
  table('species_traits', 'speciesTrait', ['species_id', 'slot']),
  table('species_biomes', 'speciesBiome', ['species_id', 'biome_id']),
  table('species_biome_zones', 'speciesBiomeZone', [
    'species_id',
    'biome_zone_id',
  ]),
  table('species_day_phases', 'speciesDayPhase', [
    'species_id',
    'day_phase_id',
  ]),
  table('skills', 'skill'),
  table('skill_effects', 'skillEffect'),
  table('species_skills', 'speciesSkill', [
    'species_id',
    'skill_id',
    'skill_learn_method_id',
  ]),
  table('evolutions', 'evolution'),
  table('item_categories', 'itemCategory'),
  table('tamer_effects', 'tamerEffect'),
  table('items', 'item'),
  table('item_stat_modifiers', 'itemStatModifier', ['item_id', 'stat_id']),
  table('tamer_levels', 'tamerLevel', ['level']),
  table('tamer_xp_sources', 'tamerXpSource'),
  table('ranked_divisions', 'rankedDivision'),
  table('pearl_packs', 'pearlPack'),
  table('energy_rules', 'energyRule'),
  table('starter_options', 'starterOption', ['species_id']),
];

export const SEED_DATA_DIR = fileURLToPath(
  new URL('../../prisma/seed-data/', import.meta.url),
);
