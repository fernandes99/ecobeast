extends Control

## O Hub, a primeira tela do jogo (.specs/hub-start/): a vitrine do Ecobeast em destaque
## (31-home-showcase.md), com o topo e os atalhos do lado, o Explorar e a Batalha e a barra
## de baixo. A ilha do Domador (04-game-look.md e 05-island-walk.md) só aparece na chegada
## de um jogador novo (06-starter-island.md).

const HUD_ICON_PATH := "res://assets/ui/hud_icons/%s.png"
const SHOP := &"shop"
const BAG := &"bag"
## Os ladrilhos de baixo, da esquerda para a direita; o id é a tela do Router, aberta por
## cima do Hub, com o Voltar (31-home-showcase.md, RF-09).
const REFUGE := &"heal_station"
const TILES: Array[Dictionary] = [
	{"id": SHOP, "title": "Loja", "icon": "tab_shop_pixel"},
	{"id": REFUGE, "title": "Refúgio", "icon": "tab_refuge_pixel"},
	{"id": &"team", "title": "Ecobeasts", "icon": "tab_team_pixel"},
	{"id": BAG, "title": "Mochila", "icon": "tab_bag_pixel"},
]
const PANEL_HEIGHT := 124
const PANEL_SIDE := 24
const PANEL_BOTTOM := 28
const BAR_HEIGHT := PANEL_HEIGHT + PANEL_BOTTOM

## O topo (32-top-resources.md): a faixa da energia, do dinheiro e da engrenagem, com o
## ícone da energia saindo 16 px pela esquerda, e o perfil embaixo dela.
const TOP_BAR_SIDE := 34
const TOP_BAR_RIGHT := 22
const TOP_BAR_TOP := 22
const PROFILE_LEFT := 10
const PROFILE_RIGHT := 18
## O cartão da missão e os efeitos do Domador, embaixo do perfil (RF-06).
const LEFT_COLUMN_X := 24.0
const LEFT_COLUMN_GAP := 28.0
const GEAR_ICON := 32.0

## O Explorar à direita, logo acima da barra de baixo, e a Batalha à esquerda, na mesma
## altura, com a pílula da Glória (31-home-showcase.md, RF-05 e RF-06).
const PARTY_GAP := 32.0
const EXPLORE_RIGHT := 24.0
const EXPLORE_GAP := 18.0
const BATTLE_CENTER_X := 92.0
const GLORY := Vector2(92.0, 28.0)
const GLORY_RADIUS := 14
const GLORY_BORDER := 2
const GLORY_FONT := 18
const GLORY_OVERLAP := 14.0

## O canto direito: a engrenagem no fim da faixa e, abaixo do perfil, o
## pergaminho de Missões com o "!".
const PRESSED_DARKEN := 0.25
const SHORTCUT_SIZE := 72.0
const SHORTCUT_GAP := 5.0
const ALERT_SIZE := 26.0

const BOUNCE_SCALE := 1.04
const BOUNCE_SECONDS := 0.18
const BOUNCE_EVERY := 3.0
const ARRIVAL_FADE_SECONDS := 0.4
## Deslizar o dedo para o lado no palco troca o Ecobeast em destaque.
const SWIPE_MIN := 60.0
const DEBUG_MARGIN := 24.0
const DEBUG_TOP := 160.0

var _featured_uid := ""
var _explore_button := HubExploreButton.new()
var _battle_button := HubActionButton.make("Batalha", HUD_ICON_PATH % "swords_pixel")
var _glory := Panel.new()
var _glory_value := Label.new()
var _bounce: Tween = null
var _tamer := TamerSprite.new()
var _profile := HubProfile.new()
var _money := HubMoneyPill.new()
var _packs := PearlPacksPanel.new()
var _effects := TamerEffectsRow.new()
var _energy := HubEnergy.new()
var _energy_panel := EnergyPanel.new()
var _quest_card := HubQuestCard.new()
var _first_steps_card := HubFirstStepsCard.new()
var _left_column := VBoxContainer.new()
var _refuge_tile: HubTile = null
var _shop_tile: HubTile = null
var _showcase := HubShowcase.new()
var _controls := ShowcaseControls.new()
var _swipe_from := Vector2.ZERO
var _swiping := false
var _quest_alert := HudIcon.make(HudIcon.Kind.ALERT, ALERT_SIZE)
## A chegada (06-starter-island.md), enquanto falta ao Domador o nome, o inicial ou o tutorial.
var _arrival: HubArrival = null
var _debug_panel: HubDebugPanel = null

@onready var _home_page: Control = %HomePage
@onready var _home_safe: SafeArea = %SafeArea
@onready var _sky: TextureRect = %Sky
@onready var _back_clouds: HubClouds = %BackClouds
@onready var _front_clouds: HubClouds = %FrontClouds
@onready var _top_bar: PanelContainer = %TopBar
@onready var _resource_row: HBoxContainer = %ResourceRow
@onready var _top_column: VBoxContainer = %TopColumn
@onready var _settings_button: Button = %SettingsButton
@onready var _stage: Control = %Stage
@onready var _island: HubIsland = %Island
@onready var _creature_tap: TapPanel = %CreatureTap
@onready var _tab_bar: Control = %TabBar
@onready var _tabs: HBoxContainer = %Tabs
@onready var _home_padding: MarginContainer = $Pages/HomePage/SafeArea/Padding
@onready var _top_space: Control = %TopSpace
@onready var _shortcuts: VBoxContainer = %Shortcuts


func _ready() -> void:
	_home_safe.bottom_override = 0
	_settings_button.pressed.connect(Router.push.bind(&"settings"))
	_build_showcase()
	_build_top_bar()
	_build_shortcuts()
	_build_stage()
	_build_explore()
	_build_tab_bar()
	get_viewport().size_changed.connect(_place_tab_bar)
	_place_tab_bar()
	WorldClock.phase_changed.connect(_paint_sky.unbind(1))
	WorldClock.synced.connect(_paint_sky)
	_paint_sky()
	Session.player_changed.connect(_refresh)
	_refresh()
	Session.quests_changed.connect(_paint_quest_dot)
	Session.first_steps_changed.connect(_paint_quest_dot)
	_paint_quest_dot()
	Session.load_quests()
	var player := Session.player
	if player != null and (not (player.has_name() and player.has_starter()) or TutorialFlow.pending()):
		_begin_arrival()
	else:
		_show_island(false)
		_start_tour.call_deferred()


## O trecho 1 do tour, logo depois da luta do tutorial; os outros trechos são da fase 06.
func _start_tour() -> void:
	var first: StringName = TourScript.MARKS[0]
	if Tour.pending() == first and not Tour.is_running():
		Tour.start(first)


func _practice_tour() -> void:
	if not Tour.is_running():
		Tour.start(TourScript.MARKS[0], true)


## Os alvos do tour (hub-tour/05); `Rect2()` com o alvo fora da tela.
func tutorial_target_rect(target: String) -> Rect2:
	var shown: Array[Control] = []
	match target:
		"tile:shop":
			shown = [_shop_tile]
		"button:battle":
			shown = [_battle_button, _glory]
		"button:explore":
			shown = [_explore_button]
		"card:first_steps":
			shown = [_first_steps_card]
	var rect := Rect2()
	for control: Control in shown:
		if control != null and control.is_visible_in_tree():
			rect = control.get_global_rect() if not rect.has_area() else rect.merge(control.get_global_rect())
	return rect


func handle_back() -> bool:
	if _arrival != null:
		return _arrival.handle_back()
	if _energy_panel.handle_back():
		return true
	if _packs.visible:
		_packs.close()
		return true
	if _debug_panel != null and _debug_panel.visible:
		_debug_panel.hide()
		return true
	return false


# --- A barra de abas ---


func _build_tab_bar() -> void:
	for tile: Dictionary in TILES:
		var button := HubTile.make(tile["title"], load(HUD_ICON_PATH % tile["icon"]) as Texture2D)
		button.pressed.connect(Router.push.bind(tile["id"]))
		_tabs.add_child(button)
		if tile["id"] == REFUGE:
			_refuge_tile = button
		elif tile["id"] == SHOP:
			_shop_tile = button


## As abas ficam acima da área segura de baixo; o Explorar e a Batalha ficam
## à direita, acima das abas, com o meio na linha de baixo da equipe. A página desce até o
## pé, e a equipe termina acima das abas.
func _place_tab_bar() -> void:
	var bottom := SafeArea.screen_insets(get_viewport())[3]
	_tab_bar.offset_top = -(BAR_HEIGHT + bottom)
	_tabs.set_anchors_preset(PRESET_FULL_RECT)
	_tabs.offset_left = PANEL_SIDE
	_tabs.offset_right = -PANEL_SIDE
	_tabs.offset_top = 0
	_tabs.offset_bottom = -(PANEL_BOTTOM + bottom)
	var explore := HubExploreButton.SIZE
	_explore_button.set_anchors_preset(PRESET_TOP_RIGHT)
	_explore_button.offset_right = -EXPLORE_RIGHT
	_explore_button.offset_left = -EXPLORE_RIGHT - explore.x
	_explore_button.offset_bottom = -EXPLORE_GAP
	_explore_button.offset_top = -EXPLORE_GAP - explore.y
	var middle := -EXPLORE_GAP - explore.y / 2.0
	_battle_button.set_anchors_preset(PRESET_TOP_LEFT)
	_battle_button.offset_left = BATTLE_CENTER_X - HubActionButton.DISC / 2.0
	_battle_button.offset_right = BATTLE_CENTER_X + HubActionButton.DISC / 2.0
	_battle_button.offset_top = middle - HubActionButton.DISC / 2.0
	_battle_button.offset_bottom = middle + HubActionButton.DISC / 2.0
	var party_bottom := 0.0 if _arrival != null else BAR_HEIGHT + bottom + PARTY_GAP
	_home_padding.add_theme_constant_override(&"margin_bottom", int(party_bottom))


# --- A Home ---


func _build_top_bar() -> void:
	get_viewport().size_changed.connect(_paint_top_bar)
	_paint_top_bar()
	_top_bar.resized.connect(_fit_top_space)
	_fit_top_space.call_deferred()
	_energy.size_flags_vertical = SIZE_SHRINK_CENTER
	_energy.pressed.connect(_open_energy)
	_resource_row.add_child(_energy)
	_resource_row.move_child(_energy, 0)
	var spacer := Control.new()
	spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	spacer.mouse_filter = MOUSE_FILTER_IGNORE
	_resource_row.add_child(spacer)
	_resource_row.move_child(spacer, 1)
	_money.size_flags_vertical = SIZE_SHRINK_CENTER
	_money.coins_pressed.connect(Router.push.bind(SHOP))
	_money.pearls_pressed.connect(Router.push.bind(SHOP, {"filter": &"pearls"}))
	_money.plus_pressed.connect(_open_packs)
	_resource_row.add_child(_money)
	_resource_row.move_child(_money, 2)
	var profile_box := MarginContainer.new()
	profile_box.mouse_filter = MOUSE_FILTER_IGNORE
	profile_box.add_theme_constant_override(&"margin_left", PROFILE_LEFT)
	profile_box.add_theme_constant_override(&"margin_right", PROFILE_RIGHT)
	_profile.pressed.connect(Router.push.bind(&"profile"))
	profile_box.add_child(_profile)
	_top_column.add_child(profile_box)
	_gear_button()
	_left_column.mouse_filter = MOUSE_FILTER_IGNORE
	_left_column.add_theme_constant_override(&"separation", 8)
	_quest_card.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_quest_card.pressed.connect(_open_quests)
	_quest_card.hide()
	_left_column.add_child(_quest_card)
	_first_steps_card.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_first_steps_card.pressed.connect(_open_first_steps)
	_first_steps_card.hide()
	_left_column.add_child(_first_steps_card)
	_left_column.add_child(_effects)
	_home_page.add_child(_left_column)
	_home_page.move_child(_left_column, _top_bar.get_index() + 1)
	_top_bar.resized.connect(_place_left_column)
	_place_left_column.call_deferred()


## Um ícone pintado da folha do dono (12-hud-icons.md): não é pixel art, e fica reduzido.
static func _hud_icon(slug: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(HUD_ICON_PATH % slug) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	return icon


## O botão é só o ícone, sem fundo; apertado, ele escurece um pouco.
static func _icon_button(button: Button, slug: String, tint := Color.WHITE) -> void:
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var icon := _hud_icon(slug)
	icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	icon.modulate = tint
	button.add_child(icon)
	button.button_down.connect(func() -> void: icon.modulate = tint.darkened(PRESSED_DARKEN))
	button.button_up.connect(func() -> void: icon.modulate = tint)


## A engrenagem azul do Figma, de 32 px no meio do botão de 48.
func _gear_button() -> void:
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		_settings_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var icon := TextureRect.new()
	icon.texture = load(HUD_ICON_PATH.replace(".png", ".svg") % "gear_blue") as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.set_anchors_and_offsets_preset(PRESET_CENTER)
	icon.offset_left = -GEAR_ICON / 2.0
	icon.offset_top = -GEAR_ICON / 2.0
	icon.offset_right = GEAR_ICON / 2.0
	icon.offset_bottom = GEAR_ICON / 2.0
	_settings_button.add_child(icon)
	_settings_button.button_down.connect(func() -> void: icon.modulate = Color.WHITE.darkened(PRESSED_DARKEN))
	_settings_button.button_up.connect(func() -> void: icon.modulate = Color.WHITE)


## O topo sem fundo, com as folgas somadas à área segura do aparelho.
func _paint_top_bar() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var bar := StyleBoxEmpty.new()
	bar.content_margin_left = insets[0] + TOP_BAR_SIDE
	bar.content_margin_top = insets[1] + TOP_BAR_TOP
	bar.content_margin_right = insets[2] + TOP_BAR_RIGHT
	_top_bar.add_theme_stylebox_override(&"panel", bar)
	_place_left_column()


## O cartão da missão e os efeitos descem junto com o fim do perfil.
func _place_left_column() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var top := _top_bar.get_global_rect().end.y - _home_page.get_global_rect().position.y
	_left_column.position = Vector2(insets[0] + LEFT_COLUMN_X, top + LEFT_COLUMN_GAP)
	_left_column.size = _left_column.get_combined_minimum_size()


## A vitrine fica por cima da ilha e embaixo da interface da Home.
func _build_showcase() -> void:
	_home_page.add_child(_showcase)
	_home_page.move_child(_showcase, _home_safe.get_index())
	_showcase.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_showcase.resized.connect(_place_tap)
	_showcase.art_changed.connect(_place_tap)


## A ilha só aparece na chegada; no resto do tempo, a vitrine toma o lugar dela.
func _show_island(on: bool) -> void:
	for control: Control in [_sky, _back_clouds, _island, _front_clouds]:
		control.visible = on
	_island.process_mode = PROCESS_MODE_INHERIT if on else PROCESS_MODE_DISABLED
	_showcase.visible = not on
	_place_tap()


## A coluna da Home começa embaixo da faixa.
func _fit_top_space() -> void:
	var column_top := _home_safe.get_theme_constant(&"margin_top") + _home_padding.get_theme_constant(&"margin_top")
	_top_space.custom_minimum_size.y = maxf(_top_bar.size.y - column_top, 0.0)


## A coluna da direita (13-figma-hud.md): Missões e, embaixo, o baú das Recompensas.
func _build_shortcuts() -> void:
	var quests := _make_shortcut("scroll_pixel", _open_quests)
	_quest_alert.position = Vector2(SHORTCUT_SIZE - ALERT_SIZE * 0.8, -ALERT_SIZE * 0.2)
	quests.add_child(_quest_alert)
	_shortcuts.add_child(quests)
	_shortcuts.add_child(_make_shortcut("gift", Router.push.bind(&"placeholder", {"title": "Recompensas"})))
	if OS.is_debug_build():
		_build_debug()
	_top_bar.resized.connect(_place_shortcuts)
	_stage.resized.connect(_place_shortcuts)
	_place_shortcuts.call_deferred()


## O atalho é só o ícone (12-hud-icons.md).
func _make_shortcut(slug: String, action: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2.ONE * SHORTCUT_SIZE
	button.size_flags_horizontal = SIZE_SHRINK_END
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_icon_button(button, slug)
	button.pressed.connect(action)
	return button


## Os atalhos ficam abaixo do topo, com a borda direita alinhada à do desenho da
## engrenagem.
func _place_shortcuts() -> void:
	var gear := _settings_button.get_global_rect()
	var stage := _stage.get_global_rect()
	var top := _top_bar.get_global_rect().end.y - stage.position.y
	_shortcuts.offset_top = top + SHORTCUT_GAP
	_shortcuts.offset_right = gear.get_center().x + GEAR_ICON / 2.0 - stage.end.x


func _open_packs() -> void:
	if _packs.get_parent() == null:
		add_child(_packs)
	_packs.open()


func _open_energy(empty := false) -> void:
	if _energy_panel.get_parent() == null:
		add_child(_energy_panel)
	_energy_panel.open(empty)


## O Debug do Hub (debug-panels/02), só na build de depuração e só pelo F5.
func _build_debug() -> void:
	_debug_panel = HubDebugPanel.new()
	_debug_panel.hide()
	add_child(_debug_panel)
	_debug_panel.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_debug_panel.offset_left = DEBUG_MARGIN
	_debug_panel.offset_right = -DEBUG_MARGIN
	_debug_panel.offset_top = DEBUG_TOP
	_debug_panel.battle_requested.connect(_open_debug_battle)
	_debug_panel.tutorial_requested.connect(_begin_arrival.bind(true))
	_debug_panel.tour_requested.connect(_practice_tour)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if _debug_panel == null or key == null or not key.pressed or key.echo or key.keycode != KEY_F5:
		return
	get_viewport().set_input_as_handled()
	if _arrival != null or not is_visible_in_tree():
		return
	if _debug_panel.visible:
		_debug_panel.hide()
	else:
		_debug_panel.open()


func _open_debug_battle(params: Dictionary) -> void:
	var center := get_viewport_rect().size / 2.0
	if await BattleIntro.cover(center, &"wild"):
		Router.push(&"board_battle", {"debug_battle": params})


func _paint_quest_dot() -> void:
	var any_done := false
	for quest: ActiveQuest in Session.quests:
		any_done = any_done or quest.done
	_quest_alert.visible = any_done or Session.first_step_ready()
	_quest_card.visible = _arrival == null and not Session.quests.is_empty()
	if _quest_card.visible:
		_quest_card.set_quest(Session.quests[0])
	var step := Session.next_first_step()
	_first_steps_card.visible = _arrival == null and step != null
	if step != null:
		_first_steps_card.set_step(step)
	_place_left_column()


func _open_quests() -> void:
	Router.push(&"quests")


func _open_first_steps() -> void:
	Router.push(&"quests", {"tab": QuestScreen.FIRST_STEPS_TAB})


func _paint_sky() -> void:
	var phase := WorldClock.phase()
	var colors: Array = UiPalette.HUB_SKY.get(phase.slug if phase != null else "", UiPalette.HUB_SKY["afternoon"])
	var gradient := Gradient.new()
	gradient.set_color(0, colors[0])
	gradient.set_color(1, colors[1])
	_sky.texture = _vertical(gradient)
	var tint: Color = UiPalette.HUB_CLOUD_TINT.get(phase.slug if phase != null else "", Color.WHITE)
	for clouds: HubClouds in [_back_clouds, _front_clouds]:
		for cloud: Node in clouds.get_children():
			(cloud as CanvasItem).self_modulate = tint


func _build_stage() -> void:
	_island.set_tamer(_tamer)
	_stage.gui_input.connect(_stage_input)
	_stage.item_rect_changed.connect(_focus_island.bind(true))
	_stage.item_rect_changed.connect(_place_tap)
	_creature_tap.pressed.connect(_open_featured)
	_creature_tap.gui_input.connect(_swipe_input)
	_stage.add_child(_controls)
	_stage.move_child(_controls, _creature_tap.get_index() + 1)
	_controls.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_controls.plate_pressed.connect(_open_featured)
	_controls.step.connect(_step)


## Tocar no chão anda com o Domador só na chegada, com a ilha à vista; fora dela, deslizar
## troca o Ecobeast em destaque.
func _stage_input(event: InputEvent) -> void:
	if _arrival != null:
		_island.handle_touch(event)
	else:
		_swipe_input(event)


func _swipe_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_swiping = true
		_swipe_from = button.position
		return
	if not _swiping:
		return
	_swiping = false
	var moved := button.position - _swipe_from
	if absf(moved.x) >= SWIPE_MIN and absf(moved.x) > absf(moved.y):
		_step(-1 if moved.x > 0.0 else 1)


## Passa para o próximo (ou o anterior) da equipe, dando a volta no fim.
func _step(direction: int) -> void:
	var party := Session.player.party
	if party.size() < 2 or _arrival != null:
		return
	_featured_uid = party[posmod(_featured_index() + direction, party.size())].uid
	_show_featured(direction)


func _show_creature(creature: CreatureInstance) -> void:
	if creature == null:
		_island.set_creature(null)
		return
	_island.set_creature(HubIsland.creature_for(GameData.get_species(creature.species_id)))


## A câmera da ilha põe o Domador no meio do palco (na criação, da parte livre do painel).
func _focus_island(smooth := false) -> void:
	var area := _arrival.focus_area() if _arrival != null else Rect2()
	if area.size == Vector2.ZERO:
		area = _stage.get_global_rect()
	_island.set_focus(_island.get_global_transform_with_canvas().affine_inverse() * area.get_center(), smooth)


## O toque do Ecobeast fica em cima da arte da vitrine.
func _place_tap() -> void:
	var art := _showcase.art_rect()
	var to_stage := _stage.get_global_transform_with_canvas().affine_inverse()
	_controls.visible = _showcase.visible and _arrival == null
	_controls.place((to_stage * _showcase.feet_global()).y)
	_creature_tap.visible = _controls.visible and art.size != Vector2.ZERO
	if not _creature_tap.visible:
		return
	var local := to_stage * art
	_creature_tap.position = local.position
	_creature_tap.size = local.size


## O Explorar e a Batalha redondos, lado a lado embaixo à direita (18-blue-hud.md); o
## Explorar dá um pulo leve a cada 3 s.
func _build_explore() -> void:
	_tab_bar.add_child(_explore_button)
	_tab_bar.add_child(_battle_button)
	_build_glory()
	Router.screen_changed.connect(_on_screen_changed)
	_on_screen_changed(&"hub")
	_explore_button.pressed.connect(_explore)
	_explore_button.button_down.connect(_stop_bounce)
	_explore_button.button_up.connect(_start_bounce)
	_explore_button.pivot_offset = _explore_button.custom_minimum_size / 2.0
	_start_bounce()
	_battle_button.pressed.connect(_open_battle)


## A pílula da Glória, no pé do disco da Batalha; some até a Glória chegar.
func _build_glory() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.RANKED_GLORY_FROM
	style.border_color = UiPalette.RANKED_GLORY_BORDER
	style.set_border_width_all(GLORY_BORDER)
	style.set_corner_radius_all(GLORY_RADIUS)
	style.anti_aliasing = true
	_glory.add_theme_stylebox_override(&"panel", style)
	_glory.mouse_filter = MOUSE_FILTER_IGNORE
	_glory.size = GLORY
	_glory.position = Vector2((HubActionButton.DISC - GLORY.x) / 2.0, HubActionButton.DISC - GLORY_OVERLAP)
	_glory_value.add_theme_font_override(&"font", HubExploreButton.BOLD)
	_glory_value.add_theme_font_size_override(&"font_size", GLORY_FONT)
	_glory_value.add_theme_color_override(&"font_color", UiPalette.RANKED_GLORY_TEXT)
	_glory_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_glory_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_glory.add_child(_glory_value)
	_glory_value.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_glory.hide()
	_battle_button.add_child(_glory)


## Na volta ao Hub, o destino do Explorar e a Glória podem ter mudado.
func _on_screen_changed(id: StringName) -> void:
	if id != &"hub" or not is_inside_tree():
		return
	_explore_button.set_destination(ViewSettings.last_destination())
	if Session.player == null or Session.player.party.is_empty():
		return
	var result: Result = await Session.load_ranked()
	if not is_inside_tree():
		return
	_glory.visible = result.ok
	if result.ok:
		_glory_value.text = NumberFormat.thousands((result.data as RankedProfile).glory)


func _open_battle() -> void:
	if not Session.player.party.is_empty():
		Router.push(&"ranked")


func _start_bounce() -> void:
	_stop_bounce()
	if _explore_button.looks_off:
		return
	_bounce = create_tween().set_loops()
	_bounce.tween_interval(BOUNCE_EVERY)
	_bounce.tween_callback(_explore_button.shine)
	_bounce.tween_property(_explore_button, "scale", Vector2.ONE * BOUNCE_SCALE, BOUNCE_SECONDS).set_trans(Tween.TRANS_SINE)
	_bounce.tween_property(_explore_button, "scale", Vector2.ONE, BOUNCE_SECONDS).set_trans(Tween.TRANS_SINE)


func _stop_bounce() -> void:
	if _bounce != null:
		_bounce.kill()
		_bounce = null
	_explore_button.scale = Vector2.ONE


static func _vertical(gradient: Gradient) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	return texture


## O selo do Refúgio: algum Ecobeast da equipe ferido ou com um estado.
static func _needs_care(player: Player) -> bool:
	for creature: CreatureInstance in player.party:
		if creature.current_hp < creature.stats.hp or creature.status_condition_id >= 0:
			return true
	return false


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só depois de "Apagar progresso", quando o Router já está
	# trocando para a tela de entrada.
	if player == null:
		return
	_profile.set_player(player)
	_refuge_tile.set_alert(_needs_care(player))
	_money.set_values(player.coins, player.pearls)
	_effects.set_effects(player.tamer_effects)
	_energy.set_player(player)
	_tamer.set_appearance(player.appearance)
	_explore_button.set_disabled_look(player.party.is_empty() or not Session.has_battle_energy(), not player.party.is_empty())
	_battle_button.set_disabled_look(player.party.is_empty())
	if _explore_button.looks_off:
		_stop_bounce()
	_show_featured()


func _featured_index() -> int:
	var party := Session.player.party
	for index: int in party.size():
		if party[index].uid == _featured_uid:
			return index
	return 0 if not party.is_empty() else -1


func _show_featured(direction := 0) -> void:
	var index := _featured_index()
	var party := Session.player.party
	if index < 0:
		_featured_uid = ""
		_show_creature(null)
		_showcase.set_creature(null)
		_controls.set_creature(null, 0, 0)
		_place_tap.call_deferred()
		return
	var creature := party[index]
	_featured_uid = creature.uid
	_show_creature(creature)
	_showcase.set_creature(creature, direction)
	_controls.set_creature(creature, index, party.size())
	_place_tap.call_deferred()


func _open_featured() -> void:
	var index := _featured_index()
	if index >= 0:
		Router.push(&"creature_details", {"uid": Session.player.party[index].uid})


# --- A chegada ---


func _hub_ui() -> Array[Control]:
	return [_top_bar, _left_column, _shortcuts, _tab_bar]


## `practice` é o tutorial do F5, a partir do bando e sem o Marco (tutorial/04).
func _begin_arrival(practice := false) -> void:
	for control: Control in _hub_ui():
		control.hide()
	_show_island(true)
	_arrival = HubArrival.new()
	add_child(_arrival)
	_arrival.focus_changed.connect(_focus_island.bind(true))
	_arrival.finished.connect(_end_arrival)
	_place_tab_bar()
	_place_tap()
	_arrival.begin(_island, _tamer, practice)


## A interface do Hub aparece aos poucos.
func _end_arrival() -> void:
	_arrival.queue_free()
	_arrival = null
	Music.play_menu()
	var tween := create_tween().set_parallel()
	var fading := _hub_ui()
	fading.append(_showcase)
	for control: Control in fading:
		control.modulate.a = 0.0
		control.show()
		tween.tween_property(control, "modulate:a", 1.0, ARRIVAL_FADE_SECONDS)
	tween.chain().tween_callback(_show_island.bind(false))
	_paint_quest_dot()
	_place_tab_bar()
	_start_bounce()


func _explore() -> void:
	if Session.player.party.is_empty():
		return
	if not Session.has_battle_energy():
		_open_energy(true)
		return
	Router.push(&"explore_menu")
