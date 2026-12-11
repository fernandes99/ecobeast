# Glossário

O vocabulário que o jogador vê e o nome que cada conceito tem no código e nos dados. Definido pelo dono do projeto (nomes no jogo) e ajustado no planejamento (nomes no código, marcados com \*).

O jogador nunca vê a coluna "Referência": ela só existe para quem implementa entender de onde o conceito veio.

| Referência          | Termo no jogo                    | Nome no código                         | Tabela / arquivo                                  |
| ------------------- | -------------------------------- | -------------------------------------- | ------------------------------------------------- |
| Pokémon             | Ecobeast                         | `CreatureSpecies` / `CreatureInstance` | `species` / `creature_instances`                  |
| Treinador           | Domador (Tamer)                  | `Player`\*                             | `players`                                         |
| Treinador NPC       | Domador (NPC)                    | `NpcTamer`\*                           | `npc_tamer_names`, `npc_tamer_greetings`; `npc_tamers` na equipe fixa |
| Pokébola            | Semente de Vínculo (Bond Seed)   | `CaptureItem`                          | `items` (categoria captura)                       |
| Insígnia de ginásio | Insígnia                         | `ArenaBadges`\*                         | `arenas.badge_slug`, `player_arenas`              |
| Elite dos Quatro    | Guardiões da Liga                | `league_members`\*                      | `league_members` (posições 1 a 4)                 |
| Campeão da Liga     | Campeão                          | `league_members`\*                      | `league_members` (posição 5)                      |
| Poção               | Tônico                           | `Item`\*                               | `items` (categoria cura)                          |
| Mochila             | Mochila                          | `InventorySlot`\*                      | `inventory_items`                                 |
| Pokédex             | Bestiário (Codex)                | `Codex`                                | `codex_entries` (estado do jogador) + `species`   |
| Tipo                | Afinidade / Elemento             | `Element`\*                            | `elements`, `element_efficacy`                    |
| Golpe / Move        | Técnica                          | `Skill`                                | `skills`, `skill_effects`, `species_skills`       |
| Habilidade          | Traço                            | `CreatureTrait`\*                      | `traits`, `species_traits`                        |
| Natureza            | Temperamento                     | `Temperament`                          | `temperaments`                                    |
| IV                  | Genes                            | `genes`                                | `creature_instance_stats.genes`                   |
| EV                  | Treino                           | `training_points`                      | `creature_instance_stats.training_points`         |
| PC (caixas)         | Santuário                        | `Storage`                              | `creature_instances.location = storage`           |
| Ginásio / Líder     | Arena / Mestre de Arena          | `Arena` / `ArenaBoss`                  | `arenas`                                          |
| Shiny               | Prismático                       | `is_prismatic`                         | `creature_instances.is_prismatic`                 |
| Lendário            | Ancestral                        | raridade `ancestral`                   | `rarities.slug = "ancestral"`                     |
| Evolução            | Evolução (evoluir)               | `Evolution` / `EvolutionRule`\*        | `evolutions`                                      |
| Centro Pokémon      | Refúgio                          | `HealStation`                          | —                                                 |
| Inicial             | Ecobeast inicial                 | starter                                | `starter_options`                                 |
| —                   | Cena                             | `StoryScene`\*                         | `res://story/scenes/<slug>.json` (no cliente)     |
| —                   | Marco (da história)              | `StoryMarks`\*                         | `player_story_marks`                              |
| —                   | Ilha casa (Liora)                | `Home`\*                               | `islands.is_home`                                 |
| —                   | Viagem                           | ação `travel`\*                        | `action_types.slug = "travel"`                    |
| —                   | Menu do Domador                  | `hub`\*                                | `res://screens/hub/`                              |
| Gemas / diamantes   | Pérola (a moeda paga, só com dinheiro de verdade) | `pearls`\*                             | `players.pearls`, `items.pearl_price`, `pearl_ledger` |
| Estamina / vigor    | Energia (o freio das lutas: cada luta gasta, o tempo devolve) | `energy`\*                   | `players.energy`, `energy_rules`                  |

## Por que alguns nomes mudaram

- **`Player` em vez de `Trainer`:** o humano que joga é sempre `Player`; Domadores controlados pelo jogo são `NpcTamer`. Assim nenhuma classe mistura os dois.
- **`Element` em vez de `ElementType`:** os elementos são linhas de uma tabela (`elements`), não um enum fixo no código. Os ids são estáveis (Fogo = 1 … Arcano = 14).
- **`CreatureTrait` em vez de `Trait`:** evita conflito com uma possível palavra reservada `trait` em versões futuras do GDScript.
- **`EvolutionRule`:** cada linha de `evolutions` é uma regra (de qual espécie, para qual, por qual gatilho).
- **Evolução no jogo:** até a [progression](progression/), o termo no jogo era "Ascensão". O dono trocou por "Evolução" e "evoluir", palavras comuns, em 03/11/2026. As specs concluídas antes disso ainda dizem "Ascensão".

## Outros termos

- **Equipe:** as até 6 criaturas ativas do Domador (`creature_instances.location = party`).
- **Catálogo:** todos os dados de design (espécies, técnicas, elementos…), iguais para todos os jogadores. Ver [game-data](game-data/).
- **Estado do jogador:** tudo que é de um Domador (nome, moedas, criaturas). Ver [onboarding/architecture.md](onboarding/architecture.md).
- **Hub:** a tela principal do jogo (TELAS.md chama de Home).
- **Som do Ecobeast:** o som característico de cada espécie, no arquivo `call.wav` da pasta dela. Não se chama `cry`, o termo do Pokémon. Ver [creature-sounds](creature-sounds/).
- **Tempo:** o tempo atmosférico do mundo (`weather`), que muda com o relógio e é igual para todos. Não confundir com o **clima** do mapa sorteado (Temperado, Frio, Quente ou Úmido), que decide os biomas. Ver [weather](weather/).
- **Mapa de exploração:** a região hexagonal gerada a cada Explorar zona (`ExplorationMap`). Ver [wild-battle](wild-battle/).
- **Bioma:** o tipo de terreno de um hexágono (`biome`), como `temperate` ou `boreal`. Ele decide o chão da luta (o Campo).
- **Bioma de encontro:** um dos 7 da tabela `biomes`, que recebem as taxas de `species_biomes`. São os 5 biomas de terreno, em hexágono plano, mais `hill` e `mountain`, que valem para qualquer colina ou montanha.
- **Relógio do mundo:** a hora do jogo, a mesma para todos os jogadores, calculada pelo servidor; um dia dura 24 minutos reais (`WorldClock`, `GET /v1/world-clock`). Ver [day-night](day-night/).
- **Parte do dia:** Manhã, Tarde, Final de tarde ou Noite (`DayPhase`, tabela `day_phases`). Ver [day-night](day-night/).
