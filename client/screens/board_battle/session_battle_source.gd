class_name SessionBattleSource
extends BattleSource

## A luta de verdade: a rota sai dos parâmetros da tela, e as vezes vão ao servidor pelo `Session`.

var _params: Dictionary = {}


func _init(params: Dictionary) -> void:
	_params = params


func start() -> Result:
	var skill_test: Dictionary = _params.get("skill_test", {})
	var debug_battle: Dictionary = _params.get("debug_battle", {})
	var test_slots: int = _params.get("test_slots", 0)
	var coord: Vector2i = _params.get("tamer_coord", _params.get("coord", Vector2i.ZERO))
	var island_tamer: int = _params.get("island_tamer", 0)
	if not skill_test.is_empty():
		return await Session.start_board_skill_test(skill_test)
	if not debug_battle.is_empty():
		return await Session.start_board_test_battle(_debug_side(debug_battle, "enemies"), int(debug_battle["slots"]), _debug_side(debug_battle, "team"))
	if test_slots > 0:
		return await Session.start_board_test_battle(_test_enemies(test_slots), test_slots)
	if bool(_params.get("ranked", false)):
		return await Session.start_ranked_battle()
	if bool(_params.get("league", false)):
		return await Session.start_league_battle()
	if island_tamer > 0:
		return await Session.start_board_island_tamer(island_tamer)
	if _params.has("tamer_coord"):
		return await Session.start_board_tamer_battle(coord)
	if _params.get("challenge", false):
		return await Session.start_board_challenge()
	return await Session.start_board_wild_battle(coord, int(_params.get("spawn_id", 0)))


func act(body: Dictionary) -> Result:
	return await Session.board_action(body)


func _test_enemies(slots: int) -> Array[Dictionary]:
	var level := 5
	if Session.player != null and not Session.player.party.is_empty():
		level = Session.player.party[0].level
	var all := GameData.get_all_species()
	var enemies: Array[Dictionary] = []
	for _index: int in slots:
		var species: CreatureSpecies = all.pick_random()
		enemies.append({"species_id": species.id, "level": level})
	return enemies


func _debug_side(debug_battle: Dictionary, key: String) -> Array[Dictionary]:
	var all := GameData.get_all_species()
	var side: Array[Dictionary] = []
	for species_id: int in debug_battle.get(key, []):
		var id := species_id if species_id > 0 else (all.pick_random() as CreatureSpecies).id
		side.append({"species_id": id, "level": int(debug_battle["level"])})
	return side
