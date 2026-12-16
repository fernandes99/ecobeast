@abstract
class_name GameService
extends RefCounted


@abstract func get_player() -> Result


@abstract func create_player(raw_name: String) -> Result


@abstract func set_tamer_name(raw_name: String) -> Result


@abstract func choose_starter(species_id: int) -> Result


@abstract func set_nickname(uid: String, raw_nickname: String) -> Result


@abstract func update_appearance(appearance: TamerAppearance) -> Result


@abstract func heal_team() -> Result


## currency: &"coins" ou &"pearls" (premium-currency/01).
@abstract func buy_item(item_id: int, quantity: int, currency: StringName) -> Result


## Entrega ao servidor uma compra de Pérolas da Google Play (premium-currency/04).
@abstract func purchase_pearls(product_id: String, purchase_token: String) -> Result


@abstract func use_item(item_id: int, creature_uid: String, extra: Dictionary = {}) -> Result


## Equipa, troca ou tira (item_id 0) o item de um Ecobeast (held-items/02).
@abstract func hold_item(creature_uid: String, item_id: int) -> Result


@abstract func load_storage() -> Result


@abstract func reorder_team(uids: Array[String]) -> Result


@abstract func bring_to_team(uid: String, replace_uid: String) -> Result


@abstract func send_to_storage(uid: String) -> Result


@abstract func release_creature(uid: String) -> Result


@abstract func reset_progress() -> Result


@abstract func start_exploration(island_id: int = 0) -> Result


## As paisagens da apresentação do mapa sorteado (explore-intro/01).
@abstract func load_explore_intro() -> Result


@abstract func list_islands() -> Result


## As ilhas do Arquipélago Auralis, em ordem (auralis/03).
@abstract func load_archipelago() -> Result


## Só com as rotas de teste ligadas no servidor.
@abstract func unlock_island(island_id: int) -> Result


## Grava hexágonos descobertos numa ilha (fog-of-war/03).
@abstract func add_island_discoveries(island_id: int, coords: Array[Vector2i]) -> Result


## Liga Marcos da história; `data` é a lista inteira depois (story/01).
@abstract func add_story_marks(marks: Array[String]) -> Result


## Só com as rotas de teste ligadas no servidor.
@abstract func forget_island_discoveries(island_id: int) -> Result


## `spawn_id` é o hostil que alcançou o Domador, fora do hexágono dele (hostile-creatures/03).
@abstract func start_board_wild_battle(coord: Vector2i, god: bool = false, spawn_id: int = 0) -> Result


@abstract func start_board_tamer_battle(coord: Vector2i, god: bool = false) -> Result


@abstract func start_board_challenge() -> Result


## A Glória e o time de batalha (competitive/03); `data` é `RankedProfile`.
@abstract func load_ranked() -> Result


@abstract func save_ranked_team(uids: Array[String]) -> Result


## `data` é `Array[RankedMatchRecord]`.
@abstract func load_ranked_history() -> Result


## A busca (competitive/04); `data` é `RankedOpponent`.
@abstract func find_ranked_match() -> Result


@abstract func start_ranked_battle() -> Result


## `data` é o `Dictionary` com `won`, `glory_delta`, `glory`, `division_before` e `division`.
@abstract func forfeit_ranked() -> Result


## O ranking (ranked-ladder/04); `data` é `RankedLeaderboard`.
@abstract func load_ranked_leaderboard() -> Result


## O Domador fixo do NPC da ilha explorada (auralis/04).
@abstract func start_board_island_tamer(npc_id: int, god: bool = false) -> Result


## As missões aceitas e não entregues (explore-hud/01) e os NPCs com missão para oferecer
## (quest-markers/01); `data` é `{quests: Array[ActiveQuest], offers: Dictionary[Vector2i, bool]}`,
## com `Vector2i(ilha, NPC)`.
@abstract func load_quests() -> Result


## Os Primeiros passos (hub-tour/03); `data` é `Array[FirstStep]`, vazio antes do tutorial.
@abstract func load_first_steps() -> Result


## Pega o presente do passo cumprido; `data` é `{step: FirstStep, coins: int, pearls: int}`,
## com os saldos novos.
@abstract func claim_first_step(id: int) -> Result


## A conversa da missão ao tocar no NPC (auralis/06 e 10); `data` é um `QuestTalk`.
@abstract func talk_quest(npc_id: int) -> Result


## Aceita a missão oferecida (auralis/10); `data` é um `QuestTalk` com `lines` e os lugares.
@abstract func accept_quest(quest_id: int) -> Result


## O Domador pisou num item no chão (auralis/09); `data` é a fala ("Você encontrou ...").
@abstract func pick_ground_item(key: int) -> Result


## O Domador pisou num lugar de missão; `data` é `{"reached": Array[String], "places": Dictionary[Vector2i, String]}`.
@abstract func reach_quest_place(coord: Vector2i) -> Result


## Com `team`, o lado do jogador é emprestado e nada é gravado (debug-panels/02).
@abstract func start_board_test_battle(enemies: Array[Dictionary], slots: int, team: Array[Dictionary] = []) -> Result


## A luta de teste da Técnica do F1 (skill-test/02): `skill_id`, `species_id`,
## `enemy_species_id`, `level`, `enemy_idle` e `slots`. Nada dela é gravado.
@abstract func start_board_skill_test(test: Dictionary) -> Result


@abstract func board_action(body: Dictionary) -> Result


@abstract func debug_almost_level_up() -> Result
@abstract func debug_add_coins(amount: int) -> Result
@abstract func debug_add_pearls(amount: int) -> Result
@abstract func debug_set_energy(energy: int) -> Result


## Troca Pérolas por energia (energy/03); `data` é o `Player`.
@abstract func refill_energy() -> Result


@abstract func debug_spawn(species_id: int, coord: Vector2i, hostile: bool = false) -> Result


@abstract func load_codex() -> Result


## Os contadores do Perfil; `data` é um `PlayerCounters` (player-stats/03).
@abstract func load_counters() -> Result


## O Estojo de Insígnias (arenas-league/01).
@abstract func load_badges() -> Result


## A placa da porta de uma sala: Arena, Liga ou nada (arenas-league/02).
@abstract func load_gate(interior_id: int) -> Result


## A luta da vez da Liga e o Desistir (arenas-league/04).
@abstract func start_league_battle(god: bool) -> Result


@abstract func abandon_league() -> Result


## O sinal de cada minuto, com os hexágonos andados por bioma (player-stats/02).
@abstract func send_counters_ping(hexes: Dictionary[String, int]) -> Result


@abstract func debug_clear_codex() -> Result


@abstract func debug_clear_spawns() -> Result


@abstract func debug_tamer(coord: Vector2i, size: int) -> Result


## O teleporte de depuração do mapa grande (minimap/03): a posição conferida vira `coord`.
@abstract func set_exploration_position(coord: Vector2i) -> Result


## A sala de um interior (interiors/01), com o `Interior` em `data`.
@abstract func load_interior(id: int) -> Result


@abstract func evolve(uid: String, accept: bool) -> Result


@abstract func learn_skill(uid: String, skill_id: int, forget_skill_id: int) -> Result


## Põe unidades de um item na Mochila; só com as rotas de teste ligadas (new-items/02).
@abstract func debug_give_item(item_id: int, quantity: int) -> Result
