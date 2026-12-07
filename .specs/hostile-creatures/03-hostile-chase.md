# 03. A perseguição no Explorar

- **Status:** concluída (conferida pelo dono no jogo em 2026-12-07)
- **Depende de:** [01](01-hostile-rules.md) (o `hostile` do spawn e o `spawn_id` da luta) e [02](02-hostile-icons.md) (o `AlertMarker`)

## Contexto

Ver o [README](README.md), onde estão as decisões e os números. Esta fase põe a perseguição no jogo: o hostil percebe o Domador, avisa, persegue, desiste ou encosta e abre a luta.

O que esta fase usa:

- `res://screens/exploration/exploration_screen.gd`: os selvagens do mapa (`_map.creatures`, `_wild_sprites`, `_refresh_wild_sprites`), a posição do Domador (`_player_coord`, `_player_point`), as travas (`_challenger`, `_in_talk()`, `_overlay_open()`, `_story_busy()`, `_showing_whole_map`, `_loading`, `_teleporting`), a equipe (`_has_team()`), a luta (`_open_battle`, que passa pelo `LeagueGuard.confirm` e pelo `BattleIntro.cover`) e a volta da luta (`_on_visibility_changed`, que tira o Ecobeast enfrentado pelo `Session.take_fought_spawn()`).
- `res://ui/components/wandering_sprite.gd`: o passeio dentro do hexágono (`wander_in`, `WALK_SPEED` 18, `_follow_depth`).
- `res://ui/components/npc_sprite.gd`: o andar por um caminho de hexágonos (`walk_to`, com `_map.path_to_any(coord, goals, Vector2.INF, false)` e `_view.surface_center`), que o `CreatureSprite` não tem.
- `res://domain/models/exploration_map.gd`: `distance`, `neighbors`, `is_blocked_hex` (água que não é vau) e `path_to_any`.
- `res://screens/exploration/walk_route.gd`: `WALK_SPEED` (130), a velocidade do Domador.

## Escopo

- O `hostile` no `MapCreature` e o `spawn_id` na luta selvagem.
- O andar por um caminho no `CreatureSprite`.
- O `HostileWatch`, que cuida de todos os hostis à vista.
- A luta ao encostar, as pausas, a desistência ao sair da cena.
- As linhas do Debug de Explorar.

## Fora do escopo

- O que o [README](README.md) põe fora do escopo.
- Mudar o Procurar.

## Requisitos

**Dados e luta**

- **RF-01:** O `MapCreature` ganha `hostile: bool`, lido de `"hostile"` (falso sem o campo).
- **RF-02:** `start_board_wild_battle(coord: Vector2i, god: bool = false, spawn_id: int = 0)` no `GameService`, no `ApiGameService` (manda `spawn_id` só quando > 0) e no `Session` (o mesmo parâmetro). A tela da luta lê `spawn_id` dos parâmetros e repassa.
- **RF-03:** `Session.debug_spawn(species_id: int, coord: Vector2i, hostile: bool = false)`, que manda `hostile: true` só quando ligado.

**O andar do hostil**

- **RF-04:** O `CreatureSprite` ganha o andar por um caminho: `follow(path: Array[Vector2i], speed: float)`, que para o passeio e anda de centro em centro (`surface_center`) virado para onde vai, com a folha `walk`, e com a velocidade medida com a altura esticada, como a do Domador (`WalkRoute.world`); `is_following() -> bool`; `halt(direction)`, que para no lugar com a folha `idle`, virado para `direction`; `wander_from(coord: Vector2i)`, que recomeça o passeio no hexágono dos pés; e `return_home(coord)`, que volta na hora ao hexágono de casa. O `foot_coord() -> Vector2i` diz o hexágono onde estão os pés, e o `flat_point()` o ponto deles no plano.
- **RF-05:** Os números ficam em constantes do `HostileWatch` (_a revisar_): `SIGHT := 3`, `WARN_SECONDS := 3.0`, `CHASE_SPEED_SHARE := 0.8` (de `WalkRoute.WALK_SPEED`), `LOSE_DISTANCE := 5`, `LEASH := 6`, `LOST_SECONDS := 1.5`, `REST_SECONDS := 8.0`.

**O HostileWatch**

- **RF-06:** `class_name HostileWatch extends Node`, em `res://screens/exploration/hostile_watch.gd`, filho da tela de Explorar. Ele guarda um estado por hostil com sprite: `IDLE`, `WARN`, `CHASE`, `CAUGHT` (encostou e a luta está abrindo), `LOST`, `RETURN` e `REST`, e põe um `AlertMarker` em cima do sprite em `WARN` (WARN), `CHASE` (CHASE) e `LOST` (LOST), sem ícone nos outros. O sprite que sai do mapa (`_refresh_wild_sprites` ou a luta) leva o estado junto.
- **RF-07:** `IDLE` → `WARN`: o hostil passeando em casa, com o Domador a até `SIGHT` hexágonos do hexágono de casa, com equipe (`_has_team()`).
- **RF-08:** `WARN`: o hostil para virado para o Domador. Se o Domador passa de `SIGHT`, volta a `IDLE` sem "?". Passados `WARN_SECONDS` com o Domador ainda a até `SIGHT`, vai para `CHASE`.
- **RF-09:** `CHASE` em terra (casa que não é `is_blocked_hex`): anda a `CHASE_SPEED_SHARE × WalkRoute.WALK_SPEED` pelo caminho do `path_to_any` do hexágono dos pés até o hexágono do Domador (os pontos são os `surface_center` dos hexágonos, e o último é o ponto do Domador), refeito cada vez que o Domador muda de hexágono.
- **RF-10:** `CHASE` na água (casa `is_blocked_hex`): o caminho só passa por hexágonos `is_blocked_hex`, por um método novo `ExplorationMap.water_path(from: Vector2i, goals: Dictionary[Vector2i, bool], home: Vector2i, radius: int) -> Array[Vector2i]` (busca em largura pelos vizinhos bloqueados, até `radius` de casa; `LEASH - 1` na perseguição), com o `water_region` para achar a água mais perto do Domador. O alvo são os hexágonos de água vizinhos ao do Domador. Sem nenhum alcançável, o alvo é o hexágono de água ligado ao dele mais perto do Domador, onde ele para e espera, ainda em `CHASE`.
- **RF-11:** Encostar, em terra: os pés no hexágono do Domador, ou num vizinho de onde se sobe até ele (`can_step`), sem parede no meio (`crosses_wall`) e a menos de meio hexágono do ponto do Domador (metade da distância entre os `HexMapView.flat_center` de dois vizinhos). Na água: o hostil para num hexágono vizinho ao do Domador. Em terra, sem caminho até o Domador (um penhasco, uma ilhota), ele desiste na hora (`LOST`); na água, espera.
- **RF-12:** Ao encostar, o `HostileWatch` emite `caught(creature_id: int)`. A tela para o Domador (`_halt_steering()` e o fim do caminho de toque), volta os outros hostis a `IDLE` em casa, sem "?" (`reset_all(except_id)`), e abre a luta: `_open_battle({"coord": _player_coord, "spawn_id": creature_id}, &"wild")`. Enquanto a luta abre (o aviso da Liga, a entrada), o `_can_act` é falso (`_opening_battle`): ninguém anda, e um segundo `_open_battle` é recusado. Com um hostil em `CAUGHT`, outro que encoste só para.
- **RF-13:** O `_open_battle` passa a devolver `bool` (falso quando o `LeagueGuard` ou o `BattleIntro` recusam). Recusada a luta, ou com erro do servidor na tela da luta, o hostil vai para `LOST`. O erro aparece como as outras recusas de luta.
- **RF-14:** `CHASE` → `LOST`: o Domador a mais de `LOSE_DISTANCE` do hexágono dos pés, ou os pés a `LEASH` hexágonos de casa.
- **RF-15:** `LOST`: para no lugar com o "?" por `LOST_SECONDS`, depois `RETURN`.
- **RF-16:** `RETURN`: anda de volta ao hexágono de casa a `WanderingSprite.WALK_SPEED`, pelo mesmo caminho da terra ou da água; sem caminho, volta na hora (`return_home`). Chegando, `wander_from` em casa e `REST`.
- **RF-17:** `REST`: passeia em casa sem perceber ninguém por `REST_SECONDS`, depois `IDLE`.
- **RF-18:** Pausa: com a tela fora da árvore, carregando, no mapa grande, com desafio de Domador NPC, conversa, caixa de fala, painel por cima, cena da história ou teleporte, nenhum hostil fora de casa anda nem conta tempo; quem está em `IDLE` ou `REST` segue passeando em casa, como os outros selvagens. O ícone continua.
- **RF-19:** Ao entrar numa sala, viajar, sair de Explorar, teleportar ou rodar uma ação de NPC (`_run_action_type`), quem saiu de casa volta a `IDLE` nela, na hora, sem "?" (`reset_all()`); quem está em `IDLE` ou `REST` fica onde está.
- **RF-20:** Depois de uma luta que abriu (`_fought`), o Ecobeast enfrentado já saiu do mapa (como hoje); um hostil em `CAUGHT` que continua no mapa (a luta não era com ele, ou deu erro) vai para `LOST`, e os outros fora de casa voltam a `IDLE` nela (`return_from_battle()` no `_on_visibility_changed`).
- **RF-21:** `HostileWatch.enabled`: desligado, todos voltam a `IDLE` em casa e ninguém percebe ninguém.

**Debug de Explorar (F4)**

- **RF-22:** A aba Spawn ganha a chave "Hostis ligados" (ligada ao abrir; liga e desliga o `HostileWatch.enabled`) e a chave "Spawn hostil": ligada, o Ecobeast escolhido na lista de spawn nasce hostil (`debug_spawn(..., true)`) no primeiro hexágono a 4 do Domador onde se anda (ou de água, se não houver), para ele ver o aviso.

## Critérios de aceite

- [ ] Com "Spawn hostil", o Ecobeast nasce a 4 hexágonos. Chegando a 3, aparece o "!" amarelo e ele para virado para o Domador.
- [ ] Afastando-se durante o aviso, o "!" some sem "?".
- [ ] Ficando parado 3 segundos, o "!" fica vermelho e ele persegue, desviando da água e das paredes.
- [ ] Correndo (toque ou joystick todo inclinado), o Domador abre distância. A mais de 5 hexágonos, ou com o hostil a 6 de casa, aparece o "?", ele volta para casa e, nos 8 segundos seguintes, não percebe o Domador.
- [ ] Deixando-se alcançar, a luta selvagem abre contra aquele Ecobeast, com a entrada e a música de selvagem. Depois da luta, ele não está mais no mapa.
- [ ] Com dois hostis atrás do Domador, o primeiro que encosta abre a luta, e o outro volta para casa.
- [ ] Um hostil da água nada pela água ligada à dele, espera na água mais perto quando o Domador está longe da margem e abre a luta quando o Domador para na margem ao lado dele.
- [ ] Abrir o Menu, conversar com um NPC ou abrir o mapa grande congela a perseguição, e fechar continua de onde parou.
- [ ] Entrar numa sala durante a perseguição faz o hostil voltar para casa sem "?".
- [ ] Com uma tentativa da Liga aberta, ser alcançado pergunta como hoje, e recusar faz o hostil mostrar o "?" e voltar.
- [ ] "Hostis ligados" desligado: ninguém percebe o Domador.
- [ ] Um Ecobeast não hostil continua só passeando, e o Procurar continua igual.
- [ ] O projeto abre no editor sem erros nem avisos de script.

## Desenho técnico

- `res://domain/models/map_creature.gd`: o RF-01.
- `res://domain/models/exploration_map.gd`: `water_path`.
- `res://core/services/game_service.gd`, `api_game_service.gd` e `res://core/autoload/session.gd`: o RF-02 e o RF-03.
- `res://screens/board_battle/board_battle_screen.gd`: o `spawn_id` dos parâmetros.
- `res://ui/components/creature_sprite.gd`: o RF-04. O `NpcSprite` herda do `CreatureSprite`; se o andar dele puder usar o `follow` sem mudar o comportamento, melhor, mas não é exigido.
- `res://screens/exploration/hostile_watch.gd`: o RF-05 a RF-21. Ele recebe a tela no `setup(screen)` e lê dela o que precisa (posição, mapa, sprites, travas) por métodos pequenos da tela, sem mexer nos campos dela.
- `res://screens/exploration/exploration_screen.gd`: criar o `HostileWatch`, ligar o `caught`, o `_open_battle` com `bool`, os `reset_all` (sala, viagem, saída, teleporte, volta da luta), a pausa (um `_can_chase()` com as travas do RF-18) e as linhas do debug.
- `res://screens/exploration/exploration_debug_panel.gd`: as duas chaves do RF-22, com os sinais `hostiles_toggled(on: bool)` e `hostile_spawn_toggled(on: bool)`.
- `client/SYSTEMS.md`: a referência do `HostileWatch` e do `AlertMarker`, ao concluir.

## Verificação

Com o servidor no ar e o jogo pelo editor (F5): os passos dos critérios de aceite, pelo F4. Para testar com espécies de verdade, o dono marca uma espécie como hostil no painel do Supabase (`species.hostile`) e entra numa área onde ela nasce. Quem implementa diz quais passos fez e quais ficaram para o dono, como o teste no aparelho.

## Tarefas

- [x] O `hostile` no `MapCreature`, o `spawn_id` e o `hostile` do debug nos serviços.
- [x] O `follow` no `CreatureSprite` e o `water_path`.
- [x] O `HostileWatch` com os estados e os ícones.
- [x] A ligação com a tela: a luta, as pausas e os `reset_all`.
- [x] As chaves do F4.
- [x] O `client/SYSTEMS.md` (os passos manuais ficam para o dono, nos critérios de aceite).
