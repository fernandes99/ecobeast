# 01. Mipmaps nas ilustrações reduzidas

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** creature-faces, creature-fronts, skill-cooldown

## Contexto

O `CreaturePortrait` e o `BoardView` mostram o `front.png` de 512 px reduzido, o `CreatureFace` mostra o `face.png` de 128 px em círculos de 40 a 160 px, e o `BattleSkillButton` mostra o ícone da Técnica (256 px) a 112 px. Os três pedem o filtro "Linear com mipmaps" (o botão de Técnica pede o mais próximo), mas a maioria dessas imagens foi importada com `mipmaps/generate=false`, e a redução sai serrilhada ([README](README.md)).

## Escopo

- `mipmaps/generate=true` no `.import` de todo `client/assets/creatures/*/front.png`, `client/assets/creatures/*/face.png` e `client/assets/skills/*.png`, e a reimportação.
- O script `.claude/skills/creature-sprites/scripts/mipmaps.py`, que faz isso e diz quantos mudou, rodado depois do `--import` sempre que entrar um front, um rosto ou um ícone de Técnica novo.
- O passo 6 da skill `creature-sprites` ganha o `mipmaps.py` e a segunda importação.
- O ícone do `BattleSkillButton` com o filtro "Linear com mipmaps".

## Fora do escopo

- A pixel art da interface em escala quebrada ([02](02-pixel-snap.md)).
- Tirar os mipmaps dos 41 PNGs de pixel art que os têm.

## Requisitos

- **RF-01:** todo front, rosto e ícone de Técnica é importado com mipmaps.
- **RF-02:** o `mipmaps.py` liga os mipmaps nesses arquivos e não mexe em nenhum outro; rodado de novo, não muda nada.
- **RF-03:** o ícone de Técnica da luta é reduzido com o filtro "Linear com mipmaps".

## Critérios de aceite

- [ ] `grep -L "mipmaps/generate=true"` nos `.import` de fronts, rostos e Técnicas não lista nenhum arquivo.
- [ ] No celular, o rosto da equipe na Home, o front no detalhe do Ecobeast e o ícone da Técnica na luta saem lisos, sem degraus no contorno.

## Desenho técnico

- `mipmaps.py`: percorre os três padrões a partir de `client/`, troca `mipmaps/generate=false` por `true` no `.import` e imprime a contagem; quem roda faz `godot --headless --path client --import` depois.
- `client/screens/board_battle/battle_skill_button.tscn`: `texture_filter = 4` no nó `Icon`.
