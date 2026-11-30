# Créditos

As folhas de `main_home/` vêm do **Main Characters Home Free Top-Down Pixel Art Asset**, da craftpix.net, usado pela licença deles (https://craftpix.net/file-licenses/), o mesmo pacote das casas `big_house`, `small_house` e `small_townhouse` de `assets/props/`. Elas são cópias, sem mudar os pixels, dos arquivos da pasta `Tiled_files` do pacote (interiors/01):

- `walls_floor.png`: `walls_floor.png`.
- `interior.png`: `Interior.png`.
- `doors_windows.png`: `Doors_windows_animation.png` (o jogo só usa o primeiro quadro de cada animação).

A sala 1 nasceu do `Interior1.tmx` do mesmo pacote, convertido pelo `import_tmx.py`; depois, ela virou o hospital do Refúgio (interiors/04).

A folha `fdr/refuge.png` é montada pelo `fdr/make_refuge_sheet.py` com peças dos tilesets **Interior** (`FDR_Interior.png`) e **Laboratory** (`FDR_Laboratory_Tiles.png`) do pacote **Fantasy Dreamland Reborn**, da ElvGames, usado pela licença do pacote (o dono confirma a licença, como na village-pack): o piso, a parede rosa, o teto com a moldura creme, o estrado, o tapete, os armários, as cápsulas, as macas, as plantas e os sofás, copiados sem mudar os pixels e só realinhados aos 16 px. A máquina de cura são três cápsulas do laboratório lado a lado. A sala é montada pelo `fdr/make_refuge_room.py`.

As folhas `fdr/fdr_*.png` e `fd/fd_*.png` são cópias, sem mudar os pixels, dos tilesets de interior dos pacotes **Fantasy Dreamland Reborn** e **Fantasy Dreamland**, da ElvGames, usados pela licença dos pacotes (o dono confirma a licença, como na village-pack), copiadas pelo `copy_elvgames.py` (arena-rooms/01): do Reborn, `FDR_Interior`, `FDR_Dungeon`, `FDR_Castle_Tiles`, `FDR_Castle_Props`, `FDR_Laboratory_Tiles`, `FDR_Blacksmith` e `FDR_Caves`; do clássico, `u_fd_interior`, `FD_Dungeon`, `FD_Dungeon_Doors`, `FD_Castle`, `FD_Caves`, `FD_Dreams` e `FD_Dreams_Doors`. As 8 salas das Arenas são montadas com elas pelo `make_arena_rooms.py`.
