extends Control

## O Hub, a primeira tela do jogo (.specs/hub-start/): a barra de abas embaixo, com a
## Home no meio, e as outras abas trocando a página dentro dele (03-tab-bar.md). A Home
## é o céu da parte do dia com a ilhota do Domador e do Ecobeast (04-game-look.md), com o
## topo e os atalhos do lado (09-top-bar.md), e o perfil no topo desenhado por código
## (11-hud-code.md), com os ícones pintados (12-hud-icons.md), na HUD azul do protótipo
## do Figma (18-blue-hud.md).

const HUD_ICON_PATH := "res://assets/ui/hud_icons/%s.png"
const HOME := &"home"
const SHOP := &"shop"
const BAG := &"bag"
## As abas, da esquerda para a direita; o id é a tela do Router mostrada na aba. A aba
## `sheet` é uma folha por cima da Home, que fica atrás sem o topo e a equipe, e desce
## até o painel da barra, sem o filete (16-figma-shop.md).
const TABS: Array[Dictionary] = [
	{"id": SHOP, "title": "Loja", "icon": "tab_shop", "sheet": true},
	{"id": &"heal_station", "title": "Refúgio", "icon": "tab_refuge"},
	{"id": HOME, "title": "Home", "icon": "tab_home"},
	{"id": &"team", "title": "Ecobeasts", "icon": "tab_team"},
	{"id": BAG, "title": "Mochila", "icon": "tab_bag"},
]

## A barra de abas azul (18-blue-hud.md): só o painel translúcido de cantos redondos com
## os ícones do atlas, sem nome, e a aba aberta com o fundo azul e o ícone maior. Na Home,
## a ilha passa por trás dela; nas outras abas, o fundo é o azul mais escuro.
const PANEL_HEIGHT := 144
const PANEL_SIDE := 24
const PANEL_BOTTOM := 24
const BAR_HEIGHT := PANEL_HEIGHT + PANEL_BOTTOM
const PANEL_ALPHA := 0.58
const TAB_ON_ALPHA := 0.45
const PANEL_RADIUS := 24
const TAB_ICON := 96.0
const TAB_ICON_ON := 106.0
const TAB_ON_RADIUS := 18
const TAB_ON_MARGIN := 6
const TAB_SWITCH_SECONDS := 0.15
## A folha termina acima do painel da barra.
const SHEET_GAP := 32

const CARD_GAP := 6.0

## O topo sem faixa (18-blue-hud.md): a folga em volta do perfil, das moedas e da
## engrenagem, que tem 8 px de toque além do desenho na direita.
const TOP_BAR_SIDE := 48
const TOP_BAR_RIGHT := 40
const TOP_BAR_TOP := 25
const GEAR_ICON := 32.0

## Os degradês da Home: o escuro que desce do alto e o azul que sobe do pé, e o desfoque
## da ilha em cima e embaixo.
const TOP_SHADE_HEIGHT := 564.0
const TOP_SHADE_STOPS: Array[Vector2] = [Vector2(0.0, 0.95), Vector2(0.178, 0.95), Vector2(0.731, 0.0), Vector2(1.0, 0.0)]
const BOTTOM_SHADE_HEIGHT := 259.0
const BOTTOM_SHADE_STOPS: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.42, 0.9), Vector2(1.0, 0.9)]
const EDGE_BLUR := preload("res://screens/hub/home_edge_blur.gdshader")

## A equipe em 2 linhas de 3, embaixo à esquerda, e o Explorar e a Batalha à direita, com
## o meio na linha de baixo da equipe.
const PARTY_COLUMNS := 3
const PARTY_STEP := Vector2(106.0, 109.0)
const PARTY_LEFT := 48.0
const PARTY_GAP := 32.0
const ACTION_RIGHT := 44.0

## O canto direito do topo: a pílula das moedas, a engrenagem e, logo abaixo dela, o
## pergaminho de Missões com o "!".
const PRESSED_DARKEN := 0.25
const SHORTCUT_SIZE := 96.0
const SHORTCUT_GAP := 5.0
const ALERT_SIZE := 32.0

const BOUNCE_SCALE := 1.04
const BOUNCE_SECONDS := 0.18
const BOUNCE_EVERY := 3.0
const ARRIVAL_FADE_SECONDS := 0.4

var _featured_uid := ""
var _card := HubCreatureCard.new()
var _current := HOME
var _pages: Dictionary[StringName, Control] = {}
var _tab_buttons: Dictionary[StringName, Button] = {}
var _tab_panel := Panel.new()
var _explore_button := HubActionButton.make("Explorar", HUD_ICON_PATH % "map")
var _battle_button := HubActionButton.make("Batalha", HUD_ICON_PATH % "swords")
var _tab_tween: Tween = null
var _bounce: Tween = null
var _tamer := TamerSprite.new()
var _creature: Node = null
var _bubbles: Array[PartyBubble] = []
var _profile := HubProfile.new()
var _coins := HubCoinPill.new()
var _top_shade := TextureRect.new()
var _bottom_shade := TextureRect.new()
var _edge_blur := ColorRect.new()
var _quest_alert := HudIcon.make(HudIcon.Kind.ALERT, ALERT_SIZE)
var _quest_list := QuestListPanel.new()
## A chegada (06-starter-island.md), enquanto falta ao Domador o nome ou o inicial.
var _arrival: HubArrival = null

@onready var _pages_host: Control = %Pages
@onready var _home_page: Control = %HomePage
@onready var _home_safe: SafeArea = %SafeArea
@onready var _sky: TextureRect = %Sky
@onready var _back_clouds: HubClouds = %BackClouds
@onready var _front_clouds: HubClouds = %FrontClouds
@onready var _top_bar: PanelContainer = %TopBar
@onready var _right_row: HBoxContainer = %RightRow
@onready var _settings_button: Button = %SettingsButton
@onready var _stage: Control = %Stage
@onready var _island: HubIsland = %Island
@onready var _creature_tap: TapPanel = %CreatureTap
@onready var _party_row: Control = %PartyRow
@onready var _action_row: HBoxContainer = %ActionRow
@onready var _tab_bar: Control = %TabBar
@onready var _tab_background: Panel = %TabBackground
@onready var _tabs: HBoxContainer = %Tabs
@onready var _home_padding: MarginContainer = $Pages/HomePage/SafeArea/Padding
@onready var _top_space: Control = %TopSpace
@onready var _shortcuts: VBoxContainer = %Shortcuts


func _ready() -> void:
	_pages[HOME] = _home_page
	_home_safe.bottom_override = 0
	_settings_button.pressed.connect(Router.push.bind(&"settings"))
	_build_shades()
	_build_top_bar()
	_build_shortcuts()
	_build_stage()
	_build_party()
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


# --- A barra de abas ---


func _build_tab_bar() -> void:
	var bar := StyleBoxFlat.new()
	bar.bg_color = UiPalette.HUD_NAVY_DEEP
	_tab_background.add_theme_stylebox_override(&"panel", bar)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(UiPalette.HUD_BLUE_DISC, PANEL_ALPHA)
	panel.set_corner_radius_all(PANEL_RADIUS)
	panel.anti_aliasing = true
	_tab_panel.add_theme_stylebox_override(&"panel", panel)
	_tab_panel.mouse_filter = MOUSE_FILTER_IGNORE
	_tab_bar.add_child(_tab_panel)
	_tab_bar.move_child(_tab_panel, _tabs.get_index())
	for tab: Dictionary in TABS:
		_tabs.add_child(_make_tab(tab))
	_show_tabs(false)


## O painel e as abas ficam acima da área segura de baixo; o Explorar e a Batalha ficam
## à direita, acima do painel, com o meio na linha de baixo da equipe. Na Home, a página
## desce até o pé, e a equipe termina acima do painel.
func _place_tab_bar() -> void:
	var bottom := SafeArea.screen_insets(get_viewport())[3]
	_tab_bar.offset_top = -(BAR_HEIGHT + bottom)
	for area: Control in [_tab_panel, _tabs]:
		area.set_anchors_preset(PRESET_FULL_RECT)
		area.offset_left = PANEL_SIDE
		area.offset_right = -PANEL_SIDE
		area.offset_top = 0
		area.offset_bottom = -(PANEL_BOTTOM + bottom)
	_action_row.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	_action_row.offset_right = -ACTION_RIGHT
	_action_row.offset_top = -PARTY_GAP - PartyBubble.SIZE / 2.0 - HubActionButton.DISC / 2.0
	_action_row.offset_bottom = _action_row.offset_top + HubActionButton.DISC
	_action_row.offset_left = _action_row.offset_right - _action_row.get_combined_minimum_size().x
	var page_bottom := BAR_HEIGHT + bottom
	if _arrival != null or _current == HOME:
		page_bottom = 0
	elif _is_sheet(_current):
		page_bottom = PANEL_BOTTOM + bottom + SHEET_GAP + PANEL_HEIGHT
	_pages_host.offset_bottom = -page_bottom
	var party_bottom := 0.0 if _arrival != null else BAR_HEIGHT + bottom + PARTY_GAP
	_home_padding.add_theme_constant_override(&"margin_bottom", int(party_bottom))
	_tab_background.visible = _current != HOME and not _is_sheet(_current)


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
	style.bg_color = Color(UiPalette.HUD_BLUE, TAB_ON_ALPHA)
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
	_card.close()
	_pages[_current].hide()
	_current = id
	_pages[id].show()
	_home_page.visible = id == HOME or _is_sheet(id)
	_home_safe.visible = id == HOME
	_top_bar.visible = id == HOME
	_action_row.visible = id == HOME
	_place_tab_bar()
	_show_tabs(true)


func _is_sheet(id: StringName) -> bool:
	for tab: Dictionary in TABS:
		if tab["id"] == id:
			return tab.get("sheet", false)
	return false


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
	_gear_button()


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
	_top_shade.custom_minimum_size.y = insets[1] + TOP_SHADE_HEIGHT
	_bottom_shade.custom_minimum_size.y = insets[3] + BOTTOM_SHADE_HEIGHT
	_top_shade.offset_bottom = _top_shade.custom_minimum_size.y
	_bottom_shade.offset_top = -_bottom_shade.custom_minimum_size.y


## Os degradês e o desfoque ficam entre a ilha e a interface da Home.
func _build_shades() -> void:
	_edge_blur.material = ShaderMaterial.new()
	(_edge_blur.material as ShaderMaterial).shader = EDGE_BLUR
	_top_shade.texture = _vertical(_shade(UiPalette.HUD_NAVY_DEEP, TOP_SHADE_STOPS))
	_bottom_shade.texture = _vertical(_shade(UiPalette.HUD_NAVY, BOTTOM_SHADE_STOPS))
	var at := _home_safe.get_index()
	for shade: Control in [_edge_blur, _top_shade, _bottom_shade]:
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		_home_page.add_child(shade)
		_home_page.move_child(shade, at)
		at += 1
	_edge_blur.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for shade: TextureRect in [_top_shade, _bottom_shade]:
		shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.stretch_mode = TextureRect.STRETCH_SCALE
	_top_shade.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_bottom_shade.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)


static func _shade(color: Color, stops: Array[Vector2]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	var colors := PackedColorArray()
	for stop: Vector2 in stops:
		offsets.append(stop.x)
		colors.append(Color(color, stop.y))
	gradient.offsets = offsets
	gradient.colors = colors
	return gradient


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


## Os atalhos ficam abaixo do topo, com a borda direita alinhada à do desenho da
## engrenagem.
func _place_shortcuts() -> void:
	var gear := _settings_button.get_global_rect()
	var stage := _stage.get_global_rect()
	var top := _top_bar.get_global_rect().end.y - stage.position.y
	_shortcuts.offset_top = top + SHORTCUT_GAP
	_shortcuts.offset_right = gear.get_center().x + GEAR_ICON / 2.0 - stage.end.x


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


func _build_stage() -> void:
	_island.set_tamer(_tamer)
	_island.moved.connect(_place_card)
	_stage.gui_input.connect(_island.handle_touch)
	_stage.gui_input.connect(_close_card_on_tap)
	_stage.item_rect_changed.connect(_focus_island.bind(true))
	_card.hide()
	_stage.add_child(_card)
	_card.pressed.connect(_open_featured)
	_creature_tap.pressed.connect(_toggle_card)


## A equipe em 2 linhas de 3, embaixo à esquerda (18-blue-hud.md).
func _build_party() -> void:
	var rows := ceili(Player.PARTY_SIZE / float(PARTY_COLUMNS))
	_party_row.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_party_row.custom_minimum_size = Vector2(PARTY_LEFT + PARTY_STEP.x * (PARTY_COLUMNS - 1) + PartyBubble.SIZE, PARTY_STEP.y * (rows - 1) + PartyBubble.SIZE)
	for index: int in Player.PARTY_SIZE:
		var bubble := PartyBubble.new()
		bubble.pressed.connect(_feature.bind(index))
		bubble.position = Vector2(PARTY_LEFT + PARTY_STEP.x * (index % PARTY_COLUMNS), PARTY_STEP.y * (index / PARTY_COLUMNS))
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


## A etiqueta (só depois do toque, RF-08) e a área de toque acompanham o Ecobeast na ilha.
func _place_card() -> void:
	var node := _island.creature_node()
	_creature_tap.visible = node != null and _arrival == null
	if not _creature_tap.visible:
		_card.close()
		return
	var art_scale := _island.pixel_scale()
	var feet := _stage.get_global_transform_with_canvas().affine_inverse() * (_island.get_global_transform_with_canvas() * _island.to_local_point(node.position))
	var top := feet.y - HubIsland.body_height(node) * art_scale
	var half_width := SheetSprite.CELL_SIZE.x * art_scale / 2.0
	_card.position = Vector2(feet.x - _card.size.x / 2.0, top - CARD_GAP - _card.size.y).round()
	_card.position.x = clampf(_card.position.x, 0.0, _stage.size.x - _card.size.x)
	_card.set_tail(feet.x - _card.position.x)
	_creature_tap.position = Vector2(feet.x - half_width, top)
	_creature_tap.size = Vector2(half_width * 2.0, feet.y - top)


## O Explorar e a Batalha redondos, lado a lado embaixo à direita (18-blue-hud.md); o
## Explorar dá um pulo leve a cada 3 s.
func _build_explore() -> void:
	_action_row.add_child(_explore_button)
	_action_row.add_child(_battle_button)
	_explore_button.pressed.connect(_explore)
	_explore_button.button_down.connect(_stop_bounce)
	_explore_button.button_up.connect(_start_bounce)
	_explore_button.pivot_offset = _explore_button.custom_minimum_size / 2.0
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
	_card.set_creature(creature, species)
	_place_card.call_deferred()


## Só muda quem aparece na ilhota; o líder continua o mesmo.
func _feature(index: int) -> void:
	var party := Session.player.party
	if index >= party.size():
		return
	_featured_uid = party[index].uid
	_show_featured()


func _toggle_card() -> void:
	if _card.visible:
		_card.close()
		return
	_place_card()
	_card.pop()


func _close_card_on_tap(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		_card.close()


func _open_featured() -> void:
	_card.close()
	var index := _featured_index()
	if index >= 0:
		Router.push(&"creature_details", {"uid": Session.player.party[index].uid})


# --- A chegada ---


func _hub_ui() -> Array[Control]:
	return [_top_bar, _edge_blur, _top_shade, _bottom_shade, _shortcuts, _party_row, _action_row, _tab_bar]


func _begin_arrival() -> void:
	for control: Control in _hub_ui():
		control.hide()
	_arrival = HubArrival.new()
	add_child(_arrival)
	_arrival.focus_changed.connect(_focus_island.bind(true))
	_arrival.finished.connect(_end_arrival)
	_place_tab_bar()
	_place_card()
	_arrival.begin(_island, _tamer)


## A interface do Hub aparece aos poucos.
func _end_arrival() -> void:
	_arrival.queue_free()
	_arrival = null
	var tween := create_tween().set_parallel()
	for control: Control in _hub_ui():
		control.modulate.a = 0.0
		control.show()
		tween.tween_property(control, "modulate:a", 1.0, ARRIVAL_FADE_SECONDS)
	_place_tab_bar()
	_place_card()
	_start_bounce()


func _explore() -> void:
	if not Session.player.party.is_empty():
		Router.push(&"explore_menu")
