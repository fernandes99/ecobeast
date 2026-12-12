# 06. As pedras do mar e os Nenúfares

- **Status:** concluída em 2026-12-12 (falta o dono conferir no F2 e em Explorar)
- **Depende de:** [03-decoration-art](03-decoration-art.md), [giant-rocks](../giant-rocks/), [sea-life](../sea-life/), [coast-rivers](../coast-rivers/)

## Contexto

Ver o [README](README.md#contexto). Duas coisas da água:

- O dono pediu, na Água profunda, "varias pedras grandes lá (que até bloqueiam)". Já existe o Rochedo da Água profunda (`wdeep_rocks`, id 28), com poucas colunas de pedra (`sea_stack`) e pedras (`sea_rock`). Esta fase o reforça com pedras gigantes que bloqueiam.
- Os Nenúfares "deve existir apenas nos LAGOS e não pode existir nos rios ou mares".

## Escopo

- As pedras gigantes do mar como peças soltas que bloqueiam, sorteadas no Rochedo da Água profunda.
- A zona Nenúfares, só nos lagos do mapa sorteado.

## Fora do escopo

- O Domador nadar ou entrar na água funda: hoje a água bloqueia, e o bloqueio das pedras passa a valer quando ele puder (`skill-tree`, a montaria do roadmap).

## Requisitos

- **RF-01:** As pedras gigantes do mar, aprovadas na prévia da [fase 02](02-decoration-preview.md), viram 3 tipos de peça solta (a coluna alta, com 2 variantes, o arco e o grupo de pedras: `sea_column`, `sea_arch` e `sea_boulders` no `make_zones.py`; no arco, só as pernas bloqueiam), com a linha de bloqueio no pé, na categoria Mar do F2, com as outras peças do mar. A parte que fica embaixo da água segue a cor da água funda.
- **RF-02:** No mapa sorteado, no `placeZoneProps` da [fase 05](05-shipwreck.md) (depois de `assignZones`), um sorteio próprio (`seed ^ SEA_ROCKS_SALT`) passa pelos hexágonos do `wdeep_rocks` e põe uma pedra gigante com a chance `SEA_ROCK_CHANCE` (0,4, _a revisar_), como as pedras da Montanha ([giant-rocks/02](../giant-rocks/02-generated-rocks.md)), sem cair em cima de outra peça nem de uma ponte.
- **RF-03:** A receita do `wdeep_rocks` sobe a chance das colunas e das pedras de hoje (`sea_stack` 0,25, `sea_rock` 0,25, _a revisar_), para a zona ficar cheia de pedras.
- **RF-04:** A migration insere a zona `wshallow_lilies` (Água rasa, "Nenúfares", `share` 0), e `HexDecorations.RECIPES` ganha a receita dela, com o `lily_pad` e o `seagrass`, aprovada na cena da fase 02.
- **RF-05:** O gerador passa a devolver os lagos separados dos rios (`GeneratedMap.lakes`, com as lagoas das nascentes, e `GeneratedMap.rivers`; hoje os dois vêm juntos em `inland`), e os três lugares que chamam `assignZones` os passam para ela. Nos lagos, os hexágonos de Água rasa de ruído mais baixo, até 40% de cada lago (_a revisar_), ficam nos Nenúfares; o resto do lago continua no Lago. Os rios, o mar, a Água profunda e o lago da Geleira nunca têm Nenúfares.
- **RF-06:** Nas ilhas, a ferramenta Zona oferece os Nenúfares só nos hexágonos de Água rasa. O dono decide onde pinta.

## Decisões da implementação

- **A arte:** o `make_zones.py` grava também, em `client/assets/props/`, `sea_column/1.png` e `2.png`, `sea_arch/1.png` e `sea_boulders/1.png`, as da prévia, com as linhas do pé medidas pela `Rock.image` das pedras gigantes (no arco, uma em cada perna).
- **A migration `sea_landmarks`:** a zona 70 (`wshallow_lilies`, `share` 0) e os tipos 240 (`sea_column`, 2 variantes), 241 (`sea_arch`) e 242 (`sea_boulders`), na categoria Mar, com as linhas do pé.
- **As pedras:** no `placeZoneProps`, depois do casco e das tocas, com o sorteio próprio `seed ^ SEA_ROCKS_SALT`, para o casco e as tocas não mudarem. Em 40 mapas, saem cerca de 0,16 pedra por hexágono do Rochedo (a chance é 0,4, e uma não encosta na outra).
- **As pontes:** o `placeZoneProps` passou a evitar todo hexágono por onde uma ponte passa, e não só as duas pontas (`bridgeHexes`, de 8 em 8 pixels pela linha). As pedras do mar também não ficam ao lado da ponte, porque a arte delas é bem mais larga que o pé.
- **Os lagos:** o `GeneratedMap` ganhou `lakes`, só os lagos e as lagoas das nascentes. O `inland` continua com os lagos e os rios juntos, porque o Lago, o Brejo e o lixo usam os dois; os rios são o `inland` menos os `lakes`, sem um campo próprio.
- **Os Nenúfares:** `lilyTiles` em `map-zones.ts`, o último argumento de `assignZones`, com até `LILY_SHARE` (0,4) da Água rasa de cada lago, os de ruído mais baixo, fora do lago da Geleira.
- **As ilhas:** a ferramenta Zona já só pinta uma zona no bioma dela, então os Nenúfares saem só na Água rasa, sem mudança (RF-06).
- **A receita do Rochedo** é a aprovada na prévia: `sea_stack` 0,25, `sea_rock` 0,25 e `kelp` 0,05.
- **Os testes:** `map-zone-props.spec.ts` (as pedras na zona, a chance e a ponte) e `map-zones.spec.ts` (os Nenúfares num lago, num rio, no mar e no lago gelado feitos à mão, e em 3 mapas sorteados). O `map-zones.spec.ts`, que gera muitos mapas, ganhou o limite de 20 s por teste (`vi.setConfig`).
- **Fotos:** as pedras do mar e os Nenúfares em 3 mapas sorteados, desenhados pelo `HexMapView`, foram ao dono.

## Critérios de aceite

- [x] Em 5 seeds com mar, os hexágonos de `wdeep_rocks` têm pedras gigantes perto da chance pedida, e nenhuma fora da zona.
- [x] Em 20 seeds com lagos e rios, os Nenúfares aparecem só em Água rasa de lago, nunca num rio, no mar ou no lago da Geleira.
- [x] O mapa de uma seed tem o mesmo terreno de antes, hexágono por hexágono.
- [ ] No F2 e em Explorar, as pedras gigantes do mar aparecem e bloqueiam pela linha do pé.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e a suíte e2e passam, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `server/src/domain/exploration/map-zone-props.ts` (da fase 05): as pedras do mar, com os testes.
- `server/src/domain/exploration/map-generator.ts`: os lagos e os rios em `GeneratedMap`.
- `server/src/domain/exploration/map-zones.ts`: os lagos separados dos rios em `assignZones` e nas chamadas dela.
- A migration da zona e dos tipos de peça, e a arte das pedras pelo `make_zones.py`.
- `res://ui/components/hex_decorations.gd`: as receitas.

## Tarefas

- [x] As pedras gigantes do mar como peças, com o bloqueio.
- [x] O sorteio das pedras no Rochedo da Água profunda, com os testes.
- [x] A zona Nenúfares, os lagos separados dos rios e os testes.
- [ ] A conferência no F2 e em Explorar.
