extends Node
## Autoload Session: o jogador atual e o serviço que o altera
## (.specs/onboarding/architecture.md). Telas falam só com o Session: nunca
## criam serviços nem leem user://. Todo método é chamado com await e devolve
## o Result do serviço.
##
## Os métodos do GameService são @abstract e o Godot não tem como saber que as
## implementações são assíncronas; daí o @warning_ignore("redundant_await").

signal player_changed
signal logged_in
## A lista das missões aceitas mudou (explore-hud/01).
signal quests_changed
## Uma missão aceita ficou pronta entre duas leituras da lista.
signal quest_ready(quest: ActiveQuest)
## A lista dos Primeiros passos mudou (hub-tour/04).
signal first_steps_changed
## Uma compra da Loja deu certo (hub-tour/05).
signal item_bought(item_id: int, quantity: int)
## A missão oferecida foi aceita, ou recusada na conversa (hub-tour/06).
signal quest_accepted(quest_id: int)
signal quest_declined(quest_id: int)

const DISCOVERY_BATCH := 1000
const PING_INTERVAL := 60.0
const NO_ENERGY_ERROR := "Sem energia."
const CLAIM_BUSY_ERROR := "Aguarde um instante."

var player: Player = null
## A ilha casa, onde o jogo abre; 0 sem casa (home-island/02).
var home_island_id: int = 0
## As salas de Arena abertas desde o começo da exploração (auralis/05).
var opened_arena_rooms: Array[int] = []
## Os lugares das missões "Vá até" da ilha explorada, que as conversas e os passos atualizam (auralis/06).
var quest_places: Dictionary[Vector2i, String] = {}
var storage: Array[CreatureInstance] = []
## As missões aceitas e não entregues, de todas as ilhas (explore-hud/01).
var quests: Array[ActiveQuest] = []
## As entregues mais recentes, da mais nova à mais velha (hub-start/28).
var completed_quests: Array[ActiveQuest] = []
## Os Primeiros passos, vazios antes do tutorial (hub-tour/04).
var first_steps: Array[FirstStep] = []
## Os NPCs com uma missão para oferecer, por (ilha, NPC), para o "!" (quest-markers/01).
var quest_offers: Dictionary[Vector2i, bool] = {}
## A ilha da exploração aberta; 0 no mapa sorteado.
var exploring_island_id: int = 0
var _claiming_steps: Dictionary[int, bool] = {}
var _quests_loaded := false

var _service: GameService = ApiGameService.new()
var _auth := AuthService.new()
var _energy_loading := false
var _fought_spawn := 0
var _fought_tamer := 0
var debug_god := false
## Os hexágonos descobertos de cada ilha que ainda não foram para o servidor
## (fog-of-war/03). Moram aqui porque a tela de exploração some antes do envio.
var _pending_discoveries: Dictionary[int, Array] = {}
var _sending_discoveries := false
## Os hexágonos andados em Explorar por bioma, até o próximo sinal de cada minuto (player-stats/02).
var _pending_hexes: Dictionary[String, int] = {}
var _sending_ping := false
var _ping_timer := Timer.new()
var _app_active := true


func _ready() -> void:
	_ping_timer.wait_time = PING_INTERVAL
	_ping_timer.timeout.connect(send_counters_ping)
	add_child(_ping_timer)


## Ir para o fundo manda o que falta; voltar manda na hora, para o servidor recomeçar a contar dali.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_app_active = false
			if not _ping_timer.is_stopped():
				_ping_timer.stop()
				send_counters_ping()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_app_active = true
			if player != null and _ping_timer.is_stopped():
				_ping_timer.start()
				send_counters_ping()


func has_auth_session() -> bool:
	return Api.session != null


func login() -> Result:
	var result: Result = await _auth.login()
	if result.ok:
		logged_in.emit()
	return result


func cancel_login() -> void:
	_auth.cancel()


func logout() -> Result:
	var result: Result = await _auth.logout()
	_forget_quests()
	_set_player(null)
	return result


func load_player() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.get_player()
	if result.ok:
		_set_player(result.data)
	return result


func create_player(raw_name: String) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.create_player(raw_name)
	if result.ok:
		_set_player(result.data)
	return result


func set_tamer_name(raw_name: String) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.set_tamer_name(raw_name)
	if result.ok:
		_set_player(result.data)
	return result


func choose_starter(species_id: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.choose_starter(species_id)
	if result.ok:
		_set_player(result.data)
	return result


func set_nickname(uid: String, raw_nickname: String) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.set_nickname(uid, raw_nickname)
	if result.ok:
		# A resposta só traz a equipe: a tela só atualiza depois do Santuário.
		if _storage_has(uid):
			await load_storage()
		_set_player(result.data)
	return result


func update_appearance(appearance: TamerAppearance) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.update_appearance(appearance)
	if result.ok:
		_set_player(result.data)
	return result


func add_story_marks(marks: Array[String]) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.add_story_marks(marks)
	if result.ok and player != null:
		player.story_marks = result.data
		player_changed.emit()
	if result.ok and marks.has(TutorialFlow.MARK):
		await load_first_steps()
	return result


func heal_team() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.heal_team()
	if result.ok:
		_set_player(result.data)
	return result


func buy_item(item_id: int, quantity: int = 1, currency: StringName = &"coins") -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.buy_item(item_id, quantity, currency)
	if result.ok:
		_set_player(result.data)
		item_bought.emit(item_id, quantity)
	return result


func purchase_pearls(product_id: String, purchase_token: String) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.purchase_pearls(product_id, purchase_token)
	if result.ok:
		_set_player(result.data)
	return result


## `extra` leva as escolhas de alguns itens, como `skill_slot` (new-items); `data` é o resumo `care`, vazio nos outros.
func use_item(item_id: int, creature_uid: String, extra: Dictionary = {}) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.use_item(item_id, creature_uid, extra)
	if not result.ok:
		return result
	_set_player(result.data["player"])
	return Result.success(result.data["care"])


func hold_item(creature_uid: String, item_id: int) -> Result:
	@warning_ignore("redundant_await")
	return await _apply_team_change(await _service.hold_item(creature_uid, item_id))


func load_storage() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.load_storage()
	if result.ok:
		storage = result.data
	return result


func load_codex() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_codex()


## O próximo membro da tentativa da Liga, ou 0 sem tentativa (arenas-league/04).
var league_run := 0


func start_league_battle() -> Result:
	@warning_ignore("redundant_await")
	return await _service.start_league_battle(debug_god)


func abandon_league() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.abandon_league()
	if result.ok:
		league_run = 0
	return result


func load_gate(interior_id: int) -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_gate(interior_id)


func load_badges() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_badges()


func load_counters() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_counters()


func debug_clear_codex() -> Result:
	@warning_ignore("redundant_await")
	return await _service.debug_clear_codex()


func reorder_team(uids: Array[String]) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.reorder_team(uids)
	if result.ok:
		_set_player(result.data)
	return result


func bring_to_team(uid: String, replace_uid: String = "") -> Result:
	@warning_ignore("redundant_await")
	return await _apply_team_change(await _service.bring_to_team(uid, replace_uid))


func send_to_storage(uid: String) -> Result:
	@warning_ignore("redundant_await")
	return await _apply_team_change(await _service.send_to_storage(uid))


func release_creature(uid: String) -> Result:
	@warning_ignore("redundant_await")
	return await _apply_team_change(await _service.release_creature(uid))


func reset_progress() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.reset_progress()
	if result.ok:
		_forget_quests()
		_set_player(null)
	return result


func start_exploration(island_id: int = 0) -> Result:
	opened_arena_rooms.clear()
	quest_places = {}
	@warning_ignore("redundant_await")
	var result: Result = await _service.start_exploration(island_id)
	if result.ok:
		quest_places = (result.data as ExplorationMap).quest_places
		exploring_island_id = (result.data as ExplorationMap).island_id
	return result


## As paisagens da apresentação do mapa sorteado (explore-intro/02); `data` é
## `Array[ExploreShowcase]`.
func load_explore_intro() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_explore_intro()


## Relê as missões aceitas; a primeira leitura não avisa as que já estavam prontas.
func load_quests() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.load_quests()
	if not result.ok:
		return result
	var fresh: Array[ActiveQuest] = result.data["quests"]
	quest_offers = result.data["offers"]
	completed_quests = result.data["completed"]
	var ready: Array[ActiveQuest] = []
	if _quests_loaded:
		var waiting := {}
		for quest in quests:
			if not quest.done:
				waiting[quest.id] = true
		for quest in fresh:
			if quest.done and waiting.has(quest.id):
				ready.append(quest)
	quests = fresh
	_quests_loaded = true
	quests_changed.emit()
	for quest in ready:
		quest_ready.emit(quest)
	load_first_steps()
	return result


## A conversa da missão; com recompensa, relê o Domador (moedas, Mochila e nível).
func talk_quest(npc_id: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.talk_quest(npc_id)
	if not result.ok:
		return result
	var talk: QuestTalk = result.data
	quest_places = talk.places
	load_quests()
	if talk.has_reward:
		await load_player()
	return result


## Aceita a missão oferecida (auralis/10) e guarda os lugares que faltam.
func accept_quest(quest_id: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.accept_quest(quest_id)
	if result.ok:
		quest_places = (result.data as QuestTalk).places
		load_quests()
		quest_accepted.emit(quest_id)
	return result


## A recusa na conversa não passa pelo servidor: só avisa quem espera o aceite (o tour).
func decline_quest(quest_id: int) -> void:
	quest_declined.emit(quest_id)


## Pega um item no chão (auralis/09) e relê o Domador, para a Mochila.
func pick_ground_item(key: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.pick_ground_item(key)
	if result.ok:
		await load_player()
	return result


## Devolve os nomes dos lugares alcançados (vazio se nenhum ou se o servidor recusou).
func reach_quest_place(coord: Vector2i) -> Array[String]:
	@warning_ignore("redundant_await")
	var result: Result = await _service.reach_quest_place(coord)
	var reached: Array[String] = []
	if result.ok:
		quest_places = result.data["places"]
		reached = result.data["reached"]
		if not reached.is_empty():
			load_quests()
	return reached


## A sala da Arena seguinte, aberta por uma vitória sem sair da ilha (auralis/05).
func open_arena_room(interior_id: int) -> void:
	if interior_id > 0 and not opened_arena_rooms.has(interior_id):
		opened_arena_rooms.append(interior_id)


func list_islands() -> Result:
	@warning_ignore("redundant_await")
	return await _service.list_islands()


func load_archipelago() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_archipelago()


func unlock_island(island_id: int) -> Result:
	@warning_ignore("redundant_await")
	return await _service.unlock_island(island_id)


func load_interior(id: int) -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_interior(id)


## Lê qual ilha publicada é a casa do jogador.
func load_home() -> Result:
	var result := await list_islands()
	if result.ok:
		home_island_id = 0
		for island: IslandSummary in result.data:
			if island.home:
				home_island_id = island.id
	return result


func add_island_discoveries(island_id: int, coords: Array[Vector2i]) -> Result:
	@warning_ignore("redundant_await")
	return await _service.add_island_discoveries(island_id, coords)


func forget_island_discoveries(island_id: int) -> Result:
	_pending_discoveries.erase(island_id)
	@warning_ignore("redundant_await")
	return await _service.forget_island_discoveries(island_id)


func queue_island_discoveries(island_id: int, coords: Array[Vector2i]) -> void:
	if island_id <= 0 or coords.is_empty():
		return
	if not _pending_discoveries.has(island_id):
		_pending_discoveries[island_id] = []
	_pending_discoveries[island_id].append_array(coords)


## Manda os pendentes em lotes, um envio por vez. O que falha volta para a fila, sem aviso.
func send_island_discoveries() -> void:
	if _sending_discoveries:
		return
	_sending_discoveries = true
	while not _pending_discoveries.is_empty():
		var island_id: int = _pending_discoveries.keys()[0]
		var queued: Array = _pending_discoveries[island_id]
		var batch: Array[Vector2i] = []
		batch.assign(queued.slice(0, DISCOVERY_BATCH))
		var rest := queued.slice(DISCOVERY_BATCH)
		if rest.is_empty():
			_pending_discoveries.erase(island_id)
		else:
			_pending_discoveries[island_id] = rest
		@warning_ignore("redundant_await")
		var result: Result = await _service.add_island_discoveries(island_id, batch)
		if not result.ok:
			queue_island_discoveries(island_id, batch)
			break
	_sending_discoveries = false


func count_hex(biome: String, amount: int = 1) -> void:
	_pending_hexes[biome] = _pending_hexes.get(biome, 0) + amount


## O que falha volta para a fila do próximo sinal, sem aviso.
func send_counters_ping() -> void:
	if _sending_ping or player == null:
		return
	_sending_ping = true
	var hexes := _pending_hexes
	_pending_hexes = {}
	@warning_ignore("redundant_await")
	var result: Result = await _service.send_counters_ping(hexes)
	if not result.ok:
		for biome: String in hexes:
			count_hex(biome, hexes[biome])
	_sending_ping = false


func take_fought_spawn() -> int:
	var spawn_id := _fought_spawn
	_fought_spawn = 0
	return spawn_id


func start_board_wild_battle(coord: Vector2i, spawn_id: int = 0) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.start_board_wild_battle(coord, debug_god, spawn_id)
	if result.ok:
		_fought_spawn = (result.data as BoardTurn).spawn_id
	return _take_energy(result)


func start_board_tamer_battle(coord: Vector2i) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.start_board_tamer_battle(coord, debug_god)
	if result.ok:
		_fought_tamer = (result.data as BoardTurn).tamer_id
	return _take_energy(result)


func take_fought_tamer() -> int:
	var tamer_id := _fought_tamer
	_fought_tamer = 0
	return tamer_id


func start_board_island_tamer(npc_id: int) -> Result:
	@warning_ignore("redundant_await")
	return _take_energy(await _service.start_board_island_tamer(npc_id, debug_god))


func start_board_challenge() -> Result:
	@warning_ignore("redundant_await")
	return _take_energy(await _service.start_board_challenge())


## A Glória e o time de batalha (competitive/03); `data` é `RankedProfile`.
func load_ranked() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_ranked()


func save_ranked_team(uids: Array[String]) -> Result:
	@warning_ignore("redundant_await")
	return await _service.save_ranked_team(uids)


## `data` é `Array[RankedMatchRecord]`.
func load_ranked_history() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_ranked_history()


## A busca (competitive/04); `data` é `RankedOpponent`.
func find_ranked_match() -> Result:
	@warning_ignore("redundant_await")
	return await _service.find_ranked_match()


## A luta competitiva começa, e a tentativa da Liga acaba.
func start_ranked_battle() -> Result:
	league_run = 0
	@warning_ignore("redundant_await")
	return await _service.start_ranked_battle()


func forfeit_ranked() -> Result:
	@warning_ignore("redundant_await")
	return await _service.forfeit_ranked()


## O ranking (ranked-ladder/04); `data` é `RankedLeaderboard`.
func load_ranked_leaderboard() -> Result:
	@warning_ignore("redundant_await")
	return await _service.load_ranked_leaderboard()


func start_board_test_battle(enemies: Array[Dictionary], slots: int, team: Array[Dictionary] = []) -> Result:
	@warning_ignore("redundant_await")
	return await _service.start_board_test_battle(enemies, slots, team)


func start_board_skill_test(test: Dictionary) -> Result:
	@warning_ignore("redundant_await")
	return await _service.start_board_skill_test(test)


func board_action(body: Dictionary) -> Result:
	@warning_ignore("redundant_await")
	return _take_energy(await _service.board_action(body))


func debug_spawn(species_id: int, coord: Vector2i, hostile: bool = false) -> Result:
	@warning_ignore("redundant_await")
	return await _service.debug_spawn(species_id, coord, hostile)


func debug_clear_spawns() -> Result:
	@warning_ignore("redundant_await")
	return await _service.debug_clear_spawns()


func debug_tamer(coord: Vector2i, size: int) -> Result:
	@warning_ignore("redundant_await")
	return await _service.debug_tamer(coord, size)


func set_exploration_position(coord: Vector2i) -> Result:
	@warning_ignore("redundant_await")
	return await _service.set_exploration_position(coord)


func debug_almost_level_up() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.debug_almost_level_up()
	if result.ok:
		_set_player(result.data)
	return result


func debug_add_coins(amount: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.debug_add_coins(amount)
	if result.ok:
		_set_player(result.data)
	return result


func debug_set_energy(energy: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.debug_set_energy(energy)
	if result.ok:
		_set_player(result.data)
	return result


## A recarga com Pérolas (energy/03).
func refill_energy() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.refill_energy()
	if result.ok:
		_set_player(result.data)
	return result


## O jogador tem energia para uma luta, pelo último saldo do servidor (energy/01).
func has_battle_energy() -> bool:
	return player != null and player.energy >= battle_energy_cost()


func battle_energy_cost() -> int:
	return int(GameData.energy_rules().get("battle_cost", 1))


## A resposta de uma rota que recusou por falta de energia.
static func is_no_energy(result: Result) -> bool:
	return not result.ok and result.error == NO_ENERGY_ERROR


## Pede o jogador de novo quando o relógio do próximo ponto chega a zero; o ponto
## quem soma é o servidor.
func refresh_energy_if_due() -> void:
	if player == null or _energy_loading or player.energy_seconds_left() != 0:
		return
	_energy_loading = true
	await load_player()
	_energy_loading = false


func _take_energy(result: Result) -> Result:
	var turn := result.data as BoardTurn if result.ok else null
	if turn != null and turn.energy >= 0 and player != null:
		player.energy = turn.energy
		player.energy_next_at = turn.energy_next_at
		player_changed.emit()
	return result


func debug_add_pearls(amount: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.debug_add_pearls(amount)
	if result.ok:
		_set_player(result.data)
	return result


func evolve(uid: String, accept: bool) -> Result:
	@warning_ignore("redundant_await")
	return await _service.evolve(uid, accept)


func learn_skill(uid: String, skill_id: int, forget_skill_id: int) -> Result:
	@warning_ignore("redundant_await")
	return await _service.learn_skill(uid, skill_id, forget_skill_id)


## O Santuário mudou com a equipe: as telas só atualizam depois de reler os dois.
func _apply_team_change(result: Result) -> Result:
	if not result.ok:
		return result
	var reloaded: Result = await load_storage()
	_set_player(result.data)
	return result if reloaded.ok else reloaded


func _storage_has(uid: String) -> bool:
	return storage.any(func(creature: CreatureInstance) -> bool: return creature.uid == uid)


func _set_player(value: Player) -> void:
	player = value
	league_run = value.league_run if value != null else 0
	if value == null:
		storage = []
		_ping_timer.stop()
		_pending_hexes = {}
	elif _app_active and _ping_timer.is_stopped():
		_ping_timer.start()
		send_counters_ping.call_deferred()
	player_changed.emit()


func load_first_steps() -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.load_first_steps()
	if result.ok:
		first_steps = result.data
		first_steps_changed.emit()
	return result


## Um toque por vez em cada passo: o segundo, com o primeiro no ar, falha sem chamar o servidor.
func claim_first_step(id: int) -> Result:
	if _claiming_steps.has(id):
		return Result.failure(CLAIM_BUSY_ERROR)
	_claiming_steps[id] = true
	@warning_ignore("redundant_await")
	var result: Result = await _service.claim_first_step(id)
	_claiming_steps.erase(id)
	if not result.ok:
		return result
	var fresh: FirstStep = result.data["step"]
	for index in first_steps.size():
		if first_steps[index].id == fresh.id:
			fresh.position = first_steps[index].position
			first_steps[index] = fresh
	if player != null:
		player.coins = result.data["coins"]
		player.pearls = result.data["pearls"]
		player_changed.emit()
	first_steps_changed.emit()
	return result


func first_step_ready() -> bool:
	return first_steps.any(func(step: FirstStep) -> bool: return step.is_ready())


## O passo da vez na Home: o primeiro pronto, ou o primeiro que falta; nulo com todos pegos.
func next_first_step() -> FirstStep:
	var missing: FirstStep = null
	for step in first_steps:
		if step.is_ready():
			return step
		if missing == null and not step.claimed:
			missing = step
	return missing


## O NPC da ilha explorada tem uma missão para oferecer.
func has_quest_offer(npc_id: int) -> bool:
	return exploring_island_id > 0 and quest_offers.has(Vector2i(exploring_island_id, npc_id))


func _forget_quests() -> void:
	quests = []
	completed_quests = []
	first_steps = []
	_claiming_steps = {}
	first_steps_changed.emit()
	quest_offers = {}
	_quests_loaded = false
	quests_changed.emit()


func debug_give_item(item_id: int, quantity: int) -> Result:
	@warning_ignore("redundant_await")
	var result: Result = await _service.debug_give_item(item_id, quantity)
	if result.ok:
		_set_player(result.data)
	return result


## O valor de um efeito do Domador ligado agora, pelo slug de `tamer_effects`; `fallback` sem ele.
func tamer_effect(slug: String, fallback: float) -> float:
	if player == null:
		return fallback
	var now := Time.get_unix_time_from_system()
	for effect: Dictionary in player.tamer_effects:
		if effect["ends_at"] <= now:
			continue
		if str(GameData.get_row("tamer_effects", effect["tamer_effect_id"]).get("slug", "")) == slug:
			return effect["value"]
	return fallback


## O passo do Domador em Explorar e nas salas, com as Sandálias do Vento.
func walk_speed() -> float:
	return WalkRoute.WALK_SPEED * tamer_effect("walk_speed", 1.0)
