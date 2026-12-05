extends Control
## A Loja do Figma (.specs/hub-start/16-figma-shop.md): a folha creme por cima da Home
## desfocada, com as moedas em cima do filete, o filtro em pílulas (a Todos e as
## categorias) e a grade de 4 colunas; tocar num item abre o detalhe com o Comprar. Fora
## do Hub, o alto fica no creme do painel e o Voltar fica embaixo da folha.

const BLUR_SHADER := preload("res://ui/components/backdrop_blur.gdshader")

## A folha começa a 428 px do frame de 1560 do Figma.
const SHEET_AT := 428.0 / 1560.0
const SHEET_MIN_BELOW_SAFE := 60.0
const LINE := 8.0
const COINS_ZOOM := 1.475
const COINS_DROP := 4.0
const PANEL_GAP := 62.0
const PANEL_SIDE := 24.0
const PANEL_RADIUS := 24
const INNER_SIDE := 22.0
const PILL_TOP := 30.0
const PILL_HEIGHT := 48.0
const PILL_GAP := 13
const PILL_FONT := 24
const PILL_OFF_ALPHA := 0.5
const GRID_TOP := 110.0
const GRID_BOTTOM := 26.0
const GRID_GAP := 12
const COLUMNS := 4
const FADE := 78.0
const BACK_HEIGHT := 72.0
const BACK_GAP := 32.0
const ALL_TEXT := "Todos"
const PURCHASED_MESSAGE := "Item comprado!"

## Os filtros: null é a Todos.
var _filters: Array[ItemCategory] = []
var _filter := 0
var _buying: bool = false

## Numa aba do Hub, a tela fica sem o Voltar (hub-start/03).
var _in_tab: bool = false
var _blur := ColorRect.new()
var _sheet := ColorRect.new()
var _line := ColorRect.new()
var _panel := Panel.new()
var _pill_row := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _grid := GridContainer.new()
var _fade := TextureRect.new()
var _coins := HubCoins.new(COINS_ZOOM)
var _back := Button.new()
var _detail := ShopItemPanel.new()


func setup(params: Dictionary) -> void:
	_in_tab = params.get("in_tab", false)


func _ready() -> void:
	var material := ShaderMaterial.new()
	material.shader = BLUR_SHADER
	_blur.material = material
	_blur.mouse_filter = MOUSE_FILTER_IGNORE
	if not _in_tab:
		_blur.material = null
		_blur.color = UiPalette.HUD_BAR_PANEL
	_sheet.color = UiPalette.HUD_CREAM
	_sheet.mouse_filter = MOUSE_FILTER_IGNORE
	_line.color = UiPalette.HUD_BROWN
	_line.mouse_filter = MOUSE_FILTER_IGNORE
	_panel.mouse_filter = MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override(&"panel", ShopItemCard.flat(UiPalette.HUD_BAR_PANEL, PANEL_RADIUS))
	_pill_row.add_theme_constant_override(&"separation", PILL_GAP)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override(&"h_separation", GRID_GAP)
	_grid.add_theme_constant_override(&"v_separation", GRID_GAP)
	_scroll.add_child(_grid)
	_fade.texture = _fade_texture()
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	ShopItemPanel.pill(_back, UiPalette.HUD_PILL, UiPalette.HUD_INK)
	_back.text = "Voltar"
	_back.visible = not _in_tab
	_back.pressed.connect(Router.back)
	for node: Control in [_blur, _sheet, _line, _panel, _pill_row, _scroll, _fade, _coins, _back, _detail]:
		add_child(node)
	_detail.buy_pressed.connect(_buy)
	_filters.append(null)
	for category: ItemCategory in GameData.get_item_categories():
		if not _items_of(category).is_empty():
			_filters.append(category)
	for index: int in _filters.size():
		_pill_row.add_child(_make_pill(index))
	resized.connect(_layout)
	_layout()
	_show_filter(0)


func handle_back() -> bool:
	if _buying:
		return true
	if _detail.visible:
		_detail.close()
		return true
	return false


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x
	var top := insets[1] + SHEET_MIN_BELOW_SAFE
	if _in_tab:
		top = maxf(roundf(get_viewport_rect().size.y * SHEET_AT), top)
	var bottom := size.y
	if not _in_tab:
		bottom -= insets[3] + PANEL_SIDE + BACK_HEIGHT + BACK_GAP
		_place(_back, Rect2(PANEL_SIDE, bottom + BACK_GAP, width - PANEL_SIDE * 2.0, BACK_HEIGHT))
	_place(_blur, Rect2(0.0, 0.0, width, top))
	# A folha passa da página: a barra de abas fica por cima dela.
	_place(_sheet, Rect2(0.0, top, width, size.y - top + 2000.0))
	_place(_line, Rect2(0.0, top - LINE / 2.0, width, LINE))
	var panel := Rect2(PANEL_SIDE, top + PANEL_GAP, width - PANEL_SIDE * 2.0, bottom - top - PANEL_GAP)
	_place(_panel, panel)
	var inner := panel.grow_individual(-INNER_SIDE, 0.0, -INNER_SIDE, 0.0)
	_place(_pill_row, Rect2(inner.position.x, panel.position.y + PILL_TOP, inner.size.x, PILL_HEIGHT))
	var grid := Rect2(inner.position.x, panel.position.y + GRID_TOP, inner.size.x, panel.size.y - GRID_TOP - GRID_BOTTOM)
	_place(_scroll, grid)
	_place(_fade, Rect2(grid.position.x, grid.end.y - FADE, grid.size.x, FADE))
	var coins := HubCoins.SIZE * COINS_ZOOM
	_place(_coins, Rect2(Vector2((width - coins.x) / 2.0, top + COINS_DROP - coins.y / 2.0), coins))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


static func _fade_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(UiPalette.HUD_BAR_PANEL, 0.0))
	gradient.set_color(1, UiPalette.HUD_BAR_PANEL)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	texture.width = 4
	texture.height = 64
	return texture


func _make_pill(index: int) -> Button:
	var pill := Button.new()
	var category := _filters[index]
	pill.text = ALL_TEXT if category == null else category.name
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = SIZE_EXPAND_FILL
	pill.focus_mode = FOCUS_NONE
	pill.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	pill.clip_text = true
	var style := ShopItemCard.flat(UiPalette.HUD_PILL, roundi(PILL_HEIGHT / 2.0))
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		pill.add_theme_stylebox_override(state, style)
	pill.add_theme_font_override(&"font", ShopItemCard.BOLD)
	pill.add_theme_font_size_override(&"font_size", PILL_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		pill.add_theme_color_override(state, UiPalette.HUD_INK)
	pill.pressed.connect(_show_filter.bind(index))
	return pill


func _items_of(category: ItemCategory) -> Array[Item]:
	var items: Array[Item] = []
	for item: Item in GameData.get_items():
		if (category == null or item.item_category_id == category.id) and item.for_sale() and item.required_badges <= Session.player.badges:
			items.append(item)
	return items


func _show_filter(index: int) -> void:
	_filter = index
	for pill_index: int in _pill_row.get_child_count():
		(_pill_row.get_child(pill_index) as Control).modulate.a = 1.0 if pill_index == index else PILL_OFF_ALPHA
	for card: Node in _grid.get_children():
		_grid.remove_child(card)
		card.queue_free()
	for item: Item in _items_of(_filters[index]):
		var card := ShopItemCard.make(item)
		card.pressed.connect(_open_detail.bind(item))
		_grid.add_child(card)
	_scroll.scroll_vertical = 0
	_refresh()


func _open_detail(item: Item) -> void:
	_detail.open(item)
	_refresh()


func _buy(item_id: int) -> void:
	_buying = true
	_back.disabled = true
	_refresh()
	var result: Result = await Session.buy_item(item_id)
	_buying = false
	_back.disabled = false
	_refresh()
	_detail.show_message(PURCHASED_MESSAGE if result.ok else result.error, not result.ok)


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	_coins.set_coins(player.coins)
	for card: ShopItemCard in _grid.get_children():
		card.set_affordable(player.coins >= card.item.price)
	if _detail.item != null:
		_detail.set_state(player.quantity_of(_detail.item.id), player.coins >= _detail.item.price, _buying)
