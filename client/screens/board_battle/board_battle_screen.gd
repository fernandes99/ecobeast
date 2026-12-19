class_name BoardBattleScreen
extends Control

## Uma vez terminou de tocar e a tela espera de novo (tutorial/02); sai adiada, depois de a tela já esperar o toque.
signal turn_shown
## O fim da despedida da Lupa ou o Pular do tutorial; sem ninguém ligado, a tela volta ao Hub.
signal tutorial_finished

const SkillButtonScene := preload("res://screens/board_battle/battle_skill_button.tscn")
const SkillDetailScene := preload("res://screens/board_battle/skill_detail_card.tscn")
const BattleLogLines := preload("res://screens/board_battle/battle_log_lines.gd")

const SKILL_SLOTS := 3
const ACTION_FONT_SIZE := 22
const ACTION_ICON_SIZE := 34
const BIG_BUTTON_FONT_SIZE := 28
const WAIT_FACE_SIZE := 72
const WAIT_FONT_SIZE := 30
const WAIT_TEXT := "Vez do %s"
const SEARCHING_TEXT := "Procurando um Ecobeast..."
const GONE_TEXT := "Essa luta não existe mais."
const TAMER_XP_TEXT := "+%d XP de Domador"
const ISLAND_UNLOCKED_TEXT := "Ilha nova aberta: %s!"
const ARENA_WON_TEXT := "Insígnia conquistada: %s!"
const PICK_ENTRY_TEXT := "Toque no hexágono verde onde ele entra."
const CANNOT_ENTER_TEXT := "Esse Ecobeast não pode entrar."
const PICK_SPHERE_TEXT := "Toque no Ecobeast selvagem."
const PICK_BERRY_TEXT := "Toque no Ecobeast selvagem para lançar a fruta."
const PICK_CALM_TEXT := "Toque no Ecobeast selvagem para tocar o apito."
const NO_BERRY_TARGET_TEXT := "Nenhum selvagem aceita essa fruta agora."
const FLEE_TEXT := "Fugir"
const FLEE_CONFIRM_TEXT := "Desfazer e fugir"
const FLEE_UNDO_TEXT := "Para fugir, o passo é desfeito. Toque de novo em Fugir."
## A luta competitiva (competitive/04): o Desistir no lugar do Fugir.
const FORFEIT_TEXT := "Desistir"
const FORFEIT_ASK_TEXT := "Desistir conta como derrota. Continuar?"
const FORFEIT_RESULT_TEXT := "Você desistiu."
const RESULT_TEXTS: Dictionary[String, String] = {
	"victory": "Você venceu!",
	"defeat": "Você perdeu.",
	"fled": "Você fugiu.",
	"captured": "Capturado!",
}
const VICTORY_WILD_TEXT := "Você venceu a luta contra %s!"
const TAMER_RESULT_TEXTS: Dictionary[String, String] = {
	"victory": "Você venceu %s!",
	"defeat": "%s venceu a luta.",
}
const EXIT_TEXT := "Voltar"
const EXIT_TO_HUB_TEXT := "Voltar ao Hub"
const NO_ENERGY_TEXT := "Sem energia."
const RETRY_TEXT := "Testar de novo"
const DAZED_TEXT := "Atordoado: não dá para andar nesta vez."
const TRAPPED_TEXT := "Preso: não dá para andar nesta vez."
const PROVOKED_TEXT := "Provocado: só dá para atacar."
const BOARD_LINES: Dictionary[String, String] = {
	"moved": "%s andou.",
	"waited": "%s esperou.",
	"ground_damage": "%s se feriu no chão.",
}
const HISTORY_ONLY: Array[String] = ["round_started", "moved", "waited", "stat_changed"]
const HP_EVENTS: Array[String] = ["damage", "recoil", "healed", "confused_hit", "status_damage", "ground_damage", "status_heal", "ground_heal", "held_heal", "collided", "collision_damage"]
## Os eventos de HP que trazem o valor em `amount`, e não em `damage`.
const AMOUNT_EVENTS: Array[String] = ["ground_damage", "healed", "status_heal", "ground_heal", "held_heal", "collided", "collision_damage"]
const LOSS_EVENTS: Array[String] = ["damage", "recoil", "confused_hit", "status_damage", "ground_damage", "collided", "collision_damage"]
const REFERENCE_BOARD_WIDTH := 624.0
## O dono pediu o golpe no ritmo clássico, com tempo de ler e processar: a frase é
## escrita inteira e fica parada, e o log mostra as 3 últimas frases.
const LINE_BEAT := 0.6
const HIT_STOP_SCALE := 0.02
const HIT_STOP := 0.06
const HIT_STOP_BIG := 0.14
const HIT_STOP_KO := 0.22
const SCREEN_SHAKE := 9.0
const SCREEN_SHAKE_KO := 14.0
const SCREEN_SHAKE_SECONDS := 0.28
const KO_SLOW_SCALE := 0.35
const KO_SLOW_SECONDS := 0.45
const FAST_SPEED := 2.0
## Pedido do dono: a luta começa mais perto, o dobro do zoom que cabe o tabuleiro 3 × 6.
const START_ZOOM := 2.0
const FOLLOW_SECONDS := 0.25
## A câmera só espera o deslize quando ele anda mais que isto (em pixels do tabuleiro).
const FOLLOW_WAIT_DISTANCE := 40.0
## Entre os golpes de uma Técnica de vários golpes (puffcoo-line/02, a revisar).
const MULTI_HIT_GAP := 0.15
const CHARS_PER_SECOND := 50.0
const EMERGENCY_RANGE := 1
const SELF_TARGET := "self"
const ALLY_TARGET := "ally"
const ANY_TARGET := "any"
const REVIVE_TITLE := "%s: quem volta?"
const NOBODY_DOWN := "Ninguém caiu."
const DASH_EFFECT_SUFFIX := "_dash"
const NO_MOVER := Vector2i(-9999, -9999)
const MIN_STAGE := -6
const MAX_STAGE := 6
const DEBUG_MARGIN := 16.0
## O zoom multiplica o ajuste do tabuleiro inteiro (camera-zoom/02).
const MAX_ZOOM := 2.5
const WHEEL_ZOOM_STEP := 1.25
## A abertura da câmera (board-size/02, a revisar): parada em cada time e a passagem.
const OPENING_HOLD := 0.6
const OPENING_PAN := 0.5
## O tabuleiro de antes da board-size: o hexágono dele inteiro na área é o da abertura.
const HEX_REFERENCE := Vector2i(3, 6)
## Os eventos que tocam antes da abertura: o tabuleiro se monta com eles.
const OPENING_SETUP: Array[String] = ["battle_started", "creature_entered", "round_started"]
## Até quanto o dedo pode correr, em pontos da tela lógica, para ainda ser um toque.
const MAX_TAP_TRAVEL := 24.0
const HEX_REVEAL_MARGIN := 8.0

var _coord := Vector2i.ZERO
## O hostil que alcançou o Domador (hostile-creatures/03), ou 0.
var _hostile_spawn := 0
var _test_slots := 0
## A luta de teste da Técnica do F1 (skill-test/02): o corpo da rota, ou vazio.
var _skill_test: Dictionary = {}
## A luta do Debug do Hub (debug-panels/02): `slots`, `level` e as espécies de `team` e `enemies`
## (0 é Sorteado; `team` vazio é a equipe de verdade), ou vazio.
var _debug_battle: Dictionary = {}
## A luta gravada do tutorial (tutorial/02): nada vai ao servidor.
var _tutorial := false
var _source: BattleSource = null
var _director: TutorialDirector = null
var _tutorial_left := false
var _retry_button: Button = null
var _against_tamer: bool = false
## O NPC do Domador da ilha (auralis/04); 0 nas outras lutas.
var _island_tamer_npc: int = 0
var _league := false
var _challenge: bool = false
var _ranked := false
var _ranked_team: Array[Dictionary] = []
var _ranked_result: RankedResult = null
var _tamer_name := ""
var _coins_won := 0
## As espécies novas que ainda vão ganhar o aviso (codex/04): id -> o total de vistas a mostrar.
var _seen_pending: Dictionary[int, int] = {}
var _seen_entered: Array[int] = []
var _captured_key := ""
var _victory: VictoryResult = null
var _biome := BoardView.DEFAULT_BIOME
var _zone := ""
var _height := BoardView.DEFAULT_HEIGHT
var _view: BoardBattleView = null
var _incoming: BoardBattleView = null
var _narrator := BattleNarrator.new()
var _busy: bool = false
var _walking: bool = false
var _needs_reload: bool = false
var _leaving: bool = false
var _attacker_key: String = ""
var _attack_skill_id := -1
var _effect_played := false
var _projectile_flown := false
var _sound_played := false
var _hits_seen := 0
var _statuses := BattleStatuses.new()
var _skill_sound := AudioStreamPlayer.new()
var _hit_sound := AudioStreamPlayer.new()

var _names: Dictionary[String, String] = {}
var _species: Dictionary[String, int] = {}
var _max_hp: Dictionary[String, int] = {}
var _team_index: Dictionary[String, int] = {}
var _level: Dictionary[String, int] = {}
## O item equipado de cada vaga (held-items/02); 0 sem item.
var _held: Dictionary[String, int] = {}
var _hp: Dictionary[String, int] = {}
var _shield: Dictionary[String, int] = {}
var _enemy_focus: String = ""
var _player_focus: String = ""
var _marks: Dictionary[Vector2i, int] = {}
var _stages: Dictionary[String, Dictionary] = {}
var _xp_by_uid: Dictionary[String, float] = {}
var _debug: BattleEffectsDebug = null
var _debug_cell: Variant = null
var _debug_key := ""

var _actor := -1
var _origin := Vector2i.ZERO
var _moved: bool = false
var _destination := Vector2i.ZERO
var _reach: Dictionary[Vector2i, Array] = {}
var _skill_slot := 0
var _revive_slot := 0
var _sphere_item := -1
## O tipo da ação da mira de item: "capture" (a Semente) ou "berry" (a Fruta).
var _aim_action := "capture"
var _targets: Array[Vector2i] = []
## O triângulo aceso pelo 1º toque, que o 2º toque confirma (board-battle/33).
var _preview: Array[Vector2i] = []
## O Teleporte (veilmoth-line/03): o 1º toque escolhe quem vai, o 2º o hexágono livre.
var _mover := NO_MOVER
var _free: Array[Vector2i] = []
## Fugir depois de andar pede um segundo toque, que desfaz o passo.
var _flee_armed: bool = false

var _entries: Array[Dictionary] = []
var _entry_team := -1

var _zoom := 1.0
## O ponto do tabuleiro, sem escala, que fica no centro da área dele.
var _view_focus := Vector2.ZERO
var _pinch := PinchZoom.new()
var _pinch_start_zoom := 1.0
var _pinch_anchor := Vector2.ZERO
var _press_at: Variant = null
var _drag_last := Vector2.ZERO
var _dragging := false
var _opening_hold := OPENING_HOLD
var _opening_pan := OPENING_PAN
var _opening_pending := false
var _opening := false
var _opening_skip := false
var _opening_tween: Tween
## O ×2 vale até o jogo fechar, como num jogo de celular.
static var _speed := 1.0
var _speed_button := Button.new()
var _layer_rest := Vector2.ZERO
var _screen_shake: Tween
var _follow_tween: Tween

@onready var _enemy_card: BoardCreatureCard = %EnemyCard
@onready var _player_card: BoardCreatureCard = %PlayerCard
@onready var _board_area: Control = %BoardArea
var _weather_badge := WeatherBadge.new()
@onready var _board_layer: Control = %BoardLayer
@onready var _board: BoardView = %Board
@onready var _message: BattleLogLines = %Message
@onready var _log_box: PanelContainer = %LogBox
@onready var _more_icon: TextureRect = %MoreIcon
@onready var _bottom_panel: PanelContainer = %BottomPanel
@onready var _bottom: VBoxContainer = %Bottom
@onready var _play_form: VBoxContainer = %PlayForm
@onready var _skills_grid: GridContainer = %SkillsGrid
@onready var _skill_detail: SkillDetailCard = SkillDetailScene.instantiate()
@onready var _emergency_button: Button = %EmergencyButton
@onready var _wait_strip: PanelContainer = %WaitStrip
@onready var _wait_row: HBoxContainer = %WaitRow
@onready var _wait_label: Label = %WaitLabel
var _wait_face := CreatureFace.new()
@onready var _bag_button: Button = %BagButton
@onready var _flee_button: Button = %FleeButton
@onready var _wait_button: Button = %WaitButton
@onready var _result_box: VBoxContainer = %ResultBox
@onready var _result_label: Label = %ResultLabel
@onready var _result_message: Label = %ResultMessage
@onready var _exit_button: Button = %ExitButton
@onready var _next_panel: NextCreaturePanel = %NextPanel
@onready var _items_panel: BattleItemsPanel = %ItemsPanel
@onready var _level_up_overlay: LevelUpOverlay = %LevelUpOverlay
@onready var _tamer_level_overlay: TamerLevelOverlay = %TamerLevelOverlay
@onready var _evolution_overlay: EvolutionOverlay = %EvolutionOverlay
@onready var _codex_overlay: CodexRegisteredOverlay = %CodexRegisteredOverlay
@onready var _codex_seen_overlay: CodexSeenOverlay = %CodexSeenOverlay
@onready var _skill_overlay: SkillLearnOverlay = %SkillLearnOverlay
@onready var _history: BattleHistoryPanel = %HistoryPanel


func setup(params: Dictionary) -> void:
	_against_tamer = params.has("tamer_coord")
	_island_tamer_npc = params.get("island_tamer", 0)
	_league = bool(params.get("league", false))
	_challenge = params.get("challenge", false)
	_ranked = bool(params.get("ranked", false))
	_ranked_team.assign(params.get("ranked_team", []))
	_coord = params.get("tamer_coord", params.get("coord", Vector2i.ZERO))
	_hostile_spawn = int(params.get("spawn_id", 0))
	_test_slots = params.get("test_slots", 0)
	_skill_test = params.get("skill_test", {})
	_debug_battle = params.get("debug_battle", {})
	_biome = params.get("biome", BoardView.DEFAULT_BIOME)
	_zone = params.get("zone", "")
	_height = params.get("height", BoardView.DEFAULT_HEIGHT)
	_tutorial = bool(params.get("tutorial", false))
	_source = RecordedBattleSource.new(_tutorial_starter()) if _tutorial else SessionBattleSource.new(params)


## O inicial do jogador: o 1º da equipe com uma gravação da linha dele.
func _tutorial_starter() -> int:
	if Session.player == null:
		return 0
	for creature: CreatureInstance in Session.player.party:
		if not RecordedBattleSource.recording_path(creature.species_id).is_empty():
			return creature.species_id
	return 0


func _ready() -> void:
	for index: int in SKILL_SLOTS:
		var button: BattleSkillButton = SkillButtonScene.instantiate()
		button.chosen.connect(_choose_skill.bind(index + 1))
		button.refused.connect(_show_message)
		button.hold_started.connect(_open_skill_detail)
		button.hold_ended.connect(_skill_detail.hide)
		_skills_grid.add_child(button)
	_skill_detail.theme_type_variation = BattleTheme.PANEL
	add_child(_skill_detail)
	_style_controls()
	if not _skill_test.is_empty() or not _debug_battle.is_empty():
		_add_retry_button()
	_reserve_bottom()
	_skill_sound.bus = AudioSettings.SFX_BUS
	_hit_sound.bus = AudioSettings.SFX_BUS
	add_child(_skill_sound)
	add_child(_hit_sound)
	_enemy_card.clear()
	_player_card.clear()
	_emergency_button.pressed.connect(_choose_skill.bind(-1))
	_wait_button.pressed.connect(_wait)
	_player_card.swap_pressed.connect(_open_switch)
	_bag_button.pressed.connect(_open_bag)
	_flee_button.pressed.connect(_flee)
	_items_panel.chosen.connect(_use_item)
	_items_panel.capture_chosen.connect(_aim_sphere)
	_items_panel.berry_chosen.connect(_aim_berry)
	_items_panel.skill_chosen.connect(_use_item_on_skill)
	_items_panel.calm_chosen.connect(_aim_calm)
	_items_panel.flee_chosen.connect(_flee_with_item)
	_items_panel.revive_chosen.connect(_revive)
	_log_box.gui_input.connect(_on_log_input)
	_exit_button.pressed.connect(_leave)
	_board.cell_tapped.connect(_on_cell_tapped)
	_board.taps_blocked = func() -> bool: return _opening or _dragging or _pinch.blocks_tap()
	_pinch.pinch_started.connect(_on_pinch_started)
	_pinch.pinched.connect(_on_pinched)
	_board_area.item_rect_changed.connect(_fit_board)
	_board_area.add_child(_weather_badge)
	_weather_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_weather_badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_next_panel.chosen.connect(_on_creature_chosen)
	_add_speed_button()
	if _tutorial:
		_flee_button.hide()
		_speed_button.hide()
		_director = TutorialDirector.new(self, _source as RecordedBattleSource, TutorialSteps.load(_tutorial_starter()))
		_director.skipped.connect(_leave_tutorial)
		add_child(_director)
	_set_busy(true)
	_begin()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _add_speed_button() -> void:
	BattleHudStyle.blue_button(_speed_button, 22)
	_speed_button.custom_minimum_size = Vector2(84, 56)
	_speed_button.pressed.connect(func() -> void:
		_speed = 1.0 if _speed > 1.0 else FAST_SPEED
		_apply_speed())
	_board_area.add_child(_speed_button)
	_speed_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 12)
	_apply_speed()


func _apply_speed() -> void:
	Engine.time_scale = _play_speed()
	_speed_button.text = "×2" if _speed > 1.0 else "×1"


## O tutorial toca sempre no ×1, sem mudar a escolha do jogador.
func _play_speed() -> float:
	return 1.0 if _tutorial else _speed


## Congela a luta inteira por um instante, atacante e alvo juntos (o "hit stop").
func _hit_stop(seconds: float) -> void:
	Engine.time_scale = HIT_STOP_SCALE
	await get_tree().create_timer(seconds, true, false, true).timeout
	_apply_speed()


func _slow_motion(factor: float, seconds: float) -> void:
	Engine.time_scale = _play_speed() * factor
	await get_tree().create_timer(seconds, true, false, true).timeout
	_apply_speed()


func _shake_screen(amount: float) -> void:
	if _screen_shake != null and _screen_shake.is_running():
		_screen_shake.kill()
		_board_layer.position = _layer_rest
	_layer_rest = _board_layer.position
	_screen_shake = create_tween()
	var steps := 6
	for index: int in steps:
		var strength := amount * (1.0 - float(index) / steps)
		_screen_shake.tween_property(_board_layer, ^"position", _layer_rest + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, SCREEN_SHAKE_SECONDS / steps)
	_screen_shake.tween_property(_board_layer, ^"position", _layer_rest, SCREEN_SHAKE_SECONDS / steps)


func _input(event: InputEvent) -> void:
	if _opening:
		if _is_press(event):
			_skip_opening()
		get_viewport().set_input_as_handled()
		return
	# No tutorial a câmera é do roteiro: sem pinça, arraste nem roda.
	if _tutorial:
		return
	var area := _zoom_area()
	if _pinch.feed(event, area):
		get_viewport().set_input_as_handled()
		return
	var step := _pinch.wheel(event, area)
	if step != 0:
		get_viewport().set_input_as_handled()
		var point := _to_layer((event as InputEventMouseButton).position)
		_zoom_around(point, _board_point(point), _zoom * pow(WHEEL_ZOOM_STEP, step))
		return
	_drag(event, area)


## A área do tabuleiro quando ele está na frente, sem janela por cima; senão, nenhuma.
func _zoom_area() -> Rect2:
	if _board.board_size() == Vector2.ZERO or _leaving:
		return Rect2()
	for panel: Control in [_history, _codex_overlay, _codex_seen_overlay, _level_up_overlay, _tamer_level_overlay, _evolution_overlay, _skill_overlay, _next_panel, _items_panel]:
		if panel.visible:
			return Rect2()
	return _board_area.get_global_rect()


func _drag(event: InputEvent, area: Rect2) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_dragging = false
			_press_at = button.position if area.has_point(button.position) else null
		else:
			_press_at = null
		return
	var motion := event as InputEventMouseMotion
	if motion == null or _press_at == null or _pinch.blocks_tap() or _zoom <= 1.0:
		return
	if not _dragging:
		if motion.position.distance_to(_press_at) <= MAX_TAP_TRAVEL:
			return
		_dragging = true
		_drag_last = _press_at
	_view_focus -= (motion.position - _drag_last) / _board.scale.x
	_drag_last = motion.position
	_fit_board()


func _on_pinch_started(center: Vector2) -> void:
	_pinch_start_zoom = _zoom
	_pinch_anchor = _board_point(_to_layer(center))


func _on_pinched(ratio: float, center: Vector2) -> void:
	_zoom_around(_to_layer(center), _pinch_anchor, _pinch_start_zoom * ratio)


## Põe o ponto `board_point` do tabuleiro embaixo de `point`, da camada, no zoom novo.
func _zoom_around(point: Vector2, board_point: Vector2, zoom: float) -> void:
	var base := _base_ratio()
	if base <= 0.0:
		return
	_zoom = clampf(zoom, 1.0, _max_zoom())
	var ratio := base * _zoom
	var slot := _board_slot()
	_view_focus = (slot.get_center() - (point - board_point * ratio)) / ratio
	_fit_board()


func _to_layer(point: Vector2) -> Vector2:
	return _board_layer.get_global_transform().affine_inverse() * point


func _board_point(layer_point: Vector2) -> Vector2:
	return (layer_point - _board.position) / _board.scale.x


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F3 and OS.has_feature("editor"):
		get_viewport().set_input_as_handled()
		_toggle_debug()


func handle_back() -> bool:
	if _leaving:
		return false
	if _director != null and _director.handle_back():
		return true
	if _history.visible:
		_history.close()
	elif _codex_overlay.visible:
		_codex_overlay.close()
	elif _codex_seen_overlay.visible:
		_codex_seen_overlay.close()
	elif _level_up_overlay.visible:
		_level_up_overlay.close()
	elif _tamer_level_overlay.visible:
		_tamer_level_overlay.close()
	elif _evolution_overlay.visible:
		_evolution_overlay.go_back()
	elif _skill_overlay.visible:
		_skill_overlay.go_back()
	elif _victory != null:
		_victory.go_back()
	elif _next_panel.visible:
		_next_panel.go_back()
	elif _items_panel.visible:
		_items_panel.go_back()
	elif _skill_slot != 0 or _sphere_item >= 0:
		_cancel_skill()
	elif _flee_armed:
		_disarm_flee()
	elif _ranked_result != null:
		_leave_ranked()
	elif _result_box.visible:
		_leave()
	elif _ranked:
		_forfeit()
	return true


func _begin() -> void:
	_show_message(SEARCHING_TEXT)
	@warning_ignore("redundant_await")
	var result: Result = await _source.start()
	_show_message("")
	if not result.ok:
		# A transição não deixa a tela preta sobre o erro (battle-intro/01).
		BattleIntro.reveal()
		Music.fade_out()
		_show_exit(result.error, false)
		if Session.is_no_energy(result):
			var panel := EnergyPanel.new()
			add_child(panel)
			panel.open(true)
		return
	var turn: BoardTurn = result.data
	_remember_xp(turn.view)
	_meet_tamer(turn.view)
	if turn.view.field_interior_id > 0:
		var room := await Session.load_interior(turn.view.field_interior_id)
		# Sem a sala, a luta segue no chão de Explorar.
		if room.ok:
			_board.set_room(room.data)
	_board.set_board(turn.view.board_cells, _biome, _height, _zone)
	_board.set_weather(turn.view.weather_id)
	_weather_badge.set_weather(turn.view.weather_id, turn.view.weather_element_id, turn.view.weather_bonus)
	_frame_cells(turn.view.player_cells.values())
	_opening_pending = true
	BattleIntro.reveal()
	await _show_turn(turn)
	_narrator.begin_turns()


func _remember_xp(view: BoardBattleView) -> void:
	for creature: BattleCreature in view.team:
		var party_creature := _party_creature(creature.uid)
		if party_creature != null:
			_xp_by_uid[creature.uid] = party_creature.xp_ratio()


func _xp_of(key: String) -> float:
	var view := _view if _view != null else _incoming
	var index: int = _team_index.get(key, -1)
	if view == null or index < 0 or index >= view.team.size():
		return -1.0
	return _xp_by_uid.get(view.team[index].uid, -1.0)


func _meet_tamer(view: BoardBattleView) -> void:
	if not view.tamer_name.is_empty():
		_tamer_name = view.tamer_name
	elif view.tamer_name_id > 0:
		_tamer_name = GameData.get_npc_tamer_name(view.tamer_name_id)
	else:
		return
	_narrator.set_tamer_name(_tamer_name)
	_flee_button.hide()
	if _ranked:
		_flee_button.text = FORFEIT_TEXT
		_flee_button.show()
		_bag_button.hide()


## O teste de Técnica e a luta do Debug do Hub com o lado emprestado não gravam nada.
func _is_sandbox() -> bool:
	return not _skill_test.is_empty() or not (_debug_battle.get("team", []) as Array).is_empty()


func _style_controls() -> void:
	theme = BattleTheme.get_theme()
	_bottom_panel.add_theme_stylebox_override(&"panel", BattleHudStyle.bottom_panel())
	_log_box.add_theme_stylebox_override(&"panel", BattleHudStyle.log_box())
	_wait_strip.add_theme_stylebox_override(&"panel", BattleHudStyle.card(UiPalette.BATTLE_LOG_ENEMY))
	for action: Array in [[_wait_button, "pass"], [_bag_button, "bag"], [_flee_button, "flee"]]:
		var button: Button = action[0]
		BattleHudStyle.blue_button(button, ACTION_FONT_SIZE)
		button.icon = BattleTheme.icon(action[1])
		button.expand_icon = true
		button.add_theme_constant_override(&"icon_max_width", ACTION_ICON_SIZE)
	BattleHudStyle.blue_button(_emergency_button, BIG_BUTTON_FONT_SIZE)
	BattleHudStyle.blue_button(_exit_button, BIG_BUTTON_FONT_SIZE)
	_wait_face.face_size = WAIT_FACE_SIZE
	_wait_row.add_child(_wait_face)
	_wait_row.move_child(_wait_face, 0)
	ShopStyle.text(_wait_label, WAIT_FONT_SIZE, Color.WHITE)
	_more_icon.texture = BattleTheme.icon("more")


func _on_log_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		_history.open()


func _show_message(text: String) -> void:
	_message.show_notice(text)
	_more_icon.visible = false


## O tabuleiro fica parado (board-battle/08): o bloco de baixo guarda sempre a altura
## da mais alta das suas formas (as Técnicas com as ações, a faixa da vez ou o resultado).
## Assim a área do tabuleiro só muda com a janela.
func _reserve_bottom() -> void:
	var tallest := 0.0
	for form: Control in [_play_form, _wait_strip, _result_box]:
		tallest = maxf(tallest, form.get_combined_minimum_size().y)
	_wait_strip.custom_minimum_size.y = _play_form.get_combined_minimum_size().y
	var gap := _bottom.get_theme_constant(&"separation")
	_bottom.custom_minimum_size.y = _player_card.get_combined_minimum_size().y + tallest + gap


## O zoom em que o hexágono fica do tamanho do 3 × 6 inteiro na mesma área, o de antes da board-size.
func _hex_zoom() -> float:
	var base := _base_ratio()
	if base <= 0.0:
		return 1.0
	return maxf(1.0, _fit_ratio(BoardView.rect_size(HEX_REFERENCE.x, HEX_REFERENCE.y)) / base)


func _start_zoom() -> float:
	return minf(_hex_zoom() * START_ZOOM, _max_zoom())


## Desliza a vista até o ponto; com `wait`, espera quando o deslize é longo.
func _follow(point: Vector2, wait: bool = false) -> void:
	if _opening or _dragging or _pinch.blocks_tap():
		return
	if _follow_tween != null:
		_follow_tween.kill()
	var distance := _view_focus.distance_to(point)
	_follow_tween = create_tween()
	_follow_tween.tween_method(_set_focus, _view_focus, point, FOLLOW_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if wait and distance > FOLLOW_WAIT_DISTANCE:
		await get_tree().create_timer(FOLLOW_SECONDS).timeout


func _token_point(key: String) -> Vector2:
	return _board.cell_center(_board.token_cell(key))


func _max_zoom() -> float:
	return MAX_ZOOM * _hex_zoom()


## O time do jogador, o inimigo e quem faz a primeira vez, no zoom do hexágono (board-size/02).
func _play_opening(first_key: String) -> void:
	_opening_pending = false
	_opening = true
	_opening_skip = false
	_zoom = _start_zoom()
	var player_center := _team_center("player:")
	var last := _board.cell_center(_board.token_cell(first_key)) if _board.has_token(first_key) else player_center
	_set_focus(player_center)
	await _opening_wait(_opening_hold)
	await _opening_pan_to(_team_center("enemy:"))
	await _opening_wait(_opening_hold)
	await _opening_pan_to(last)
	if _opening_skip:
		_set_focus(last)
	_opening = false


## Os Ecobeasts entram já no zoom da abertura, sem o campo inteiro antes dela.
func _frame_cells(cells: Array) -> void:
	_zoom = _start_zoom()
	if cells.is_empty():
		_fit_board()
		return
	var total := Vector2.ZERO
	for cell: Vector2i in cells:
		total += _board.cell_center(cell)
	_set_focus(total / cells.size())


func _first_actor(events: Array[Dictionary]) -> String:
	for event: Dictionary in events:
		if DictFields.get_string(event, "type") == "vez_started":
			return "%s:%d" % [DictFields.get_string(event, "side"), DictFields.get_int(event, "position")]
	return ""


func _team_center(prefix: String) -> Vector2:
	var total := Vector2.ZERO
	var count := 0
	for key: String in _names:
		if key.begins_with(prefix) and _board.has_token(key):
			total += _board.cell_center(_board.token_cell(key))
			count += 1
	return total / count if count > 0 else _view_focus


func _set_focus(point: Vector2) -> void:
	_view_focus = point
	_fit_board()


func _opening_wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not _opening_skip:
		await get_tree().process_frame
		left -= get_process_delta_time()


func _opening_pan_to(point: Vector2) -> void:
	if _opening_skip:
		return
	if _opening_pan <= 0.0:
		_set_focus(point)
		return
	_opening_tween = create_tween()
	_opening_tween.tween_method(_set_focus, _view_focus, point, _opening_pan).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while _opening_tween.is_running():
		await get_tree().process_frame


func _skip_opening() -> void:
	_opening_skip = true
	if _opening_tween != null:
		_opening_tween.kill()


static func _is_press(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	if button != null:
		return button.pressed
	var touch := event as InputEventScreenTouch
	return touch != null and touch.pressed


func _base_ratio() -> float:
	return _fit_ratio(_board.board_size())


func _fit_ratio(board_size: Vector2) -> float:
	if board_size == Vector2.ZERO:
		return 0.0
	var area := _board_area.size
	return minf(minf(area.x / board_size.x, area.y / board_size.y), area.x / REFERENCE_BOARD_WIDTH)


func _board_slot() -> Rect2:
	return _board_layer.get_global_transform().affine_inverse() * _board_area.get_global_rect()


## No eixo em que o tabuleiro aproximado passa da área, ele a cobre inteira; no outro,
## fica centralizado.
func _fit_board() -> void:
	var base := _base_ratio()
	# Antes de a coluna ter tamanho, não há onde pôr o tabuleiro.
	if base <= 0.0:
		return
	var board_size := _board.board_size()
	var ratio := base * _zoom
	var scaled := board_size * ratio
	var slot := _board_slot()
	var at := slot.get_center() - _view_focus * ratio
	for axis: int in 2:
		if scaled[axis] > slot.size[axis]:
			at[axis] = clampf(at[axis], slot.end[axis] - scaled[axis], slot.position[axis])
		else:
			at[axis] = slot.position[axis] + (slot.size[axis] - scaled[axis]) / 2.0
	_view_focus = (slot.get_center() - at) / ratio
	_board.scale = Vector2.ONE * ratio
	_board.size = board_size
	_board.position = at
	_board.cover_screen(_unzoomed_screen(base, board_size, slot))


## A tela no tabuleiro com o zoom 1: presa pelo RF-05, a vista de qualquer zoom fica dentro dela.
func _unzoomed_screen(base: float, board_size: Vector2, slot: Rect2) -> Rect2:
	var at := slot.position + (slot.size - board_size * base) / 2.0
	var screen := _board_layer.get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	return Rect2((screen.position - at) / base, screen.size / base)


func _show_turn(turn: BoardTurn) -> void:
	_set_busy(true)
	_incoming = turn.view
	_board.light([], Color.TRANSPARENT)
	_narrator.set_team_names(_team_names(turn.view))
	_queue_discovered(turn)
	for event: Dictionary in turn.events:
		if _opening_pending and not OPENING_SETUP.has(DictFields.get_string(event, "type")):
			await _play_opening(_first_actor(turn.events))
			await _announce_seen()
		await _play_event(event)
		_note_entered(event)
		if not _opening_pending:
			await _announce_seen()
		if _director != null and DictFields.get_string(event, "type") == "vez_started" and DictFields.get_string(event, "side") == "enemy":
			await _director.hold()
	if _opening_pending:
		await _play_opening(_first_actor(turn.events))
	await _announce_seen()
	if turn.view.phase == "ended":
		_play_end_music(turn.view.result)
	var destination := _narrator.describe_captured_to(turn.captured_to)
	if not destination.is_empty():
		_history.add_line(destination)
	if not _tutorial:
		for species_id: int in turn.registered_species_ids:
			await _codex_overlay.play(species_id)
	_view = turn.view
	_sync_board()
	match _view.phase:
		"choose_action":
			_begin_vez()
			turn_shown.emit.call_deferred()
		"choose_next":
			_begin_entries()
			turn_shown.emit.call_deferred()
		"ended":
			_show_controls(false)
			var highlights := _end_highlights(turn)
			var extra := _end_lines(turn)
			if _shows_victory(turn):
				if _director != null:
					await _director.hold()
				await _show_victory(turn, highlights, extra)
				return
			highlights.append_array(extra)
			if not _tutorial:
				await _celebrate(turn.progression)
				await _celebrate_tamer(turn.tamer_progress)
			if turn.has_ranked:
				_show_ranked_result(_view.result == "victory", _result_text(), turn.ranked_glory_delta, turn.ranked_glory, highlights, turn.ranked_division_before, turn.ranked_division)
			else:
				_show_exit(_exit_text(highlights), true)
			turn_shown.emit.call_deferred()


## A Insígnia e a Liga, em destaque na vitória, e o que elas mudam no Session.
func _end_highlights(turn: BoardTurn) -> Array[String]:
	var lines: Array[String] = []
	if not turn.arena_won_name.is_empty():
		lines.append(ARENA_WON_TEXT % turn.arena_won_name)
		Session.open_arena_room(turn.arena_next_interior_id)
	if turn.league_result:
		lines.append(league_text(turn))
		Session.league_run = 0 if turn.league_champion else turn.league_next_position
	return lines


## Os outros avisos do fim: os Marcos e a ilha nova.
func _end_lines(turn: BoardTurn) -> Array[String]:
	var lines: Array[String] = []
	for milestone: Dictionary in turn.milestones:
		lines.append(BadgeCasePanel.milestone_text(milestone))
	if not turn.island_unlocked_name.is_empty():
		lines.append(ISLAND_UNLOCKED_TEXT % turn.island_unlocked_name)
	return lines


func _exit_text(extra: Array[String]) -> String:
	var lines: Array[String] = [_result_text()]
	lines.append_array(extra)
	return "\n".join(lines).strip_edges()


func _shows_victory(turn: BoardTurn) -> bool:
	if _tutorial:
		return _view.result in ["victory", "captured"]
	return _view.result in ["victory", "captured"] and not turn.has_ranked and not _is_sandbox()


## A tela de vitória (board-battle/48). Ela pausa em cada nível subido para as telas de nível;
## o Continuar só sai da luta.
func _show_victory(turn: BoardTurn, highlights: Array[String], extra: Array[String]) -> void:
	_board.light([], Color.TRANSPARENT)
	var members: Array[Dictionary] = []
	var shown: Array[CreatureProgress] = []
	var progression: Array[CreatureProgress] = []
	if not _tutorial:
		progression = turn.progression
	for progress: CreatureProgress in progression:
		if progress.xp_gained <= 0 and not progress.leveled_up():
			continue
		var creature: BattleCreature = _view.team[progress.team_index]
		members.append({
			"species_id": creature.species_id,
			"name": _player_name(creature),
			"level_before": progress.level_before,
			"level_after": progress.level_after,
			"ratio_before": _xp_by_uid.get(progress.uid, 0.0),
			"ratio_after": progress.xp_ratio(),
			"xp": progress.xp_gained,
		})
		shown.append(progress)
		_xp_by_uid[progress.uid] = progress.xp_ratio()
	_victory = VictoryResult.new()
	# No tutorial, 2 desmaiam e o último é capturado: o motor chama isso de vitória.
	var captured := _view.result == "captured" or (_tutorial and not _captured_key.is_empty())
	if captured:
		_victory.ribbon_text = VictoryResult.CAPTURE_TEXT
		_victory.hero_species_id = _species.get(_captured_key, -1)
	elif turn.league_champion:
		_victory.ribbon_text = VictoryResult.CHAMPION_TEXT
	add_child(_victory)
	# Por baixo das telas de nível, da Evolução e das Técnicas, que tocam no meio dela.
	move_child(_victory, _level_up_overlay.get_index())
	_victory.level_reached.connect(func(index: int) -> void:
		var progress := shown[index]
		var creature: BattleCreature = _view.team[progress.team_index]
		var final := await _celebrate_level(progress, creature, _player_name(creature))
		if _victory == null:
			return
		_victory.set_member(index, final["species_id"], final["name"])
		_victory.resume())
	_victory.tamer_leveled.connect(func() -> void:
		if Session.player != null:
			await _tamer_level_overlay.play(turn.tamer_progress, Session.player.appearance)
		if _victory != null:
			_victory.resume())
	var headline := _victory_headline()
	if captured:
		headline = _narrator.describe_captured_to(turn.captured_to)
		if headline.is_empty():
			headline = RESULT_TEXTS["captured"]
	if _tutorial:
		_victory.open(headline, members, 0, null, highlights, extra)
		turn_shown.emit.call_deferred()
		await _victory.continue_pressed
		_finish_tutorial()
		return
	_victory.open(headline, members, _coins_won, turn.tamer_progress, highlights, extra)
	turn_shown.emit.call_deferred()
	await _victory.continue_pressed
	_victory.queue_free()
	_victory = null
	# O resultado de hoje fica por baixo: se recarregar o jogador falhar, o erro e o Voltar aparecem nele.
	highlights.append_array(extra)
	_show_exit(_exit_text(highlights), true)
	_leave()


func _finish_tutorial() -> void:
	if _leaving or _tutorial_left or _victory == null:
		return
	_victory.queue_free()
	_victory = null
	if _director != null:
		await _director.farewell(Session.player.name if Session.player != null else "")
	_leave_tutorial()


func _leave_tutorial() -> void:
	if _leaving or _tutorial_left:
		return
	_tutorial_left = true
	if not tutorial_finished.get_connections().is_empty():
		tutorial_finished.emit()
		return
	_leaving = true
	Music.fade_out()
	Home.go()


func _victory_headline() -> String:
	if not _tamer_name.is_empty():
		return TAMER_RESULT_TEXTS["victory"] % _tamer_name
	var names: Array[String] = []
	for key: String in _names:
		if key.begins_with("enemy:") and not names.has(_names[key]):
			names.append(_names[key])
	if names.is_empty():
		return RESULT_TEXTS["victory"]
	var listed := names[-1] if names.size() == 1 else "%s e %s" % [", ".join(names.slice(0, -1)), names[-1]]
	return VICTORY_WILD_TEXT % listed


## O fim da luta competitiva (competitive/06): a tela de resultado por cima do tabuleiro.
func _show_ranked_result(won: bool, headline: String, delta: int, glory: int, extra: Array[String], division_before: Dictionary = {}, division: Dictionary = {}) -> void:
	_needs_reload = true
	_board.light([], Color.TRANSPARENT)
	_show_controls(false)
	_ranked_result = RankedResult.new()
	add_child(_ranked_result)
	_ranked_result.back_pressed.connect(_leave_ranked)
	_ranked_result.again_pressed.connect(_leave_ranked)
	_ranked_result.open(won, headline, delta, glory, _ranked_team, extra, true, division_before, division)


func _leave_ranked() -> void:
	if _leaving:
		return
	_ranked_result.set_busy(true)
	await _leave()
	if is_inside_tree() and not _leaving:
		RankedResult.search_again = false
		_ranked_result.set_busy(false)
		_ranked_result.set_error(_result_message.text)


## A tentativa da Liga no fim da luta (arenas-league/04).
static func league_text(turn: BoardTurn) -> String:
	if turn.league_champion:
		return "Você é Campeão da Liga!"
	if turn.league_next_position > 1:
		return "Guardião %d de 4 vencido" % (turn.league_next_position - 1)
	return "A sua tentativa na Liga acabou."


func _queue_discovered(turn: BoardTurn) -> void:
	if _tutorial:
		return
	var count := turn.discovered_species_ids.size()
	for index: int in count:
		var species_id := turn.discovered_species_ids[index]
		if not _seen_pending.has(species_id):
			_seen_pending[species_id] = turn.codex_seen_count - count + index + 1


func _note_entered(event: Dictionary) -> void:
	if DictFields.get_string(event, "type") != "creature_entered" or DictFields.get_string(event, "side") != "enemy":
		return
	var species_id := DictFields.get_int(event, "species_id")
	if _seen_pending.get(species_id, 0) > 0 and not _seen_entered.has(species_id):
		_seen_entered.append(species_id)


## Um aviso por espécie nova que já está no tabuleiro; ela sai da lista e não volta.
func _announce_seen() -> void:
	var total := GameData.get_all_species().size()
	while not _seen_entered.is_empty():
		var species_id: int = _seen_entered.pop_front()
		var seen: int = _seen_pending[species_id]
		_seen_pending[species_id] = 0
		await _codex_seen_overlay.play(species_id, seen, total)


func _play_event(event: Dictionary) -> void:
	var type := DictFields.get_string(event, "type")
	if type == "coins_gained":
		_coins_won += DictFields.get_int(event, "amount")
	var side := DictFields.get_string(event, "side")
	var key := "%s:%d" % [side, DictFields.get_int(event, "position")]
	var thrower := key
	if type == "capture_attempted" or type == "berry_eaten":
		# A Semente não tem lado, e a Fruta é de quem lança: `target` é a vaga do selvagem.
		side = "enemy"
		key = "enemy:%d" % DictFields.get_int(event, "target")
	match type:
		"capture_attempted":
			_focus(side, key)
			if DictFields.get_bool(event, "success"):
				_captured_key = key
			await _board.capture(key, DictFields.get_bool(event, "success"))
		"berry_eaten":
			_focus(side, key)
			await _board.throw_berry(thrower, key, _item_texture(DictFields.get_id(event, "item_id")))
		"creature_entered":
			_enter(key, side, event)
		"vez_started":
			_attacker_key = ""
			_attack_skill_id = -1
			_board.set_active(key)
			_focus(side, key)
			if side == "enemy":
				_show_wait(key)
			elif not _result_box.visible:
				_show_controls(true)
			if _board.has_token(key):
				_follow(_token_point(key))
		"moved":
			var path := _path_of(event)
			if not path.is_empty() and _board.has_token(key) and _board.token_cell(key) != path[-1]:
				await _board.walk(key, path)
		"skill_used":
			_attacker_key = key
			_attack_skill_id = DictFields.get_id(event, "skill_id")
			_effect_played = false
			_projectile_flown = false
			_sound_played = false
			_hits_seen = 0
			var area := _cells_of(DictFields.get_array(event, "cells"))
			_board.light(area, UiPalette.BOARD_AREA)
			if not area.is_empty() and _board.has_token(key):
				await _follow((_token_point(key) + _area_center(area)) / 2.0, true)
			# Primeiro "Ruvo usou Arranhão.", com a área acesa; depois o golpe.
			await _say(type, side, key, event)
			await _play_user_effect(key, area)
			if _targets_self() or area.is_empty():
				await _board.attack_shake(key)
			elif not _dashes():
				await _board.lunge(key, _area_center(area))
			var projectile := _projectile_texture()
			if projectile != null:
				# A Técnica que voa (board-battle/15): o impacto do próximo evento vem junto da chegada.
				await _fly_projectile(area, projectile)
				_board.light([], Color.TRANSPARENT)
				return
			_board.light([], Color.TRANSPARENT)
			# A proteção e a cura em si mesmo não geram evento com efeito (board-battle/18).
			if _targets_self():
				await _play_skill_effect(key)
			if _protects() and _statuses.protect(key):
				_show_statuses([key])
		"teleported":
			await _board.teleport(key, BoardBattleView.cell_of(DictFields.get_dict(event, "to")))
		"dashed":
			await _dash(key, _path_of(event))
		"displaced":
			await _board.slide_along(key, _path_of(event))
		"fainted":
			_shake_screen(SCREEN_SHAKE_KO)
			_slow_motion(KO_SLOW_SCALE, KO_SLOW_SECONDS)
			_board.fade(key)
			_set_stages(key, {})
		"creature_left":
			var defeated: bool = side == "enemy" and _hp.get(key, 1) <= 0
			await _board.vanish(key, defeated)
			_refresh_cards()
		"mark_placed":
			_marks[BoardBattleView.cell_of(DictFields.get_dict(event, "cell"))] = DictFields.get_int(event, "ground_effect_id")
			_refresh_marks()
		"mark_ended":
			_marks.erase(BoardBattleView.cell_of(DictFields.get_dict(event, "cell")))
			_refresh_marks()
		"item_used":
			_update_team_hp(DictFields.get_int(event, "team_index"), DictFields.get_int(event, "hp"))
			if not DictFields.get_string(event, "cured_status").is_empty():
				_cure_team(DictFields.get_int(event, "team_index"))
		"shielded":
			if not _effect_played and _board.has_token(key):
				await _play_skill_effect(key)
			_set_shield(key, DictFields.get_int(event, "shield"))
		"shield_broken":
			_set_shield(key, 0)
		"stat_changed", "status_applied":
			if not _effect_played and _board.has_token(key):
				await _play_skill_effect(key)
			_board.float_sign(key, BattleSign.from_event(event))
			_show_statuses(_statuses.apply(event, key))
			if type == "stat_changed":
				_set_stage(key, DictFields.get_string(event, "stat"), DictFields.get_int(event, "value"))
	if type != "status_applied":
		_show_statuses(_statuses.apply(event, key))
	if type in HP_EVENTS and _board.has_token(key):
		# A cura de uma Técnica para o time também mostra o efeito em quem recebe.
		var repeated_hit := type == "damage" and _multi_hit() and _hits_seen > 0
		if (type == "damage" and not repeated_hit) or (type == "healed" and not _effect_played):
			await _play_skill_effect(key)
		if type == "damage":
			_hits_seen += 1
		var before: int = _hp.get(key, 0)
		var max_hp: int = _max_hp.get(key, 0)
		_hp[key] = DictFields.get_int(event, "hp")
		if event.has("shield"):
			_set_shield(key, DictFields.get_int(event, "shield"))
		var amount := DictFields.get_int(event, "amount") if type in AMOUNT_EVENTS else DictFields.get_int(event, "damage")
		if type in LOSS_EVENTS:
			var kind := _hit_kind(type, event)
			_play_hit_sound(kind)
			var critical := type == "damage" and DictFields.get_bool(event, "is_critical")
			var knocked_out: bool = _hp[key] <= 0
			var big := kind == "super" or critical
			await _hit_stop(HIT_STOP_KO if knocked_out else HIT_STOP_BIG if big else HIT_STOP)
			# A vida começa a descer no impacto, e a frase só vem quando ela termina.
			_board.set_hp(key, _hp[key], max_hp)
			_focus(side, key)
			var drain := HpBar.drain_seconds(float(before) / max_hp, float(_hp[key]) / max_hp) if max_hp > 0 else 0.0
			var settle := get_tree().create_timer(drain)
			_board.hit(key)
			if big and not knocked_out:
				_shake_screen(SCREEN_SHAKE)
			_board.float_damage(key, amount, kind if kind != "normal" else "", critical)
			if type == "damage" and _multi_hit():
				await get_tree().create_timer(MULTI_HIT_GAP).timeout
			else:
				await settle.timeout
		else:
			_board.set_hp(key, _hp[key], max_hp)
			_focus(side, key)
			_board.float_heal(key, amount)
	if type != "skill_used":
		await _say(type, side, key, event)


func _say(type: String, side: String, key: String, event: Dictionary) -> void:
	var line := _line_for(type, side, key, event)
	if line.is_empty():
		return
	_history.add_line(line)
	# Os golpes seguidos só vão ao histórico; o log escreve o "Acertou N vezes!".
	if type in HISTORY_ONLY or (type == "damage" and _multi_hit()):
		return
	await _type_line(_colorize(line, key))
	await get_tree().create_timer(LINE_BEAT).timeout


func _area_center(area: Array[Vector2i]) -> Vector2:
	var total := Vector2.ZERO
	for cell: Vector2i in area:
		total += _board.cell_center(cell)
	return total / area.size()


## As cores das frases (pedido do dono): o seu lado, o outro, a eficácia e o nome da
## Técnica na cor do Elemento dela; o HP perdido ou recuperado fica na cor neutra. `key` é quem a frase conta, e o nome dele
## ganha a cor do lado dele mesmo quando os dois lados têm a mesma espécie.
func _colorize(line: String, key: String) -> String:
	var text := line.replace("[", "[lb]")
	var paints: Array[Array] = []
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	if skill != null:
		paints.append([skill.name, GameData.get_element(skill.element_id).color.lightened(UiPalette.BATTLE_LOG_ELEMENT_LIGHTEN)])
	paints.append(["Muito eficaz!", UiPalette.HUD_GOLD])
	paints.append(["Pouco eficaz.", UiPalette.HUD_DIM])
	paints.append(["Crítico!", UiPalette.BATTLE_LOG_CRITICAL])
	var names: Array[String] = []
	if _names.has(key):
		names.append(key)
	for other: String in _names:
		if other != key:
			names.append(other)
	for name_key: String in names:
		paints.append([_names[name_key], UiPalette.BATTLE_LOG_PLAYER if name_key.begins_with("player:") else UiPalette.BATTLE_LOG_ENEMY])
	# Cada trecho vira uma marca antes de ganhar a cor, para um nome não pintar dentro de outro.
	var pieces: Array[String] = []
	for paint: Array in paints:
		var needle: String = paint[0]
		if needle.is_empty() or not text.contains(needle):
			continue
		text = text.replace(needle, "\u0001%d\u0002" % pieces.size())
		pieces.append("[color=#%s]%s[/color]" % [(paint[1] as Color).to_html(false), needle])
	for index: int in pieces.size():
		text = text.replace("\u0001%d\u0002" % index, pieces[index])
	return text


func _play_skill_effect(target_key: String) -> void:
	if _attack_skill_id < 0:
		return
	_effect_played = true
	var skill := GameData.get_skill(_attack_skill_id)
	if skill == null:
		return
	# Com projétil ou efeito em quem usa, o som já tocou; o impacto fica com o som de dano.
	if not _sound_played:
		_play_skill_sound(skill)
	var path := ContentFiles.SKILL_EFFECT_PATH % skill.slug
	if not ResourceLoader.exists(path):
		return
	var from: Variant = _board.token_position(_attacker_key)
	var to: Variant = _board.token_position(target_key)
	var mirrored: bool = from != null and to != null and (from as Vector2).x > (to as Vector2).x
	var flipped: bool = _projectile_flown and from != null and to != null and (from as Vector2).y < (to as Vector2).y
	await _board.play_effect(target_key, load(path) as Texture2D, mirrored, flipped, SkillFx.of(skill.slug))


## O efeito em quem usa (board-battle/55), antes do golpe, com o som da Técnica.
func _play_user_effect(user_key: String, area: Array[Vector2i]) -> void:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	if skill == null:
		return
	var path := ContentFiles.SKILL_USER_EFFECT_PATH % skill.slug
	if not ResourceLoader.exists(path):
		return
	var from: Variant = _board.token_position(user_key)
	var mirrored: bool = from != null and not area.is_empty() and (from as Vector2).x > _area_center(area).x
	_play_skill_sound(skill)
	await _board.play_effect(user_key, load(path) as Texture2D, mirrored, false, SkillFx.of(skill.slug + "_user"))


func _play_skill_sound(skill: Skill) -> void:
	_sound_played = true
	var path := ContentFiles.SKILL_SOUND_PATH % skill.slug
	if ResourceLoader.exists(path):
		_skill_sound.stream = load(path) as AudioStream
		_skill_sound.play()


## O avanço (starter-skills/07): o fogo corre pelo caminho e o Ecobeast desliza junto.
## O efeito tem o nome `<slug>_dash`, para o golpe no alvo não tocá-lo de novo.
func _dash(key: String, path: Array[Vector2i]) -> void:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	if skill == null or path.is_empty():
		return
	if not _sound_played:
		_play_skill_sound(skill)
	var effect_name := skill.slug + DASH_EFFECT_SUFFIX
	var file := ContentFiles.SKILL_EFFECT_PATH % effect_name
	var texture: Texture2D = load(file) as Texture2D if ResourceLoader.exists(file) else null
	await _board.dash(key, path, texture, SkillFx.of(effect_name))


func _dashes() -> bool:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	return skill != null and skill.is_dash()


func _projectile_texture() -> Texture2D:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	if skill == null:
		return null
	var path := ContentFiles.SKILL_PROJECTILE_PATH % skill.slug
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _item_texture(item_id: int) -> Texture2D:
	var item := GameData.get_item(item_id)
	if item == null:
		return null
	var path := ItemIcon.SPRITE_PATH % item.slug
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _multi_hit() -> bool:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	return skill != null and skill.max_hits > 1


func _protects() -> bool:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	if skill == null:
		return false
	for effect: SkillEffect in skill.effects:
		if effect.effect_slug == "protect":
			return true
	return false


func _targets_self() -> bool:
	var skill := GameData.get_skill(_attack_skill_id) if _attack_skill_id >= 0 else null
	return skill != null and GameData.get_row("skill_targets", skill.skill_target_id).get("slug", "") == SELF_TARGET


func _fly_projectile(area: Array[Vector2i], texture: Texture2D) -> void:
	_projectile_flown = true
	_play_skill_sound(GameData.get_skill(_attack_skill_id))
	await _board.fly_projectile(_attacker_key, area, texture)


func _hit_kind(type: String, event: Dictionary) -> String:
	if type != "damage":
		return "normal"
	var multiplier := DictFields.get_float(event, "multiplier", 1.0)
	if multiplier > 1.0:
		return "super"
	if multiplier < 1.0:
		return "weak"
	return "normal"


func _play_hit_sound(kind: String) -> void:
	var path := ContentFiles.HIT_SOUND_PATH % kind
	if ResourceLoader.exists(path):
		_hit_sound.stream = load(path) as AudioStream
		_hit_sound.play()




## Escreve a frase no log letra por letra; termina com ela inteira (board-battle/09).
## Espera um timer, e não o Tween, para nunca ficar presa se o Tween for trocado.
func _type_line(text: String) -> void:
	_more_icon.visible = false
	var seconds := _message.push(text, CHARS_PER_SECOND)
	await get_tree().create_timer(seconds).timeout
	_message.finish_typing()
	_more_icon.visible = true


func _enter(key: String, side: String, event: Dictionary) -> void:
	var species_id := DictFields.get_int(event, "species_id")
	var team_index := DictFields.get_int(event, "team_index")
	var display_name := GameData.get_species(species_id).name
	_held[key] = 0
	if side == "player" and _incoming != null and team_index < _incoming.team.size():
		display_name = _player_name(_incoming.team[team_index])
		_held[key] = _incoming.team[team_index].held_item_id
	_names[key] = display_name
	_species[key] = species_id
	_max_hp[key] = DictFields.get_int(event, "max_hp")
	_level[key] = DictFields.get_int(event, "level")
	_hp[key] = DictFields.get_int(event, "hp")
	_team_index[key] = team_index
	var cell := BoardBattleView.cell_of(DictFields.get_dict(event, "cell"))
	_board.place(key, side, species_id, _hp[key], _max_hp[key], cell)
	_set_stages(key, {})
	_refresh_cards()


func _revived_name(side: String, event: Dictionary) -> String:
	var team_index := DictFields.get_int(event, "team_index")
	if side == "player" and _incoming != null and team_index < _incoming.team.size():
		return _player_name(_incoming.team[team_index])
	return GameData.get_species(DictFields.get_int(event, "species_id")).name


func _line_for(type: String, side: String, key: String, event: Dictionary) -> String:
	var who: String = _names.get(key, "")
	if BOARD_LINES.has(type):
		return BOARD_LINES[type] % who
	match type:
		"round_started":
			return "Rodada %d." % DictFields.get_int(event, "round")
		"mark_placed":
			return "%s!" % GameData.get_ground_effect(DictFields.get_int(event, "ground_effect_id")).name
		"coins_gained":
			var species := GameData.get_species(DictFields.get_int(event, "species_id"))
			return "Você recebeu %d moedas por derrotar %s." % [DictFields.get_int(event, "amount"), species.name]
		"coins_lost":
			return "Você perdeu %d moedas." % DictFields.get_int(event, "amount")
		"teleported":
			return ("%s se teleportou." if key == _attacker_key else "%s foi teleportado.") % who
		"displaced":
			return ("%s foi puxado." if DictFields.get_bool(event, "pull") else "%s foi empurrado.") % who
		"collided":
			var against := DictFields.get_dict(event, "against")
			if against.is_empty():
				return "%s bateu na borda!" % who
			var other: String = _names.get("%s:%d" % [DictFields.get_string(against, "side"), DictFields.get_int(against, "position")], "")
			return "%s bateu em %s!" % [who, other]
		"revived":
			var back := _revived_name(side, event)
			var hp := DictFields.get_int(event, "hp")
			if DictFields.get_bool(event, "entered"):
				return "%s voltou com %d de HP!" % [back, hp]
			return "%s voltou com %d de HP e está na reserva." % [back, hp]
		"shielded":
			return "%s ganhou um escudo." % who
		"extra_vez":
			return "%s ganhou uma vez a mais!" % who
		"shield_full":
			return "%s já está com o escudo cheio." % who
		"shield_broken":
			return "O escudo de %s quebrou!" % who
		"guarded_hit":
			var guard: String = _names.get("%s:%d" % [side, DictFields.get_int(event, "guard_position")], "")
			return "%s entrou na frente de %s!" % [guard, who]
		"berry_eaten":
			var thrower: String = _names.get("player:%d" % DictFields.get_int(event, "position"), "")
			var berry := GameData.get_item(DictFields.get_id(event, "item_id")).name
			return "%s lançou %s em %s. A captura ficou mais fácil." % [thrower, berry, who]
		"vez_started", "mark_ended", "creature_left", "dashed", "collision_damage":
			return ""
	if side == "player" or side == "enemy":
		_narrator.set_side_name(side, who)
	return _narrator.describe(event)


func _sync_board() -> void:
	var present: Dictionary[String, bool] = {}
	for slot: int in _view.player_cells:
		var creature := _view.player_at(slot)
		if creature != null:
			_sync_token("player:%d" % slot, "player", creature, _view.player_cells[slot], _view.player_actives[slot])
			present["player:%d" % slot] = true
	for slot: int in _view.enemy_cells:
		if _view.enemies.has(slot):
			_sync_token("enemy:%d" % slot, "enemy", _view.enemies[slot], _view.enemy_cells[slot], -1)
			present["enemy:%d" % slot] = true
	for key: String in _names.keys():
		if not present.has(key):
			_board.remove(key)
			_names.erase(key)
			_statuses.erase(key)
			_stages.erase(key)
	_marks.clear()
	for mark: GroundMark in _view.marks:
		_marks[mark.cell] = mark.ground_effect_id
	_refresh_marks()
	var current := _view.current()
	_board.set_active(current.key() if current != null else "")
	if current != null:
		_player_focus = current.key()
	_refresh_cards()


func _sync_token(key: String, side: String, creature: BattleCreature, cell: Vector2i, team_index: int) -> void:
	var display_name := _player_name(creature) if side == "player" else GameData.get_species(creature.species_id).name
	var same: bool = _board.has_token(key) and _species.get(key, -1) == creature.species_id and _names.get(key, "") == display_name
	if not same:
		_names[key] = display_name
		_species[key] = creature.species_id
		_team_index[key] = team_index
		_board.place(key, side, creature.species_id, creature.hp, creature.max_hp, cell)
	elif _board.token_cell(key) != cell:
		_board.snap(key, cell)
	_max_hp[key] = creature.max_hp
	_level[key] = creature.level
	_held[key] = creature.held_item_id
	_hp[key] = creature.hp
	_board.set_hp(key, creature.hp, creature.max_hp)
	_set_shield(key, creature.shield)
	_statuses.sync(key, creature.status, creature.confused, creature.dazed, creature.trapped, creature.soaked, creature.invigorated, creature.berry_item_id > 0, creature.calm_turns > 0, creature.provoked, creature.guarded)
	_board.set_statuses(key, _statuses.of(key))
	var stages: Dictionary = {}
	for stat: String in creature.stages:
		if creature.stages[stat] != 0:
			stages[stat] = creature.stages[stat]
	_set_stages(key, stages)


func _focus(side: String, key: String) -> void:
	if side == "enemy":
		_enemy_focus = key
	elif side == "player":
		_player_focus = key
	_refresh_cards()


func _set_shield(key: String, shield: int) -> void:
	_shield[key] = shield
	_board.set_shield(key, shield, _max_hp.get(key, 0))
	_refresh_cards()


func _refresh_cards() -> void:
	_enemy_focus = _focus_or_first(_enemy_focus, "enemy:")
	_player_focus = _focus_or_first(_player_focus, "player:")
	_show_card(_enemy_card, _enemy_focus)
	_show_card(_player_card, _player_focus)


func _focus_or_first(focus: String, prefix: String) -> String:
	if _board.has_token(focus):
		return focus
	var found := ""
	for key: String in _names:
		if key.begins_with(prefix) and _board.has_token(key) and (found.is_empty() or key < found):
			found = key
	return found


func _show_card(card: BoardCreatureCard, key: String) -> void:
	if key.is_empty() or not _species.has(key):
		card.clear()
		return
	card.set_creature(_species[key], _names[key], _level.get(key, 1), _hp.get(key, 0), _max_hp.get(key, 0), _held.get(key, 0))
	card.set_shield(_shield.get(key, 0), _max_hp.get(key, 0))
	if card == _player_card:
		card.set_xp(_xp_of(key))


## Os hexágonos sem obstáculo (creature-roles/09): ninguém pisa nem atravessa os outros.
func _open_cells() -> Array[Vector2i]:
	var open: Array[Vector2i] = []
	for cell: Vector2i in _view.board_cells:
		if not (_marks.has(cell) and GameData.get_ground_effect(_marks[cell]).blocks):
			open.append(cell)
	return open


func _refresh_marks() -> void:
	var colors: Dictionary[Vector2i, Color] = {}
	var kinds: Dictionary[Vector2i, String] = {}
	var blocks: Dictionary[Vector2i, Color] = {}
	for cell: Vector2i in _marks:
		var ground_effect := GameData.get_ground_effect(_marks[cell])
		kinds[cell] = ground_effect.slug
		if ground_effect.blocks:
			blocks[cell] = ground_effect.color
			continue
		var color := ground_effect.color
		color.a = 0.55
		colors[cell] = color
	_board.set_marks(colors, kinds, blocks)
	_refresh_debug()


func _set_stage(key: String, stat: String, value: int) -> void:
	var stages: Dictionary = _stages.get(key, {}).duplicate()
	if value == 0:
		stages.erase(stat)
	else:
		stages[stat] = value
	_set_stages(key, stages)


func _set_stages(key: String, stages: Dictionary) -> void:
	_stages[key] = stages
	_board.set_stages(key, stages)
	_refresh_debug()


func _show_statuses(keys: Array[String]) -> void:
	for changed: String in keys:
		_board.set_statuses(changed, _statuses.of(changed))
	_refresh_debug()


func _toggle_debug() -> void:
	if _debug == null:
		_debug = BattleEffectsDebug.new()
		_debug.anchor_left = 0.0
		_debug.anchor_right = 1.0
		_debug.anchor_top = 1.0
		_debug.anchor_bottom = 1.0
		_debug.offset_left = DEBUG_MARGIN
		_debug.offset_right = -DEBUG_MARGIN
		_debug.offset_bottom = -DEBUG_MARGIN
		_debug.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_debug.status_toggled.connect(_on_debug_status)
		_debug.stage_changed.connect(_on_debug_stage)
		_debug.mark_toggled.connect(_on_debug_mark)
		_debug.cleared.connect(_on_debug_cleared)
		_debug.closed.connect(_toggle_debug)
		add_child(_debug)
		_debug.hide()
	_debug.visible = not _debug.visible
	if _debug.visible and _debug_cell != null:
		_board.light([_debug_cell], UiPalette.BOARD_TARGET)
	elif not _debug.visible and _view != null and _view.phase == "choose_action" and not _busy:
		_light_reach()
	elif not _debug.visible:
		_board.light([], Color.TRANSPARENT)
	_refresh_debug()


func _pick_debug(cell: Vector2i) -> void:
	_debug_cell = cell
	_debug_key = ""
	for key: String in _names:
		if _board.has_token(key) and _board.token_cell(key) == cell:
			_debug_key = key
	_debug.select(cell, _debug_key, _names.get(_debug_key, ""))
	_board.light([cell], UiPalette.BOARD_TARGET)
	_refresh_debug()


func _refresh_debug() -> void:
	if _debug == null or not _debug.visible:
		return
	if not _debug_key.is_empty() and not _board.has_token(_debug_key):
		_debug_key = ""
		_debug.select(_debug_cell, "", "")
	var mark_id: int = _marks.get(_debug_cell, -1) if _debug_cell != null else -1
	_debug.show_state(_statuses.of(_debug_key), _stages.get(_debug_key, {}), mark_id)


# A depuração é só visual (board-battle/23): o servidor não sabe dela.
func _on_debug_status(key: String, slug: String) -> void:
	_statuses.toggle(key, slug)
	_show_statuses([key])


func _on_debug_stage(key: String, stat: String, delta: int) -> void:
	var level: int = _stages.get(key, {}).get(stat, 0)
	_set_stage(key, stat, clampi(level + delta, MIN_STAGE, MAX_STAGE))


func _on_debug_mark(cell: Vector2i, ground_effect_id: int) -> void:
	if _marks.get(cell, -1) == ground_effect_id:
		_marks.erase(cell)
	else:
		_marks[cell] = ground_effect_id
	_refresh_marks()


func _on_debug_cleared() -> void:
	_show_statuses(_statuses.clear_all())
	for key: String in _stages.keys():
		_set_stages(key, {})
	_marks.clear()
	_refresh_marks()


func _cure_team(team_index: int) -> void:
	for key: String in _team_index:
		if key.begins_with("player:") and _team_index[key] == team_index:
			_statuses.cure(key)
			_board.set_statuses(key, _statuses.of(key))


func _update_team_hp(team_index: int, hp: int) -> void:
	for key: String in _team_index:
		if key.begins_with("player:") and _team_index[key] == team_index:
			_hp[key] = hp
			_board.set_hp(key, hp, _max_hp.get(key, 0))
	_refresh_cards()


func _begin_vez() -> void:
	var current := _view.current()
	if current == null or not current.is_player() or not _view.player_cells.has(current.position):
		return
	_actor = current.position
	_player_focus = current.key()
	_refresh_cards()
	_origin = _view.player_cells[_actor]
	_moved = false
	_skill_slot = 0
	_sphere_item = -1
	_disarm_flee()
	var blocked := _view.occupied_cells()
	blocked.erase(_origin)
	var dazed := _view.player_at(_actor).dazed
	var trapped := _view.player_at(_actor).trapped
	_reach = BoardGeometry.reachable(_open_cells(), blocked, _origin)
	if dazed or trapped:
		_reach.clear()
	_fill_skills(_view.player_at(_actor))
	_light_reach()
	_show_message(DAZED_TEXT if dazed else TRAPPED_TEXT if trapped else "")
	_show_controls(true)
	_set_busy(false)


func _fill_skills(creature: BattleCreature) -> void:
	var has_pp := false
	for index: int in SKILL_SLOTS:
		var slot: SkillSlot = creature.skills[index] if index < creature.skills.size() else null
		var button := _skills_grid.get_child(index) as BattleSkillButton
		button.set_skill(slot)
		var skill: Skill = GameData.get_skill(slot.skill_id) if slot != null else null
		button.set_blocked(PROVOKED_TEXT if creature.provoked and skill != null and not skill.deals_damage() else "")
		button.disabled = false
		has_pp = has_pp or (slot != null and slot.current_pp > 0)
	_skills_grid.visible = has_pp
	_emergency_button.visible = not has_pp
	_mark_skill()


func _mark_skill() -> void:
	for index: int in _skills_grid.get_child_count():
		(_skills_grid.get_child(index) as BattleSkillButton).set_selected(_skill_slot == index + 1)


func _open_skill_detail(button: BattleSkillButton) -> void:
	_skill_detail.open(button.get_slot(), button.get_global_rect())


func _here() -> Vector2i:
	return _destination if _moved else _origin


func _actor_key() -> String:
	return "player:%d" % _actor


func _light_reach() -> void:
	var cells: Array[Vector2i] = []
	cells.append_array(_reach.keys())
	if _moved:
		cells.append(_origin)
	_board.light(cells, UiPalette.BOARD_REACH)


func _on_cell_tapped(cell: Vector2i) -> void:
	if _debug != null and _debug.visible:
		_pick_debug(cell)
		return
	if _busy or _walking or _view == null:
		return
	if _view.phase == "choose_next":
		_pick_entry_cell(cell)
		return
	if _view.phase != "choose_action":
		return
	_disarm_flee()
	if _sphere_item >= 0:
		if _targets.has(cell):
			var target := {"q": cell.x, "r": cell.y}
			if _aim_action == "calm":
				_send({"type": "item", "item_id": _sphere_item, "team_index": _view.player_actives[_actor], "target": target})
			else:
				_send({"type": _aim_action, "item_id": _sphere_item, "target": target})
			return
		_cancel_skill()
	if _skill_slot > 0 and _aims_anyone():
		_pick_teleport(cell)
		return
	if _skill_slot != 0:
		if _preview.has(cell):
			cell = _preview[-1]
		elif _targets.has(cell) and _aims_triangle():
			_show_triangle(cell)
			return
		if _targets.has(cell):
			_preview.clear()
			var action := {"type": "emergency"} if _skill_slot == -1 else {"type": "skill", "slot": _skill_slot}
			action["target"] = {"q": cell.x, "r": cell.y}
			_send(action)
			return
		_cancel_skill()
	if cell == _here():
		return
	if cell == _origin or _reach.has(cell):
		_step_to(cell)


## Anda de onde o Ecobeast está; o servidor ainda recebe só a origem e o destino.
func _step_to(cell: Vector2i) -> void:
	_walking = true
	_board.light([], Color.TRANSPARENT)
	var path: Array[Vector2i] = []
	if _moved:
		var blocked := _view.occupied_cells()
		blocked.erase(_origin)
		path.assign(BoardGeometry.reachable(_open_cells(), blocked, _here(), _open_cells().size()).get(cell, []))
	if path.is_empty():
		_board.snap(_actor_key(), _origin)
		path.assign(_reach.get(cell, []))
	await _board.walk(_actor_key(), path)
	_moved = cell != _origin
	_destination = cell
	_walking = false
	_light_reach()


func _choose_skill(slot: int) -> void:
	if _busy or _walking:
		return
	_disarm_flee()
	_preview.clear()
	if _skill_slot == slot:
		_cancel_skill()
		return
	_sphere_item = -1
	_show_message("")
	var foes: Array[Vector2i] = []
	foes.append_array(_view.enemy_cells.values())
	if slot == -1:
		_skill_slot = -1
		_targets.clear()
		for foe: Vector2i in foes:
			if BoardGeometry.distance(_here(), foe) <= EMERGENCY_RANGE:
				_targets.append(foe)
	else:
		var skill := GameData.get_skill(_view.player_at(_actor).skills[slot - 1].skill_id)
		var target_slug: String = GameData.get_row("skill_targets", skill.skill_target_id).get("slug", "")
		if skill.is_revive():
			_choose_revived(slot, skill)
			return
		if skill.area_shape == "around":
			_choose_around(slot, skill)
			return
		if target_slug == SELF_TARGET:
			_send({"type": "skill", "slot": slot})
			return
		_skill_slot = slot
		if target_slug == ANY_TARGET:
			_targets = _ally_cells()
			_targets.append_array(foes)
		elif target_slug == ALLY_TARGET:
			_targets = BoardGeometry.ally_targets(skill, _ally_cells(), _here())
		elif skill.is_dash():
			# O autor sai de onde está: o hexágono de onde andou fica livre.
			var occupied := _view.occupied_cells()
			occupied.erase(_origin)
			_targets = BoardGeometry.dash_targets(skill, _open_cells(), occupied, _here())
		else:
			_targets = BoardGeometry.targets(skill, _open_cells(), foes, _here())
	_mark_skill()
	_board.light(_targets, UiPalette.BOARD_TARGET)
	if slot > 0:
		_light_landings(GameData.get_skill(_view.player_at(_actor).skills[slot - 1].skill_id))


## Onde cada inimigo que dá para mirar vai parar com o Empurrar ou o Puxar (creature-roles/05).
func _light_landings(skill: Skill) -> void:
	var effect := skill.displacement()
	if effect == null:
		return
	var occupied := _ally_cells()
	occupied.append_array(_view.enemy_cells.values())
	var landings: Array[Vector2i] = []
	for target: Vector2i in _targets:
		var landing := BoardGeometry.displaced_cell(_open_cells(), occupied, _here(), target, effect.value, effect.effect_slug == "pull")
		if landing != target:
			landings.append(landing)
	_board.add_light(landings, UiPalette.BOARD_AREA)


## A área em volta não tem mira: acende a área, e um toque nela manda a Técnica (creature-roles/06).
func _choose_around(slot: int, skill: Skill) -> void:
	_skill_slot = slot
	var area := BoardGeometry.around(skill, _view.board_cells, _here())
	_targets = area.duplicate()
	_targets.append(_here())
	_mark_skill()
	_board.light([_here()], UiPalette.BOARD_TARGET)
	_board.add_light(area, UiPalette.BOARD_AREA)


func _aims_anyone() -> bool:
	var skill := GameData.get_skill(_view.player_at(_actor).skills[_skill_slot - 1].skill_id)
	return GameData.get_row("skill_targets", skill.skill_target_id).get("slug", "") == ANY_TARGET


## Tocar de novo em quem vai, ou fora dos acesos, volta à escolha de quem vai.
func _pick_teleport(cell: Vector2i) -> void:
	if _mover != NO_MOVER:
		if _free.has(cell):
			_send({"type": "skill", "slot": _skill_slot, "target": {"q": _mover.x, "r": _mover.y}, "destination": {"q": cell.x, "r": cell.y}})
			return
		_mover = NO_MOVER
		_board.light(_targets, UiPalette.BOARD_TARGET)
		return
	if not _targets.has(cell):
		_cancel_skill()
		return
	_mover = cell
	_free = _free_cells()
	_board.light([cell], UiPalette.BOARD_TARGET)
	_board.add_light(_free, UiPalette.BOARD_AREA)


## O autor conta onde está agora, e o hexágono de onde saiu fica livre.
func _free_cells() -> Array[Vector2i]:
	var taken: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _ally_cells():
		taken[cell] = true
	for cell: Vector2i in _view.enemy_cells.values():
		taken[cell] = true
	var free: Array[Vector2i] = []
	for cell: Vector2i in _open_cells():
		if not taken.has(cell):
			free.append(cell)
	return free


func _aims_triangle() -> bool:
	if _skill_slot <= 0:
		return false
	return GameData.get_skill(_view.player_at(_actor).skills[_skill_slot - 1].skill_id).area_shape == "triangle"


func _show_triangle(vertex: Vector2i) -> void:
	var skill := GameData.get_skill(_view.player_at(_actor).skills[_skill_slot - 1].skill_id)
	var foes: Array[Vector2i] = []
	foes.append_array(_view.enemy_cells.values())
	_preview = BoardGeometry.area(skill, _open_cells(), foes, _here(), vertex)
	_board.light(_targets, UiPalette.BOARD_TARGET)
	_board.add_light(_preview, UiPalette.BOARD_AREA)


## O autor conta onde está agora, depois de andar nesta vez.
func _ally_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = [_here()]
	for slot: int in _view.player_cells:
		if slot != _actor and _view.player_at(slot) != null:
			cells.append(_view.player_cells[slot])
	return cells


func _cancel_skill() -> void:
	if _sphere_item >= 0:
		_show_message("")
	_skill_slot = 0
	_preview.clear()
	_mover = NO_MOVER
	_free.clear()
	_sphere_item = -1
	_targets.clear()
	_mark_skill()
	_light_reach()


func _wait() -> void:
	_disarm_flee()
	_send({"type": "wait"})


func _can_choose() -> bool:
	return not _busy and not _walking and _view != null and _view.phase == "choose_action" and _actor >= 0


func _open_bag() -> void:
	if not _can_choose():
		return
	_disarm_flee()
	_cancel_skill()
	_items_panel.open(_view.items, _view.team, _team_names(_view), _tamer_name.is_empty(), _view.player_actives)


func _choose_revived(slot: int, skill: Skill) -> void:
	if not _view.team.any(func(creature: BattleCreature) -> bool: return creature.hp <= 0):
		_show_message(NOBODY_DOWN)
		return
	_revive_slot = slot
	_items_panel.open_revive(REVIVE_TITLE % skill.name, _view.team, _team_names(_view))


func _revive(team_index: int) -> void:
	_items_panel.close()
	_send({"type": "skill", "slot": _revive_slot, "team_index": team_index})


func _use_item(item_id: int, team_index: int) -> void:
	_items_panel.close()
	_send({"type": "item", "item_id": item_id, "team_index": team_index})


func _use_item_on_skill(item_id: int, team_index: int, skill_slot: int) -> void:
	_items_panel.close()
	_send({"type": "item", "item_id": item_id, "team_index": team_index, "skill_slot": skill_slot})


func _flee_with_item(item_id: int) -> void:
	_items_panel.close()
	_send({"type": "item", "item_id": item_id, "team_index": _view.player_actives[_actor]})


## O Apito Manso mira um selvagem, como a Fruta (new-items/02).
func _aim_calm(item_id: int) -> void:
	_items_panel.close()
	_skill_slot = 0
	_sphere_item = item_id
	_aim_action = "calm"
	_targets.clear()
	_targets.append_array(_view.enemy_cells.values())
	_board.light(_targets, UiPalette.BOARD_TARGET)
	_show_message(PICK_CALM_TEXT)


func _aim_sphere(item_id: int) -> void:
	_items_panel.close()
	_skill_slot = 0
	_sphere_item = item_id
	_aim_action = "capture"
	_targets.clear()
	_targets.append_array(_view.enemy_cells.values())
	_board.light(_targets, UiPalette.BOARD_TARGET)
	_show_message(PICK_SPHERE_TEXT)


## Só acende quem ainda aceita a fruta: o servidor recusa uma igual ou mais fraca que a marca.
func _aim_berry(item_id: int) -> void:
	_items_panel.close()
	var boost := GameData.get_item(item_id).capture_boost
	var cells: Array[Vector2i] = []
	for slot: int in _view.enemy_cells:
		var enemy: BattleCreature = _view.enemies.get(slot)
		if enemy == null:
			continue
		var eaten := GameData.get_item(enemy.berry_item_id).capture_boost if enemy.berry_item_id > 0 else 0.0
		if eaten < boost:
			cells.append(_view.enemy_cells[slot])
	if cells.is_empty():
		_show_message(NO_BERRY_TARGET_TEXT)
		return
	_skill_slot = 0
	_sphere_item = item_id
	_aim_action = "berry"
	_targets.clear()
	_targets.append_array(cells)
	_board.light(_targets, UiPalette.BOARD_TARGET)
	_show_message(PICK_BERRY_TEXT)


func _open_switch() -> void:
	if not _can_choose():
		return
	_disarm_flee()
	_cancel_skill()
	_next_panel.open(_view.team, _team_names(_view), _view.player_actives[_actor], true)


func _on_creature_chosen(team_index: int) -> void:
	if _view == null:
		return
	if _view.phase == "choose_next":
		_on_entry_chosen(team_index)
		return
	var creature := _view.team[team_index]
	if creature.hp <= 0 or _view.player_actives.has(team_index):
		_next_panel.show_error(CANNOT_ENTER_TEXT)
		return
	_next_panel.close()
	_send({"type": "switch", "team_index": team_index})


## O servidor recusa andar e fugir juntos: depois de andar, o primeiro toque
## avisa, e o segundo desfaz o passo e foge.
func _flee() -> void:
	if _ranked:
		_forfeit()
		return
	if not _can_choose():
		return
	_cancel_skill()
	if _moved and not _flee_armed:
		_flee_armed = true
		_flee_button.text = FLEE_CONFIRM_TEXT
		_show_message(FLEE_UNDO_TEXT)
		return
	_disarm_flee()
	if _moved:
		_board.snap(_actor_key(), _origin)
		_moved = false
	_send({"type": "flee"})


## O Desistir da luta competitiva: pergunta antes e termina como derrota.
func _forfeit() -> void:
	if _busy or _result_box.visible or _ranked_result != null or _leaving:
		return
	if not await LeagueGuard.ask(self, FORFEIT_ASK_TEXT, FORFEIT_TEXT, "Batalha"):
		return
	_set_busy(true)
	var result: Result = await Session.forfeit_ranked()
	if not is_inside_tree():
		return
	_set_busy(false)
	if not result.ok:
		_show_message(result.error)
		return
	var data: Dictionary = result.data
	Music.fade_out()
	var no_lines: Array[String] = []
	_show_ranked_result(false, FORFEIT_RESULT_TEXT, DictFields.get_int(data, "glory_delta"), DictFields.get_int(data, "glory"), no_lines, DictFields.get_dict(data, "division_before"), DictFields.get_dict(data, "division"))


func _disarm_flee() -> void:
	_flee_armed = false
	_flee_button.text = FORFEIT_TEXT if _ranked else FLEE_TEXT
	if _message.notice == FLEE_UNDO_TEXT:
		_show_message("")


func _has_reserve() -> bool:
	if _view == null:
		return false
	for index: int in _view.team.size():
		if _view.team[index].hp > 0 and not _view.player_actives.has(index):
			return true
	return false


func _send(action: Dictionary) -> void:
	if _busy or _walking:
		return
	var body := {"position": _actor, "action": action}
	if _moved:
		body["move"] = {"q": _destination.x, "r": _destination.y}
	_set_busy(true)
	_board.light([], Color.TRANSPARENT)
	@warning_ignore("redundant_await")
	var result: Result = await _source.act(body)
	if not result.ok:
		_board.snap(_actor_key(), _origin)
		_begin_vez()
		_show_message(result.error)
		return
	if result.data == null:
		_show_battle_gone()
		return
	await _show_turn(result.data)


## Manda a vez gravada como se o jogador a tocasse, andando antes até o hexágono do `move` (tutorial/02).
func tutorial_send(body: Dictionary) -> void:
	if not _can_choose():
		return
	_items_panel.close()
	_cancel_skill()
	var move: Variant = body.get("move")
	var cell := BoardBattleView.cell_of(move) if move is Dictionary else _origin
	if cell != _here():
		await _step_to(cell)
	var action: Variant = body.get("action")
	_send(action if action is Dictionary else {})


## O retângulo global do alvo do roteiro (tutorial/03), ou `Rect2()` quando ele não está na tela.
func tutorial_target_rect(target: String) -> Rect2:
	var parts := target.split(":")
	match parts[0]:
		"card":
			return _shown_rect(_player_card)
		"skill":
			var index := int(parts[1]) - 1 if parts.size() > 1 else -1
			if index < 0 or index >= _skills_grid.get_child_count() or not _skills_grid.visible:
				return Rect2()
			return _shown_rect(_skills_grid.get_child(index))
		"button":
			var button: Control = {"bag": _bag_button, "wait": _wait_button}.get(parts[1] if parts.size() > 1 else "")
			return _shown_rect(button) if button != null else Rect2()
		"item":
			return _items_panel.item_rect(parts[1]) if parts.size() > 1 else Rect2()
		"creature":
			if parts.size() > 2 and parts[1] == "player" and _items_panel.is_choosing_target():
				var position := int(parts[2])
				if _view == null or position >= _view.player_actives.size():
					return Rect2()
				return _items_panel.target_rect(_view.player_actives[position])
	var cell: Variant = _tutorial_cell(target)
	return _cell_rect(cell) if cell != null else Rect2()


## Se o toque em `point` cai no alvo: no tabuleiro, pelo hexágono que o toque escolheria.
func tutorial_hits(target: String, point: Vector2) -> bool:
	var cell: Variant = _tutorial_cell(target)
	if cell == null or (target.begins_with("creature:player") and _items_panel.is_choosing_target()):
		return tutorial_target_rect(target).has_point(point)
	if not _board_area.get_global_rect().has_point(point):
		return false
	return _board.cell_at(_board.get_global_transform().affine_inverse() * point) == cell


## Se o passo do alvo já aconteceu sem mandar a vez: andou, escolheu a Técnica, abriu a Mochila ou o item.
func tutorial_target_reached(target: String) -> bool:
	var parts := target.split(":")
	match parts[0]:
		"skill":
			return parts.size() > 1 and _skill_slot == int(parts[1])
		"hex":
			return _moved and not _walking and _destination == _tutorial_cell(target)
		"button":
			return parts.size() > 1 and parts[1] == "bag" and _items_panel.visible
		"item":
			for item: Item in GameData.get_items():
				if parts.size() > 1 and item.slug == parts[1]:
					return _items_panel.is_choosing_target() or _sphere_item == item.id
	return false


## Traz o hexágono do alvo para dentro da área do tabuleiro.
func tutorial_reveal(target: String) -> void:
	var cell: Variant = _tutorial_cell(target)
	if cell == null or (target.begins_with("creature:player") and _items_panel.is_choosing_target()):
		return
	var area := _board_area.get_global_rect().grow(-HEX_REVEAL_MARGIN)
	if area.encloses(_cell_rect(cell)):
		return
	_follow(_board.cell_center(cell))
	await get_tree().create_timer(FOLLOW_SECONDS).timeout


## Onde a caixa de fala do tutorial se apoia: em cima do painel do pé, no pé dele ou embaixo do alto da tela.
func tutorial_dialog_floor() -> float:
	return _bottom_panel.get_global_rect().position.y


func tutorial_dialog_bottom() -> float:
	return _bottom_panel.get_global_rect().end.y


func tutorial_dialog_ceiling() -> float:
	return _enemy_card.get_global_rect().position.y


func _tutorial_cell(target: String) -> Variant:
	var parts := target.split(":")
	if parts[0] == "hex" and parts.size() > 1:
		var coords := parts[1].split(",")
		return Vector2i(int(coords[0]), int(coords[1])) if coords.size() == 2 else null
	if parts[0] == "creature" and parts.size() > 2:
		var key := "%s:%s" % [parts[1], parts[2]]
		return _board.token_cell(key) if _board.has_token(key) else null
	return null


func _cell_rect(cell: Vector2i) -> Rect2:
	var size := Vector2(BoardView.HEX_WIDTH, BoardView.HEX_HEIGHT)
	return _board.get_global_transform() * Rect2(_board.cell_center(cell) - size / 2.0, size)


static func _shown_rect(control: Control) -> Rect2:
	return control.get_global_rect() if control.is_visible_in_tree() else Rect2()


func _begin_entries() -> void:
	_entries.clear()
	_ask_entry()


func _ask_entry() -> void:
	_entry_team = -1
	_board.light([], Color.TRANSPARENT)
	_set_busy(false)
	_next_panel.open(_view.team, _team_names(_view))


func _on_entry_chosen(team_index: int) -> void:
	if _view == null or _view.phase != "choose_next":
		return
	var creature := _view.team[team_index]
	var taken := _view.player_actives.has(team_index) or _entries.any(func(entry: Dictionary) -> bool: return entry["team_index"] == team_index)
	if creature.hp <= 0 or taken:
		_next_panel.show_error(CANNOT_ENTER_TEXT)
		return
	_next_panel.close()
	_entry_team = team_index
	_show_message(PICK_ENTRY_TEXT)
	_board.light(_free_entry_cells(), UiPalette.BOARD_TARGET)


func _free_entry_cells() -> Array[Vector2i]:
	var free: Array[Vector2i] = []
	for cell: Vector2i in _view.entry_cells:
		if not _entries.any(func(entry: Dictionary) -> bool: return entry["cell"] == {"q": cell.x, "r": cell.y}):
			free.append(cell)
	return free


func _pick_entry_cell(cell: Vector2i) -> void:
	if _entry_team < 0 or not _free_entry_cells().has(cell):
		return
	_entries.append({
		"position": _view.pending_positions[_entries.size()],
		"team_index": _entry_team,
		"cell": {"q": cell.x, "r": cell.y},
	})
	_show_message("")
	if _entries.size() < _view.pending_positions.size():
		_ask_entry()
		return
	_set_busy(true)
	_board.light([], Color.TRANSPARENT)
	@warning_ignore("redundant_await")
	var result: Result = await _source.act({"entries": _entries})
	if not result.ok:
		_show_message(result.error)
		_begin_entries()
		return
	if result.data == null:
		_show_battle_gone()
		return
	await _show_turn(result.data)


func _celebrate(progression: Array[CreatureProgress]) -> void:
	for progress: CreatureProgress in progression:
		if progress.xp_gained <= 0 and not progress.leveled_up():
			continue
		var creature: BattleCreature = _view.team[progress.team_index]
		var display_name := _player_name(creature)
		_player_card.set_creature(creature.species_id, display_name, progress.level_before, creature.hp, creature.max_hp, creature.held_item_id)
		_player_card.set_xp(_xp_by_uid.get(progress.uid, 0.0))
		for level: int in range(progress.level_before + 1, progress.level_after + 1):
			await _player_card.fill_xp(1.0)
			await _player_card.level_up_to(level)
		if progress.leveled_up():
			await _celebrate_level(progress, creature, display_name)
		await _player_card.fill_xp(progress.xp_ratio())
		_xp_by_uid[progress.uid] = progress.xp_ratio()


func _celebrate_tamer(progress: TamerProgress) -> void:
	if progress == null:
		return
	_history.add_line(TAMER_XP_TEXT % progress.xp_gained)
	if progress.leveled_up() and Session.player != null:
		await _tamer_level_overlay.play(progress, Session.player.appearance)


## Devolve a espécie e o nome do fim (`species_id` e `name`), que mudam se ele evoluir.
func _celebrate_level(progress: CreatureProgress, creature: BattleCreature, display_name: String) -> Dictionary:
	var final := {"species_id": creature.species_id, "name": display_name}
	await _level_up_overlay.play(progress, creature.species_id, display_name)
	var learned := progress.learned_skill_ids
	var pending := progress.pending_skill_ids
	var known := _known_skills(progress.uid, learned)
	if progress.evolution_species_id >= 0:
		var evolved := await _evolution_overlay.play(
			progress.uid, creature.species_id, progress.evolution_species_id, display_name
		)
		if evolved == null:
			return final
		for species_id: int in evolved.registered_species_ids:
			await _codex_overlay.play(species_id)
		var species := GameData.get_species(evolved.creature.species_id)
		display_name = evolved.creature.display_name(species)
		final = {"species_id": species.id, "name": display_name}
		_player_card.set_creature(species.id, display_name, progress.level_after, creature.hp, creature.max_hp, creature.held_item_id)
		learned = evolved.learned_skill_ids
		pending = evolved.pending_skill_ids
		known = evolved.creature.skills
	for skill_id: int in learned:
		await _skill_overlay.play_learned(display_name, skill_id)
	for skill_id: int in pending:
		var chosen := await _skill_overlay.play_choice(progress.uid, display_name, skill_id, known)
		if chosen != null:
			known = chosen.creature.skills
	return final


func _known_skills(uid: String, learned: Array[int]) -> Array[SkillSlot]:
	var known: Array[SkillSlot] = []
	var party_creature := _party_creature(uid)
	if party_creature != null:
		known.append_array(party_creature.skills)
	for skill_id: int in learned:
		known.append(SkillSlot.create(skill_id, GameData.get_skill(skill_id).max_pp))
	return known


func _show_battle_gone() -> void:
	Music.fade_out()
	_history.add_line(GONE_TEXT)
	_show_exit(GONE_TEXT, true)


func _play_end_music(result: String) -> void:
	if result == "victory" or result == "captured":
		Music.play_victory()
	else:
		Music.fade_out()


func _show_exit(text: String, needs_reload: bool) -> void:
	# A luta de teste não grava nada: não há o que recarregar.
	_needs_reload = needs_reload and not _is_sandbox() and not _tutorial
	_exit_button.text = EXIT_TO_HUB_TEXT if _exits_to_hub() else EXIT_TEXT
	_board.light([], Color.TRANSPARENT)
	if _out_of_energy():
		text = NO_ENERGY_TEXT if text.is_empty() else "%s\n%s" % [text, NO_ENERGY_TEXT]
	_result_label.text = text
	_result_label.visible = not text.is_empty()
	_show_controls(false)
	_result_box.show()


func _leave() -> void:
	if _exit_button.disabled:
		return
	if _needs_reload:
		_exit_button.disabled = true
		_result_message.hide()
		var result: Result = await Session.load_player()
		_exit_button.disabled = false
		if not result.ok:
			_result_message.text = result.error
			_result_message.show()
			return
	_leaving = true
	Music.fade_out()
	if _exits_to_hub() or not Router.can_go_back():
		# A exploração acabou no servidor, ou a luta veio da Viagem: volta para casa (home-island/03).
		Home.go()
	else:
		Router.back()


func is_skill_test() -> bool:
	return not _skill_test.is_empty()


func _add_retry_button() -> void:
	_retry_button = Button.new()
	_retry_button.text = RETRY_TEXT
	_retry_button.theme_type_variation = BattleTheme.BUTTON
	_retry_button.custom_minimum_size = _exit_button.custom_minimum_size
	_retry_button.pressed.connect(_retry)
	_result_box.add_child(_retry_button)
	_result_box.move_child(_retry_button, _exit_button.get_index())


func _retry() -> void:
	if _leaving:
		return
	_leaving = true
	Music.play_battle(&"wild")
	if not _debug_battle.is_empty():
		Router.replace(&"board_battle", {"debug_battle": _debug_battle})
	else:
		Router.replace(&"board_battle", {"skill_test": _skill_test})


func _result_text() -> String:
	if not _tamer_name.is_empty() and TAMER_RESULT_TEXTS.has(_view.result):
		return TAMER_RESULT_TEXTS[_view.result] % _tamer_name
	return RESULT_TEXTS.get(_view.result, "")


func _exits_to_hub() -> bool:
	if _out_of_energy():
		return true
	return _view != null and _view.phase == "ended" and _view.result == "defeat" and _view.tamer_source in ["map", "island", "league"]


## A luta de Explorar acabou e deixou a energia sem o bastante para outra: o
## Explorar fecha, e a saída é o Hub (energy/02, RF-06).
func _out_of_energy() -> bool:
	if _view == null or _view.phase != "ended" or not _from_exploration():
		return false
	return not Session.has_battle_energy()


## Selvagem, hostil, Domador do mapa ou da ilha: as lutas abertas de dentro de Explorar.
func _from_exploration() -> bool:
	return not (_tutorial or _is_sandbox() or _ranked or _league or _challenge or _test_slots > 0 or not _skill_test.is_empty() or not _debug_battle.is_empty())


func _set_busy(busy: bool) -> void:
	_busy = busy
	_wait_button.disabled = busy
	_emergency_button.disabled = busy
	_bag_button.disabled = busy
	_flee_button.disabled = busy or _view == null or not (_view.can_flee or _ranked)
	if busy:
		_skill_detail.hide()
	for button: Node in _skills_grid.get_children():
		if busy:
			(button as Button).disabled = true
	if not busy and _actor >= 0 and _view != null and _view.player_at(_actor) != null:
		_fill_skills(_view.player_at(_actor))
	_player_card.set_swap_enabled(_can_choose() and _has_reserve())


func _show_controls(playing: bool) -> void:
	_skill_detail.hide()
	_play_form.visible = playing
	_wait_strip.visible = false
	_result_box.visible = false


## A vez de um Ecobeast do outro lado (board-battle/47 RF-07): a faixa no lugar das Técnicas.
func _show_wait(key: String) -> void:
	if not _species.has(key):
		return
	_skill_detail.hide()
	_wait_face.set_species(_species[key])
	_wait_label.text = WAIT_TEXT % _names.get(key, "")
	_play_form.visible = false
	_result_box.visible = false
	_wait_strip.visible = true


func _path_of(event: Dictionary) -> Array[Vector2i]:
	return _cells_of(DictFields.get_array(event, "path"))


func _cells_of(items: Array) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for item: Variant in items:
		if item is Dictionary:
			cells.append(BoardBattleView.cell_of(item))
	return cells


func _party_creature(uid: String) -> CreatureInstance:
	if Session.player == null:
		return null
	for creature: CreatureInstance in Session.player.party:
		if creature.uid == uid:
			return creature
	return null


func _player_name(creature: BattleCreature) -> String:
	var species := GameData.get_species(creature.species_id)
	var party_creature := _party_creature(creature.uid)
	return party_creature.display_name(species) if party_creature != null else species.name


func _team_names(view: BoardBattleView) -> Array[String]:
	var names: Array[String] = []
	for creature: BattleCreature in view.team:
		names.append(_player_name(creature))
	return names
