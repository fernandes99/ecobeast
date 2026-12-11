# new-items — arquitetura

O desenho que as fases compartilham: as colunas novas de `items`, as tabelas novas, os itens com os ids e onde moram as regras.

## Os itens

Os ids seguem o próximo livre de `items` (hoje 22) e de `item_categories` (hoje 6); confira na fase e ajuste esta tabela se outro item tiver entrado antes. Todos nascem com `price` nulo, fora da Loja.

| id | slug | Nome | Categoria | Fase |
| --- | --- | --- | --- | --- |
| 22 | `full_tonic` | Tônico Total | 2 Cura | 01 |
| 23 | `revival_breath` | Sopro de Volta | 2 Cura | 01 |
| 24 | `skill_nectar` | Néctar das Técnicas | 2 Cura | 01 |
| 25 | `fury_dust` | Pó de Fúria | 6 Luta | 01 |
| 26 | `shield_dust` | Pó de Escudo | 6 Luta | 01 |
| 27 | `escape_smoke` | Fumaça de Fuga | 6 Luta | 01 |
| 28 | `calm_whistle` | Apito Manso | 6 Luta | 01 |
| 29 | `luck_talisman` | Talismã da Sorte | 5 Equipáveis | 03 |
| 30 | `stubborn_heart` | Coração Teimoso | 5 Equipáveis | 03 |
| 31 | `swift_feather` | Pena Veloz | 5 Equipáveis | 03 |
| 32 | `sharp_claw` | Garra Afiada | 5 Equipáveis | 03 |
| 33 | `thick_shell` | Casca Grossa | 5 Equipáveis | 03 |
| 34 | `firm_root` | Raiz Firme | 5 Equipáveis | 03 |
| 35 | `xp_candy_small` | Bala de Experiência Pequena | 7 Cuidado | 04 |
| 36 | `xp_candy_medium` | Bala de Experiência Média | 7 Cuidado | 04 |
| 37 | `xp_candy_large` | Bala de Experiência Grande | 7 Cuidado | 04 |
| 38 | `training_grains` | Grãos de Treino | 7 Cuidado | 04 |
| 39 | `temperament_herb` | Erva do Temperamento | 7 Cuidado | 04 |
| 40 | `memory_flower` | Flor da Memória | 7 Cuidado | 04 |
| 41 | `scroll_whirlwind` | Pergaminho: Redemoinho | 7 Cuidado | 05 |
| 42 | `scroll_thirsty_bite` | Pergaminho: Mordida Sedenta | 7 Cuidado | 05 |
| 43 | `scroll_iron_guard` | Pergaminho: Guarda de Ferro | 7 Cuidado | 05 |
| 44 | `ice_stone` | Pedra do Gelo | 8 Evolução | 05 |
| 45 | `flora_stone` | Pedra da Flora | 8 Evolução | 05 |
| 46 | `fire_stone` | Pedra do Fogo | 8 Evolução | 05 |
| 47 | `earth_stone` | Pedra da Terra | 8 Evolução | 05 |
| 48 | `arcane_stone` | Pedra do Arcano | 8 Evolução | 05 |
| 49 | `wisdom_incense` | Incenso do Saber | 9 Domador | 06 |
| 50 | `luck_clover` | Trevo da Sorte | 9 Domador | 06 |
| 51 | `wind_sandals` | Sandálias do Vento | 9 Domador | 06 |
| 52 | `lantern` | Lanterna | 9 Domador | 06 |

As categorias novas (fase 01): 6 `battle` "Luta", 7 `care` "Cuidado", 8 `evolution` "Evolução" e 9 `tamer` "Domador", com o `sort_order` seguindo o id e uma cor própria cada (a escolher na prévia da fase 02).

## As colunas novas de `items`

Seguem o padrão das Frutas e da held-items: uma coluna por efeito, nula (ou falsa) nos itens sem ele. Cada uma nasce na fase que a usa.

| Coluna | Tipo | CHECK | Itens | Fase |
| --- | --- | --- | --- | --- |
| `heal_percent` | int, nulo | 1–100 | Tônico Total (100): a porcentagem do HP máximo curada | 01 |
| `revive_percent` | int, nulo | 1–100 | Sopro de Volta (50): levanta um Ecobeast caído com essa porcentagem do HP máximo | 01 |
| `restores_pp` | bool, `false` | | Néctar das Técnicas: enche o PP de uma Técnica | 01 |
| `battle_stat_id` | int, nulo, FK `stats` | junto com as duas de baixo | Pó de Fúria (2, Ataque) e Pó de Escudo (3, Defesa) | 01 |
| `battle_stat_percent` | int, nulo | 1–100 | Os Pós (5) | 01 |
| `battle_stat_max` | int, nulo | 1–10 | Os Pós (3): quantos do mesmo item um Ecobeast recebe por luta | 01 |
| `sure_flee` | bool, `false` | | Fumaça de Fuga | 01 |
| `calm_turns` | int, nulo | 1–5 | Apito Manso (1): quantas vezes o selvagem perde | 01 |
| `status_chance_factor` | float, nulo | > 0 e ≤ 1 | Talismã da Sorte (0,5) | 03 |
| `endure_once` | bool, `false` | | Coração Teimoso | 03 |
| `moves_first` | bool, `false` | | Pena Veloz | 03 |
| `immovable` | bool, `false` | | Raiz Firme | 03 |
| `xp_amount` | int, nulo | ≥ 1 | Balas (250, 1.000 e 4.000) | 04 |
| `training_points` | int, nulo | 1–252 | Grãos de Treino (10) | 04 |
| `rerolls_temperament` | bool, `false` | | Erva do Temperamento | 04 |
| `relearns_skill` | bool, `false` | | Flor da Memória | 04 |
| `teaches_skill_id` | int, nulo, FK `skills` | | Os Pergaminhos | 05 |
| `tamer_effect_id` | int, nulo, FK `tamer_effects` | junto com as duas de baixo | Os itens do Domador | 06 |
| `effect_minutes` | int, nulo | 1–600 | Os itens do Domador (30) | 06 |
| `effect_value` | float, nulo | > 0 | Incenso 2 (×2), Trevo 1,5 (×1,5), Sandálias 1,25 (×1,25), Lanterna 2 (+2 hexágonos) | 06 |

As Pedras não ganham coluna: elas são o `item_id` de uma linha de `evolutions`.

## As tabelas novas

**`item_stat_modifiers`** (catálogo, fase 03): o que um item segurado muda nos atributos de quem segura, na luta.

| Coluna | Tipo | Nota |
| --- | --- | --- |
| `item_id` | int, FK `items` | PK junto com `stat_id` |
| `stat_id` | int, FK `stats` | |
| `percent` | int | CHECK −50 a 50, diferente de 0 |

Linhas: Pena Veloz (Defesa −10), Garra Afiada (Ataque +10) e Casca Grossa (Defesa +10).

**`tamer_effects`** (catálogo, fase 06): os efeitos do Domador.

| id | slug | name | O que o `effect_value` faz |
| --- | --- | --- | --- |
| 1 | `xp` | Saber | multiplica o XP dos Ecobeasts nas lutas |
| 2 | `coins` | Sorte | multiplica as moedas das lutas |
| 3 | `walk_speed` | Vento | multiplica a velocidade de andar em Explorar |
| 4 | `light_radius` | Luz | soma hexágonos à luz da noite e à névoa descoberta |

**`player_tamer_effects`** (estado do jogador, fase 06): `player_id` (FK `players`), `tamer_effect_id` (FK), `value` (float, o do item usado) e `ends_at` (timestamptz), com PK `(player_id, tamer_effect_id)`. Um efeito com `ends_at` no passado vale como ausente e é apagado no próximo uso.

## As Pedras (fase 05)

A migration troca as 5 evoluções para o gatilho `item` (id 2), põe o `item_id` da Pedra e troca o `CHECK (item_id IS NULL)` de `evolutions.item_id` pela FK para `items`.

| Pedra | Evolução | `min_level` | `min_bond` |
| --- | --- | --- | --- |
| Pedra do Gelo | Fuzzap → Blizzvolt | nulo | 220 |
| Pedra da Flora | Nectoad → Toxbloom | 22 | nulo |
| Pedra do Fogo | Smeltrudge → Magmollusk | 32 | nulo |
| Pedra da Terra | Mantrock → Summitra | 34 | nulo |
| Pedra do Arcano | Veilmoth → Gatemoth | nulo | nulo |

Usar a Pedra num Ecobeast confere a evolução dele com aquele `item_id`; com o nível ou o Vínculo abaixo do pedido, o servidor recusa e o item não é gasto.

## As 3 Técnicas novas (fase 05)

| Técnica | Elemento | Categoria | Poder | Precisão | PP | Alcance e forma | Alvo | Recarga | Efeito |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Redemoinho | Vento | especial | 60 | 95 | 15 | 3, `line` | inimigo | 2 | marca `whirlwind` por 3 turnos |
| Mordida Sedenta | Sombra | física | 65 | 100 | 15 | 1, `single` | inimigo | 2 | `drain` de 50% |
| Guarda de Ferro | Metal | suporte | 0 | 0 | 10 | 1, `single` | si mesmo | 3 | `protect` |

Ninguém aprende essas Técnicas por nível: só pelo Pergaminho, e só um Ecobeast com o Elemento da Técnica entre os seus.

## Onde moram as regras

- `server/src/domain/items/use-item.ts`: o uso de cura, de Sopro e de Néctar, na luta e fora dela (fase 01).
- `server/src/domain/items/battle-items.ts` (novo): os Pós, a Fumaça e o Apito (fase 01).
- `server/src/domain/items/held-effects.ts` (novo): o Talismã, o Coração, a Pena, a Raiz e os modificadores de atributo (fase 03). O efeito de cada item na luta é chamado pelo `board-engine.ts`, como a Seiva Restauradora.
- `server/src/domain/items/care-items.ts` (novo): as Balas, os Grãos, a Erva, a Flor, os Pergaminhos e as Pedras (fases 04 e 05).
- `server/src/domain/items/tamer-effects.ts` (novo): somar o tempo, o teto de 2 horas e o multiplicador ativo (fase 06).

O uso fora da luta continua em `POST /v1/me/items/use`, que ganha os campos opcionais `skill_slot` (Néctar e Flor), `stat_id` (Grãos), `skill_id` (Flor) e `forget_slot` (Flor e Pergaminho). Os itens do Domador usam a mesma rota sem `creature_uid`. Na luta, a ação `item` (que já leva `item_id` e `team_index`) ganha `skill_slot` (Néctar) e `target` (o selvagem do Apito).

## Espelhos

Toda coluna e tabela de catálogo nova muda junto, na mesma fase: `server/prisma/schema.prisma` (com a migration escrita à mão e o `migrate deploy`), `.specs/game-data/architecture.md`, `client/core/data/catalog_schema.gd`, `server/prisma/seed-data/` e `server/src/catalog/catalog-tables.ts` (com a contagem no `catalog-tables.spec.ts` e no `database.e2e-spec.ts`).
