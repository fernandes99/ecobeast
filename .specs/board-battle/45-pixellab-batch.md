# 45. As folhas da luta que chegam do PixelLab

- **Status:** concluída: todo Ecobeast do catálogo tem as folhas da luta desde 2026-12-08, conferidas pelo dono na luta
- **Depende de:** [07](07-battle-sprites.md), [17](17-idle-facing.md), [41](41-battle-sprite-size.md), [42](42-ruvo-line-pixellab.md)

## Contexto

Em 2026-11-28, o dono começou a mandar os zips do PixelLab dos Ecobeasts que já têm as animações da luta: "Vou te mandando os zips dos ecobeasts que já animações para batalha, vai colocando elas no projeto". Os primeiros foram os da linha da Nilu (Nilu, Nilgar e Nilgorr), na exportação em pastas (`Idle/animations/<Idle|Walking>/<direção>/`, `Idle/rotations/` e `metadata.json`), com o idle e o walk nas 8 direções.

## Escopo

- Cada zip em `art-source/<slug>/pixellab.zip`, como veio, e as folhas `idle.png` e `walk.png` em `client/assets/creatures/<slug>/battle/`, pelo `battle_sheets.py`, com os `.import` do Godot.
- A tabela abaixo, com uma linha por Ecobeast que chegar.

## Fora do escopo

- Mudar o jogo: o `BattleSheets` acha as folhas pelo slug, e quem as ganha deixa de usar o `front.png` reduzido na luta.
- Gerar no PixelLab, que gasta os créditos do dono.

## Requisitos

- **RF-01:** Antes de gerar as folhas, o zip passa no `check_battle.py <slug> <zip>`, com o canvas da regra da [41](41-battle-sprite-size.md). Um zip fora da regra não entra: Claude avisa o dono.
- **RF-02:** As folhas saem com as 5 vistas do idle e do walk quando o zip tem as 8 direções. Uma animação com outro nome, ou uma vista sem animação, se resolve pelo `art-source/<slug>/battle.json`, como na [43](43-custom-pixellab.md).

| Ecobeast | Chegou em | Canvas | Célula | Altura do idle / walk | Largura do idle / walk |
| --- | --- | --- | --- | --- | --- |
| Nilu | 2026-11-28 | 48 | 60 | 37 / 37 px | 41 / 41 px |
| Nilgar | 2026-11-28 | 64 | 76 | 55 / 55 px | 54 / 65 px |
| Nilgorr | 2026-11-28 | 80 | 104 | 69 / 71 px | 77 / 72 px |
| Puffcoo | 2026-11-28 | 48 | 60 | 40 / 39 px | 38 / 38 px |
| Hushling | 2026-11-28 | 48 | 68 | 44 / 45 px | 43 / 48 px |
| Ingot | 2026-11-28 | 80 | 108 | 66 / 67 px | 74 / 74 px |
| Crag | 2026-11-28 | 80 (a regra pede 64) | 100 | 58 / 64 px | 66 / 64 px |
| Clod | 2026-11-28 | 48 | 64 | 40 / 41 px | 43 / 42 px |
| Tidebud | 2026-11-28 | 48 | 56 | 41 / 41 px | 27 / 27 px |
| Fuzzap | 2026-12-07 | 48 | 64 | 41 / 41 px | 45 / 46 px |
| Blizzvolt | 2026-12-07 | 80 | 104 | 64 / 68 px | 67 / 74 px |
| Snelt | 2026-12-07 | 48 | 56 | 40 / 40 px | 37 / 37 px |
| Smeltrudge | 2026-12-07 | 64 | 84 | 61 / 60 px | 57 / 57 px |
| Magmollusk | 2026-12-07 | 80 | 112 | 78 / 78 px | 72 / 74 px |
| Glimshell | 2026-12-07 | 48 | 64 | 37 / 38 px | 44 / 43 px |
| Lumoshell | 2026-12-07 | 64 | 80 | 50 / 51 px | 57 / 58 px |
| Prismback | 2026-12-07 | 80 | 100 | 66 / 66 px | 69 / 69 px |
| Veilmoth | 2026-12-07 | 48 | 60 | 39 / 39 px | 46 / 46 px |
| Gatemoth | 2026-12-07 | 80 | 104 | 76 / 76 px | 82 / 82 px |
| Sandlurk | 2026-12-07 | 48 | 60 | 37 / 37 px | 42 / 43 px |
| Pouchmend | 2026-12-07 | 80 | 104 | 74 / 74 px | 51 / 55 px |
| Umbrantis | 2026-12-07 | 80 | 96 | 67 / 68 px | 54 / 56 px |
| Solantis | 2026-12-07 | 80 | 96 | 70 / 72 px | 56 / 66 px |
| Hopling | 2026-12-07 | 64 (a regra pede 48) | 84 | 60 / 60 px | 43 / 47 px |
| Summitra | 2026-12-08 | 80 | 88 | 63 / 65 px | 54 / 58 px |
| Mantrock | 2026-12-08 | 64 | 80 | 56 / 58 px | 47 / 63 px |
| Kidzen | 2026-12-08 | 48 | 64 | 44 / 45 px | 35 / 36 px |
| Bloomarch | 2026-12-08 | 80 | 92 | 64 / 64 px | 60 / 66 px |
| Buzzwork | 2026-12-08 | 64 | 76 | 55 / 56 px | 38 / 44 px |
| Bumbit | 2026-12-08 | 48 | 52 | 35 / 35 px | 34 / 34 px |
| Galafly | 2026-12-08 | 80 | 100 | 72 / 72 px | 75 / 75 px |
| Cheerwing | 2026-12-08 | 48 | 64 | 44 / 44 px | 44 / 44 px |
| Budflit | 2026-12-08 | 48 | 56 | 40 / 40 px | 40 / 40 px |
| Toxbloom | 2026-12-08 | 64 | 76 | 52 / 53 px | 52 / 56 px |
| Nectoad | 2026-12-08 | 48 | 56 | 38 / 37 px | 35 / 37 px |
| Dunestrike | 2026-12-08 | 80 | 112 | 68 / 66 px | 71 / 77 px |

O idle do Tidebud é o walk dele, a pedido do dono ("a mesma animação de walk vai ser para o idle dele"): o `art-source/tidebud/battle.json` aponta as 5 vistas do idle para a animação `walk`, de 9 quadros. Ele flutua, então parado e andando têm o mesmo balanço.

Em 2026-12-07, o dono pediu: "Veja todos que já tem animações do battle do pixellab e coloque no projeto". Claude listou os personagens da conta do PixelLab e baixou o zip de cada um que ainda não tinha folha de luta. Os 15 acima, de Fuzzap a Hopling, entraram com `export_asset`, que dá um link sem chave. Quatro precisaram de um `battle.json`:

- **Fuzzap:** o idle se chama `Stand_in_place_rhythmically_puffing_the_fur_while`, sem "idle" no nome.
- **Veilmoth e Gatemoth:** só têm uma animação, a de voo (`Flying` e `Slowly_beat_the_wings_in_a_wide_rhythmic_arc_while`, de 9 quadros), usada no idle e no walk, como no Owlume e no Arbornix.
- **Magmollusk:** o walk veio sem a vista de costas (north), que o tabuleiro não usa; ela fica com a imagem parada (`"rotation"`).

O Hopling veio no canvas de 64, e a regra pede 48 para os 0,6 m dele. O dono decidiu usar assim mesmo ("Usar assim mesmo"), e o `art-source/hopling/battle.json` guarda o canvas aceito. O walk dele de lado (east e west) veio com o fundo cinza-escuro (41, 41, 41) opaco: no zip guardado, essa cor foi tirada dos 16 quadros, partindo das bordas de cada um, sem tocar no desenho.

Ficaram de fora o Dunestrike, que só tem o idle (o dono vai gerar o walk: "Esperar o walk"), e o personagem "Idle" de 48 px, um sapo que ainda não tem o walk.

Em 2026-12-08, o dono avisou: "finalizei as animações de batalha de todos os ecos que tem no projeto ali no pixellab, pode trazer todos para o projeto?". Claude baixou os 12 que ainda não tinham folha de luta, de Summitra a Dunestrike na tabela, e todos passaram no `check_battle.py` com o canvas da regra. Com eles, todo Ecobeast do catálogo tem as folhas da luta.

- **Budflit, Bumbit, Cheerwing e Galafly:** só têm a animação de voo, de 9 quadros, usada no idle e no walk pelo `battle.json`, como no Veilmoth e no Gatemoth.
- **Kidzen:** o zip tem dois estados, o `Idle`, só com as imagens paradas, e o `small_young_mountain`, com o `idle_breathing` e o `Walking`. As folhas saem do segundo, sem `battle.json`, porque o `battle_sheets.py` lê as animações de qualquer estado.
- **Dunestrike:** chegou com o walk que faltava.
- **Nectoad:** a animação a mais, de agachar, fica de fora. O idle do Bloomarch não tem a vista north-west, que o tabuleiro não usa.

O zip do Crag veio no canvas de 80, e a regra pede 64 para o 1,0 m dele, então ele fica quase do tamanho do Ingot (66 px). O dono decidiu usar assim mesmo ("Usar assim mesmo"), e o `check_battle.py` dele falha só no canvas, como exceção aceita.

## Critérios de aceite

- [x] O `check_battle.py` passa em cada Ecobeast da tabela, menos no canvas do Crag (a exceção acima); o do Hopling passa pelo canvas aceito no `battle.json`.
- [x] As folhas têm 5 linhas e 8 quadros por linha.
- [x] O dono vê cada um na luta (pela luta de teste do F1, para quem não aparece cedo); conferido em 2026-12-08.

## Verificação

```bash
cd server && npm run start:dev
python -I .claude/skills/creature-sprites/scripts/check_battle.py <slug> art-source/<slug>/pixellab.zip
python -I .claude/skills/creature-sprites/scripts/battle_sheets.py <slug>
python -I .claude/skills/creature-sprites/scripts/check_battle.py <slug>
godot --headless --path client --import
```
