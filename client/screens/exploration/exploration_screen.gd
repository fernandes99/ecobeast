class_name ExplorationScreen
extends Control

## A câmera da cena chegou (story/07).
signal camera_settled

const LOADING_TEXT := "Gerando mapa..."
const ISLAND_LOADING_TEXT := "Chegando na ilha..."
const TELEPORT_BLOCKED_TEXT := "Não dá para ir para esse hexágono."
## O deslize até o degrau inteiro ao soltar a pinça e na roda (camera-zoom/03). A revisar.
const ZOOM_SETTLE_SECONDS := 0.15
## A voz dos Domadores NPC, que não têm NPC no catálogo (dialogue-voices/02).
const NPC_TAMER_VOICE := "medium"
const ACTION_TINT_ALPHA := 0.45
const MAP_MARKER_ACTIONS: Array[String] = ["refuge", "shop", "travel"]
const MENU_ICON := "res://ui/icons/person.svg"
const BACK_ICON := "res://ui/icons/back.svg"
const BAG_ICON := preload("res://assets/ui/hud_icons/tab_bag.png")
const BAG_SIDE := 84.0
const BAG_ICON_SIDE := 56.0
## A cabeça do Domador, onde fica o bico do balão "?", na altura do quadro do sprite.
const BUBBLE_HEAD := 0.72
const NO_TARGET := Vector2i(-1000000, -1000000)
const BANNER_GAP := 18.0
const QUEST_READY_TEXT := "Missão pronta: %s. Fale com %s."
## De quanto em quanto tempo o quadro relê as missões "Fique" e "Explore" da ilha (explore-hud/03).
const QUEST_POLL_SECONDS := 30.0
const QUEST_SLIDE := 12.0
const QUEST_SLIDE_SECONDS := 0.2
const BACK_SIDE := 72.0
const BACK_ICON_SIDE := 30.0
const LIVE_QUEST_TYPES: Array[StringName] = [&"stay_minutes", &"explore_percent"]
## Na criação, o Domador fica no meio da parte de cima, acima do painel.
const CREATOR_CENTER := 0.24
## Na casa, o campo e a vila em volta do início já vêm descobertos (liora-intro/04). A revisar.
const HOME_KNOWN_RADIUS := 30
const EXPLORE_MUSIC_FADE_IN := 1.0
const NO_PATH_TEXT := "Não dá para chegar lá."
const ARENA_LOCKED_TEXT := "Essa Arena ainda está trancada."
const QUEST_REACHED_TEXT := "Você chegou em %s."
## Encostado numa peça: a até isto das linhas dela, em pixels da arte (free-objects/03).
const TOUCH_REACH := 8.0
const HIT_ALPHA := 0.5
const ALMOST_LEVEL_UP_TEXT := "A equipe está a 1 XP do próximo nível."
const SPAWNED_TEXT := "%s apareceu aqui."
## Pixels da arte por segundo ao subir ou descer de altura.
const RISE_SPEED := 160.0
## O plano é o da linha um pouco abaixo dos pés, para a linha da frente não cobri-los.
const FEET_DEPTH := 6.0
const ROUTE_DOT_SPACING := 16.0
## O joystick olha um pouco além do passo, para os pés nunca pararem em cima de uma
## linha de bloqueio (joystick-movement/01).
const STEER_PROBE := 2.0
## O botão de ação aparece a até isto da linha de uma peça, em pixels da arte (joystick-movement/02).
const ACTION_REACH := 16.0
## Só as peças com o pé a até isto do Domador entram na conta do botão de ação.
const ACTION_SEARCH := 200.0
const ACTION_TEXTS: Dictionary[StringName, String] = {&"npc": "Falar", &"enter": "Entrar", &"look": "Ver"}
## Até quanto o dedo pode correr, em pontos da tela lógica, para ainda ser um toque.
const MAX_TAP_TRAVEL := 24.0
## O mapa desenhado com 1 pixel por pixel da arte é o padrão (performance/05).
const DEFAULT_ART_TEXELS := 1
## De quanto em quanto tempo os hexágonos descobertos de uma ilha vão para o servidor.
const DISCOVERY_SYNC_INTERVAL := 5.0
## Até onde os Ecobeasts existem como nós, em hexágonos, no zoom de partida: passa
## da tela com folga, para eles nascerem e saírem sem ninguém ver. A revisar.
const CREATURE_RADIUS := 16
## A luz em volta do Domador à noite, em pixels da arte (day-night/03). A revisar.
const TAMER_LIGHT_LIFT := 10.0
const TAMER_LIGHT_RADIUS := 56.0
const TAMER_LIGHT_COLOR := Color("ffe8c0")
const PERF_MARGIN := 16.0
const PERF_TOP_RATIO := 0.22
const PERF_NIGHT_HOUR := 0.0
const TOUR_CAMERA_SECONDS := 0.6

var _island_id: int = 0
var _map: ExplorationMap = null
var _prop_lights: Array[MapLight] = []
var _swarms := PackedVector2Array()
var _swarm_coords: Array[Vector2i] = []
var _lava_glows := PackedVector2Array()
var _lava_glow_coords: Array[Vector2i] = []
var _discovery := MapDiscovery.new()
var _sync_timer := Timer.new()
## Os nomes das construções: o texto, o ponto na arte e o hexágono do meio.
var _building_labels: Array[Dictionary] = []
var _player_coord := Vector2i.ZERO
## O ponto dos pés no chão plano, sem a altura (wild-battle/15).
var _player_point := Vector2.ZERO
var _shown_rise := 0.0
var _loading: bool = true
var _walking: bool = false
## O jeito de andar das Configurações (joystick-movement/01).
var _joystick_mode := true
var _steering := false
var _controls_enabled := true
## O alvo do botão de ação: um NPC ou o índice de uma peça (joystick-movement/02).
var _action_npc: NpcSprite = null
var _action_prop := -1
## As peças com fala, sala ou ação do mapa aberto, pelo índice.
var _touchable_props: Array[int] = []
var _next_point: Variant = null
var _route: Array[RouteMark] = []
var _press_position := Vector2.ZERO
var _showing_whole_map: bool = false
var _wild_sprites: Dictionary[int, CreatureSprite] = {}
var _tamer_sprites: Dictionary[int, TamerSprite] = {}
var _challenger: MapTamer = null
var _npc_sprites: Array[NpcSprite] = []
var _npc_target: NpcSprite = null
## A peça com bloqueio ou ação até onde o Domador anda (free-objects/03), ou -1.
var _prop_target := -1
var _prop_images: Dictionary[String, Image] = {}
var _talking: NpcSprite = null
## A peça que está falando (prop-dialogue/01), ou -1.
var _talking_prop := -1
var _talk_lines: Array[String] = []
var _talk_index := 0
## O NPC cujas falas de missão estão na caixa, ou esperando o servidor (auralis/06).
## A conversa com um NPC numa ilha, com a missão dele (auralis/10).
var _conversation: QuestConversation = null
var _conversing := false
var _reaching_place := false
## Os itens no chão ainda no mapa, pela key (auralis/09), e os que estão indo ao servidor.
var _ground_items: Dictionary[int, GroundItemSprite] = {}
var _picking_items: Dictionary[int, bool] = {}
## A caixa de fala mostra "Você encontrou ..."; tocar nela fecha.
var _found_item := false
var _debug_spawn_ids: Array[int] = []
var _debug_tamer_ids: Array[int] = []
var _pinch := PinchZoom.new()
var _pinch_start_zoom := float(HexMapView.DEFAULT_ZOOM)
var _zoom_tween: Tween = null
## O degrau para onde o deslize do zoom vai (camera-zoom/03).
var _zoom_target := HexMapView.DEFAULT_ZOOM
var _minimap_image := MinimapImage.new()
var _markers: Array[MapMarker] = []
## Abrir o mapa grande no meio de uma caminhada a para onde o Domador está (minimap/02).
var _stop_walk := false
## A história (story/02 e 03).
var _story := StoryPlayer.new()
var _story_choices := StoryChoicePanel.new()
var _story_fade := ColorRect.new()
var _story_test := false
var _tour_npc: NpcSprite = null
var _tour_offer_checked := false
var _tour_has_offer := false
## A cena de área que espera a caminhada acabar.
var _area_scene: StoryScene = null
## O ponto da arte no centro da tela; INF é o Domador.
var _camera_focus := Vector2.INF
var _camera_tween: Tween = null
var _camera_target_zoom := 0.0
## A altura da tela onde o Domador fica, de 0 a 1 (a criação o sobe).
var _center_ratio := 0.5
var _creating := false
var _followers: Array[NpcSprite] = []
## Os hexágonos por onde o Domador passou, do mais recente ao mais antigo.
var _trail: Array[Vector2i] = []
var _teleporting := false
var _debug_panel := ExplorationDebugPanel.new()
## A placa de desempenho, só na build de depuração (performance/02).
var _perf: PerfOverlay = null
var _art := ArtResolution.new()
var _touches: Dictionary[int, bool] = {}
var _weather := WeatherLayer.new()
var _creature_noise := CreatureNoise.new()
## O ouvido do barulho dos Ecobeasts fica no Domador (creature-sounds/04).
var _ear := AudioListener2D.new()
var _quest_card := HubQuestCard.new()
var _effects_row := TamerEffectsRow.new()
## A missão do cartão, para saber quando ele pula (explore-ui/02 RF-07): id, progresso e pronta.
var _shown_quest := Vector3i(-1, -1, -1)
var _quest_slide: Tween = null
var _quest_timer := Timer.new()
## As missões prontas avisadas com a tela escondida, para a volta.
var _ready_quests: Array[ActiveQuest] = []
## Os Ecobeasts hostis (hostile-creatures/03) e a chave do spawn hostil do F4.
var _hostiles := HostileWatch.new()
var _hostile_spawn := false
## A luta está abrindo (o aviso da Liga, a entrada): ninguém anda nem persegue.
var _opening_battle := false
## Houve luta desde que a tela escondeu: na volta, os hostis voltam para casa.
var _fought := false
var _codex: Codex = null

@onready var _map_area: Control = %MapArea
@onready var _map_view: HexMapView = %MapView
@onready var _marker: TamerSprite = %PlayerMarker
@onready var _message: MapToast = %Message
@onready var _bottom_bar: Control = %BottomBar
@onready var _party: PartyStrip = %Party
@onready var _challenge_slot: Control = %ChallengeSlot
var _challenge_card := ExploreChallengeCard.new()
var _challenge_bubble := ChallengeBubble.new()
## O hexágono do Ecobeast que o cartão Enfrentar mostra (explore-ui/03).
var _challenge_coord := NO_TARGET
var _biome_banner := BiomeBanner.new()
## O último bioma do aviso grande (explore-ui/04); vazio volta a avisar.
var _announced_biome := ""
@onready var _bag_button: Button = %BagButton
@onready var _joystick: WalkJoystick = %Joystick
@onready var _action_slot: Control = %ActionSlot
var _action_button := WalkJoystick.make_action_button()
@onready var _back_button: Button = %BackButton
@onready var _greeting: TamerGreetingPanel = %TamerGreeting
@onready var _plates: ExplorePlates = %Plates
@onready var _building_names: BuildingNamesLayer = %BuildingNames
@onready var _day_light: DayLightLayer = %DayLight
@onready var _fog: FogLayer = %Fog
@onready var _minimap: Minimap = %Minimap
@onready var _top_row: HBoxContainer = %TopRow
@onready var _minimap_space: Control = %MinimapSpace
@onready var _island_map: IslandMapPanel = %IslandMap
var _gate := ArenaGatePanel.new()


func setup(params: Dictionary) -> void:
	_island_id = int(params.get("island_id", 0))
	_story_test = bool(params.get("story_test", false))


func _ready() -> void:
	if Session.player != null:
		_marker.set_appearance(Session.player.appearance)
	Session.player_changed.connect(_refresh_team_controls)
	_map_view.zoom_level = ViewSettings.explore_zoom()
	_pinch.pinch_started.connect(_on_pinch_started)
	_pinch.pinched.connect(func(ratio: float, _center: Vector2) -> void: _show_zoom(_pinch_start_zoom * ratio))
	_pinch.pinch_ended.connect(func() -> void: _settle_zoom(roundi(_camera_zoom())))
	_pinch.excluded = _joystick.covers
	_map_area.gui_input.connect(_on_map_input)
	_apply_movement_mode()
	_action_slot.add_child(_action_button)
	_action_button.pressed.connect(_act)
	_challenge_slot.add_child(_challenge_card)
	_challenge_card.pressed.connect(_fight_wild)
	add_child(_challenge_bubble)
	move_child(_challenge_bubble, ($SafeArea as Control).get_index())
	_challenge_bubble.pressed.connect(_fight_wild)
	add_child(_biome_banner)
	move_child(_biome_banner, ($SafeArea as Control).get_index())
	_bag_button.pressed.connect(Router.push.bind(&"bag"))
	_style_hud()
	_party.tapped.connect(_open_team)
	_greeting.visibility_changed.connect(_refresh_bottom_bar)
	if _at_home():
		_back_button.pressed.connect(_open_menu)
	else:
		_back_button.pressed.connect(_leave)
	_sync_timer.wait_time = DISCOVERY_SYNC_INTERVAL
	_sync_timer.timeout.connect(Session.send_island_discoveries)
	add_child(_sync_timer)
	_build_debug_panel()
	_build_weather()
	if OS.is_debug_build():
		_build_perf()
	_build_creature_noise()
	add_child(_art)
	_set_art(DEFAULT_ART_TEXELS)
	_build_quests()
	_greeting.tapped.connect(_on_greeting_tapped)
	_build_story()
	resized.connect(_fit_view.call_deferred)
	_minimap.tapped.connect(_open_island_map)
	_island_map.hex_tapped.connect(_teleport)
	add_child(_gate)
	add_child(_hostiles)
	_hostiles.track(_wild_sprites)
	_hostiles.caught.connect(_on_hostile_caught)
	visibility_changed.connect(_on_visibility_changed)
	WorldClock.sync()
	WorldWeather.sync()
	_load_codex()
	_begin()


func _debug_next_hour() -> void:
	WorldClock.debug_offset_minutes += 60.0
	_show_debug_time()


func _debug_set_time(minute: float) -> void:
	WorldClock.debug_set_minute(minute)
	_show_debug_time()


func _debug_real_time() -> void:
	WorldClock.debug_offset_minutes = 0.0
	_show_debug_time()


func _show_debug_time() -> void:
	var phase := WorldClock.phase()
	_debug_panel.show_time(WorldClock.clock_text(), WorldClock.minute_of_day())
	_show_message("%s — %s" % [WorldClock.clock_text(), phase.name if phase != null else "sem hora do servidor"], &"SecondaryLabel")


func handle_back() -> bool:
	if _gate.visible:
		_gate.close_panel()
		return true
	if _island_map.visible:
		_island_map.close_panel()
		return true
	if _loading or _challenger != null or _in_talk() or _story_busy():
		return true
	if _at_home():
		_open_menu()
		return true
	if not _story_test:
		_leave()
		return true
	return false


## Em casa, o Voltar vira o menu do Domador (home-island/02); o teste de cena do F2 sai como sempre.
func _at_home() -> bool:
	return Home.is_home(_island_id) and not _story_test


## Fora de casa, sair é voltar para ela (home-island/03); o teste de cena volta ao F2.
func _leave() -> void:
	if _story_test:
		Router.back()
	elif not _back_button.disabled:
		Home.go()


func _open_menu() -> void:
	if not _back_button.disabled:
		Router.push(&"hub")


## A lista de música do hexágono do Domador, ou a de Explorar (area-music/03); o mapa
## sorteado toca a de Explorar, entrando aos poucos só na volta da luta.
func _update_music(fade_in: float = 0.0) -> void:
	if _map == null:
		return
	if _map.island_id == 0:
		Music.play_explore(fade_in)
	else:
		Music.play_list(_map.music_of(_player_coord))


func _exit_tree() -> void:
	if _perf != null:
		HexMapView.animated = true
	if _story_test:
		Story.end_test()
	Music.fade_out()
	Session.send_island_discoveries()
	Session.send_counters_ping()


func _begin() -> void:
	_show_message(ISLAND_LOADING_TEXT if _island_id > 0 else LOADING_TEXT, &"SecondaryLabel", true)
	var result: Result = await Session.start_exploration(_island_id)
	_loading = false
	_back_button.disabled = false
	if not result.ok:
		_show_message(result.error, &"DangerLabel", true)
		if Session.is_no_energy(result):
			var panel := EnergyPanel.new()
			add_child(panel)
			panel.open(true)
		return
	_map = result.data
	_announced_biome = ""
	_map.set_prop_lines(GameData.prop_blocks_by_key())
	_player_coord = _map.start
	_player_point = HexMapView.flat_center(_player_coord)
	_map_view.chunk_columns = HexMapView.EXPLORE_CHUNK_COLUMNS
	_map_view.set_map(_map)
	_map_view.set_props(_map.props)
	_prop_lights = _map_view.prop_lights(_map.props)
	_swarms = _map_view.firefly_swarms()
	_swarm_coords = _map_view.firefly_swarm_tiles()
	_lava_glows = _map_view.lava_glows()
	_lava_glow_coords = _map_view.lava_glow_tiles()
	_day_light.set_lava_map(_map)
	_discovery = MapDiscovery.new()
	_discovery.add(_map.discovered)
	_reveal_home_field()
	Session.queue_island_discoveries(_map.island_id, _discovery.reveal_around(_map, _player_coord))
	_fog.set_map(_map, _discovery)
	_debug_panel.set_forget_enabled(_map.island_id > 0)
	_debug_panel.set_scenes(Story.library.for_island(_map.island_id))
	if _map.island_id > 0:
		_sync_timer.start()
	_shown_rise = _map.rise_at(_player_point)
	_map_view.set_current(_player_coord)
	_map_view.set_actor_depth(_marker, _player_point, _feet_row())
	_reveal_player()
	_show_island()
	_add_npcs()
	_index_touchable_props()
	_add_ground_items()
	_markers = _build_markers()
	_rebuild_minimap()
	_minimap.show()
	_refresh_wild_sprites()
	_map_view.show()
	_marker.show()
	_message.hide_now()
	_update_music()
	_bag_button.disabled = false
	if OS.is_debug_build():
		_debug_panel.fill_species()
	_fit_view.call_deferred()
	_refresh_quests()
	Session.load_quests()
	_quest_timer.start()
	Story.begin_entry()
	_refresh_team_controls()
	_start_story.call_deferred()
	_start_liora_tour.call_deferred()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if _perf != null:
		_count_fingers(event)
	var area := _zoom_area()
	if _hand_to_pinch(event, area):
		get_viewport().set_input_as_handled()
		return
	if _pinch.feed(event, area):
		get_viewport().set_input_as_handled()
		return
	var step := _pinch.wheel(event, area)
	if step != 0:
		get_viewport().set_input_as_handled()
		_settle_zoom((_zoom_target if _zoom_tween != null else _map_view.zoom_level) + step)


## Um segundo dedo logo depois do primeiro solta o joystick, e os dois viram pinça
## (explore-ui/01 RF-07).
func _hand_to_pinch(event: InputEvent, area: Rect2) -> bool:
	var touch := event as InputEventScreenTouch
	if touch == null or not touch.pressed or not _joystick.just_grabbed() or touch.index == _joystick.touch_index():
		return false
	if not area.has_point(touch.position):
		return false
	_pinch.adopt(_joystick.touch_index(), _joystick.touch_position())
	_halt_steering()
	return _pinch.feed(event, area, true)


## O mapa acima do painel de botões, quando o toque nele valeria; senão, nenhuma.
func _zoom_area() -> Rect2:
	if _map == null or _showing_whole_map or _challenger != null or _in_talk() or _overlay_open() or _story_busy():
		return Rect2()
	return _map_area.get_global_rect()


func _on_pinch_started(_center: Vector2) -> void:
	_stop_zoom_tween()
	_pinch_start_zoom = _camera_zoom()


## O zoom fracionário da pinça e do deslize, entre 1 e 4; o degrau mais perto vale para
## o raio dos seres (camera-zoom/03).
func _show_zoom(zoom: float) -> void:
	zoom = clampf(zoom, HexMapView.MIN_ZOOM, HexMapView.MAX_ZOOM)
	var level := roundi(zoom)
	if level != _map_view.zoom_level:
		_map_view.zoom_level = level
		_refresh_wild_sprites()
	_map_view.story_zoom = zoom
	_fit_view()


## Desliza até o degrau, que já fica guardado no aparelho.
func _settle_zoom(level: int) -> void:
	level = clampi(level, HexMapView.MIN_ZOOM, HexMapView.MAX_ZOOM)
	_stop_zoom_tween()
	_zoom_target = level
	ViewSettings.set_explore_zoom(level)
	var from := _camera_zoom()
	if is_equal_approx(from, level):
		_finish_zoom(level)
		return
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_method(_show_zoom, from, float(level), ZOOM_SETTLE_SECONDS)
	_zoom_tween.finished.connect(_finish_zoom.bind(level))


func _finish_zoom(level: int) -> void:
	_zoom_tween = null
	_map_view.story_zoom = 0.0
	if level != _map_view.zoom_level:
		_map_view.zoom_level = level
		_refresh_wild_sprites()
	_fit_view()


func _stop_zoom_tween() -> void:
	if _zoom_tween != null:
		_zoom_tween.kill()
		_zoom_tween = null


func _on_map_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse == null or mouse.button_index != MOUSE_BUTTON_LEFT or _pinch.blocks_tap():
		return
	if mouse.pressed:
		_press_position = mouse.position
	elif mouse.position.distance_to(_press_position) <= MAX_TAP_TRAVEL and not _joystick_mode:
		_tap(mouse.position)


func _tap(point: Vector2) -> void:
	if _map == null or _showing_whole_map or _challenger != null or _in_talk() or _overlay_open() or _story_busy():
		return
	var art_point := (point - _map_view.position) / _map_view.pixel_scale()
	if _walking:
		_next_point = art_point
	else:
		_go_to(art_point)


## O Domador anda até o ponto tocado; com uma parede no centro do hexágono, chega por
## um vizinho.
func _go_to(art_point: Vector2) -> void:
	_npc_target = null
	_prop_target = -1
	var npc := _npc_hit(art_point)
	if npc != null:
		_go_to_npc(npc)
		return
	var piece := _prop_hit(art_point)
	if piece >= 0:
		_go_to_prop(piece)
		return
	var deck_point := _map.deck_point_of_art(art_point)
	var target := HexMapView.grid_coord(deck_point) if deck_point.is_finite() else _map_view.coord_at(art_point)
	if not _map.has(target):
		return
	var goals: Dictionary[Vector2i, bool] = {target: true}
	var finish := deck_point if deck_point.is_finite() else art_point + Vector2(0.0, _rise_at(target))
	if not deck_point.is_finite() and HexMapView.grid_coord(finish) != target:
		finish = HexMapView.flat_center(target)
	if deck_point.is_finite():
		# No piso de uma ponte (bridges/04): chega por uma ponta e anda pelo piso.
		var bridge := _map.bridges[_map.deck_of(deck_point)]
		goals = {HexMapView.grid_coord(bridge.from): true, HexMapView.grid_coord(bridge.to): true}
		if _map.is_clear(_player_point, finish):
			goals = {_player_coord: true}
	elif _map.is_blocked_hex(target):
		# Na água: vai até a terra mais perto e para rente a ela.
		goals = _map.shore_goals(target)
	elif target != _player_coord and _map.is_center_walled(target):
		# Uma parede passa pelo centro (free-fences/02): o Domador chega por um vizinho
		# e anda até o ponto tocado, parando rente a ela.
		goals = _map.approach_goals(target, finish)
	var hexes: Array[Vector2i] = [_player_coord]
	if not goals.has(_player_coord) and (target != _player_coord or _map.is_blocked_hex(target)):
		var path := _map.path_to_any(_player_coord, goals, _player_point)
		if path.is_empty():
			_show_message(NO_PATH_TEXT, &"SecondaryLabel")
			return
		hexes.append_array(path)
	if finish.distance_to(_player_point) < 1.0:
		return
	var route := WalkRoute.points(_map, _player_point, hexes, finish)
	if route.size() < 2 or route[route.size() - 1].distance_to(_player_point) < 1.0:
		return
	_walk(route)


## Quadro a quadro: o hexágono muda quando os pés cruzam a borda (wild-battle/15).
func _walk(route: PackedVector2Array) -> void:
	_walking = true
	_stop_walk = false
	_message.hide_now()
	_show_route(route)
	_marker.play_run()
	var total := WalkRoute.length(route)
	var traveled := 0.0
	var origin := _player_coord
	var tamer: MapTamer = null
	while traveled < total and _next_point == null and tamer == null and not _stop_walk:
		await get_tree().process_frame
		var delta := get_process_delta_time()
		traveled = minf(total, traveled + Session.walk_speed() * delta)
		var at := WalkRoute.point_at(route, traveled)
		if at != _player_point:
			_marker.face_toward(WalkRoute.world(at - _player_point))
		_player_point = at
		var coord := HexMapView.grid_coord(at)
		if coord != _player_coord and _map.has(coord):
			origin = _player_coord
			tamer = _enter_hex(coord)
			if _area_scene != null:
				_stop_walk = true
		_place_player(delta)
		_trim_route(traveled)
	while _shown_rise != _map.rise_at(_player_point):
		await get_tree().process_frame
		_place_player(get_process_delta_time())
	_clear_route()
	if _next_point == null or tamer != null:
		_marker.play_idle()
	_walking = false
	if _story_busy():
		_stop_walk = false
		_next_point = null
		return
	if _stop_walk:
		_stop_walk = false
		_npc_target = null
		_prop_target = -1
		if _area_scene != null:
			var scene := _area_scene
			_area_scene = null
			_play_scene(scene)
		return
	if tamer != null:
		_next_point = null
		_npc_target = null
		_prop_target = -1
		_challenge(tamer)
	elif _next_point != null:
		var next: Vector2 = _next_point
		_next_point = null
		_go_to(next)
	elif _prop_target >= 0:
		var piece := _prop_target
		_prop_target = -1
		if _touching_prop(piece):
			_open_prop(piece)
	elif _npc_target != null:
		var npc := _npc_target
		_npc_target = null
		if ExplorationMap.distance(_player_coord, npc.coord) <= 1:
			_talk(npc)
	else:
		_enter_action(_map.action_at(origin), _map.action_at(_player_coord))


## Os pés entraram num hexágono novo, andando por toque ou pelo joystick. Devolve o
## Domador NPC do hexágono, que para o andar; a cena da área fica em `_area_scene`.
func _enter_hex(coord: Vector2i) -> MapTamer:
	var origin := _player_coord
	_player_coord = coord
	_update_music()
	Session.count_hex(_map.tile_at(coord).biome)
	_map_view.set_current(coord)
	_discover()
	_check_quest_place(coord)
	_check_ground_item(coord)
	_refresh_wild_sprites()
	_lead_followers(origin)
	if _story_busy():
		return null
	_area_scene = Story.scene_for_tile(_map.island_id, coord)
	return _map.tamer_at(coord)


# O andar pelo joystick e pelo teclado (joystick-movement/01).


func _apply_movement_mode() -> void:
	_joystick_mode = ViewSettings.uses_joystick()
	_joystick.visible = _joystick_mode and _bottom_bar.visible
	_action_slot.visible = _joystick_mode
	if not _joystick_mode:
		_stop_steering()
		_set_action_target(null, -1)


func _process(delta: float) -> void:
	_joystick.visible = _joystick_mode and _bottom_bar.visible
	_refresh_challenge()
	_place_bubble()
	_announce_biome()
	_creature_noise.update(_noise_sources(), _can_hear_creatures(), delta)
	_hostiles.update(delta, _map, _player_coord, _player_point, _can_act(), _has_team())
	if not _joystick_mode or _map == null:
		return
	if not _walking:
		var direction: Vector2 = _joystick.steer_vector() if _can_steer() else Vector2.ZERO
		if direction == Vector2.ZERO:
			_stop_steering()
			if _shown_rise != _map.rise_at(_player_point):
				_place_player(delta)
		else:
			_steer(direction, delta)
	_refresh_action()


func _can_steer() -> bool:
	return _can_act() and _controls_enabled and _bottom_bar.visible and not _pinch.blocks_tap()


## O mapa está livre para o Domador agir: nada aberto por cima, nenhuma conversa nem cena.
func _can_act() -> bool:
	return is_visible_in_tree() and not _loading and not _showing_whole_map and _challenger == null \
		and not _in_talk() and not _overlay_open() and not _story_busy() and not _teleporting and not _opening_battle


## Um passo na direção da tela, no ritmo do toque: a velocidade é medida com a altura
## esticada, como no `WalkRoute`. Bloqueado, tenta só o lado e depois só cima e baixo.
func _steer(direction: Vector2, delta: float) -> void:
	var unit := direction.normalized()
	var stretched := WalkRoute.world(unit).length()
	var step := unit * Session.walk_speed() * direction.length() * delta / stretched
	_marker.face_toward(WalkRoute.world(unit))
	var moved := false
	for attempt: Vector2 in [step, Vector2(step.x, 0.0), Vector2(0.0, step.y)]:
		if attempt.length() > 0.01 and _steer_clear(attempt):
			_player_point += attempt
			moved = true
			break
	if not moved:
		_stop_steering()
		return
	if not _steering:
		_steering = true
		_message.hide_now()
		_marker.play_run()
	var coord := HexMapView.grid_coord(_player_point)
	if coord != _player_coord and _map.has(coord):
		var origin := _player_coord
		var tamer := _enter_hex(coord)
		_place_player(delta)
		if tamer != null:
			_halt_steering()
			_challenge(tamer)
			return
		if _area_scene != null:
			var scene := _area_scene
			_area_scene = null
			_halt_steering()
			_play_scene(scene)
			return
		_enter_action(_map.action_at(origin), _map.action_at(coord))
		return
	_place_player(delta)


func _steer_clear(step: Vector2) -> bool:
	var probe := step + step.normalized() * STEER_PROBE
	return WalkRoute.is_clear(_map, _player_point, _player_point + probe)


# O botão de ação (joystick-movement/02).


func _index_touchable_props() -> void:
	_touchable_props.clear()
	for index: int in _map.props.size():
		if _map.props[index].is_touchable():
			_touchable_props.append(index)


func _refresh_action() -> void:
	if not _can_act() or _walking:
		_set_action_target(null, -1)
		return
	var best_npc: NpcSprite = null
	var best_prop := -1
	var best := INF
	for sprite: NpcSprite in _npc_sprites:
		if not _can_talk_to(sprite) or ExplorationMap.distance(_player_coord, sprite.coord) > 1:
			continue
		var distance := sprite.position.distance_to(_player_art_point())
		if distance < best:
			best = distance
			best_npc = sprite
	for index: int in _touchable_props:
		var prop := _map.props[index]
		if prop.foot().distance_to(_player_point) > ACTION_SEARCH or not _discovery.is_discovered(prop.coord):
			continue
		var distance := _prop_distance(index)
		if distance <= ACTION_REACH and distance < best:
			best = distance
			best_npc = null
			best_prop = index
	_set_action_target(best_npc, best_prop)


## A distância dos pés até a linha de bloqueio mais perto da peça ou, sem linhas, até o pé.
func _prop_distance(index: int) -> float:
	return _player_point.distance_to(_prop_touch_point(index))


func _prop_touch_point(index: int) -> Vector2:
	var lines := _map.prop_world_lines(index)
	if lines.is_empty():
		return _map.props[index].foot()
	return ExplorationMap.nearest_on_lines(lines, _player_point)


func _set_action_target(npc: NpcSprite, prop: int) -> void:
	_action_npc = npc
	_action_prop = prop
	var kind := &""
	if npc != null:
		kind = &"npc"
	elif prop >= 0:
		var piece := _map.props[prop]
		kind = &"enter" if piece.interior_id > 0 or piece.action_type_id > 0 else &"look"
	WalkJoystick.pop(_action_button, kind != &"")
	_action_button.disabled = not _controls_enabled
	if kind != &"" and _action_button.text != ACTION_TEXTS[kind]:
		_action_button.text = ACTION_TEXTS[kind]


func _act() -> void:
	if not WalkJoystick.is_popped(_action_button) or _action_button.disabled or not _can_act() or _walking:
		return
	var npc := _action_npc
	var prop := _action_prop
	_halt_steering()
	_set_action_target(null, -1)
	if npc != null and is_instance_valid(npc):
		_marker.face_toward(WalkRoute.world(npc.position - _player_art_point()))
		_talk(npc)
	elif prop >= 0:
		var toward := _prop_touch_point(prop)
		if toward != _player_point:
			_marker.face_toward(WalkRoute.world(toward - _player_point))
		_open_prop(prop)


func _stop_steering() -> void:
	if _steering:
		_steering = false
		_marker.play_idle()


## Para e solta o dedo: o joystick só volta a andar num toque novo.
func _halt_steering() -> void:
	_joystick.release()
	_stop_steering()


func _place_player(delta: float) -> void:
	_shown_rise = move_toward(_shown_rise, _map.rise_at(_player_point), RISE_SPEED * delta)
	_map_view.set_actor_depth(_marker, _player_point, _feet_row())
	_reveal_player()
	_move_map(_player_centered_position())
	_minimap.set_center(_player_point)


## O terreno das linhas da frente que cobre o Domador fica transparente (terrain-height/03).
func _reveal_player() -> void:
	var cell := Vector2(_marker.cell_size()) * _marker.scale
	var margin := HexMapView.REVEAL_MARGIN
	var feet := _player_art_point()
	_map_view.set_reveal(Rect2(feet - Vector2(cell.x / 2.0 + margin, cell.y + margin), Vector2(cell.x + margin * 2.0, cell.y + margin)), _feet_row())


func _rise_at(coord: Vector2i) -> float:
	var tile := _map.tile_at(coord)
	return HexMapView.LEVEL_HEIGHTS[tile.height] if tile != null else 0.0


func _feet_row() -> int:
	return HexMapView.grid_coord(_player_point + Vector2(0.0, FEET_DEPTH)).y


func _player_art_point() -> Vector2:
	return _player_point - Vector2(0.0, _shown_rise)


## Um ponto a cada `ROUTE_DOT_SPACING`, na altura do hexágono embaixo dele; no fim, um anel.
func _show_route(route: PackedVector2Array) -> void:
	_clear_route()
	var total := WalkRoute.length(route)
	var count := maxi(1, floori(total / ROUTE_DOT_SPACING))
	for index: int in range(1, count + 1):
		var last := index == count
		var at := route[route.size() - 1] if last else WalkRoute.point_at(route, index * ROUTE_DOT_SPACING)
		var coord := HexMapView.grid_coord(at)
		var mark := RouteMark.new(index, last)
		mark.place(at - Vector2(0.0, _map.rise_at(at)))
		_map_view.set_ground_overlay(mark, coord.y)
		_route.append(mark)


## Tira os pontos por onde o Domador já passou.
func _trim_route(traveled: float) -> void:
	while not _route.is_empty() and _route[0].order * ROUTE_DOT_SPACING <= traveled and _route.size() > 1:
		_route.pop_front().queue_free()


func _clear_route() -> void:
	for mark: RouteMark in _route:
		mark.queue_free()
	_route.clear()


## O Ecobeast enfrentável: o do hexágono do Domador ou, como a água bloqueia (bridges/04),
## o de um hexágono de água vizinho, o mais perto do pé; sem nenhum, `NO_TARGET`.
func _wild_target() -> Vector2i:
	if _map == null:
		return NO_TARGET
	if _map.has_creature(_player_coord):
		return _player_coord
	var nearest := NO_TARGET
	var best := INF
	for next: Vector2i in _map.neighbors(_player_coord):
		if not _map.is_blocked_hex(next) or not _map.has_creature(next):
			continue
		var gap := HexMapView.flat_center(next).distance_to(_player_point)
		if gap < best:
			best = gap
			nearest = next
	return nearest


func _fight_wild() -> void:
	if _walking or _challenger != null or not _has_team() or not _controls_enabled:
		return
	if _challenge_coord == NO_TARGET or not _challenge_card.is_shown():
		return
	_open_battle({"coord": _challenge_coord}, &"wild")


## O cartão Enfrentar e o balão "?" aparecem com um Ecobeast enfrentável e o mapa livre
## (explore-ui/03 RF-07 e RF-08).
func _refresh_challenge() -> void:
	var target := NO_TARGET
	if _can_act() and _controls_enabled and not _walking and _has_team() and _bottom_bar.visible:
		target = _wild_target()
	_challenge_coord = target
	if target == NO_TARGET:
		_challenge_card.vanish()
		_challenge_bubble.vanish()
		return
	var creature := _creature_at(target)
	if creature != null:
		_challenge_card.set_species(creature.species_id, _knows(creature.species_id))
	_challenge_card.appear()
	_challenge_bubble.appear()


func _knows(species_id: int) -> bool:
	return _codex != null and _codex.status(species_id) != Codex.Status.UNKNOWN


## O Bestiário diz quem aparece às cegas no Enfrentar (explore-ui/05).
func _load_codex() -> void:
	var result: Result = await Session.load_codex()
	if not result.ok or not is_inside_tree():
		return
	_codex = result.data
	var creature := _creature_at(_challenge_coord) if _challenge_coord != NO_TARGET else null
	if creature != null:
		_challenge_card.set_species(creature.species_id, _knows(creature.species_id))


func _creature_at(coord: Vector2i) -> MapCreature:
	for creature: MapCreature in _map.creatures.values():
		if creature.coord == coord:
			return creature
	return null


## O aviso grande do bioma, ao mudar de bioma e ao chegar no mapa (explore-ui/04).
func _announce_biome() -> void:
	var biome := _plates.biome()
	if biome == _announced_biome or biome.is_empty() or _loading or _story_busy() or _greeting.visible or not is_visible_in_tree():
		return
	_announced_biome = biome
	var below: Control = _effects_row if _effects_row.visible else (_quest_card if _quest_card.visible else _top_row)
	_biome_banner.position = Vector2(0.0, below.get_global_rect().end.y + BANNER_GAP)
	_biome_banner.size = Vector2(size.x, BiomeBanner.HEIGHT)
	_biome_banner.show_biome(biome, _plates.biome_title(), _plates.biome_icon(), _plates.time_line())


## O bico do balão na cabeça do Domador, na tela.
func _place_bubble() -> void:
	if not _challenge_bubble.visible:
		return
	var head := _marker.position - Vector2(0.0, Vector2(_marker.cell_size()).y * _marker.scale.y * BUBBLE_HEAD)
	_challenge_bubble.point_at(_map_area.get_global_transform_with_canvas() * (_map_view.position + head * _map_view.pixel_scale()))


## Depois da luta, ganhando, perdendo ou correndo, o Ecobeast já saiu do mapa, e o
## Domador também. Se a luta contra o Domador nem começou, ele fica, e o mapa destrava
## até o jogador sair do hexágono e entrar de novo.
func _on_visibility_changed() -> void:
	_pinch.cancel()
	if not visible:
		Session.send_island_discoveries()
		Session.send_counters_ping()
	if visible:
		_apply_movement_mode()
	if visible and _map != null:
		_update_music(EXPLORE_MUSIC_FADE_IN)
		var fought := Session.take_fought_spawn()
		_map.creatures.erase(fought)
		_debug_spawn_ids.erase(fought)
		var fought_tamer := Session.take_fought_tamer()
		_map.tamers.erase(fought_tamer)
		_debug_tamer_ids.erase(fought_tamer)
		_refresh_debug_clear()
		_release_challenge()
		_refresh_wild_sprites()
		if _fought:
			_fought = false
			_load_codex()
			_hostiles.return_from_battle()
		_refresh_team_controls()
		Session.load_quests()
		_show_ready_quests()


func _show_island() -> void:
	_show_biome()
	_building_labels.clear()
	# Uma camada por linha, para a linha seguinte e os atores ficarem por cima.
	var rows: Dictionary[int, Array] = {}
	for action: MapAction in _map.actions:
		var type := GameData.get_row("action_types", action.action_type_id)
		var color := Color.from_string(str(type.get("color_hex", "")), UiPalette.TEXT)
		color.a = ACTION_TINT_ALPHA
		for coord: Vector2i in action.tiles:
			if not rows.has(coord.y):
				rows[coord.y] = []
			rows[coord.y].append({"coord": coord, "color": color})
		var middle := BuildingNamesLayer.middle_of(action.tiles)
		_building_labels.append({"text": str(type.get("name", "")), "point": _map_view.surface_center(middle), "coord": middle})
	for row: int in rows:
		var layer := HexTintLayer.new(false, rows[row].size())
		layer.set_raised(true)
		for hex: Dictionary in rows[row]:
			var tile := _map.tile_at(hex["coord"])
			if tile != null:
				layer.set_hex(hex["coord"], hex["color"], tile.height)
		_map_view.set_ground_overlay(layer, row)
	_refresh_building_names()


## A placa de cima mostra o bioma do hexágono do Domador (explore-hud/04).
func _show_biome() -> void:
	var tile := _map.tile_at(_player_coord) if _map != null else null
	_plates.set_biome(tile.biome if tile != null else "")
	if tile != null:
		_weather.biome = tile.biome
		_plates.set_weather_biome(tile.biome)


func _open_island_map() -> void:
	if _map == null or _challenger != null or _in_talk():
		return
	if _walking:
		_stop_walk = true
		_next_point = null
	_debug_panel.hide()
	_island_map.open(_minimap_image, _markers, _discovery, _showing_whole_map, _player_point, _map.island_name)


## O teleporte de depuração do mapa grande (minimap/03).
func _teleport(coord: Vector2i) -> void:
	if _map == null or _teleporting or _story_busy() or _in_talk() or _challenger != null:
		return
	if not _map.has(coord) or _map.is_blocked_hex(coord) or _map.is_walled_hex(coord):
		_island_map.close_panel()
		_show_message(TELEPORT_BLOCKED_TEXT, &"DangerLabel")
		return
	_teleporting = true
	var result: Result = await Session.set_exploration_position(coord)
	_teleporting = false
	if not result.ok:
		_island_map.close_panel()
		_show_message(result.error, &"DangerLabel")
		return
	while _walking:
		_stop_walk = true
		await get_tree().process_frame
	_island_map.close_panel()
	_clear_route()
	_next_point = null
	_npc_target = null
	_prop_target = -1
	_player_coord = coord
	_update_music()
	_player_point = HexMapView.flat_center(coord)
	_shown_rise = _map.rise_at(_player_point)
	_marker.play_idle()
	_map_view.set_current(coord)
	_place_player(0.0)
	_discover()
	_refresh_wild_sprites()
	_hostiles.reset_all()
	_place_followers()


func _place_followers() -> void:
	var spots: Array[Vector2i] = []
	for near: Vector2i in _map.neighbors(_player_coord):
		if _map.has(near) and not _map.is_blocked_hex(near) and not _map.is_walled_hex(near):
			spots.append(near)
	_trail.clear()
	for index: int in _followers.size():
		var spot := spots[index % spots.size()] if not spots.is_empty() else _player_coord
		_followers[index].jump_to(spot)
		_trail.append(spot)


func _rebuild_minimap() -> void:
	_minimap_image.build(_map, _discovery, _showing_whole_map)
	_minimap.set_source(_minimap_image, _markers, _discovery)
	_minimap.set_show_all(_showing_whole_map)
	_minimap.set_center(_player_point)


## O Refúgio e a Loja, das ações e das peças com ação, e os NPCs (minimap/architecture).
func _build_markers() -> Array[MapMarker]:
	var markers: Array[MapMarker] = []
	for action: MapAction in _map.actions:
		var kind := _marker_kind(action.action_type_id)
		if kind != &"":
			markers.append(MapMarker.make(kind, BuildingNamesLayer.middle_of(action.tiles)))
	for prop: MapProp in _map.props:
		var kind := _marker_kind(prop.action_type_id)
		if kind != &"":
			markers.append(MapMarker.make(kind, prop.coord, HexMapView.flat_center(prop.coord) + Vector2(prop.offset)))
	for sprite: NpcSprite in _npc_sprites:
		markers.append(MapMarker.following(sprite))
	return markers


func _marker_kind(action_type_id: int) -> StringName:
	if action_type_id <= 0:
		return &""
	var slug := str(GameData.get_row("action_types", action_type_id).get("slug", ""))
	return StringName(slug) if MAP_MARKER_ACTIONS.has(slug) else &""


func _refresh_building_names() -> void:
	_building_names.clear()
	for label: Dictionary in _building_labels:
		if _is_visible_hex(label["coord"]):
			_building_names.add_name(label["text"], label["point"])


## Os hexágonos a mais da Lanterna (new-items/07).
func _lantern_hexes() -> int:
	return int(Session.tamer_effect("light_radius", 0.0))


## Descobre os hexágonos em volta do Domador e tira a névoa deles (fog-of-war/02).
func _discover() -> void:
	_show_biome()
	var found := _discovery.reveal_around(_map, _player_coord, MapDiscovery.REVEAL_RADIUS + _lantern_hexes())
	if found.is_empty():
		return
	Session.queue_island_discoveries(_map.island_id, found)
	_fog.reveal(found)
	_minimap_image.reveal(found)
	_refresh_building_names()
	_refresh_lights()


func _is_visible_hex(coord: Vector2i) -> bool:
	return _showing_whole_map or _discovery.is_discovered(coord)


func _enter_action(from: int, to: int) -> void:
	if to >= 0 and to != from:
		_run_action(to)


func _run_action(index: int) -> void:
	_run_action_type(_map.actions[index].action_type_id)


func _run_action_type(type_id: int) -> void:
	if ActionScreens.screen_for(type_id) == &"":
		return
	_debug_panel.hide()
	_hostiles.reset_all()
	var text := ActionScreens.open(type_id)
	if not text.is_empty():
		_show_message(text, &"SecondaryLabel")


## A peça com fala fala antes (prop-dialogue/01); depois, a com sala abre o interior
## (interiors/02), e a outra roda a ação dela.
func _open_prop(index: int) -> void:
	var lines := _map.props[index].talk_lines()
	if not lines.is_empty():
		_talking_prop = index
		_talk_lines = lines
		_talk_index = 0
		_marker.face_toward(_map.props[index].foot() - _player_point)
		_marker.play_idle()
		_debug_panel.hide()
		_message.hide_now()
		_set_controls_enabled(false)
		_say_line()
		return
	_finish_prop(index)


func _finish_prop(index: int) -> void:
	var prop := _map.props[index]
	if prop.interior_id > 0:
		_open_room(prop.interior_id)
		return
	_run_action_type(prop.action_type_id)


## A sala de uma Arena passa pela placa da porta antes (arenas-league/02).
func _open_room(interior_id: int) -> void:
	var result: Result = await Session.load_gate(interior_id)
	if not is_inside_tree() or _map == null:
		return
	var gate: Dictionary = result.data if result.ok and result.data is Dictionary else {}
	if gate.get("kind") != null:
		if gate.get("kind") == "arena" and Session.opened_arena_rooms.has(interior_id):
			gate["locked"] = false
		_gate.show_gate(gate)
		if not await _gate.entered_or_closed():
			return
	elif _map.locked_interior_ids.has(interior_id) and not Session.opened_arena_rooms.has(interior_id):
		_show_message(ARENA_LOCKED_TEXT, &"SecondaryLabel")
		return
	_debug_panel.hide()
	_hostiles.reset_all()
	Router.push(&"interior", {"interior_id": interior_id, "tamer_npc_ids": _map.tamer_npc_ids, "gate": gate})


func _challenge(tamer: MapTamer) -> void:
	_challenger = tamer
	_debug_panel.hide()
	_message.hide_now()
	_set_controls_enabled(false)
	_greeting.say(GameData.get_npc_tamer_greeting(tamer.greeting_id), GameData.voice_by_slug(NPC_TAMER_VOICE), GameData.get_npc_tamer_name(tamer.name_id))


func _add_ground_items() -> void:
	for item: MapGroundItem in _map.ground_items:
		var sprite := GroundItemSprite.make(item)
		sprite.place_on(_map_view)
		_ground_items[item.key] = sprite
	_check_ground_item(_player_coord)


## Pisar no hexágono de um item o pega; o escondido só brilha de perto, e o de uma
## missão só existe com ela aceita e não entregue (auralis/12).
func _check_ground_item(coord: Vector2i) -> void:
	var quests := {}
	for quest: ActiveQuest in Session.quests:
		quests[quest.id] = true
	for key: int in _ground_items:
		var sprite := _ground_items[key]
		sprite.active = sprite.item.quest_id <= 0 or quests.has(sprite.item.quest_id)
		sprite.show_near(coord)
		if not sprite.active or sprite.item.coord != coord or _picking_items.has(key):
			continue
		_pick_ground_item(key)


func _pick_ground_item(key: int) -> void:
	_picking_items[key] = true
	var result: Result = await Session.pick_ground_item(key)
	_picking_items.erase(key)
	if not is_inside_tree():
		return
	if not result.ok:
		_show_message(result.error, &"DangerLabel")
		return
	var sprite: GroundItemSprite = _ground_items.get(key)
	_ground_items.erase(key)
	if sprite != null:
		sprite.queue_free()
	if _in_talk() or _story_busy():
		_show_message(str(result.data), &"SecondaryLabel")
		return
	_stop_walk = true
	_found_item = true
	_set_controls_enabled(false)
	_greeting.say(str(result.data), GameData.voice_by_slug(StoryPlayer.NARRATION_VOICE))


func _add_npcs() -> void:
	for npc: MapNpc in _map.npcs:
		var sprite := NpcSprite.make(npc)
		if sprite == null:
			continue
		sprite.place_on(_map_view, _map)
		sprite.scale = _marker.scale
		_npc_sprites.append(sprite)


func _npc_hit(art_point: Vector2) -> NpcSprite:
	for sprite: NpcSprite in _npc_sprites:
		if _can_talk_to(sprite) and sprite.hits(art_point):
			return sprite
	return null


func _can_talk_to(sprite: NpcSprite) -> bool:
	if not sprite.visible or _followers.has(sprite) or not _discovery.is_discovered(sprite.coord):
		return false
	return sprite.npc.has_talk() or Story.scene_for_npc(_map.island_id, sprite.npc.npc_id) != null


## Perto, a conversa abre; longe, o Domador anda até o hexágono do NPC ou um vizinho,
## o mais perto, e ela abre ao chegar.
func _go_to_npc(npc: NpcSprite) -> void:
	if ExplorationMap.distance(_player_coord, npc.coord) <= 1:
		_talk(npc)
		return
	var goals: Dictionary[Vector2i, bool] = {}
	for coord: Vector2i in [npc.coord] + _map.neighbors(npc.coord):
		if _map.has(coord):
			goals[coord] = true
	var path := _map.path_to_any(_player_coord, goals, _player_point)
	if path.is_empty():
		_show_message(NO_PATH_TEXT, &"SecondaryLabel")
		return
	var hexes: Array[Vector2i] = [_player_coord]
	hexes.append_array(path)
	_npc_target = npc
	_walk(WalkRoute.points(_map, _player_point, hexes, HexMapView.flat_center(path[path.size() - 1])))


## A peça da frente com fala, sala ou ação cuja arte tem um pixel desenhado em `art_point`, ou -1.
## As outras, mesmo com bloqueio, deixam o toque passar para o chão: tocar na copa de
## uma árvore anda até o ponto tocado, atrás dela (prop-depth-blocks/04).
func _prop_hit(art_point: Vector2) -> int:
	var best := -1
	for index: int in _map.props.size():
		var prop := _map.props[index]
		if not prop.is_touchable() or not _discovery.is_discovered(prop.coord):
			continue
		if best >= 0 and prop.foot().y < _map.props[best].foot().y:
			continue
		var slug := PropArt.slug_of(prop.prop_type_id)
		var rect := PropArt.rect(slug, prop.variant)
		var local := art_point - (prop.foot() - Vector2(0.0, _rise_at(prop.coord)))
		if prop.mirrored:
			local.x = -local.x - 1.0
		if not rect.has_point(local):
			continue
		var image := _prop_image(slug, prop.variant)
		var pixel := Vector2i(local - rect.position)
		if image != null and image.get_pixelv(pixel.clamp(Vector2i.ZERO, image.get_size() - Vector2i.ONE)).a < HIT_ALPHA:
			continue
		best = index
	return best


func _prop_image(slug: String, variant: int) -> Image:
	var key := "%s/%d" % [slug, variant]
	if not _prop_images.has(key):
		var texture := PropArt.icon(slug, variant)
		_prop_images[key] = texture.get_image() if texture != null else null
	return _prop_images[key]


## Se o Domador está encostado na peça: a até TOUCH_REACH de uma linha dela, ou do pé,
## numa sem linhas.
func _touching_prop(index: int) -> bool:
	var lines := _map.prop_world_lines(index)
	if lines.is_empty():
		return _player_point.distance_to(_map.props[index].foot()) <= TOUCH_REACH * 2.0
	return ExplorationMap.nearest_on_lines(lines, _player_point).distance_to(_player_point) <= TOUCH_REACH


## O Domador anda até o ponto da peça mais perto dele e para rente ao bloqueio; a ação
## da peça acontece se ele chegar encostado. Já encostado, ela acontece sem andar.
func _go_to_prop(index: int) -> void:
	var prop := _map.props[index]
	if _touching_prop(index):
		_open_prop(index)
		return
	var lines := _map.prop_world_lines(index)
	var finish := prop.foot() if lines.is_empty() else ExplorationMap.nearest_on_lines(lines, _player_point)
	var target := HexMapView.grid_coord(finish)
	if not _map.has(target):
		_show_message(NO_PATH_TEXT, &"SecondaryLabel")
		return
	var goals: Dictionary[Vector2i, bool] = {target: true}
	if _map.is_center_walled(target):
		goals = _map.approach_goals(target, finish)
	var hexes: Array[Vector2i] = [_player_coord]
	if not goals.has(_player_coord):
		var path := _map.path_to_any(_player_coord, goals, _player_point)
		if path.is_empty():
			_show_message(NO_PATH_TEXT, &"SecondaryLabel")
			return
		hexes.append_array(path)
	_prop_target = index
	_walk(WalkRoute.points(_map, _player_point, hexes, finish))


func _talk(npc: NpcSprite) -> void:
	var scene := Story.scene_for_npc(_map.island_id, npc.npc.npc_id)
	if scene != null:
		npc.hold(true, _player_art_point())
		_marker.face_toward(npc.position - _player_art_point())
		_marker.play_idle()
		await _play_scene(scene, npc)
		if is_instance_valid(npc) and not _followers.has(npc):
			npc.resume()
		return
	if _map.island_id > 0:
		_converse(npc)
		return
	var lines := npc.npc.lines()
	if lines.is_empty():
		_finish_talk(npc.npc)
		return
	_talking = npc
	_talk_lines = lines
	_talk_index = 0
	npc.hold(true, _player_art_point())
	_marker.face_toward(npc.position - _player_art_point())
	_marker.play_idle()
	_debug_panel.hide()
	_message.hide_now()
	_set_controls_enabled(false)
	_say_line()


## Numa ilha, a missão do NPC decide a conversa (auralis/10); depois vem a luta ou a ação.
func _converse(npc: NpcSprite) -> void:
	var map_npc := npc.npc
	_conversing = true
	npc.hold(true, _player_art_point())
	_marker.face_toward(npc.position - _player_art_point())
	_marker.play_idle()
	_debug_panel.hide()
	_message.hide_now()
	_set_controls_enabled(false)
	await _conversation.run(map_npc, _quest_scene.bind(npc))
	if not is_inside_tree():
		return
	_conversing = false
	_set_controls_enabled(true)
	if is_instance_valid(npc) and not _followers.has(npc):
		npc.hold(false)
	_finish_talk(map_npc)


## A cena do início da missão, sem olhar as condições dela; devolve se tocou.
func _quest_scene(slug: String, npc: NpcSprite) -> bool:
	var scene := Story.library.find(slug)
	if scene == null or scene.island_id != _map.island_id or _story_busy() or not _playable(scene):
		return false
	await _story.play(scene, npc if is_instance_valid(npc) else null)
	_set_controls_enabled(false)
	return true


func _say_line() -> void:
	if _talking_prop >= 0:
		_greeting.say(_talk_lines[_talk_index], GameData.voice_by_slug(StoryPlayer.NARRATION_VOICE))
		return
	var npc_id := _talking.npc.npc_id
	var line := _talk_lines[_talk_index]
	_greeting.say(line, GameData.npc_voice(npc_id), str(GameData.get_npc(npc_id).get("name", "")), NpcBust.for_npc(npc_id, line))


func _on_greeting_tapped() -> void:
	if _conversing:
		return
	if _found_item:
		_found_item = false
		_greeting.close()
		_set_controls_enabled(true)
		return
	if not _in_talk():
		_fight_challenger()
		return
	_talk_index += 1
	if _talk_index < _talk_lines.size():
		_say_line()
		return
	if _talking_prop >= 0:
		var prop := _talking_prop
		_talking_prop = -1
		_greeting.close()
		_set_controls_enabled(true)
		_finish_prop(prop)
		return
	var npc := _talking
	_talking = null
	_greeting.close()
	_set_controls_enabled(true)
	npc.hold(false)
	_finish_talk(npc.npc)


func _check_quest_place(coord: Vector2i) -> void:
	if _reaching_place or not Session.quest_places.has(coord):
		return
	_reaching_place = true
	var reached: Array[String] = await Session.reach_quest_place(coord)
	_reaching_place = false
	if is_inside_tree() and not reached.is_empty():
		_show_message(QUEST_REACHED_TEXT % ", ".join(reached), &"SecondaryLabel")


## O Domador da ilha luta no lugar da ação (auralis/04).
func _finish_talk(npc: MapNpc) -> void:
	if npc.tamer:
		_open_battle({"island_tamer": npc.npc_id}, &"tamer")
	else:
		_run_action_type(npc.action_type_id)


func _in_talk() -> bool:
	return _talking != null or _talking_prop >= 0 or _conversing or _found_item


func _fight_challenger() -> void:
	if _challenger == null:
		return
	_open_battle({"tamer_coord": _challenger.coord}, &"tamer")


func _release_challenge() -> void:
	if _challenger == null:
		return
	_challenger = null
	_greeting.close()
	_set_controls_enabled(true)


func _set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	if not enabled:
		_halt_steering()
	_bag_button.disabled = not enabled
	_back_button.disabled = not enabled


func _forget_island() -> void:
	if _map == null or _map.island_id <= 0:
		return
	_debug_panel.hide()
	var result: Result = await Session.forget_island_discoveries(_map.island_id)
	if not result.ok:
		_show_message(result.error, &"DangerLabel")
		return
	_discovery.clear()
	_reveal_home_field()
	Session.queue_island_discoveries(_map.island_id, _discovery.reveal_around(_map, _player_coord))
	_fog.set_map(_map, _discovery)
	_fog.visible = not _showing_whole_map
	_rebuild_minimap()
	_refresh_building_names()
	_refresh_lights()


func _toggle_whole_map() -> void:
	if _walking or _challenger != null:
		_debug_panel.set_whole_map(_showing_whole_map)
		return
	_debug_panel.hide()
	_showing_whole_map = not _showing_whole_map
	_fog.visible = not _showing_whole_map
	_rebuild_minimap()
	_refresh_building_names()
	_refresh_wild_sprites()
	_fit_view()


## O tempo entre o mapa e o filtro da hora, e o relâmpago depois dele (weather/02).
func _build_weather() -> void:
	_map_area.add_child(_weather)
	_map_area.move_child(_weather, _day_light.get_index())
	_map_area.add_child(_weather.flash)
	_map_area.move_child(_weather.flash, _day_light.get_index() + 1)
	_weather.snap()


func _build_debug_panel() -> void:
	_debug_panel.hide()
	var column := _top_row.get_parent()
	column.add_child(_debug_panel)
	column.move_child(_debug_panel, _top_row.get_index() + 1)
	_debug_panel.whole_map_toggled.connect(_toggle_whole_map)
	_debug_panel.god_toggled.connect(_toggle_god)
	_debug_panel.forget_pressed.connect(_forget_island)
	_debug_panel.scene_chosen.connect(_debug_play_scene)
	_debug_panel.species_chosen.connect(_spawn)
	_debug_panel.clear_spawns_pressed.connect(_clear_creatures)
	_debug_panel.board_test_pressed.connect(_open_board_test)
	_debug_panel.tamer_pressed.connect(_debug_tamer)
	_debug_panel.almost_level_up_pressed.connect(_almost_level_up)
	_debug_panel.contour_toggled.connect(_toggle_contour)
	_debug_panel.rounded_toggled.connect(_toggle_rounded)
	_debug_panel.height_cues_changed.connect(_toggle_height_cues)
	_debug_panel.next_hour_pressed.connect(_debug_next_hour)
	_debug_panel.time_chosen.connect(_debug_set_time)
	_debug_panel.real_time_pressed.connect(_debug_real_time)
	_debug_panel.hostiles_toggled.connect(_hostiles.set_enabled)
	_debug_panel.hostile_spawn_toggled.connect(func(on: bool) -> void: _hostile_spawn = on)


# A placa de desempenho (performance/02) e o teste da resolução da arte (performance/04).


func _build_perf() -> void:
	_perf = PerfOverlay.new()
	_perf.hide()
	add_child(_perf)
	_perf.layer_toggled.connect(_on_perf_layer)
	_perf.art_changed.connect(_set_art)


func _toggle_perf() -> void:
	_perf.visible = not _perf.visible
	_perf.position = Vector2(PERF_MARGIN, size.y * PERF_TOP_RATIO)


## Três dedos na tela ao mesmo tempo abrem e fecham a placa: o celular não tem o F7.
func _count_fingers(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch == null:
		return
	if not touch.pressed:
		_touches.erase(touch.index)
		return
	_touches[touch.index] = true
	if _touches.size() == 3:
		_toggle_perf()


func _on_perf_layer(layer: StringName, on: bool) -> void:
	match layer:
		&"fog":
			_fog.visible = on and not _showing_whole_map
		&"light":
			_day_light.set_process(on)
			_day_light.visible = on
		&"night":
			_day_light.fixed_hour = PERF_NIGHT_HOUR if on else -1.0
		&"weather":
			_weather.set_process(on)
			_weather.visible = on
			_weather.flash.visible = on
		&"decorations":
			_map_view.set_decorations_visible(on)
		&"animations":
			HexMapView.animated = on
		&"minimap":
			_minimap.visible = on


func _set_art(texels: int) -> void:
	if texels == 0:
		_art.disable()
	else:
		_art.enable(_map_area, _building_names, texels)
	if _perf != null:
		_perf.extra_viewport = _art.viewport_rid()
	if _ear.is_inside_tree():
		_ear.make_current()
	_fit_view()


func _toggle_debug_menu() -> void:
	_debug_panel.visible = not _debug_panel.visible
	_debug_panel.refresh_toggles()
	_debug_panel.set_whole_map(_showing_whole_map)
	_debug_panel.show_time(WorldClock.clock_text(), WorldClock.minute_of_day())


func _toggle_god() -> void:
	Session.debug_god = not Session.debug_god
	_debug_panel.refresh_toggles()


func _toggle_contour() -> void:
	_map_view.set_contour_visible(not HexMapView.contour_visible)
	_debug_panel.refresh_toggles()


func _toggle_rounded() -> void:
	_map_view.set_rounded_corners(not HexMapView.rounded_corners)
	_debug_panel.refresh_toggles()


func _toggle_height_cues(lips: bool, shadows: bool, tint: bool) -> void:
	_map_view.set_height_cues(lips, shadows, tint)
	_debug_panel.refresh_toggles()


func _open_board_test(slots: int) -> void:
	if _walking or _challenger != null:
		return
	_debug_panel.hide()
	_open_battle({"test_slots": slots}, &"wild")


## Falso quando a Liga ou a entrada recusam, e a luta não abre.
func _open_battle(params: Dictionary, opponent: StringName) -> bool:
	if _opening_battle:
		return false
	_opening_battle = true
	_halt_steering()
	var opened := await _cover_battle(params, opponent)
	_opening_battle = false
	if opened:
		_fought = true
		Router.push(&"board_battle", _battle_params(params))
	return opened


func _cover_battle(params: Dictionary, opponent: StringName) -> bool:
	if not params.get("league", false) and not await LeagueGuard.confirm(self):
		return false
	return await BattleIntro.cover(_map_area.get_global_transform_with_canvas() * (_map_view.position + _marker.position * _map_view.pixel_scale()), opponent)


## O hostil encostou (hostile-creatures/03): o Domador para, os outros voltam para casa
## e a luta abre com ele, fora do hexágono dele.
func _on_hostile_caught(creature_id: int) -> void:
	if _walking:
		_stop_walk = true
		_next_point = null
	_halt_steering()
	_hostiles.reset_all(creature_id)
	if not await _open_battle({"coord": _player_coord, "spawn_id": creature_id}, &"wild"):
		_hostiles.give_up(creature_id)


func _battle_params(params: Dictionary) -> Dictionary:
	var tile: HexTile = _map.tile_at(_player_coord) if _map != null else null
	if tile != null:
		params["biome"] = tile.biome
		params["zone"] = tile.zone
		params["height"] = tile.height
	return params


func _spawn(species: CreatureSpecies) -> void:
	if _walking or _challenger != null:
		return
	var at := _hostile_spot() if _hostile_spawn else _player_coord
	var result: Result = await Session.debug_spawn(species.id, at, _hostile_spawn)
	if not result.ok:
		_show_message(result.error, &"DangerLabel")
		return
	var creature: MapCreature = result.data
	_map.creatures[creature.id] = creature
	_debug_spawn_ids.append(creature.id)
	_refresh_wild_sprites()
	_refresh_debug_clear()
	_show_message(SPAWNED_TEXT % species.name, &"SecondaryLabel")


## O primeiro hexágono a 4 do Domador onde se anda, para o hostil do F4 ser visto de
## fora da visão; sem nenhum, um de água; sem nada, o do Domador.
func _hostile_spot() -> Vector2i:
	var water := _player_coord
	for q: int in range(-4, 5):
		for r: int in range(-4, 5):
			var coord := _player_coord + Vector2i(q, r)
			if ExplorationMap.distance(coord, _player_coord) != 4 or not _map.has(coord):
				continue
			if _map.is_blocked_hex(coord):
				water = coord if water == _player_coord else water
			elif not _map.is_walled_hex(coord):
				return coord
	return water


func _debug_tamer(team_size: int) -> void:
	if _walking or _challenger != null:
		return
	_debug_panel.hide()
	var result: Result = await Session.debug_tamer(_player_coord, team_size)
	if not result.ok:
		_show_message(result.error, &"DangerLabel")
		return
	var replaced := _map.tamer_at(_player_coord)
	if replaced != null:
		_map.tamers.erase(replaced.id)
		_debug_tamer_ids.erase(replaced.id)
	var tamer: MapTamer = result.data
	_map.tamers[tamer.id] = tamer
	_debug_tamer_ids.append(tamer.id)
	_refresh_wild_sprites()
	_refresh_debug_clear()
	_challenge(tamer)


func _clear_creatures() -> void:
	_debug_panel.set_clear_enabled(false)
	var result: Result = await Session.debug_clear_spawns()
	if not result.ok:
		_refresh_debug_clear()
		_show_message(result.error, &"DangerLabel")
		return
	var removed: Dictionary = result.data
	for id: int in removed["creature_ids"]:
		_map.creatures.erase(id)
	for id: int in removed["tamer_ids"]:
		_map.tamers.erase(id)
	_debug_spawn_ids.clear()
	_debug_tamer_ids.clear()
	_refresh_wild_sprites()


func _refresh_debug_clear() -> void:
	_debug_panel.set_clear_enabled(not (_debug_spawn_ids.is_empty() and _debug_tamer_ids.is_empty()))


func _almost_level_up() -> void:
	_debug_panel.set_xp_busy(true)
	var result: Result = await Session.debug_almost_level_up()
	_debug_panel.set_xp_busy(false)
	_debug_panel.hide()
	if result.ok:
		_show_message(ALMOST_LEVEL_UP_TEXT, &"SecondaryLabel")
	else:
		_show_message(result.error, &"DangerLabel")


func _refresh_wild_sprites() -> void:
	_refresh_tamer_sprites()
	for id: int in _wild_sprites.keys():
		if not _map.creatures.has(id) or not _is_near(_map.creatures[id]):
			_wild_sprites[id].queue_free()
			_wild_sprites.erase(id)
	for creature: MapCreature in _map.creatures.values():
		if not _wild_sprites.has(creature.id) and _is_near(creature):
			var species := GameData.get_species(creature.species_id)
			if species != null and CreatureSprite.has_sheets(species.slug):
				_wild_sprites[creature.id] = _add_creature_sprite(species.slug, creature.coord)


func _refresh_tamer_sprites() -> void:
	for id: int in _tamer_sprites.keys():
		if not _map.tamers.has(id) or not _is_near_coord(_map.tamers[id].coord):
			_tamer_sprites[id].queue_free()
			_tamer_sprites.erase(id)
	for tamer: MapTamer in _map.tamers.values():
		if not _tamer_sprites.has(tamer.id) and _is_near_coord(tamer.coord):
			var sprite := TamerSprite.new()
			_place_wanderer(sprite, tamer.coord)
			_tamer_sprites[tamer.id] = sprite


func _is_near(creature: MapCreature) -> bool:
	return _is_near_coord(creature.coord)


func _is_near_coord(coord: Vector2i) -> bool:
	return _showing_whole_map or ExplorationMap.distance(coord, _player_coord) <= _creature_radius()


func _build_creature_noise() -> void:
	add_child(_creature_noise)
	_marker.add_child(_ear)
	_ear.make_current()


func _can_hear_creatures() -> bool:
	return _map != null and is_visible_in_tree() and not _loading and not _showing_whole_map


func _noise_sources() -> Array[Dictionary]:
	var sources: Array[Dictionary] = []
	if _map == null:
		return sources
	for id: int in _wild_sprites:
		var creature: MapCreature = _map.creatures.get(id)
		if creature == null:
			continue
		var tile := _map.tile_at(creature.coord)
		sources.append({
			"id": id,
			"node": _wild_sprites[id],
			"distance": ExplorationMap.distance(creature.coord, _player_coord),
			"biome": tile.biome if tile != null else "",
		})
	return sources


func _creature_radius() -> int:
	return maxi(CREATURE_RADIUS, ceili(CREATURE_RADIUS * float(HexMapView.DEFAULT_ZOOM) / _map_view.zoom_level))


func _add_creature_sprite(slug: String, coord: Vector2i) -> CreatureSprite:
	var creature := CreatureSprite.new(slug)
	_place_wanderer(creature, coord)
	return creature


func _place_wanderer(sprite: WanderingSprite, coord: Vector2i) -> void:
	_map_view.add_child(sprite)
	sprite.depth_view = _map_view
	sprite.wander_in(coord, _map_view.surface_center(coord), _map)
	sprite.scale = _marker.scale


func _fit_view() -> void:
	if _map == null:
		return
	if _showing_whole_map:
		_map_view.show_whole_map(Rect2(Vector2.ZERO, size))
		_marker.position = _player_art_point()
	else:
		_map_view.show_pixel_art()
		_move_map(_player_centered_position())
	# Filhos do mapa, eles encolheriam junto com o mapa inteiro.
	_marker.scale = _map_view.art_scale() / _map_view.pixel_scale()
	for creature: CreatureSprite in _wild_sprites.values():
		creature.scale = _marker.scale
	for tamer: TamerSprite in _tamer_sprites.values():
		tamer.scale = _marker.scale
	for npc: NpcSprite in _npc_sprites + _followers:
		npc.scale = _marker.scale
	_sync_view_layers()


func _sync_view_layers() -> void:
	_building_names.set_view(_map_view.position, _map_view.pixel_scale())
	_day_light.set_view(_map_view.position, _map_view.pixel_scale().x)
	_weather.set_view(_map_view.position, _map_view.pixel_scale().x)
	_weather.set_player(_player_art_point())
	_fog.set_view(_map_view.position, _map_view.pixel_scale().x)
	_art.sync(_map_view.position, _map_view.pixel_scale().x, float(get_window().size.y) / get_window().get_visible_rect().size.y)
	_refresh_lights()


## A luz do Domador e, depois, as das peças que tocam a tela, das mais perto dele para
## as mais longe, até o limite do filtro (day-night/03); os enxames de vagalumes do
## mesmo jeito, numa lista à parte (fireflies/01).
func _refresh_lights() -> void:
	if _map == null:
		return
	var art_scale := _map_view.pixel_scale().x
	var view := Rect2(-_map_view.position / art_scale, _map_area.size / art_scale)
	var player := _player_art_point()
	var near: Array[MapLight] = []
	for light: MapLight in _prop_lights:
		if _is_visible_hex(light.coord) and view.grow(light.radius).has_point(light.position):
			near.append(light)
	near.sort_custom(func(a: MapLight, b: MapLight) -> bool: return a.position.distance_squared_to(player) < b.position.distance_squared_to(player))
	var radius := TAMER_LIGHT_RADIUS + _lantern_hexes() * HexMapView.STEP_X
	var lights: Array[MapLight] = [MapLight.make(player - Vector2(0.0, TAMER_LIGHT_LIFT), radius, TAMER_LIGHT_COLOR)]
	lights.append_array(near.slice(0, DayLightLayer.MAX_LIGHTS - 1))
	_day_light.set_lights(lights)
	var swarms: Array[Vector2] = []
	var swarm_view := view.grow(DayLightLayer.SWARM_REACH)
	for index: int in _swarms.size():
		var swarm := _swarms[index]
		if _is_visible_hex(_swarm_coords[index]) and swarm_view.has_point(swarm):
			swarms.append(swarm)
	swarms.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(player) < b.distance_squared_to(player))
	_day_light.set_swarms(PackedVector2Array(swarms.slice(0, DayLightLayer.MAX_SWARMS)))
	var glows: Array[Vector2] = []
	var glow_view := view.grow(DayLightLayer.LAVA_REACH)
	for index: int in _lava_glows.size():
		var glow := _lava_glows[index]
		if _is_visible_hex(_lava_glow_coords[index]) and glow_view.has_point(glow):
			glows.append(glow)
	glows.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(player) < b.distance_squared_to(player))
	_day_light.set_lava_glows(PackedVector2Array(glows.slice(0, DayLightLayer.MAX_LAVA_GLOWS)))


## Parte do centro já arredondado: em uma tela de tamanho ímpar, ele cai no meio de
## um pixel, e arredondar depois da conta deixaria o Domador fora do hexágono.
func _screen_center() -> Vector2:
	return Vector2(size.x / 2.0, size.y * _center_ratio)


func _player_centered_position() -> Vector2:
	var focus := _camera_focus if _camera_focus.is_finite() else _player_art_point()
	return _map_view.snapped_to_pixels(_screen_center()) - focus * _map_view.pixel_scale()


## Sempre em pixels reais inteiros, para a pixel art não borrar no caminho. O Domador
## é filho do mapa: a posição dele desconta o mapa, e ele fica parado na tela.
func _move_map(value: Vector2) -> void:
	_map_view.position = _map_view.snapped_to_pixels(value)
	if _camera_focus.is_finite():
		_marker.position = _player_art_point()
	else:
		_marker.position = (_map_view.snapped_to_pixels(_screen_center()) - _map_view.position) / _map_view.pixel_scale()
	_sync_view_layers()


func _show_message(text: String, variation: StringName, sticky := false) -> void:
	_message.show_text(text, variation, sticky)


# A história (story/02 e 03).

func _build_story() -> void:
	_story_fade.color = Color(UiPalette.BACKGROUND_DEEP, 0.0)
	_story_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_area.add_child(_story_fade)
	var column := _greeting.get_parent()
	column.add_child(_story_choices)
	column.move_child(_story_choices, _greeting.get_index())
	_story.setup(self, _greeting, _story_choices, _story_fade)
	_conversation = QuestConversation.new(_greeting, _story_choices)
	_conversation.declined.connect(Session.decline_quest)
	add_child(_story)


## Ao entrar: a cena de teste do editor, ou a de área do hexágono de chegada, ou a `auto`.
func _start_story() -> void:
	if _map == null or _map.island_id <= 0:
		return
	if _story_test and Story.is_testing():
		if _playable(Story.test_scene()):
			await _story.play(Story.test_scene())
		Story.end_test()
		_story_test = false
		return
	var scene := Story.scene_for_tile(_map.island_id, _player_coord)
	if scene != null:
		_play_scene(scene)
	else:
		_play_auto()


func _play_scene(scene: StoryScene, touched: NpcSprite = null) -> void:
	if _story_busy() or scene == null or not _playable(scene):
		return
	await _story.play(scene, touched)
	_play_auto()


func _play_auto() -> void:
	if _map == null or _story_busy():
		return
	var scene := Story.scene_for_auto(_map.island_id)
	if scene != null:
		Story.note_auto_played(scene)
		_play_scene(scene)
	elif Home.is_home(_map.island_id) and Session.player != null and not Session.player.has_name():
		_open_creation()


## Os passos da introdução só tocam na ilha casa; fora dela, a cena não toca.
func _playable(scene: StoryScene) -> bool:
	var errors := StoryValidator.home_errors(scene, Session.home_island_id)
	for error: String in errors:
		push_warning(error)
	return errors.is_empty()


func _reveal_home_field() -> void:
	if Home.is_home(_map.island_id):
		Session.queue_island_discoveries(_map.island_id, _discovery.reveal_around(_map, _map.start, HOME_KNOWN_RADIUS))


func _story_busy() -> bool:
	return _story.playing or _creating


# O trecho 3 do tour do Hub (hub-tour/06), na primeira ilha do Arquipélago.

## Espera a cena da chegada e relê as ofertas, para o `no_offer` não decidir com a lista velha.
## O Marco do trecho 2 pode ainda estar indo para o servidor quando Liora abre.
func _start_liora_tour() -> void:
	if _map == null or _map.island_id <= 0:
		return
	var island_id := _map.island_id
	while is_inside_tree() and Tour.is_busy():
		await get_tree().process_frame
	if not is_inside_tree() or not Tour.liora_due():
		return
	var islands: Result = await Session.load_archipelago()
	if not is_inside_tree() or not islands.ok or _first_island(islands.data) != island_id:
		return
	await Session.load_quests()
	while is_inside_tree() and (Tour.is_busy() or tutorial_busy()):
		await get_tree().process_frame
	if is_inside_tree() and _map != null and _map.island_id == island_id and Tour.liora_due():
		Tour.start_liora(self)


static func _first_island(islands: Array[ArchipelagoIsland]) -> int:
	var first: ArchipelagoIsland = null
	for island: ArchipelagoIsland in islands:
		if island.state != ArchipelagoIsland.HIDDEN and (first == null or island.order < first.order):
			first = island
	return first.id if first != null else 0


func tutorial_busy() -> bool:
	return _loading or _in_talk() or _story_busy()


## Decidido uma vez por entrada: depois do aceite, o NPC já não tem "!", e o passo 18 ainda toca.
func tutorial_skip(condition: String) -> bool:
	if condition != "no_offer":
		return false
	if not _tour_offer_checked:
		_tour_offer_checked = true
		_tour_has_offer = _tour_offer_npc() != null
	return not _tour_has_offer


func tutorial_target_rect(target: String) -> Rect2:
	if target != "npc:offer":
		return Rect2()
	var npc := _tour_npc if is_instance_valid(_tour_npc) else _tour_offer_npc()
	if npc == null:
		return Rect2()
	var art := npc.art_rect()
	var to_screen := _map_area.get_global_transform()
	var scale_now := _map_view.pixel_scale()
	var top_left := to_screen * (_map_view.position + art.position * scale_now)
	var bottom_right := to_screen * (_map_view.position + art.end * scale_now)
	return Rect2(top_left, bottom_right - top_left).intersection(_map_area.get_global_rect())


func tutorial_focus(target: String) -> void:
	var npc := _tour_offer_npc() if target == "npc:offer" else null
	if npc == null:
		return
	_tour_npc = npc
	npc.hold(true, _player_art_point())
	await story_camera_to(npc.coord, TOUR_CAMERA_SECONDS)


func tutorial_unfocus() -> void:
	if is_instance_valid(_tour_npc) and not _followers.has(_tour_npc) and not _in_talk():
		_tour_npc.hold(false)
	_tour_npc = null
	if is_inside_tree():
		story_camera_back(TOUR_CAMERA_SECONDS)


## O NPC com "!" mais perto do Domador, sem cena própria da história.
func _tour_offer_npc() -> NpcSprite:
	var best: NpcSprite = null
	var player := _player_art_point()
	for sprite: NpcSprite in _npc_sprites:
		if not _can_talk_to(sprite) or not Session.has_quest_offer(sprite.npc.npc_id):
			continue
		if Story.scene_for_npc(_map.island_id, sprite.npc.npc_id) != null:
			continue
		if best == null or sprite.position.distance_squared_to(player) < best.position.distance_squared_to(player):
			best = sprite
	return best


func _has_team() -> bool:
	return Session.player != null and Session.player.has_starter()


## Sem equipe (liora-intro/03): sem o líder, o Enfrentar e o Menu; voltam quando o inicial chega.
func _refresh_team_controls() -> void:
	var team := _has_team()
	_party.visible = team
	var creatures: Array[CreatureInstance] = []
	if Session.player != null:
		creatures = Session.player.party
	_party.set_team(creatures)
	_back_button.visible = (team or not _at_home()) and not _story_busy()
	_refresh_bottom_bar()


## A caixa de fala fica no lugar dos controles de baixo; numa cena, tudo some (explore-hud/02).
func _refresh_bottom_bar() -> void:
	_bottom_bar.visible = not _greeting.visible and not _story_busy()


func _open_team() -> void:
	if not _controls_enabled or _loading or _in_talk() or _story_busy():
		return
	Router.push(&"team")


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if _joystick_mode and WalkJoystick.is_action_key(key) and WalkJoystick.is_popped(_action_button):
		get_viewport().set_input_as_handled()
		_act()
		return
	if (key.physical_keycode == KEY_F or WalkJoystick.is_action_key(key)) and _challenge_card.is_shown():
		get_viewport().set_input_as_handled()
		_fight_wild()
		return
	if key.keycode == KEY_F7 and _perf != null:
		get_viewport().set_input_as_handled()
		_toggle_perf()
		return
	if key.keycode != KEY_F4 or not OS.is_debug_build():
		return
	get_viewport().set_input_as_handled()
	if _map == null or _story_busy() or _in_talk() or _overlay_open() or _challenger != null:
		return
	_toggle_debug_menu()


func _refresh_effects() -> void:
	if Session.player != null:
		_effects_row.set_effects(Session.player.tamer_effects)


# O quadro de missões (explore-hud/03).


func _build_quests() -> void:
	var column := _top_row.get_parent()
	_quest_card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_quest_card.visible = false
	column.add_child(_quest_card)
	column.move_child(_quest_card, _top_row.get_index() + 1)
	_quest_card.pressed.connect(_open_quest_list)
	_effects_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(_effects_row)
	column.move_child(_effects_row, _quest_card.get_index() + 1)
	_refresh_effects()
	Session.player_changed.connect(_refresh_effects)
	_quest_timer.wait_time = QUEST_POLL_SECONDS
	_quest_timer.timeout.connect(_poll_quests)
	add_child(_quest_timer)
	Session.quests_changed.connect(_refresh_quests)
	Session.quest_ready.connect(_on_quest_ready)
	_refresh_quests()


## O mapa grande ou o portão abertos travam o mapa.
func _overlay_open() -> bool:
	return _island_map.visible or _gate.visible


func _current_island() -> int:
	return _map.island_id if _map != null else _island_id


func _refresh_quests() -> void:
	_show_quest_card()
	if _map != null and not _ground_items.is_empty():
		_check_ground_item(_player_coord)
	for sprite: NpcSprite in _npc_sprites:
		sprite.show_quest_offer(Session.has_quest_offer(sprite.npc.npc_id))


## A primeira missão, as da ilha aberta primeiro, no cartão da Home (explore-ui/02).
func _show_quest_card() -> void:
	var quests := ActiveQuest.ordered(Session.quests, _current_island())
	var wanted := _map != null and not quests.is_empty() and not _story_busy()
	if not wanted:
		_quest_card.visible = false
		_shown_quest = Vector3i(-1, -1, -1)
		return
	var quest := quests[0]
	_quest_card.set_quest(quest)
	var key := Vector3i(quest.id, quest.progress, int(quest.done))
	var arriving := not _quest_card.visible
	_quest_card.visible = true
	if arriving:
		_slide_in(_quest_card)
	elif key.x == _shown_quest.x and key != _shown_quest:
		_quest_card.bump()
	_shown_quest = key


## O cartão entra deslizando 12 px da esquerda e aparecendo (explore-ui/02 RF-07).
func _slide_in(card: Control) -> void:
	if _quest_slide != null:
		_quest_slide.kill()
	card.modulate.a = 0.0
	_quest_slide = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_quest_slide.tween_property(card, "modulate:a", 1.0, QUEST_SLIDE_SECONDS)
	_quest_slide.tween_method(func(offset: float) -> void: card.position.x = offset, -QUEST_SLIDE, 0.0, QUEST_SLIDE_SECONDS)


func _open_quest_list() -> void:
	if _map == null or _story_busy() or _challenger != null or _island_map.visible:
		return
	if _walking:
		_stop_walk = true
		_next_point = null
	_debug_panel.hide()
	Router.push(&"quests", {"island_id": _current_island()})


## Só relê com uma missão "Fique" ou "Explore" da ilha aberta por cumprir.
func _poll_quests() -> void:
	if not is_visible_in_tree() or _map == null or _map.island_id <= 0:
		return
	for quest in Session.quests:
		if quest.island_id == _map.island_id and not quest.done and LIVE_QUEST_TYPES.has(quest.type):
			Session.load_quests()
			return


func _on_quest_ready(quest: ActiveQuest) -> void:
	_ready_quests.append(quest)
	_show_ready_quests()


func _show_ready_quests() -> void:
	if not is_visible_in_tree() or _ready_quests.is_empty() or _story_busy():
		return
	var quest: ActiveQuest = _ready_quests.pop_back()
	_ready_quests.clear()
	_show_message(QUEST_READY_TEXT % [quest.title, quest.npc_name], &"SecondaryLabel")


func _style_hud() -> void:
	var back_icon := load(MENU_ICON if _at_home() else BACK_ICON) as Texture2D
	HubActionButton.dress(_back_button, back_icon, BACK_SIDE, Vector2.ONE * BACK_ICON_SIDE, UiPalette.HUD_ICE)
	HubActionButton.dress(_bag_button, BAG_ICON, BAG_SIDE, Vector2.ONE * BAG_ICON_SIDE)


## Na casa sem nome e sem cena para dar o nome, a criação abre sozinha.
func _open_creation() -> void:
	_creating = true
	story_began()
	await story_create_tamer()
	_creating = false
	story_ended()
	_play_auto()


## Toca a cena sem gravar nada, com os Marcos que ela exige (story/02, RF-15).
func _debug_play_scene(scene: StoryScene) -> void:
	_debug_panel.hide()
	if _story_busy() or _walking:
		return
	Story.begin_test(scene, scene.requires)
	await _story.play(scene)
	Story.end_test()


func story_began() -> void:
	if _zoom_tween != null:
		_stop_zoom_tween()
		_finish_zoom(_zoom_target)
	_npc_target = null
	_prop_target = -1
	_debug_panel.hide()
	_message.hide_now()
	_back_button.hide()
	_bottom_bar.hide()
	_challenge_card.hide_now()
	_challenge_bubble.hide_now()
	_biome_banner.hide_now()
	_quest_card.hide()
	_shown_quest = Vector3i(-1, -1, -1)
	_minimap.hide()
	# A câmera da cena mostra o mapa inteiro; a névoa volta, como estava, quando ela termina.
	_fog.visible = false


func story_ended() -> void:
	_refresh_team_controls()
	_refresh_quests()
	_minimap.show()
	_fog.visible = not _showing_whole_map
	_fit_view.call_deferred()


func story_island_npc(npc_id: int, touched: NpcSprite) -> NpcSprite:
	if touched != null and touched.npc.npc_id == npc_id:
		return touched
	for sprite: NpcSprite in _followers + _npc_sprites:
		if sprite.npc.npc_id == npc_id:
			return sprite
	return null


func story_add_actor(npc_id: int, coord: Variant) -> NpcSprite:
	if not coord is Vector2i or not NpcSprite.can_draw(npc_id) or not _map.has(coord):
		return null
	var npc := MapNpc.new()
	npc.npc_id = npc_id
	npc.coord = coord
	npc.still = true
	var sprite := NpcSprite.make(npc)
	sprite.place_on(_map_view, _map)
	sprite.scale = _marker.scale
	return sprite


## Ao fim da cena: quem segue fica; o NPC da ilha volta a passear; o resto sai do mapa.
func story_release(sprite: NpcSprite, _created: bool) -> void:
	if _followers.has(sprite):
		return
	if _npc_sprites.has(sprite):
		sprite.resume()
	else:
		sprite.queue_free()


func story_set_follow(sprite: NpcSprite, on: bool) -> void:
	if on and not _followers.has(sprite):
		_followers.append(sprite)
		sprite.scripted = true
		sprite.walk_speed = WalkRoute.WALK_SPEED
	elif not on and _followers.has(sprite):
		_followers.erase(sprite)
		sprite.walk_speed = NpcSprite.STORY_SPEED


## Cada seguidor anda até onde o da frente estava: o primeiro, até o hexágono que o
## Domador acabou de deixar.
func _lead_followers(left: Vector2i) -> void:
	_trail.push_front(left)
	_trail.resize(mini(_trail.size(), maxi(_followers.size(), 1)))
	for index: int in _followers.size():
		if index < _trail.size():
			_followers[index].walk_to(_trail[index])


func story_walk_tamer(coord: Vector2i) -> void:
	while _walking:
		_stop_walk = true
		await get_tree().process_frame
	var goals: Dictionary[Vector2i, bool] = {coord: true}
	var hexes: Array[Vector2i] = [_player_coord]
	if coord != _player_coord:
		var path := _map.path_to_any(_player_coord, goals, _player_point)
		if path.is_empty():
			push_warning("Cena: o Domador não acha caminho até (%d, %d)." % [coord.x, coord.y])
			return
		hexes.append_array(path)
	var finish := HexMapView.flat_center(coord)
	if finish.distance_to(_player_point) < 1.0:
		return
	var route := WalkRoute.points(_map, _player_point, hexes, finish)
	if route.size() < 2:
		return
	await _walk(route)


func story_tamer_point() -> Vector2:
	return _player_art_point()


func story_hex_point(coord: Vector2i) -> Vector2:
	return HexMapView.flat_center(coord) - Vector2(0.0, _rise_at(coord))


func story_face_tamer(point: Vector2) -> void:
	if point != _player_art_point():
		_marker.face_toward(point - _player_art_point())


## `zoom` 0 mantém o zoom para onde a câmera vai, que sempre é um degrau inteiro (story/07).
func story_camera_to(coord: Vector2i, seconds: float, zoom: int = 0) -> void:
	var target_zoom := float(zoom) if zoom > 0 else (_camera_target_zoom if _camera_tween != null else float(_map_view.zoom_level))
	_slide_camera(story_hex_point(coord), target_zoom, seconds, false)
	await camera_settled


## Volta ao Domador e ao zoom do jogador.
func story_camera_back(seconds: float) -> void:
	var zoom := float(ViewSettings.explore_zoom())
	if _camera_tween == null and not _camera_focus.is_finite() and is_equal_approx(_camera_zoom(), zoom):
		return
	_slide_camera(_player_art_point(), zoom, seconds, true)
	await camera_settled


func story_camera_idle() -> void:
	if _camera_tween != null:
		await camera_settled


func _camera_zoom() -> float:
	return _map_view.story_zoom if _map_view.story_zoom > 0.0 else float(_map_view.zoom_level)


## Um movimento novo para o anterior e parte de onde a câmera está, sem saltar.
func _slide_camera(target: Vector2, zoom: float, seconds: float, back: bool) -> void:
	if _camera_tween != null:
		_camera_tween.kill()
	_camera_target_zoom = zoom
	var start := _camera_focus if _camera_focus.is_finite() else _player_art_point()
	_camera_focus = start
	_camera_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_method(_camera_frame.bind(start, target, _camera_zoom(), zoom), 0.0, 1.0, maxf(seconds, 0.01))
	_camera_tween.finished.connect(_camera_arrived.bind(zoom, back))


## O foco e a escala saem do mesmo valor, para o mapa não escorregar enquanto aproxima.
func _camera_frame(weight: float, start: Vector2, target: Vector2, from_zoom: float, to_zoom: float) -> void:
	_camera_focus = start.lerp(target, weight)
	if is_equal_approx(from_zoom, to_zoom):
		_move_map(_player_centered_position())
		return
	_map_view.story_zoom = lerpf(from_zoom, to_zoom, weight)
	_fit_view()


func _camera_arrived(zoom: float, back: bool) -> void:
	_camera_tween = null
	var level := roundi(zoom)
	if _map_view.story_zoom > 0.0 or level != _map_view.zoom_level:
		_map_view.zoom_level = level
		_map_view.story_zoom = 0.0
		_refresh_wild_sprites()
		_fit_view()
	if back:
		_camera_focus = Vector2.INF
		_move_map(_player_centered_position())
	camera_settled.emit()


## O passo `create_tamer`: a criação por cima do mapa, com o Domador maior e acima do painel.
func story_create_tamer() -> void:
	var panel := TamerCreatorPanel.new()
	panel.appearance_changed.connect(_marker.set_appearance)
	add_child(panel)
	var zoom := _map_view.zoom_level
	_map_view.zoom_level = HexMapView.MAX_ZOOM
	_center_ratio = CREATOR_CENTER
	_fit_view()
	await panel.done
	panel.queue_free()
	_map_view.zoom_level = zoom
	_center_ratio = 0.5
	if Session.player != null:
		_marker.set_appearance(Session.player.appearance)
	_refresh_wild_sprites()
	_fit_view()


## O passo `choose_starter`: a escolha do inicial, sem Voltar; quem já tem inicial pula.
func story_choose_starter() -> void:
	if _has_team():
		return
	await story_open_screen(&"starter_select", {"story": true})
	_refresh_team_controls()


func story_open_screen(screen: StringName, params: Dictionary = {}) -> void:
	Router.push(screen, params)
	await get_tree().process_frame
	while not is_visible_in_tree():
		await visibility_changed
