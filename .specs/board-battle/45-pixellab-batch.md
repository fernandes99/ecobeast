# 45. As folhas da luta que chegam do PixelLab

- **Status:** em andamento (o dono manda os zips aos poucos)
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

O idle do Tidebud é o walk dele, a pedido do dono ("a mesma animação de walk vai ser para o idle dele"): o `art-source/tidebud/battle.json` aponta as 5 vistas do idle para a animação `walk`, de 9 quadros. Ele flutua, então parado e andando têm o mesmo balanço.

O zip do Crag veio no canvas de 80, e a regra pede 64 para o 1,0 m dele, então ele fica quase do tamanho do Ingot (66 px). O dono decidiu usar assim mesmo ("Usar assim mesmo"), e o `check_battle.py` dele falha só no canvas, como exceção aceita.

## Critérios de aceite

- [x] O `check_battle.py` passa em cada Ecobeast da tabela, menos no canvas do Crag (a exceção acima).
- [x] As folhas têm 5 linhas e 8 quadros por linha.
- [ ] O dono vê cada um na luta (pela luta de teste do F1, para quem não aparece cedo).

## Verificação

```bash
cd server && npm run start:dev
python -I .claude/skills/creature-sprites/scripts/check_battle.py <slug> art-source/<slug>/pixellab.zip
python -I .claude/skills/creature-sprites/scripts/battle_sheets.py <slug>
python -I .claude/skills/creature-sprites/scripts/check_battle.py <slug>
godot --headless --path client --import
```
