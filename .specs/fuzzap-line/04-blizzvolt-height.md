# 04. O Blizzvolt mais alto

- **Status:** concluída
- **Depende de:** [01-fuzzap-line](01-fuzzap-line.md) e [creature-scale](../creature-scale/)

## Contexto

A [01](01-fuzzap-line.md) deu ao Blizzvolt 0,9 m (RF-01) e 17 pixels nas folhas do mapa (RF-09). Em 2026-12-07, o dono pediu: "Aumente o blizzvolt, quero que ele tenha 1,1".

## Escopo

- A migration `blizzvolt_height`: o Blizzvolt (id 42) passa a ter 1,1 m.
- As folhas `idle.png` e `walk.png` do mapa do Blizzvolt, na altura nova.

## Fora do escopo

- O peso (45 kg) e os números da luta: a altura só muda o tamanho na tela.
- As folhas da luta (`battle/`), que ainda não existem. Pela regra da [board-battle/41](../board-battle/41-battle-sprite-size.md), o canvas do PixelLab dele passa de 64 para **80**.

## Requisitos

- **RF-01:** Em `species`, o id 42 tem `height_m` 1.1.
- **RF-02:** As folhas do mapa do Blizzvolt têm **20 pixels** de altura, pela regra da skill `creature-sprites` (`arredondar(1,1 × 25 / 1,70 + 4)`). O desenho cresce sem ampliar os pixels, com o `stretched`: uma linha a mais na cabeça, no corpo e nas pernas, que continuam longas.

## Critérios de aceite

- [x] O `GET /v1/species/blizzvolt` mostra a altura 1.1.
- [x] O `check_sheets.py` passa na pasta do Blizzvolt, com o servidor no ar.
- [ ] No spawn de depuração de Explorar, o Blizzvolt fica parado e anda, mais alto que antes.

## Verificação

```bash
cd server && npx prisma migrate deploy
python -I .claude/skills/creature-sprites/scripts/check_sheets.py client/assets/creatures/blizzvolt/explore
godot --headless --path client --import
```

Em 2026-12-07, a migration foi aplicada (`prisma migrate deploy`), a API deu 1.1 e o `check_sheets.py` passou com 20 pixels nas duas folhas.
