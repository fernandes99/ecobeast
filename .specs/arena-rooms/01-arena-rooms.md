# 01. As folhas da ElvGames e as salas das Arenas

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [interiors](../interiors/), [arena-editor](../arena-editor/)

## Contexto

Ver o [README](README.md).

## Requisitos

- **RF-01:** `client/assets/interiors/copy_elvgames.py <pasta ElvGames>` copia as 14 folhas para `assets/interiors/fdr/` e `assets/interiors/fd/`, com os slugs `fdr_interior`, `fdr_dungeon`, `fdr_castle`, `fdr_castle_props`, `fdr_lab`, `fdr_blacksmith`, `fdr_caves`, `fd_interior`, `fd_dungeon`, `fd_dungeon_doors`, `fd_castle`, `fd_caves`, `fd_dreams` e `fd_dreams_doors`.
- **RF-02:** as folhas entram no fim de `InteriorTiles.SHEETS`, com o caminho em `SHEET_PATHS`, e a `InteriorPalette` as mostra numa lista, com um nome em português para cada uma.
- **RF-03:** `client/assets/interiors/make_arena_rooms.py <saída.sql> [pasta]` escreve o SQL das 8 salas e, com a pasta, uma prévia ampliada de cada uma (`arena_<n>.png`).
- **RF-04:** cada sala tem 19×16 quadrados e a porta em (9, 15). Bloqueiam a parede de cima, as laterais, a linha de baixo (menos a porta) e o pé dos braseiros, das colunas e dos orbes.
- **RF-05:** a migration `arena_rooms` insere as 8 salas em `interiors`, com os tiles, os objetos e os bloqueios, sem NPCs.

## Critérios de aceite

- [x] As 8 salas estão no banco depois do `migrate deploy` (ids 1169 a 1176), com 370 tiles e 12 objetos cada uma.
- [x] Uma cena sem janela (pasta temporária em `client/`, apagada no fim) desenha 3 salas pelo `InteriorView` com as folhas novas, e a paleta monta a lista das 18 folhas.
- [ ] O dono liga uma sala a um prédio, marca como Arena, põe os NPCs e entra nela no jogo.

## Desenho técnico

- `client/assets/interiors/copy_elvgames.py` e `client/assets/interiors/make_arena_rooms.py`.
- `client/ui/components/interior_tiles.gd`: `SHEETS` e `SHEET_PATHS`.
- `client/tools/interior_editor/interior_palette.gd`: a lista (`OptionButton`) no lugar das abas.
- `server/prisma/migrations/20270308000000_arena_rooms/migration.sql`: um bloco `DO` por sala, com o id do `RETURNING`.
- `client/assets/interiors/CREDITOS.md`: as folhas novas.

## Verificação

```bash
python client/assets/interiors/make_arena_rooms.py saida.sql previas/
cd server && npx prisma migrate deploy
```
