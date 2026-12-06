# 01. O campo de lajes nas salas de Arena

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [arena-rooms/01](../arena-rooms/01-arena-rooms.md), [first-arenas/01](../first-arenas/01-first-arenas.md)

## Contexto

Em 2026-12-01, o dono viu as três prévias e escolheu o campo calçado de lajes hexagonais (a C): "C, lajes hexagonais". As decisões estão no [README](README.md).

## Escopo

- A sala ganha o campo de luta, nos dados e na migration das 8 salas de Arena.
- O servidor monta o tabuleiro de uma luta numa sala a partir desse campo.
- A tela da luta desenha a sala e as lajes no lugar do chão de Explorar.
- O script das lajes, com uma laje para cada um dos 8 temas.

## Fora do escopo

- Editar o campo no F2 (fase 2). Até lá, o campo de uma sala nova se põe pelo painel do Supabase.
- O campo nas outras salas, como o Refúgio e a "Arena 1" que o dono montou.
- Obstáculos no campo, os NPCs da sala assistindo e as luzes da sala.

## Requisitos

- **RF-01:** A migration `room_field` acrescenta à tabela `interiors` cinco colunas, nulas por padrão:
  - `field_columns` e `field_rows` (smallint, de 4 a 16): o tamanho do tabuleiro;
  - `field_x` e `field_y` (smallint): o canto de cima à esquerda do tabuleiro, em pixels da sala;
  - `field_slab` (texto, `^[a-z0-9_]{1,40}$`): a laje.

  Um CHECK exige as cinco nulas ou as cinco preenchidas, e que o tabuleiro caiba na sala. A largura do tabuleiro é `field_columns × 32 + 16` px e a altura `(field_rows − 1) × 21 + 29` px. O Prisma e o seed seguem a migration.
- **RF-02:** A mesma migration dá o campo às 8 salas de Arena da `arena_rooms`, achadas pelo tile do campo no meio da sala (o nome muda no F2). Cada uma fica com 5×5, a laje do tema e o tabuleiro centrado no campo de lajes da planta (os quadrados 4 a 14 na largura). O `make_arena_field.py` calcula o `field_x` e o `field_y` e confere que o tabuleiro não cobre o tapete do Mestre nem o capacho. Antes de aplicar, confira que as salas 1169 e 1171 (first-arenas) estão entre as 8.
  - Os slugs das lajes: `stone` (Pedra), `brick` (Tijolo), `castle` (Castelo), `fortress` (Fortaleza), `blue` (Azul), `pink` (Rosa), `lilac` (Lilás) e `dark` (Sombria).
- **RF-03:** Na luta contra um Domador da ilha, o servidor procura a sala onde o NPC dele está posto (`interior_npcs`; se estiver em mais de uma, vale a primeira, pelo id). Na luta da Liga, vale a sala da Liga. Se essa sala tiver campo:
  - o tabuleiro é o `makeBoard` com as colunas e as linhas dele, sem o `rollBoardSize` nem o `biteBoard`;
  - as marcas da casa (`arenaMarkCells`) caem nesse tabuleiro como hoje.

  Sem sala ou sem campo, a luta sai como hoje.
- **RF-04:** A resposta da luta ganha `board.field_interior_id`, a sala do campo, ou `null`. Ele é guardado no `StoredBattle` e volta igual em toda resposta da mesma luta. A documentação em `/docs` descreve o campo.
- **RF-05:** O `make_arena_field.py` (`client/assets/interiors/`) grava, para cada tema, a folha `client/assets/interiors/slabs/<slug>.png`. As cores saem do tile do campo do tema (`THEMES[...]["field"]` do `make_arena_rooms.py`). A folha tem:
  - 4 lajes de 32×29 px, nos cantos do hexágono da luta divididos por 3. Cada laje tem o tom base do campo, a luz nas duas arestas de cima, a sombra nas duas de baixo e pintas das outras cores do tile, num tom levemente diferente nas 4;
  - a junta: o mesmo hexágono 2 px maior, na cor do campo escurecida.

  Sem transparência parcial. O script também grava a prévia de cada sala com o campo, como a prévia C.
- **RF-06:** Na tela da luta, com `field_interior_id`, o `BoardView`:
  - esconde o chão de Explorar (`HexMapView`), as decorações baixas, a luz da hora (`DayLightLayer`) e o escurecido de fora do tabuleiro (`BOARD_OUTSIDE`);
  - desenha embaixo de tudo a sala pelo `InteriorView`, na escala 3, sem os NPCs, com o canto do tabuleiro em (`field_x`, `field_y`) da sala;
  - desenha, por cima da sala e embaixo das marcas, a junta de cada hexágono e uma das 4 lajes, escolhida pela posição do hexágono, sempre a mesma.

  A sala vem pelo mesmo caminho da tela da sala (`GET /v1/interiors/:id`), que passa a mandar o `field` (as colunas, as linhas, o `x`, o `y` e a laje, ou nulo). A borda branca do tabuleiro não é desenhada na sala, porque a junta das lajes já a marca. Sem a sala, a luta segue no chão de Explorar. As marcas, os hexágonos acesos, a vez, os Ecobeasts, a abertura e a pinça continuam como são.
- **RF-07:** Salvar no F2 uma sala que encolheu e onde o campo não cabe mais apaga o campo dela, em vez de o banco recusar.

## Critérios de aceite

- [ ] Na Arena Garra e na Arena Colmeia, a luta contra cada Domador e contra o Mestre abre dentro da sala, com o tabuleiro de 5×5 em lajes da pedra da sala.
- [ ] Duas lutas seguidas na mesma sala têm o mesmo tabuleiro.
- [ ] A luta de Explorar e a luta contra um Domador do mapa saem como antes.

## Desenho técnico

- `server/prisma/migrations/<data>_room_field/migration.sql`, `server/prisma/schema.prisma` (`Interior`) e o seed das salas, se ele tiver as salas de Arena.
- `server/src/domain/board/board.ts` (o tabuleiro fixo, sem sorteio) e `board.spec.ts`.
- `server/src/board-battle/board-battle.service.ts` (`begin` recebe o campo; a sala do Domador e da Liga), `board-battle.dto.ts` (`field_interior_id`) e o `StoredBattle`.
- `client/assets/interiors/make_arena_field.py` e `client/assets/interiors/slabs/`.
- `client/screens/board_battle/board_view.gd` e `board_battle_screen.gd`. O `InteriorView` desenha a sala, e a `Interior` vem do catálogo da sala.

## Verificação

- No servidor: `lint`, `typecheck`, o teste do tabuleiro fixo e o e2e da luta contra um Domador numa sala com campo (o tabuleiro de 5×5, o `field_interior_id` e o mesmo tabuleiro na segunda luta) e numa sala sem campo.
- No cliente: o `--check-only` dos scripts mexidos e uma cena temporária (`client/zz_tmp_check`) que monta o `BoardView` com a Arena do Castelo e 4 Ecobeasts e fotografa. Depois, a pasta é apagada.

## Tarefas

- [x] O `make_arena_field.py`, as 8 lajes e as prévias.
- [x] A migration, o Prisma e o seed.
- [x] O tabuleiro do campo no servidor e o `field_interior_id`.
- [x] A sala e as lajes no `BoardView`.
- [x] A foto no jogo.

## Notas

- O dono renomeou duas salas no F2 (1169 virou Arena Garra e 1171 virou Arena Colmeia). Por isso a migration acha cada sala pelo tile do campo no meio dela, que é diferente em cada tema, e não pelo nome. As 8 salas, 1169 a 1176, ganharam o campo; o Refúgio e a "Arena 1" ficaram sem.
- O seed não tem as salas, então não mudou.
- A migration já foi aplicada no banco (`prisma migrate deploy`).
- A foto saiu de uma cena temporária com o `BoardView` na Arena Colmeia e na Arena Garra. As lajes, a junta e o tabuleiro de 5×5 caíram no campo de cada sala, entre o tapete do Mestre e o capacho.
- No `npm test`, três testes do gerador de mapa estouraram os 5 s com a suíte inteira e passam sozinhos; não têm relação com esta fase.
