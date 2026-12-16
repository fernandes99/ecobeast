extends Control
## O Explorar da Home (.specs/hub-start/29-explore-hub.md): um banner ilustrado por destino,
## o Arquipélago Auralis e as Ilhas Errantes (o mapa sorteado), com o Voltar no rodapé.

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 64.0
const TITLE_FONT := 44
const SUBTITLE_FONT := 22
const SUBTITLE_HEIGHT := 32.0
const GAP := 28.0
const BANNER_GAP := 28
const BANNER_MIN := 360.0
const BANNER_MAX := 560.0
const FOOTER_GAP := 16.0
const ARCHIPELAGO_ART := preload("res://assets/backgrounds/explore/archipelago.png")
const WILD_ART := preload("res://assets/backgrounds/explore/wild.png")
const ISLAND_ICON := preload("res://assets/ui/hud_icons/map.png")
const BADGE_ICON := preload("res://ui/icons/arenas.svg")
const PHASE_ICON := "res://assets/ui/hud_icons/phase_%s.png"
const SUBTITLE_TEXT := "Para onde vamos hoje?"
const ARCHIPELAGO_TAG := "HISTÓRIA"
const ARCHIPELAGO_TITLE := "Arquipélago Auralis"
const ARCHIPELAGO_TEXT := "A jornada principal. Abra as ilhas uma a uma, ajude os moradores e conquiste as insígnias."
const WILD_TAG := "LIVRE"
const WILD_TITLE := "Ilhas Errantes"
const WILD_TEXT := "Uma ilha nova surge da névoa a cada viagem, cheia de Ecobeasts selvagens."
const ISLANDS_TEXT := "Ilhas %d/%d"
const BADGES_TEXT := "Insígnias %d/%d"

var _title := Label.new()
var _subtitle := Label.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _archipelago := DestinationBanner.make(ARCHIPELAGO_ART, ARCHIPELAGO_TAG, ARCHIPELAGO_TITLE, ARCHIPELAGO_TEXT)
var _wild := DestinationBanner.make(WILD_ART, WILD_TAG, WILD_TITLE, WILD_TEXT)
var _footer := HudFooter.new()
var _islands := Vector2i(-1, 0)
var _badges := Vector2i(-1, 0)


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Explorar"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	ShopStyle.text(_subtitle, SUBTITLE_FONT, UiPalette.HUD_DIM, true)
	_subtitle.text = SUBTITLE_TEXT
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_subtitle)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", BANNER_GAP)
	_scroll.add_child(_list)
	add_child(_scroll)
	_archipelago.pressed.connect(func() -> void:
		ViewSettings.set_last_destination(ARCHIPELAGO_TITLE)
		Router.push(&"archipelago"))
	_wild.pressed.connect(func() -> void:
		ViewSettings.set_last_destination(WILD_TITLE)
		ExploreEntry.open_random())
	_list.add_child(_archipelago)
	_list.add_child(_wild)
	_footer.back.pressed.connect(Router.back)
	add_child(_footer)
	resized.connect(_layout)
	WorldClock.phase_changed.connect(func(_phase: DayPhase) -> void: _refresh_pills())
	_refresh_pills()
	_layout()
	_load()


## Os alvos do tour (hub-tour/06): os dois banners, levados para a área visível.
func tutorial_target_rect(target: String) -> Rect2:
	var banner: Control = {"banner:wild": _wild, "banner:archipelago": _archipelago}.get(target)
	if banner == null or not banner.is_visible_in_tree():
		return Rect2()
	_scroll.ensure_control_visible(banner)
	return banner.get_global_rect().intersection(_scroll.get_global_rect())


## As contas das pílulas, sem passar pelo servidor (a prévia da spec).
func show_counts(islands: Vector2i, badges: Vector2i) -> void:
	_islands = islands
	_badges = badges
	_refresh_pills()


func _load() -> void:
	var archipelago: Result = await Session.load_archipelago()
	if not is_inside_tree():
		return
	if archipelago.ok:
		var open := 0
		for island: ArchipelagoIsland in archipelago.data:
			if island.state == ArchipelagoIsland.OPEN:
				open += 1
		_islands = Vector2i(open, archipelago.data.size())
	var case: Result = await Session.load_badges()
	if not is_inside_tree():
		return
	if case.ok:
		var badges := case.data as ArenaBadges
		_badges = Vector2i(badges.badges, badges.league_badges)
	_refresh_pills()


func _refresh_pills() -> void:
	var pills: Array[Dictionary] = []
	if _islands.x >= 0:
		pills.append({"icon": ISLAND_ICON, "text": ISLANDS_TEXT % [_islands.x, _islands.y]})
	if _badges.x >= 0:
		pills.append({"icon": BADGE_ICON, "text": BADGES_TEXT % [_badges.x, _badges.y], "tint": UiPalette.HUD_GOLD})
	_archipelago.set_pills(pills)
	var wild: Array[Dictionary] = []
	var phase := WorldClock.phase()
	if phase != null and ResourceLoader.exists(PHASE_ICON % phase.slug):
		wild.append({"icon": load(PHASE_ICON % phase.slug), "text": phase.name})
	_wild.set_pills(wild)


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	_place(_subtitle, Rect2(SIDE, top + BAR, width, SUBTITLE_HEIGHT))
	var y := top + BAR + SUBTITLE_HEIGHT + GAP
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var height := footer_top - FOOTER_GAP - y
	_place(_scroll, Rect2(SIDE, y, width, height))
	var banner := clampf((height - BANNER_GAP - DestinationBanner.STEP * 2.0) / 2.0, BANNER_MIN, BANNER_MAX)
	for child: Control in [_archipelago, _wild]:
		child.custom_minimum_size.y = banner


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size
