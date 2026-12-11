class_name BoardTurn
extends RefCounted

var view: BoardBattleView = null
var events: Array[Dictionary] = []
var captured_to: String = ""
var spawn_id: int = 0
var tamer_id: int = 0
var progression: Array[CreatureProgress] = []
var registered_species_ids: Array[int] = []
## As espécies vistas pela primeira vez nesta resposta e o total de vistas depois dela (codex/04).
var discovered_species_ids: Array[int] = []
var codex_seen_count: int = 0
## O XP do Domador no fim da luta; nulo nas outras respostas (tamer-level/02).
var tamer_progress: TamerProgress = null
## A ilha que a vitória contra o Domador da ilha abriu (auralis/04); vazio sem.
var island_unlocked_name: String = ""
## A Arena cujo Mestre foi vencido pela primeira vez (auralis/05): o nome e a sala da seguinte (0 sem).
var arena_won_name: String = ""
var arena_next_interior_id: int = 0
## Os marcos de insígnias pagos nesta vitória (arenas-league/03).
var milestones: Array[Dictionary] = []
## A tentativa da Liga depois desta luta (arenas-league/04).
var league_result := false
var league_next_position := 0
var league_champion := false
## O fim da luta competitiva (competitive/04).
var has_ranked := false
var ranked_won := false
var ranked_glory_delta := 0
var ranked_glory := 0
## A divisão antes e depois da luta: `division_id` e `step` (ranked-ladder/03).
var ranked_division_before: Dictionary = {}
var ranked_division: Dictionary = {}
## A energia depois do começo de uma luta que gasta ou do fim (energy/01); -1 quando não veio.
var energy: int = -1
var energy_next_at: float = 0.0


static func from_dict(d: Dictionary) -> BoardTurn:
	if not (d.get("battle") is Dictionary and d.get("events") is Array):
		return null
	var turn := BoardTurn.new()
	turn.view = BoardBattleView.from_dict(d["battle"])
	turn.captured_to = DictFields.get_string(d, "captured_to")
	turn.spawn_id = DictFields.get_int(d, "spawn_id")
	turn.tamer_id = DictFields.get_int(d, "tamer_id")
	if d.get("energy") is int or d.get("energy") is float:
		turn.energy = int(d["energy"])
		turn.energy_next_at = Player.unix_of(DictFields.get_string(d, "energy_next_at"))
	for event: Variant in d["events"]:
		if event is Dictionary:
			turn.events.append(event)
	for item: Variant in DictFields.get_array(d, "progression"):
		if item is Dictionary:
			turn.progression.append(CreatureProgress.from_dict(item))
	for value: Variant in DictFields.get_array(d, "registered_species_ids"):
		if value is int or value is float:
			turn.registered_species_ids.append(int(value))
	for value: Variant in DictFields.get_array(d, "discovered_species_ids"):
		if value is int or value is float:
			turn.discovered_species_ids.append(int(value))
	turn.codex_seen_count = DictFields.get_int(d, "codex_seen_count")
	var tamer: Variant = d.get("tamer_progress")
	if tamer is Dictionary:
		turn.tamer_progress = TamerProgress.from_dict(tamer)
	turn.island_unlocked_name = DictFields.get_string(DictFields.get_dict(d, "island_unlocked"), "name")
	var arena := DictFields.get_dict(d, "arena_won")
	turn.arena_won_name = DictFields.get_string(arena, "name")
	turn.arena_next_interior_id = DictFields.get_int(arena, "next_interior_id")
	var ranked: Variant = d.get("ranked")
	if ranked is Dictionary:
		turn.has_ranked = true
		turn.ranked_won = DictFields.get_bool(ranked, "won")
		turn.ranked_glory_delta = DictFields.get_int(ranked, "glory_delta")
		turn.ranked_glory = DictFields.get_int(ranked, "glory")
		turn.ranked_division_before = DictFields.get_dict(ranked, "division_before")
		turn.ranked_division = DictFields.get_dict(ranked, "division")
	var league: Variant = d.get("league")
	if league is Dictionary:
		turn.league_result = true
		turn.league_champion = bool(league.get("champion", false))
		var next: Variant = league.get("next_position")
		turn.league_next_position = int(next) if next != null else 0
	for row: Variant in d.get("milestones", []):
		if row is Dictionary:
			turn.milestones.append(row)
	return turn
