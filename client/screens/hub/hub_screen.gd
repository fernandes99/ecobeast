extends Control

## O Hub, a primeira tela do jogo (.specs/hub-start/): a barra de abas embaixo, com a
## Home no meio, e as outras abas trocando a página dentro dele (03-tab-bar.md). A Home
## é o céu da parte do dia com a ilhota do Domador e do Ecobeast (04-game-look.md), com o
## topo e os atalhos do lado (09-top-bar.md), e o perfil no topo desenhado por código
## (11-hud-code.md), com os ícones pintados (12-hud-icons.md).

const HUD_ICON_PATH := "res://assets/ui/hud_icons/%s.png"
const HOME := &"home"
const SHOP := &"shop"
const BAG := &"bag"
## As abas, da esquerda para a direita; o id é a tela do Router mostrada na aba.
const TABS: Array[Dictionary] = [
	{"id": SHOP, "title": "Loja", "icon": "tab_shop"},
	{"id": &"heal_station", "title": "Refúgio", "icon": "tab_refuge"},
	{"id": HOME, "title": "Home", "icon": "tab_home"},
	{"id": &"team", "title": "Ecobeasts", "icon": "tab_team"},
	{"id": BAG, "title": "Mochila", "icon": "tab_bag"},
]

## A barra de abas do protótipo do Figma (13-figma-hud.md): o filete marrom em cima, o
## creme e o painel de cantos redondos com os ícones do atlas, sem nome; a aba aberta tem
## o fundo mais escuro e o ícone maior.
const BAR_HEIGHT := 136
const BAR_LINE := 10
const BAR_LINE_MID := 4
const PANEL_SIDE := 16
const PANEL_GAP := 12
const PANEL_RADIUS := 24
const TAB_ICON := 64.0
const TAB_ICON_ON := 80.0
const TAB_ON_RADIUS := 18
const TAB_ON_MARGIN := 6
const TAB_SWITCH_SECONDS := 0.15

const OUTLINE := 8
const SHADE_ALPHA := 0.55
const SHADE_BOTTOM_ALPHA := 0.85
const SHADE_FADE := 120.0

const PLATE_GAP := 10.0

## A folga do topo em volta do perfil, das moedas e da engrenagem (13-figma-hud.md).
const TOP_BAR_SIDE := 40
const TOP_BAR_TOP := 16
const TOP_BAR_BOTTOM := 12

## O canto direito do topo: a pílula das moedas, a engrenagem e, logo abaixo dela, o
## pergaminho de Missões com o "!".
const PRESSED_DARKEN := 0.25
const SHORTCUT_SIZE := 96.0
const SHORTCUT_GAP := 14.0
const ALERT_SIZE := 32.0

const BOUNCE_SCALE := 1.04
const BOUNCE_SECONDS := 0.18
const BOUNCE_EVERY := 3.0
const ARRIVAL_FADE_SECONDS := 0.4

var _featured_uid := ""
var _current := HOME
var _pages: Dictionary[StringName, Control] = {}
var _tab_buttons: Dictionary[StringName, Button] = {}
var _tab_panel := Panel.new()
var _explore_button := HubActionButton.make("Explorar", HUD_ICON_PATH % "compass", UiPalette.ACTION_COLORS[&"explore"][0])
var _battle_button := HubActionButton.make("Batalha", HUD_ICON_PATH % "swords", UiPalette.ACTION_COLORS[&"challenge"][0])
var _tab_tween: Tween = null
var _bounce: Tween = null
var _tamer := TamerSprite.new()
var _creature: Node = null
var _bubbles: Array[PartyBubble] = []
var _profile := HubProfile.new()
var _coins := HubCoins.new()
var _quest_alert := HudIcon.make(HudIcon.Kind.ALERT, ALERT_SIZE)
var _quest_list := QuestListPanel.new()
## A chegada (06-starter-island.md), enquanto falta ao Domador o nome ou o inicial.
var _arrival: HubArrival = null

@onready var _pages_host: Control = %Pages
@onready var _home_page: Control = %HomePage
@onready var _home_safe: SafeArea = %SafeArea
@onready var _sky: TextureRect = %Sky
@onready var _scene_shade: TextureRect = %SceneShade
@onready var _vignette: TextureRect = %Vignette
@onready var _back_clouds: HubClouds = %BackClouds
@onready var _front_clouds: HubClouds = %FrontClouds
@onready var _top_bar: PanelContainer = %TopBar
@onready var _right_row: HBoxContainer = %RightRow
@onready var _settings_button: Button = %SettingsButton
@onready var _stage: Control = %Stage
@onready var _island: HubIsland = %Island
@onready var _creature_tap: TapPanel = %CreatureTap
@onready var _plate: PanelContainer = %Plate
@onready var _featured_name: Label = %FeaturedName
@onready var _featured_level: Label = %FeaturedLevel
@onready var _featured_hp: HpBar = %FeaturedHp
@onready var _party_row: HBoxContainer = %PartyRow
@onready var _action_row: HBoxContainer = %ActionRow
@onready var _tab_bar: Control = %TabBar
@onready var _tab_background: Panel = %TabBackground
@onready var _tabs: HBoxContainer = %Tabs
@onready var _home_padding: MarginContainer = $Pages/HomePage/SafeArea/Padding
@onready var _top_space: Control = %TopSpace
@onready var _day_badge: Control = %DayPhaseIcon
@onready var _shortcuts: VBoxContainer = %Shortcuts


func _ready() -> void:
	_pages[HOME] = _home_page
	_home_safe.bottom_override = 0
	_settings_button.pressed.connect(Router.push.bind(&"settings"))
	_build_top_bar()
	_build_shortcuts()
	for label: Label in [_featured_name, _featured_level]:
		_outline(label, OUTLINE)
	_vignette.texture = _vignette_texture()
	_build_stage()
	_build_party()
	_build_explore()
	_build_tab_bar()
	get_viewport().size_changed.connect(_place_tab_bar)
	_place_tab_bar()
	resized.connect(_layout_scene)
	_party_row.item_rect_changed.connect(_layout_scene)
	_layout_scene.call_deferred()
	WorldClock.phase_changed.connect(_paint_sky.unbind(1))
	WorldClock.synced.connect(_paint_sky)
	_paint_sky()
	Session.player_changed.connect(_refresh)
	_refresh()
	Session.quests_changed.connect(_paint_quest_dot)
	_paint_quest_dot()
	Session.load_quests()
	var player := Session.player
	if player != null and not (player.has_name() and player.has_starter()):
		_begin_arrival()


## Numa aba, a tela dela fecha o que tem aberto; sem nada, o Voltar leva à Home.
func handle_back() -> bool:
	if _arrival != null:
		return _arrival.handle_back()
	if _quest_list.visible:
		_quest_list.close_panel()
		return true
	if _current == HOME:
		return false
	var page := _pages[_current]
	if page.has_method(&"handle_back") and page.call(&"handle_back"):
		return true
	_select(HOME)
	return true


static func _outline(label: Label, size: int) -> void:
	label.add_theme_constant_override(&"outline_size", size)
	label.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)


# --- A barra de abas ---


func _build_tab_bar() -> void:
	var bar := StyleBoxFlat.new()
	bar.bg_color = UiPalette.HUD_CREAM
	bar.border_color = UiPalette.HUD_BAR_LINE
	bar.border_width_top = BAR_LINE
	_tab_background.add_theme_stylebox_override(&"panel", bar)
	var mid := ColorRect.new()
	mid.color = UiPalette.HUD_BAR_LINE_MID
	mid.mouse_filter = MOUSE_FILTER_IGNORE
	mid.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	mid.offset_top = (BAR_LINE - BAR_LINE_MID) / 2.0
	mid.offset_bottom = mid.offset_top + BAR_LINE_MID
	_tab_background.add_child(mid)
	var panel := StyleBoxFlat.new()
	panel.bg_color = UiPalette.HUD_BAR_PANEL
	panel.set_corner_radius_all(PANEL_RADIUS)
	panel.anti_aliasing = true
	_tab_panel.add_theme_stylebox_override(&"panel", panel)
	_tab_panel.mouse_filter = MOUSE_FILTER_IGNORE
	_tab_bar.add_child(_tab_panel)
	_tab_bar.move_child(_tab_panel, _tabs.get_index())
	for tab: Dictionary in TABS:
		_tabs.add_child(_make_tab(tab))
	_show_tabs(false)


## O painel e as abas ficam dentro do creme, acima da área segura de baixo.
func _place_tab_bar() -> void:
	var bottom := SafeArea.screen_insets(get_viewport())[3]
	_tab_bar.offset_top = -(BAR_HEIGHT + bottom)
	for area: Control in [_tab_panel, _tabs]:
		area.set_anchors_preset(PRESET_FULL_RECT)
		area.offset_left = PANEL_SIDE
		area.offset_right = -PANEL_SIDE
		area.offset_top = BAR_LINE + PANEL_GAP
		area.offset_bottom = -(PANEL_GAP + bottom)
	_pages_host.offset_bottom = 0.0 if _arrival != null else float(-(BAR_HEIGHT + bottom))


## A aba é o ícone do atlas, sem nome, sobre o fundo da aba aberta.
func _make_tab(tab: Dictionary) -> Button:
	var button := Button.new()
	button.tooltip_text = tab["title"]
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var on := Panel.new()
	on.name = "On"
	on.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_TAB_ON
	style.set_corner_radius_all(TAB_ON_RADIUS)
	style.anti_aliasing = true
	on.add_theme_stylebox_override(&"panel", style)
	on.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, TAB_ON_MARGIN)
	button.add_child(on)
	var icon := _hud_icon(tab["icon"])
	icon.name = "Icon"
	icon.set_anchors_preset(PRESET_CENTER)
	icon.size = Vector2.ONE * TAB_ICON
	icon.position = -icon.size / 2.0
	icon.pivot_offset = icon.size / 2.0
	button.add_child(icon)
	button.resized.connect(func() -> void: icon.position = (button.size - icon.size) / 2.0)
	button.pressed.connect(_select.bind(tab["id"]))
	_tab_buttons[tab["id"]] = button
	return button


func _select(id: StringName) -> void:
	if id == _current:
		return
	_open_page(id)
	_pages[_current].hide()
	_current = id
	_pages[id].show()
	_show_tabs(true)


## A tela da aba, criada na primeira vez e guardada até sair do Hub.
func _open_page(id: StringName) -> void:
	if _pages.has(id):
		return
	var page: Control = (load(Router.SCREENS[id]) as PackedScene).instantiate()
	page.set_meta(Router.SCREEN_ID_META, id)
	if page.has_method(&"setup"):
		page.call(&"setup", {"in_tab": true})
	var safe := page.get_node_or_null("SafeArea") as SafeArea
	if safe != null:
		safe.bottom_override = 0
	page.hide()
	_pages_host.add_child(page)
	_pages[id] = page


func _show_tabs(animate: bool) -> void:
	if _tab_tween != null:
		_tab_tween.kill()
	_tab_tween = create_tween().set_parallel() if animate else null
	for tab: Dictionary in TABS:
		var button := _tab_buttons[tab["id"]]
		var opened: bool = tab["id"] == _current
		(button.get_node("On") as Control).visible = opened
		var icon := button.get_node("Icon") as Control
		var wanted := Vector2.ONE * (TAB_ICON_ON / TAB_ICON if opened else 1.0)
		if animate:
			_tab_tween.tween_property(icon, "scale", wanted, TAB_SWITCH_SECONDS)
		else:
			icon.scale = wanted


# --- A Home ---


func _build_top_bar() -> void:
	get_viewport().size_changed.connect(_paint_top_bar)
	_paint_top_bar()
	_top_bar.resized.connect(_fit_top_space)
	_fit_top_space.call_deferred()
	_profile.size_flags_vertical = SIZE_SHRINK_BEGIN
	_profile.pressed.connect(Router.push.bind(&"profile"))
	_top_bar.add_child(_profile)
	_top_bar.move_child(_profile, 0)
	_coins.size_flags_vertical = SIZE_SHRINK_CENTER
	_coins.pressed.connect(_select.bind(SHOP))
	_right_row.add_child(_coins)
	_right_row.move_child(_coins, 0)
	var right_box := _right_row.get_parent() as Control
	right_box.resized.connect(func() -> void: _profile.reserve_right(right_box.size.x))
	_icon_button(_settings_button, "gear")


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


## O topo não tem fundo: só as folgas, somadas à área segura do aparelho.
func _paint_top_bar() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var bar := StyleBoxEmpty.new()
	bar.content_margin_left = insets[0] + TOP_BAR_SIDE
	bar.content_margin_top = insets[1] + TOP_BAR_TOP
	bar.content_margin_right = insets[2] + TOP_BAR_SIDE
	bar.content_margin_bottom = TOP_BAR_BOTTOM
	_top_bar.add_theme_stylebox_override(&"panel", bar)


## A coluna da Home começa embaixo da faixa.
func _fit_top_space() -> void:
	var column_top := _home_safe.get_theme_constant(&"margin_top") + _home_padding.get_theme_constant(&"margin_top")
	_top_space.custom_minimum_size.y = maxf(_top_bar.size.y - column_top, 0.0)


## A coluna da direita (13-figma-hud.md): Missões e, embaixo, o baú das Recompensas.
func _build_shortcuts() -> void:
	var quests := _make_shortcut("scroll", _open_quests)
	_quest_alert.position = Vector2(SHORTCUT_SIZE - ALERT_SIZE * 0.8, -ALERT_SIZE * 0.2)
	quests.add_child(_quest_alert)
	_shortcuts.add_child(quests)
	_shortcuts.add_child(_make_shortcut("chest", Router.push.bind(&"placeholder", {"title": "Recompensas"})))
	add_child(_quest_list)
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


## Os atalhos ficam abaixo do topo, para não cobrir a ponta da barra de XP, com a borda
## direita alinhada à da engrenagem.
func _place_shortcuts() -> void:
	var gear := _settings_button.get_global_rect()
	var stage := _stage.get_global_rect()
	_shortcuts.offset_top = _top_bar.get_global_rect().end.y + SHORTCUT_GAP - stage.position.y
	_shortcuts.offset_right = gear.end.x - stage.end.x


func _paint_quest_dot() -> void:
	var any_done := false
	for quest: ActiveQuest in Session.quests:
		any_done = any_done or quest.done
	_quest_alert.visible = any_done


func _open_quests() -> void:
	_quest_list.open(Session.quests, -1)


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


## As bordas da Home escurecem de leve, por baixo da interface.
func _vignette_texture() -> GradientTexture2D:
	var clear := UiPalette.HUB_VIGNETTE
	clear.a = 0.0
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([clear, clear, UiPalette.HUB_VIGNETTE])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.1, 0.5)
	return texture


func _build_stage() -> void:
	_island.set_tamer(_tamer)
	_island.moved.connect(_place_plate)
	_stage.gui_input.connect(_island.handle_touch)
	_stage.item_rect_changed.connect(_focus_island.bind(true))
	_creature_tap.pressed.connect(_open_featured)


func _build_party() -> void:
	for index: int in Player.PARTY_SIZE:
		var bubble := PartyBubble.new()
		bubble.pressed.connect(_feature.bind(index))
		_party_row.add_child(bubble)
		_bubbles.append(bubble)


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


## A etiqueta e a área de toque acompanham o Ecobeast na ilha.
func _place_plate() -> void:
	var node := _island.creature_node()
	_plate.visible = node != null and _arrival == null
	_creature_tap.visible = _plate.visible
	if node == null:
		return
	var art_scale := _island.pixel_scale()
	var feet := _stage.get_global_transform_with_canvas().affine_inverse() * (_island.get_global_transform_with_canvas() * _island.to_local_point(node.position))
	var top := feet.y - HubIsland.body_height(node) * art_scale
	var half_width := SheetSprite.CELL_SIZE.x * art_scale / 2.0
	_plate.size = _plate.get_combined_minimum_size()
	_plate.position = Vector2(feet.x - _plate.size.x / 2.0, top - PLATE_GAP - _plate.size.y).round()
	_plate.position.x = clampf(_plate.position.x, 0.0, _stage.size.x - _plate.size.x)
	_creature_tap.position = Vector2(feet.x - half_width, top)
	_creature_tap.size = Vector2(half_width * 2.0, feet.y - top)


## O Explorar e a Batalha redondos, lado a lado e centralizados acima da equipe
## (13-figma-hud.md); o Explorar dá um pulo leve a cada 3 s.
func _build_explore() -> void:
	_action_row.add_child(_explore_button)
	_action_row.add_child(_battle_button)
	_explore_button.pressed.connect(_explore)
	_explore_button.button_down.connect(_stop_bounce)
	_explore_button.button_up.connect(_start_bounce)
	_explore_button.resized.connect(func() -> void: _explore_button.pivot_offset = _explore_button.size / 2.0)
	_start_bounce()
	_battle_button.pressed.connect(_open_battle)


func _open_battle() -> void:
	if not Session.player.party.is_empty():
		Router.push(&"ranked")


func _start_bounce() -> void:
	_stop_bounce()
	if _explore_button.disabled:
		return
	_bounce = create_tween().set_loops()
	_bounce.tween_interval(BOUNCE_EVERY)
	_bounce.tween_property(_explore_button, "scale", Vector2.ONE * BOUNCE_SCALE, BOUNCE_SECONDS).set_trans(Tween.TRANS_SINE)
	_bounce.tween_property(_explore_button, "scale", Vector2.ONE, BOUNCE_SECONDS).set_trans(Tween.TRANS_SINE)


func _stop_bounce() -> void:
	if _bounce != null:
		_bounce.kill()
		_bounce = null
	_explore_button.scale = Vector2.ONE


func _layout_scene() -> void:
	var page := _home_page.size
	if page.y <= 0.0:
		return
	var origin := _home_page.get_global_rect().position
	var party_top := _party_row.get_global_rect().position.y - origin.y
	var dim_at := clampf(party_top / page.y, 0.0, 1.0)
	_scene_shade.texture = _shade_gradient(clampf((party_top - SHADE_FADE) / page.y, 0.0, dim_at), dim_at)


## O céu fica limpo atrás da ilhota e escurece da fileira para baixo.
func _shade_gradient(fade_start: float, dim_at: float) -> GradientTexture2D:
	var clear := UiPalette.BACKGROUND
	clear.a = 0.0
	var dim := UiPalette.BACKGROUND
	dim.a = SHADE_ALPHA
	var solid := UiPalette.BACKGROUND_DEEP
	solid.a = SHADE_BOTTOM_ALPHA
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, fade_start, dim_at, 1.0])
	gradient.colors = PackedColorArray([clear, clear, dim, solid])
	return _vertical(gradient)


static func _vertical(gradient: Gradient) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	return texture


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só depois de "Apagar progresso", quando o Router já está
	# trocando para a tela de entrada.
	if player == null:
		return
	_profile.set_player(player)
	_coins.set_coins(player.coins)
	_tamer.set_appearance(player.appearance)
	for index: int in Player.PARTY_SIZE:
		var creature: CreatureInstance = player.party[index] if index < player.party.size() else null
		_bubbles[index].set_creature(creature)
	_explore_button.set_disabled_look(player.party.is_empty())
	_battle_button.set_disabled_look(player.party.is_empty())
	if _explore_button.disabled:
		_stop_bounce()
	_show_featured()


func _featured_index() -> int:
	var party := Session.player.party
	for index: int in party.size():
		if party[index].uid == _featured_uid:
			return index
	return 0 if not party.is_empty() else -1


func _show_featured() -> void:
	var index := _featured_index()
	var party := Session.player.party
	for slot: int in Player.PARTY_SIZE:
		_bubbles[slot].set_selected(slot == index)
	if index < 0:
		_featured_uid = ""
		_show_creature(null)
		return
	var creature := party[index]
	_featured_uid = creature.uid
	var species := GameData.get_species(creature.species_id)
	_show_creature(creature)
	_featured_name.text = creature.display_name(species)
	_featured_level.text = "Nv. %d" % creature.level
	_featured_hp.set_hp(creature.current_hp, creature.stats.hp)
	_place_plate.call_deferred()


## Só muda quem aparece na ilhota; o líder continua o mesmo.
func _feature(index: int) -> void:
	var party := Session.player.party
	if index >= party.size():
		return
	_featured_uid = party[index].uid
	_show_featured()


func _open_featured() -> void:
	var index := _featured_index()
	if index >= 0:
		Router.push(&"creature_details", {"uid": Session.player.party[index].uid})


# --- A chegada ---


func _hub_ui() -> Array[Control]:
	return [_top_bar, _day_badge, _shortcuts, _party_row, _action_row, _tab_bar]


func _begin_arrival() -> void:
	for control: Control in _hub_ui():
		control.hide()
	_arrival = HubArrival.new()
	add_child(_arrival)
	_arrival.focus_changed.connect(_focus_island.bind(true))
	_scene_shade.hide()
	_arrival.finished.connect(_end_arrival)
	_place_tab_bar()
	_place_plate()
	_arrival.begin(_island, _tamer)


## A interface do Hub aparece aos poucos.
func _end_arrival() -> void:
	_arrival.queue_free()
	_arrival = null
	_scene_shade.show()
	var tween := create_tween().set_parallel()
	for control: Control in _hub_ui():
		control.modulate.a = 0.0
		control.show()
		tween.tween_property(control, "modulate:a", 1.0, ARRIVAL_FADE_SECONDS)
	_place_tab_bar()
	_place_plate()
	_start_bounce()


func _explore() -> void:
	if not Session.player.party.is_empty():
		Router.push(&"explore_menu")
