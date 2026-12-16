extends Control
## O Arquipélago Auralis (auralis/03, azul na hub-tour/02): as ilhas em ordem, entrando nas
## abertas, com o que falta na ilha da vez. O estado de cada uma vem pronto do servidor.

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 64.0
const TITLE_FONT := 44
const SUBTITLE_FONT := 22
const SUBTITLE_HEIGHT := 32.0
const MESSAGE_FONT := 22
const GAP := 28.0
const CARD_GAP := 20
const FOOTER_GAP := 16.0
const TITLE_TEXT := "Arquipélago Auralis"
const SUBTITLE_TEXT := "Abra as ilhas uma a uma."
const LOADING_TEXT := "Carregando ilhas..."
const EMPTY_TEXT := "Nenhuma ilha no Arquipélago ainda."

var _loading := true
var _load_id := 0
## O cartão da ilha da vez, alvo do tour.
var _current_card: ArchipelagoCard = null

var _title := Label.new()
var _subtitle := Label.new()
var _message := Label.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _footer := HudFooter.new()


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = TITLE_TEXT
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	ShopStyle.text(_subtitle, SUBTITLE_FONT, UiPalette.HUD_DIM, true)
	_subtitle.text = SUBTITLE_TEXT
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_subtitle)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_DIM, true)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	add_child(_message)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", CARD_GAP)
	_scroll.add_child(_list)
	add_child(_scroll)
	_footer.back.pressed.connect(Router.back)
	add_child(_footer)
	resized.connect(_layout)
	_layout()
	_load()


func handle_back() -> bool:
	return _loading


## Monta a lista sem passar pelo servidor (a prévia da spec); uma carga em andamento é descartada.
## Os alvos do tour (hub-tour/06): a primeira ilha aberta, o que falta na ilha da vez e a
## próxima, levados para a área visível.
func tutorial_target_rect(target: String) -> Rect2:
	var shown: Control = null
	match target:
		"island:open:first":
			var first := _list.get_child(0) as ArchipelagoCard if _list.get_child_count() > 0 else null
			shown = first if first != null and first.island.state == ArchipelagoIsland.OPEN else null
		"island:progress":
			shown = _current_card.progress_block if _current_card != null else null
		"island:next":
			for card: Node in _list.get_children():
				if card is ArchipelagoCard and (card as ArchipelagoCard).island.state == ArchipelagoIsland.NEXT:
					shown = card
	if shown == null or not shown.is_visible_in_tree() or shown.is_queued_for_deletion():
		return Rect2()
	_scroll.ensure_control_visible(shown)
	return shown.get_global_rect().intersection(_scroll.get_global_rect())


func show_islands(islands: Array[ArchipelagoIsland]) -> void:
	_load_id += 1
	_set_loading(false)
	_fill(islands)


func _load() -> void:
	_load_id += 1
	var load_id := _load_id
	_set_loading(true)
	_clear()
	_show_message(LOADING_TEXT, UiPalette.HUD_DIM)
	var result: Result = await Session.load_archipelago()
	if not is_inside_tree() or load_id != _load_id:
		return
	_set_loading(false)
	if not result.ok:
		_show_message(result.error, UiPalette.HUD_DOWN)
		return
	_fill(result.data)


func _fill(islands: Array[ArchipelagoIsland]) -> void:
	_clear()
	if islands.is_empty():
		_show_message(EMPTY_TEXT, UiPalette.HUD_DIM)
		return
	_message.hide()
	var previous := ""
	for index: int in islands.size():
		var island := islands[index]
		var completed := islands.slice(index + 1).any(func(later: ArchipelagoIsland) -> bool: return later.state == ArchipelagoIsland.OPEN)
		var card := ArchipelagoCard.make(island, index + 1, previous, completed)
		if island.state == ArchipelagoIsland.OPEN:
			card.pressed.connect(_enter.bind(island.id))
			if island.has_progress:
				_current_card = card
		elif island.state == ArchipelagoIsland.NEXT:
			card.unlock_pressed.connect(_unlock.bind(island.id))
		_list.add_child(card)
		previous = island.name


func _clear() -> void:
	_current_card = null
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()


func _set_loading(loading: bool) -> void:
	_loading = loading
	_footer.back.disabled = loading


func _enter(island_id: int) -> void:
	Router.go_to(&"exploration", {"island_id": island_id})


func _unlock(island_id: int) -> void:
	if _loading:
		return
	var result: Result = await Session.unlock_island(island_id)
	if not is_inside_tree():
		return
	if not result.ok:
		_show_message(result.error, UiPalette.HUD_DOWN)
		return
	_load()


func _show_message(text: String, color: Color) -> void:
	_message.text = text
	_message.add_theme_color_override(&"font_color", color)
	_message.show()


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	_place(_subtitle, Rect2(SIDE, top + BAR, width, SUBTITLE_HEIGHT))
	var y := top + BAR + SUBTITLE_HEIGHT + GAP
	_place(_message, Rect2(SIDE, y, width, BAR))
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	_place(_scroll, Rect2(SIDE, y, width, footer_top - FOOTER_GAP - y))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size
