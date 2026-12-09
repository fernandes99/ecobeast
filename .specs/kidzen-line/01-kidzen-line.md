# 01. Linha do Kidzen

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [budflit-line/01](../budflit-line/01-budflit-line.md) (o mesmo caminho), [creature-roles](../creature-roles/), [creature-scale](../creature-scale/), [creature-faces](../creature-faces/), [day-phase-spawns](../day-phase-spawns/) e [biome-zones](../biome-zones/)

## Contexto

A linha nova do dono ([README](README.md#contexto)). Siga a [budflit-line/01](../budflit-line/01-budflit-line.md). Os números são _a revisar_ depois de jogar.

## Escopo

- A migração `20270226000002_kidzen_rarity`, que trocou a raridade de Comum (1), a do começo, pela que o dono pediu depois, e a `20270226000003_kidzen_balance`, que baixou a captura (de 75, 45 e 25) e a taxa do Kidzen (de 35 e 20) para a raridade nova, e a `20270226000004_kidzen_rarity_scale`, que a pôs na escala da [game-data/09](../game-data/09-rarity-rates.md): a captura do Kidzen 55 e a do Mantrock 35, e a Summitra com 2 na Montanha.
- A migração `20270226000000_kidzen_line`, com linhas novas em `species`, `species_elements`, `species_stats`, `species_traits`, `species_skills`, `evolutions`, `species_biomes`, `species_biome_zones` e `species_day_phases`.
- A arte: `client/assets/creatures/kidzen`, `mantrock` e `summitra`, cada uma com `front.png`, `face.png` e `explore/` (`sprites.py`, `idle.png` e `walk.png`), e os quadrados novos no `client/assets/creatures/faces.json`.
- A Summitra na tabela "Os papéis de hoje" da [creature-roles](../creature-roles/README.md#os-papéis-de-hoje).

## Requisitos

**Espécies**

- **RF-01:** Três espécies novas, com crescimento Médio (2) e `gender_ratio` 0.5, o Kidzen e o Mantrock Incomuns (2) e a Summitra Rara (3). O Mantrock evolui do Kidzen, e a Summitra do Mantrock.

  | id | slug | name | Elementos | XP | Captura | Altura (m) | Peso (kg) |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | 51 | `kidzen` | Kidzen | Psíquico (10) | 52 | 55 | 0.5 | 8.0 |
  | 52 | `mantrock` | Mantrock | Psíquico (10) | 138 | 35 | 0.9 | 35.0 |
  | 53 | `summitra` | Summitra | Psíquico (10), Terra (5) | 220 | 15 | 1.4 | 90.0 |

  Descrições do Bestiário:
  - **Kidzen:** "Fecha os olhos e cruza as patinhas para meditar como os mais velhos, mas espia com um olho só. Não aguenta ficar parado por muito tempo e logo sai pulando de pedra em pedra."
  - **Mantrock:** "Repete o mesmo mantra até as pedrinhas em volta dos chifres flutuarem. É teimoso: quando escolhe proteger alguém, finca os cascos e não sai da frente por nada."
  - **Summitra:** "Medita no ponto mais alto da montanha desde antes de o sol nascer. O anel de pedras atrás da cabeça vira escudo para quem está perto, e quem fica ao lado dela para de ter medo."

- **RF-02:** Um Suporte que aguenta o lado físico: o HP e a Defesa em destaque, os ataques baixos e a Velocidade média. Entre parênteses fica o Treino.

  | Espécie | HP | Atq | Def | Atq.E | Def.E | Vel | Total |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | Kidzen | 50 | 35 | 60 (1) | 45 | 55 | 55 | 300 |
  | Mantrock | 70 | 45 | 85 (2) | 55 | 75 | 70 | 400 |
  | Summitra | 95 | 60 | 110 (2) | 75 | 95 (1) | 85 | 520 |

- **RF-03:** As três têm Casca Dura (4) no slot 1, não oculto, e Brisa Ligeira (6) no slot 3, oculto.
- **RF-04:** As evoluções são as linhas 73 e 74 de `evolutions`, pelo gatilho `level` (1): 51 → 52 no nível 16 e 52 → 53 no nível 34.
- **RF-04b:** Antes de gravar, confira no banco os maiores ids de `species`, `evolutions`, `skills` e `skill_effects`. Em 2026-11-28 eram 50, 72, 131 e 93.

**Learnsets**

- **RF-05:** Por nível (método 1), com as Técnicas que já existem. As novas entram na [fase 2](02-summit-skills.md).

  | Nível | Kidzen | Mantrock | Summitra |
  | --- | --- | --- | --- |
  | 1 | Arremesso de Torrão (48) | Arremesso de Torrão (48) | Arremesso de Torrão (48) |
  | 9 | Nuvem de Poeira (47) | Nuvem de Poeira (47) | Nuvem de Poeira (47) |
  | 22 | — | Eco Mental (44) | Eco Mental (44) |
  | 26 | — | Palavra Guardada (46) | Palavra Guardada (46) |
  | 38 | — | — | Desabamento (50) |

**Onde e quando nascem**

- **RF-06:** As taxas em `species_biomes` e, por zona, em `species_biome_zones` (sem linha, a zona vale 100%).

  | Espécie | Montanha (5) | Pedra (3) |
  | --- | --- | --- |
  | Kidzen | 25 | 15 |
  | Mantrock | 10 | 5 |
  | Summitra | 2 | 1 |

  | Espécie | Rochedo (20) |
  | --- | --- |
  | as três | 200% |

- **RF-07:** Em `species_day_phases`, as três têm a Manhã (1), a Tarde (2) e o Final de tarde (3).

**Arte**

- **RF-08:** Os `front.png` são de 512×512, recortados pelo `crop_line.py` da imagem do dono (`art-source/kidzen/line.webp`; a Summitra, desde 2026-12-08, da `line_v2.webp`, de olhos abertos, a pedido do dono), que tira o fundo branco pela cor dos cantos. O Kidzen e o Mantrock olham quase de frente e a Summitra para a direita, então nenhuma foi espelhada; as pedras e os traços lilases soltos ficam com a forma mais perto, e a laje da Summitra fica com ela. Depois, o `make_faces.py` grava o `face.png` pelo quadrado do `faces.json`, posto à mão nos olhos, na marca e no começo dos chifres: `[145, 105, 230]`, `[185, 60, 230]` e `[225, 50, 190]`.

  ```bash
  python -I .claude/skills/creature-sprites/scripts/crop_line.py art-source/kidzen/line.webp kidzen mantrock -
  python -I .claude/skills/creature-sprites/scripts/crop_line.py art-source/kidzen/line_v2.webp - - summitra
  python -I .claude/skills/creature-sprites/scripts/make_faces.py
  ```

- **RF-09:** As folhas `idle.png` e `walk.png` seguem a skill `creature-sprites`, nas alturas da regra (`height_in_pixels`): **11 pixels** para o Kidzen (0,5 m), **17** para o Mantrock (0,9 m) e **25** para a Summitra (1,4 m). As três ficam de pé e andam nas quatro patas, pelo `rig`, com as diagonais juntas, e têm o contorno escuro por fora (`outline`), com as pedras flutuando contornadas de lilás, que sobem e descem 1 pixel fora do tempo do corpo:
  - o **Kidzen** (como o Ruvo) tem a cabeça grande, com os chifres em caracol para os lados, as orelhas caídas, a marca lilás e o focinho creme, e uma pedrinha ao lado;
  - o **Mantrock** tem as patas finas com uma pedra grudada, a gola creme, os chifres curvados para trás e duas pedras;
  - a **Summitra** tem os chifres longos em arco, os olhos violeta (fechados até 2026-12-08, quando o front mudou), a gola dourada com a gema, as faixas douradas nas patas e quatro pedras do anel, duas grandes e duas pequenas.

  O Kidzen fica de pé, e não sentado como na imagem, para andar no mapa como os outros; os pulinhos do walk ficaram de fora, porque o `rig` não sobe o corpo junto das patas.

## Critérios de aceite

- [x] `GET /v1/species/kidzen`, `/mantrock` e `/summitra` respondem 200, e `/v1/species/kidzen/evolutions` mostra as regras dos níveis 16 e 34.
- [x] `check_sheets.py` passa nas três pastas, com o servidor no ar.
- [x] O `godot --headless -d --path client --quit-after 240` roda sem erro de script, com o `CatalogValidator` aceitando o catálogo.
- [x] Os testes de unidade e e2e do servidor passam, menos as falhas antigas.
- [ ] No F1 e no Bestiário, as três espécies aparecem com o `front.png`, e o rosto aparece nas bolinhas da Home.
- [ ] No spawn de depuração de Explorar, as três formas ficam paradas e andam.
- [ ] O Kidzen aparece na Montanha do mapa sorteado, e à Noite não.

## Verificação

```bash
cd server && npx prisma migrate deploy && npm test && npm run test:e2e
python -I .claude/skills/creature-sprites/scripts/check_sheets.py client/assets/creatures/kidzen/explore
python -I .claude/skills/creature-sprites/scripts/check_sheets.py client/assets/creatures/mantrock/explore
python -I .claude/skills/creature-sprites/scripts/check_sheets.py client/assets/creatures/summitra/explore
godot --headless --path client --import
godot --headless -d --path client --quit-after 240
```
