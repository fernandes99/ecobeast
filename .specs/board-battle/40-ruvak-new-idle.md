# 40. O idle novo do Ruvak, do PixelLab

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [24](24-ruvak-idle.md) (o idle do Ruvak tirado de um zip do PixelLab)

## Contexto

Em 2026-11-23, o dono gerou o Ruvak de novo no PixelLab, no desenho do `front.png` refeito na [creature-fronts](../creature-fronts/README.md), e mandou a pasta: "veja essa pasta que é a do ruvak, pega as animações dele e atualize no ecobeast lá". A exportação veio em pastas (`Idle/animations/Idle/<direção>/frame_NNN.png`, `Idle/rotations/<direção>.png` e `metadata.json`), e não na folha única da [24](24-ruvak-idle.md). Ela traz o idle de 8 quadros só de frente (south) e nas diagonais descendo (south-east e south-west), e as 8 imagens paradas, em células de 64. O desenho tem 43 pixels de altura, contra 58 do idle de antes e 61 do walk do boneco.

## Escopo

- O `idle.png` da luta do Ruvak com a arte nova.
- O `idle_from_spritesheet.py` lendo também a exportação em pastas, com as trocas do `battle.json`.

## Fora do escopo

- O walk do Ruvak: continua o do boneco, maior e num estilo diferente, até o dono mandar o walk do PixelLab.
- As folhas do mapa (`explore/`) e o `front.png`.

## Requisitos

- **RF-01:** O `idle.png` do Ruvak tem as 5 linhas da [17](17-idle-facing.md): south e south-east com os 8 quadros do idle novo, e north, east e north-east com a imagem parada da direção (1 quadro), porque a exportação não traz o idle delas. A diagonal da esquerda continua a da direita espelhada no jogo.
- **RF-02:** A célula e a linha dos pés são as do `walk.png` (64 e 63), como na [24](24-ruvak-idle.md), RF-02.
- **RF-03:** O `idle_from_spritesheet.py` reconhece o zip de pastas (sem o `.json` da folha única) e escolhe cada vista como o `battle_sheets.py`, com o `art-source/<slug>/battle.json`. O do Ruvak é `{"idle": {"north": "rotation", "east": "rotation", "north-east": "rotation"}}`. Com o zip da folha única, o resultado não muda.
- **RF-04:** O zip do dono substitui o `art-source/ruvak/pixellab_idle.zip` (o de antes fica no histórico do git).

## Critérios de aceite

- [x] O jogo lê o Ruvak com o idle de 5 linhas (8, 1, 8, 1 e 1 quadros), na célula de 64, com os pés na linha 63.
- [x] O zip antigo, rodado na ferramenta nova, dá o mesmo `idle.png` de antes.
- [ ] O dono vê o Ruvak na luta com F5.

## Desenho técnico

**Criar:** `art-source/ruvak/battle.json`.

**Alterar:** `art-source/ruvak/pixellab_idle.zip`, `client/assets/creatures/ruvak/battle/idle.png`, `.claude/skills/creature-sprites/scripts/idle_from_spritesheet.py` e a seção das folhas da luta na skill.

```bash
python -I .claude/skills/creature-sprites/scripts/idle_from_spritesheet.py ruvak art-source/ruvak/pixellab_idle.zip
```

## Resultado da verificação

Em 2026-11-23: com o zip antigo, a ferramenta escreveu o mesmo `idle.png`, sem diferença no git. Com o zip novo, escreveu o `idle.png` de 512 × 320, e um teste sem janela do `BattleSheets` leu a célula de 64, os pés na 63 e o idle com 8, 1, 8, 1 e 1 quadros. Parado depois de andar, o Ruvak fica menor que andando (43 contra 61 pixels), porque o walk ainda é o do boneco. Falta o dono ver na luta com F5.
