# Arquitetura

O modelo relacional do catálogo, o formato dos arquivos e como o jogo os lê.

## Convenções

- **Tabela = array de linhas.** Cada tabela é um array JSON; cada elemento é uma linha (objeto) com exatamente as colunas da tabela. É o formato de cada tabela em `GET /v1/catalog` e dos arquivos da carga inicial (`server/prisma/seed-data/<tabela>.json`, antes `res://data/`).
- **Nomes** de tabelas e colunas em inglês, `snake_case`, tabelas no plural.
- **Chave primária:** `id` inteiro, começando em 1, estável (nunca renumerar nem reaproveitar). Tabelas de junção usam chave composta, indicada abaixo.
- **Chave estrangeira:** `<tabela_no_singular>_id` (`element_id`, `species_id`). Quando a mesma tabela aparece duas vezes, o nome diz o papel (`attacker_element_id`, `evolved_species_id`).
- **`slug`:** identificador em inglês, `snake_case`, único na tabela, para o código se referir a uma linha sem decorar ids (`GameData.get_stat_id("spd")`).
- **`name` e `description`:** texto em pt-BR, exibido ao jogador.
- **Nulo:** colunas marcadas com `?` aceitam `null`, e o valor sempre aparece na linha (nada de coluna omitida).
- **Números:** o `JSON` do Godot lê todo número como `float`; o carregador converte as colunas `int` para `int`.
- **Ordem das linhas** no arquivo não tem significado; ordenação é feita por coluna (`slot`, `level`, `sort_order`).

Tipos usados abaixo: `int`, `float`, `string`, `bool`. `FK → tabela` indica a chave estrangeira.

## Diagrama

```
elements ─┬─< element_efficacy (atacante × defensor)
          ├─< species_elements >── species ──< species_stats >── stats
          ├─< skills ──< skill_effects ──> effect_types, status_conditions, stats, skill_targets
          │     └──> area_shapes, ground_effects ──> status_conditions
          └─< status_condition_immunities >── status_conditions

species ──< species_traits >── traits
species ──< species_skills >── skills          (skill_learn_methods)
species ──< evolutions >── species              (evolution_triggers)
species ──> growth_rates, rarities, species (evolves_from), sub_roles ──> roles
species ──< starter_options
species ──< species_biomes >── biomes
species ──< species_biome_zones >── biome_zones >── biomes
species ──< species_day_phases >── day_phases
temperaments ──> stats (aumentado, diminuído)
```

## Tabelas do MVP

### Referência (preenchidas em [02-core-tables](02-core-tables.md))

**`elements`** — os 15 elementos.

| Coluna    | Tipo   | Observação                                 |
| --------- | ------ | ------------------------------------------ |
| id        | int    | 1 Fogo … 14 Arcano (ordem do GDD)          |
| slug      | string | `fire`, `water`, …                         |
| name      | string | "Fogo"                                     |
| color_hex | string | `#RRGGBB`, cor do elemento na interface    |
| is_rare   | bool   | `true` só para Arcano (elemento dos Ancestrais) |

**`element_efficacy`** — chave (`attacker_element_id`, `defender_element_id`). Só pares com multiplicador ≠ 1.

| Coluna              | Tipo  | Observação           |
| ------------------- | ----- | -------------------- |
| attacker_element_id | int   | FK → elements        |
| defender_element_id | int   | FK → elements        |
| multiplier          | float | `0`, `0.5` ou `2`    |

**`stats`** — atributos.

| Coluna         | Tipo   | Observação                                                       |
| -------------- | ------ | ---------------------------------------------------------------- |
| id             | int    |                                                                  |
| slug           | string | `hp`, `atk`, `def`, `sp_atk`, `sp_def`, `spd`, `accuracy`, `evasion` |
| name           | string | "Ataque Especial"                                                |
| short_name     | string | "Atq.E"                                                          |
| is_battle_only | bool   | `true` para precisão e evasão (só existem como estágio em batalha) |

**`growth_rates`** — curvas de XP. XP total para o nível n = `floor(xp_multiplier · n³)`.

| Coluna        | Tipo   | Observação         |
| ------------- | ------ | ------------------ |
| id            | int    |                    |
| slug          | string | `fast`, `medium`, `slow` |
| name          | string |                    |
| xp_multiplier | float  | 0,8 / 1,0 / 1,25   |

**`rarities`** — `id`, `slug` (`common`, `uncommon`, `rare`, `epic`, `ancestral`), `name`, `sort_order` (int), `max_herd` (int ≥ 1: o teto do bando das espécies da raridade, `.specs/wild-herds/`).

**`roles`** — as 5 famílias de papel na luta ([creature-roles](../creature-roles/README.md)): `id`, `slug` (`guardian`, `support`, `controller`, `attacker`, `fighter`), `name`, `sort_order` (int, único). Só desenho: nenhuma regra lê.

**`sub_roles`** — os 16 subpapéis: `id`, `slug` (`wall`, `swift`, `brawler`…), `name`, `role_id` (FK → roles), `sort_order` (int, único na tabela).

**`temperaments`** — 25 combinações; neutro quando os dois stats são iguais.

| Coluna            | Tipo   | Observação                                 |
| ----------------- | ------ | ------------------------------------------ |
| id                | int    |                                            |
| slug              | string |                                            |
| name              | string | "Ousado"                                   |
| increased_stat_id | int    | FK → stats (só `atk`…`spd`, nunca `hp`)    |
| decreased_stat_id | int    | FK → stats (idem)                          |

**`skill_categories`** — `id`, `slug` (`physical`, `special`, `support`), `name`.

**`skill_targets`** — `id`, `slug` (`enemy`, `self`, `all`, `ally`), `name`. O `ally` ("Meu time") é um Ecobeast do próprio lado ao alcance, o autor incluído ([skill-editor/03](../skill-editor/03-team-target.md)).

**`area_shapes`** — `id`, `slug` (`single`, `line`, `triangle`), `name`: a forma da área de uma Técnica no tabuleiro ([board-battle/01](../board-battle/01-skill-areas.md) e [33](../board-battle/33-triangle-area.md)). O jogo só aceita as formas que sabe desenhar.

**`ground_effects`** — `id`, `slug`, `name`, `damage_percent` (1–100, anulável: dano em % do HP máximo), `heal_percent` (1–100, anulável: cura em % do HP máximo, [field-effects/01](../field-effects/01-field-rules.md)), `status_condition_id` (FK anulável) e `color_hex`: o que uma marca no chão do tabuleiro faz a quem está nela, depois de cada vez da fila ([board-battle/01](../board-battle/01-skill-areas.md)).

**`skill_learn_methods`** — `id`, `slug` (`level_up`, `evolution`, `teachable`), `name`.

**`status_conditions`** — `id`, `slug`, `name`, `is_volatile` (bool: some ao trocar de criatura), `description` (o que o estado faz, com os números das regras; mostrada no F1, `.specs/status-descriptions/`).

**`status_condition_immunities`** — chave (`status_condition_id`, `element_id`): criaturas desse elemento não recebem o status.

**`effect_types`** — `id`, `slug`, `name`. Os tipos e as colunas de `skill_effects` que cada um usa:

| slug           | Colunas usadas em `skill_effects`                           |
| -------------- | ----------------------------------------------------------- |
| `apply_status` | `status_condition_id`, `chance`                             |
| `modify_stat`  | `skill_target_id`, `stat_id`, `stages` (−6 a +6), `chance`  |
| `heal`         | `percent` (do HP máximo de quem usa)                        |
| `drain`        | `percent` (do dano causado)                                 |
| `recoil`       | `percent` (do dano causado), o "Contragolpe"                |
| `flinch`       | `chance`                                                    |
| `multi_turn`   | — (carrega no 1º turno, ataca no 2º)                        |
| `fixed_damage` | `value` (`null` = dano igual ao nível de quem usa)          |
| `set_weather`  | `weather_id` (tabela futura), `min_turns`                   |
| `protect`      | —                                                           |
| `switch`       | —                                                           |

**`counters`** — `id`, `slug`, `name`, `subject` (`none`, `element`, `day_phase` ou `biome`: o que o `subject_id` de `player_counters` quer dizer). Os números do Domador no Perfil ([player-stats](../player-stats/architecture.md)).

**`tamer_levels`** — `level` (a chave, de 1 em diante, sem buraco), `xp_total` (o XP somado para chegar no nível, 0 no 1, crescente), `reward_coins`, `reward_item_id?` → `items` e `reward_item_quantity?` (vêm juntos). O nível do Domador e a recompensa de cada um ([tamer-level](../tamer-level/README.md)).

**`tamer_xp_sources`** — `id`, `slug`, `name`, `amount`. Quanto XP de Domador cada fonte dá; `battle_xp_percent` é uma porcentagem do XP bruto da luta ([tamer-level](../tamer-level/README.md)).

**`ranked_divisions`** — `id`, `slug`, `name`, `min_glory` (o começo da divisão, único, 0 na primeira), `step_glory` (o tamanho de cada um dos 3 degraus), `loss_percent` (quanto da perda normal uma derrota tira, de 1 a 300) e `color_hex`. As divisões do competitivo, do Bronze ao Diamante ([ranked-ladder](../ranked-ladder/README.md)).

**`pearl_packs`** — `id`, `product_id` (o id do produto na Play Console, único), `pearls` (≥ 1), `bonus_pearls` (≥ 0) e `sort_order`. Os pacotes de Pérolas vendidos pela Google Play; o preço não fica no banco, vem do Google na moeda do jogador ([premium-currency/04](../premium-currency/04-google-play.md)).

**`energy_rules`** — uma linha só (`id = 1`): `max_energy` (até onde o tempo recarrega), `regen_seconds` (quanto leva 1 ponto), `battle_cost` (quanto cada luta gasta), `level_up_energy` (quanto cada nível de Domador dá), `refill_energy` e `refill_pearl_price` (a recarga com Pérolas) e `energy_cap` (o máximo que a recarga deixa juntar, `≥ max_energy`). Os números da energia ([energy](../energy/README.md)).

**`evolution_triggers`** — `id`, `slug` (`level`, `item`, `bond`, `time_of_day`, `zone`, `trade`, `temperament`), `name`. No MVP só `level` é usado em `evolutions`.

### Conteúdo (preenchidas em [03-starter-content](03-starter-content.md))

**`species`**

| Coluna                  | Tipo    | Observação                                         |
| ----------------------- | ------- | -------------------------------------------------- |
| id                      | int     | Número no Bestiário                                |
| slug                    | string  | `ruvo`                                             |
| name                    | string  | "Ruvo"                                             |
| description             | string  | Texto do Bestiário                                 |
| growth_rate_id          | int     | FK → growth_rates                                  |
| rarity_id               | int     | FK → rarities                                      |
| base_xp_yield           | int     | XP dado ao ser derrotado                           |
| capture_rate            | int     | 0–100 (0 = não captura, 100 = mais fácil)          |
| gender_ratio            | float   | Fração de machos, 0–1; `-1` = sem gênero           |
| height_m                | float   |                                                    |
| weight_kg               | float   |                                                    |
| evolves_from_species_id | int?    | FK → species; `null` na forma base                 |
| sub_role_id             | int     | FK → sub_roles; o papel principal (a família vem dele) |
| hostile                 | bool    | O selvagem persegue o Domador em Explorar (`.specs/hostile-creatures/`) |
| herd_min                | int     | ≥ 1; o menor bando em que o selvagem nasce (`.specs/wild-herds/`) |
| herd_max                | int     | ≥ herd_min; o maior, limitado pelo `max_herd` da raridade |

**`species_elements`** — chave (`species_id`, `slot`). `slot` 1 = primário, 2 = secundário. `element_id` FK → elements.

**`species_stats`** — chave (`species_id`, `stat_id`). Uma linha para cada stat não exclusivo de batalha.

| Coluna         | Tipo | Observação                           |
| -------------- | ---- | ------------------------------------ |
| species_id     | int  | FK → species                         |
| stat_id        | int  | FK → stats (`is_battle_only = false`) |
| base_value     | int  | 1–255                                |
| training_yield | int  | 0–3: pontos de Treino dados ao vencedor |

**`traits`** — `id`, `slug`, `name`, `description`. O efeito em batalha é implementado no battle-core pelo `slug`.

**`species_traits`** — chave (`species_id`, `slot`).

| Coluna     | Tipo | Observação                         |
| ---------- | ---- | ---------------------------------- |
| species_id | int  | FK → species                       |
| trait_id   | int  | FK → traits                        |
| slot       | int  | 1 e 2 = normais; 3 = oculto        |
| is_hidden  | bool | `true` se, e só se, `slot = 3`     |

**`skills`**

| Coluna            | Tipo   | Observação                                   |
| ----------------- | ------ | -------------------------------------------- |
| id                | int    |                                              |
| slug              | string |                                              |
| name              | string | Sempre original                              |
| description       | string |                                              |
| element_id        | int    | FK → elements                                |
| skill_category_id | int    | FK → skill_categories                        |
| power             | int    | 0–250; 0 em técnicas de suporte              |
| accuracy          | int    | 0–100; 0 = nunca erra                        |
| max_pp            | int    | 5–40                                         |
| priority          | int    | −7 a +5                                      |
| crit_stage        | int    | 0 normal, 1 crítico alto                     |
| skill_target_id   | int    | FK → skill_targets                           |
| makes_contact     | bool   |                                              |
| min_hits          | int    | 1 normal                                     |
| max_hits          | int    | ≥ `min_hits`                                 |
| area_shape_id     | int    | FK → area_shapes; padrão `single`            |
| range             | int    | 1–6; padrão 1 (com `single`, corpo a corpo)  |
| pierces           | bool   | Só na `line`: atravessa os inimigos          |
| ground_effect_id  | int?   | FK → ground_effects: a marca que fica no chão |
| ground_turns      | int?   | 1–20 vezes da fila; nulo junto com a marca   |
| cooldown          | int    | 0–5 rodadas bloqueada depois de usada (skill-cooldown) |

**`skill_effects`** — chave `id`; cada técnica tem zero ou mais efeitos, aplicados na ordem de `sort_order`.

| Coluna              | Tipo  | Observação                                    |
| ------------------- | ----- | --------------------------------------------- |
| id                  | int   |                                               |
| skill_id            | int   | FK → skills                                   |
| effect_type_id      | int   | FK → effect_types                             |
| sort_order          | int   | 1, 2… dentro da técnica                       |
| chance              | int   | 1–100; 100 = sempre                           |
| skill_target_id     | int?  | FK → skill_targets (quem recebe, em `modify_stat`) |
| status_condition_id | int?  | FK → status_conditions                        |
| stat_id             | int?  | FK → stats                                    |
| stages              | int?  | −6 a +6, sem 0                                |
| percent             | int?  | 1–100                                         |
| value               | int?  |                                               |
| weather_id          | int?  | FK futura (`weathers`); `null` no MVP         |
| min_turns           | int?  |                                               |

Colunas que o tipo do efeito não usa ficam `null`.

**`species_skills`** — learnset e técnicas ensináveis. Chave (`species_id`, `skill_id`, `skill_learn_method_id`).

| Coluna                | Tipo | Observação                                               |
| --------------------- | ---- | -------------------------------------------------------- |
| species_id            | int  | FK → species                                             |
| skill_id              | int  | FK → skills                                              |
| skill_learn_method_id | int  | FK → skill_learn_methods                                 |
| level                 | int? | ≥ 1 em `level_up`; 0 em `evolution`; `null` em `teachable` |

**`evolutions`** — regras de Ascensão. Chave `id`.

| Coluna               | Tipo    | Observação                                  |
| -------------------- | ------- | ------------------------------------------- |
| id                   | int     |                                             |
| species_id           | int     | FK → species (de)                           |
| evolved_species_id   | int     | FK → species (para)                         |
| evolution_trigger_id | int     | FK → evolution_triggers                     |
| min_level            | int?    | Obrigatório com o gatilho `level`           |
| item_id              | int?    | FK futura (`items`); `null` no MVP          |
| min_bond             | int?    | 0–255                                       |
| time_of_day          | string? | `day` ou `night`                            |
| zone_id              | int?    | FK futura (`zones`); `null` no MVP          |

**`starter_options`** — chave `species_id` (FK → species); `sort_order` int. As espécies oferecidas na escolha do inicial.

**`item_categories`** e **`items`** — as categorias, que viram as abas da Loja, e os itens, com preço e efeito. As colunas e o conteúdo estão em [inventory-shop/architecture.md](../inventory-shop/architecture.md#tabelas).

**`biomes`** — os 9 biomas de encontro (o Deserto e a Neve vieram na [desert-snow](../desert-snow/)). O `slug` é usado no código; `name` e `description` são livres.

| Coluna      | Tipo   | Observação                                                                  |
| ----------- | ------ | --------------------------------------------------------------------------- |
| id          | int    |                                                                             |
| slug        | string | `temperate`, `boreal`, `stone`, `hill`, `mountain`, `wshallow`, `wdeep`, `desert` ou `snow` |
| name        | string | "Planície"                                                                  |
| description | string |                                                                             |

**`species_biomes`** — onde cada espécie nasce. Chave (`species_id`, `biome_id`). Sem linha para um bioma, a espécie não nasce nele.

| Coluna     | Tipo | Observação                                                                  |
| ---------- | ---- | --------------------------------------------------------------------------- |
| species_id | int  | FK → species                                                                |
| biome_id   | int  | FK → biomes                                                                 |
| rate       | int  | 0–100, o peso da espécie na disputa pelas vagas do bioma                    |

Como elas viram Ecobeasts no mapa está em [biome-encounters/architecture.md](../biome-encounters/architecture.md).

**`biome_zones`** — as zonas de cada bioma, com plantas próprias e, no mapa sorteado, a taxa mudada por `species_biome_zones` ([biome-zones](../biome-zones/)). A zona Comum de um bioma é a linha com o slug dele (ids 1 a 11).

| Coluna     | Tipo   | Observação                                                                 |
| ---------- | ------ | -------------------------------------------------------------------------- |
| id         | int    |                                                                            |
| slug       | string | `temperate_woods`; a receita de plantas do jogo é achada por ele           |
| biome_id   | int    | FK → biomes                                                                |
| name       | string | "Bosque"                                                                   |
| share      | int    | 0–100, a parte do bioma no mapa sorteado, dividida pela soma das zonas dele |
| sort_order | int    | a ordem das manchas no mapa sorteado, dentro do bioma                      |

**`species_biome_zones`** — as exceções de nascimento por zona, só no mapa sorteado. Chave (`species_id`, `biome_zone_id`). A taxa na zona é `species_biomes.rate × rate_percent / 100`; sem linha, vale 100.

| Coluna        | Tipo | Observação          |
| ------------- | ---- | ------------------- |
| species_id    | int  | FK → species        |
| biome_zone_id | int  | FK → biome_zones    |
| rate_percent  | int  | 0–1000              |

**`species_day_phases`** — as partes do dia em que cada espécie nasce como selvagem, no mapa sorteado e nas áreas das ilhas. Chave (`species_id`, `day_phase_id`). Sem linha para uma parte do dia, a espécie não nasce nela; as equipes dos Domadores NPC não olham esta tabela. Como o sorteio a usa está em [day-phase-spawns](../day-phase-spawns/).

| Coluna       | Tipo | Observação          |
| ------------ | ---- | ------------------- |
| species_id   | int  | FK → species        |
| day_phase_id | int  | FK → day_phases     |

**`npc_tamer_names`** — os nomes que um Domador NPC sorteado pode ter (`id`, `name`, de 1 a 20 caracteres). **`npc_tamer_greetings`** — as falas do desafio (`id`, `text`, de 1 a 120 caracteres), escritas sem o nome na frente: o jogo monta `"{name}: {text}"`. As duas não têm FK, e o catálogo é recusado com alguma delas vazia. Como elas são sorteadas está em [npc-tamers/architecture.md](../npc-tamers/architecture.md).

**`action_types`** e **`ground_types`** são os tipos das ilhas: o que uma ação faz (`kind` em `open_screen`; era `building_types`) e as trilhas e os pisos (`kind` em `trail` ou `floor`, e `hardness` de 1 a 3: na emenda entre dois chãos, o mais duro se espalha sobre o outro, [free-trails/architecture.md](../free-trails/architecture.md)); os tipos 9 a 28 vieram na [ground-variety](../ground-variety/README.md). O desenho deles está em [island-villages/architecture.md](../island-villages/architecture.md). Os objetos de grade (`map_object_types` e `map_object_type_tiles`) saíram na [free-objects/04](../free-objects/04-objects-to-props.md): viraram os tipos de peça 22 a 27 (só o 22, o prédio do Refúgio, continua; os outros saíram na [prop-cleanup](../prop-cleanup/)).

**`prop_categories`** são as categorias da ferramenta Peças do editor (`slug` e `name`, na ordem do `id`), como Casas, Árvores e Placas ([editor-ui/01](../editor-ui/01-prop-categories.md)).

**`prop_types`** são os tipos de peça solta das ilhas (`slug`, `name`, `variants` ≥ 1 e a categoria, `prop_category_id`, 10 se não for dada), postas num ponto em pixels. A arte e o vento são do jogo, pelo `slug`. O desenho está em [free-props/architecture.md](../free-props/architecture.md). Os tipos 28 a 60 têm a arte de pacotes da craftpix.net ([vegetation-packs](../vegetation-packs/architecture.md#os-tipos)).

**`prop_type_blocks`** são as linhas de bloqueio padrão de cada tipo de peça (`prop_type_id`, `variant`, `position`, `closed` e `points`, os pixels `x0, y0, …` a partir do pé, de 4 a 128 números): a peça bloqueia o Domador por elas, como uma parede, a menos que tenha as próprias. A `variant` 0 vale para as variantes sem linhas próprias. O desenho está em [free-objects/architecture.md](../free-objects/architecture.md) e em [prop-depth-blocks/architecture.md](../prop-depth-blocks/architecture.md#o-bloqueio-por-variante).

**`wall_types`** são os tipos de parede das ilhas (`slug` em `^[a-z0-9_]+$`, `name` e `visible`): a cerca de madeira, o muro de pedra e a parede invisível, com ids estáveis. A parede é uma linha em pixels guardada em `island_walls`; a arte de um tipo visível é do jogo, pelo `slug`. O desenho está em [free-fences/architecture.md](../free-fences/architecture.md).

**`npcs`** são os NPCs que o editor põe nas ilhas (`slug` e `sprite` em `^[a-z0-9_]+$`, `name` e `description` em pt-BR): o `name` é o que a caixa de fala mostra, a `description` só aparece no editor e o `sprite` é a pasta `assets/creatures/<sprite>/` do jogo, com `idle.png` e `walk.png`. O diálogo e a ação são de cada NPC posto no mapa. O desenho está em [island-npcs/architecture.md](../island-npcs/architecture.md). O `voice_id` é a voz dele na caixa de fala (padrão 4, a Média). O `default_dialogue` (até 2.000 caracteres, vazio por padrão) é a fala que o F2 copia para o NPC ao pô-lo numa ilha ou numa sala; os moradores da vila (ids 7 a 16, [village-crowd](../village-crowd/)) já vêm com uma. O `bust` (nulo por padrão, `^[a-z0-9_]+$`, até 40) é a pasta `assets/characters/busts/<bust>/` do jogo, o busto que sobe atrás da caixa de fala quando o NPC fala ([npc-busts](../npc-busts/)).

**`voices`** são as vozes da caixa de fala (`slug` em `^[a-z0-9_]+$`, que é o arquivo `assets/sounds/voices/<slug>.wav` do jogo, e `name`), com o ritmo de cada uma: `chars_per_second` (de 20 a 90), `letters_per_blip` (de 1 a 4) e `pitch_variation` (de 0 a 25, em %). O jogo precisa das vozes `narration`, `tamer` e `medium`. O desenho está em [dialogue-voices/architecture.md](../dialogue-voices/architecture.md).

**`music_tracks`** são as músicas de fundo das áreas das ilhas (`slug` em `^[a-z0-9_]+$`, que é o arquivo `assets/music/<slug>.ogg` do jogo, e `name`, de 1 a 40 caracteres). O jogo precisa da música `explore`. As listas de uma ilha ficam em `island_area_tracks` (a da área de Ecobeasts, de 0 a 20 músicas, em `position`) e em `island_sound_area_tracks` (a das áreas de música, `island_sound_areas`, de 1 a 20), e o hexágono aponta para a área de música dele em `island_tiles.sound_area_id`. O desenho está em [area-music/architecture.md](../area-music/architecture.md).

**`body_types`**, **`appearance_slots`**, **`appearance_parts`** e **`palettes`** são a aparência do Domador: os corpos (`slug` é a pasta `assets/tamer/bodies/<slug>/`, e `adult_body_type_id`, nulo no adulto, faz do corpo uma criança só de NPC, que veste as peças desse adulto, [village-crowd/02](../village-crowd/02-children.md)), os lugares do corpo na ordem de desenho (`layer` único, `palette_kind` `skin`, `hair`, `cloth` ou nulo para cor fixa, e `required`), as peças (`slug` é a pasta `assets/tamer/parts/<slug>/`, `appearance_slot_id`, `body_type_id` nulo para servir nos dois corpos e `hair_cut` `none`, `top` ou `all`) e as paletas (`kind` e as 4 cores `color1_hex` a `color4_hex`, da luz à sombra, em `^#[0-9a-f]{6}$`). O jogador guarda `players.body_type_id`, `players.skin_palette_id` e as peças vestidas em `player_appearance_parts`, uma por lugar. O desenho está em [tamer-appearance/architecture.md](../tamer-appearance/architecture.md).

**`interiors`**, **`interior_tiles`**, **`interior_objects`**, **`interior_blocks`** e **`interior_npcs`** são as salas dos prédios: o nome, o tamanho (4 a 64 quadrados) e a porta; os tiles das 4 camadas (`floor`, `floor_detail`, `wall`, `wall_detail`), da folha (`sheet`) e da coluna e linha nela; os objetos, retângulos de tiles de uma folha, com a ação do toque (`interior_objects.action_type_id`, nulo sem ação; a `refuge` é a máquina de cura, interiors/04); os quadrados bloqueados; e os NPCs parados, com a fala e a ação. A sala pode ter o campo de luta (`interiors.field_*`, o tabuleiro fixo da luta nela, [arena-field](../arena-field/)). Elas não entram no `GET /v1/catalog`: o jogo baixa uma sala ao entrar nela (`GET /v1/interiors/:id`), e o editor as monta no modo Interiores do F2. A peça solta leva à sua sala por `island_props.interior_id`. O desenho está em [interiors/architecture.md](../interiors/architecture.md).

**`item_stat_modifiers`** e **`tamer_effects`** são da [new-items](../new-items/architecture.md): o quanto um equipável muda cada atributo (`item_id`, `stat_id` e `percent`, de −50 a 50) e os efeitos do Domador que os itens ligam por um tempo (`slug`, `name` e `description`).

## Tabelas futuras (só documentadas)

Entram com as iniciativas do [roadmap](../roadmap.md); não têm arquivo no MVP.

- `weathers`.
- `zones` não vai existir como seleção de zonas: a [wild-battle](../wild-battle/) trocou isso pelo mapa hexagonal, e `biomes` e `species_biomes` substituem `zone_encounters`. As colunas `evolutions.zone_id` e `creature_instances.caught_zone_id` seguem nulas até uma iniciativa decidir o que guardam.
- A equipe fixa e as Arenas já existem com outros nomes: `tamers` e `tamer_creatures` (a [auralis/04](../auralis/04-island-tamers.md), montados pelo F2 na [npc-fixed-teams](../npc-fixed-teams/)) e `arenas` (a [auralis/05](../auralis/05-arenas.md)).

### Estado do jogador (no servidor)

O cliente nunca lê essas tabelas: recebe o jogador pronto, no formato do contrato descrito em [onboarding/architecture.md](../onboarding/architecture.md). Elas ficam registradas aqui para o banco do backend nascer junto com o catálogo.

- `players` (`id` uuid, `name`, `level`, `xp`, `coins`, `created_at`, `last_ping_at?`, `last_play_day?`). O `xp` é o XP total do Domador ([tamer-level](../tamer-level/README.md)).
- `creature_instances` (`uid` uuid, `player_id`, `species_id`, `nickname?`, `level`, `current_xp`, `current_hp`, `temperament_id`, `trait_id`, `gender`, `is_prismatic`, `bond`, `held_item_id?`, `status_condition_id?`, `location` `party`/`storage`, `party_slot?`, `original_player_id`, `caught_at`, `caught_zone_id?`, `battles`).
- `player_counters` (`player_id`, `counter_id`, `subject_id`, `value`): os contadores do Domador ([player-stats](../player-stats/architecture.md)).
- `creature_instance_stats` (`creature_uid`, `stat_id`, `genes` 0–31, `training_points` 0–252).
- `creature_instance_skills` (`creature_uid`, `slot` 1–3, `skill_id`, `current_pp`).
- `inventory_items` (`player_id`, `item_id`, `quantity`).
- `codex_entries` (`player_id`, `species_id`, `seen_at`, `caught_at?`): o Bestiário, uma linha por espécie que o jogador já viu numa luta ([codex](../codex/architecture.md#tabela)).
- `player_first_steps` (`player_id`, `first_step_id`, `base`, `claimed_at?`): o progresso dos Primeiros passos ([hub-tour/03](../hub-tour/03-first-steps-server.md)). O catálogo deles, `first_step_kinds` (ids fixos: 1 `counter`, 2 `quests_claimed`, 3 `ranked_team`, 4 `badges`) e `first_steps` (`position`, `title`, `first_step_kind_id`, `counter_id?` só no `counter`, `amount`, `coins`, `pearls`, `item_id?` e `item_quantity?` juntos), mora no banco e se edita pelo Supabase, mas não entra no `GET /v1/catalog`: como as missões de ilha, o jogo recebe a lista pronta pelo `GET /v1/me/first-steps`.

## Como o jogo lê o catálogo

```
GET /v1/catalog ──> HttpDataSource ──> Catalog ──> GameData (autoload) ──> telas e serviços
                    (DataSource)      ▲
             user://catalog_cache.json  CatalogValidator + CatalogSchema
```

- **`DataSource`** (`@abstract`): `load_tables(names: PackedStringArray) -> Dictionary` (nome da tabela → `Array[Dictionary]`) e `get_errors() -> Array[String]`. `HttpDataSource` baixa as tabelas da API com `await fetch(host)` e guarda a última cópia em `user://catalog_cache.json`, com a versão, para o servidor responder `304` quando nada mudou ([backend-api/07](../backend-api/07-client-remote-catalog.md)). Até essa fase, `StaticJsonDataSource` lia `res://data/<nome>.json`.
- **`CatalogSchema`**: constante com cada tabela, sua chave, colunas, tipos, nulidade, FKs, FKs futuras, valores permitidos e faixas. É o espelho em código das tabelas acima; quando um muda, o outro muda no mesmo commit.
- **`CatalogValidator`**: confere as tabelas carregadas contra o schema e as regras de consistência ([01-data-layer](01-data-layer.md)) e devolve a lista de erros.
- **`Catalog`** (`RefCounted`): converte tipos, monta os índices e os modelos tipados de `res://domain/models/` e responde às consultas.
- **`GameData`** (autoload): cria `HttpDataSource` + `Catalog` no `load_catalog()`, assíncrono, que devolve `LOAD_OK`, `LOAD_OFFLINE` ou `LOAD_INVALID`, e expõe as consultas do `Catalog` para o resto do jogo.

A matriz de efetividade é montada uma vez como `PackedFloat32Array` de 14 × 14 (índice `(atacante − 1) · 14 + (defensor − 1)`), com padrão 1,0, e `get_efficacy(atacante, defensores)` multiplica os valores dos elementos defensores.

## Sprites

Não há coluna de imagem. O sprite de frente de uma espécie fica em `res://assets/creatures/<slug>/front.png`; quando não existe, o `CreaturePortrait` desenha o placeholder ([foundation/02](../foundation/02-ui-shell.md)). Costas, ícone e som seguem a mesma pasta (`back.png`, `icon.png`, `cry.ogg`) quando existirem.

## Export

Arquivos `.json` não são recursos do Godot. A predefinição de export precisa incluir `data/*.json` em "Filtros para exportar arquivos que não são recursos" (iniciativa `release-pipeline`).
