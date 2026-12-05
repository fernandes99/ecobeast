extends Control

const CardScene := preload("res://screens/shop/shop_item_card.tscn")

const TAB_HEIGHT := 64.0
const TAB_FONT := 24
const PURCHASED_MESSAGE := "Item comprado!"

var _categories: Array[ItemCategory] = []
var _buying: bool = false

## Numa aba do Hub, a tela fica sem o Voltar (hub-start/03).
var _in_tab: bool = false
var _coins := HubCoins.new()

@onready var _top_bar: HBoxContainer = %TopBar
@onready var _title_space: Control = %TitleSpace
@onready var _title: Label = %Title
@onready var _tab_row: HBoxContainer = %TabRow
@onready var _scroll: ScrollContainer = %Scroll
@onready var _item_list: VBoxContainer = %ItemList
@onready var _message: Label = %Message
@onready var _back_button: Button = %BackButton


func setup(params: Dictionary) -> void:
	_in_tab = params.get("in_tab", false)


func _ready() -> void:
	HudPage.add_background(self)
	HudPage.style_title(_title)
	_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coins.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_top_bar.add_child(_coins)
	_title_space.custom_minimum_size.x = HubCoins.SIZE.x
	HudPage.style_tab(_back_button, false)
	_back_button.visible = not _in_tab
	_back_button.pressed.connect(Router.back)
	for category: ItemCategory in GameData.get_item_categories():
		if not _items_of(category).is_empty():
			_tab_row.add_child(_make_tab(category, _categories.size()))
			_categories.append(category)
	if not _categories.is_empty():
		_show_tab(0)


func handle_back() -> bool:
	return _buying


func _make_tab(category: ItemCategory, index: int) -> Button:
	var tab := Button.new()
	tab.text = category.name
	tab.custom_minimum_size = Vector2(0.0, TAB_HEIGHT)
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_theme_font_size_override(&"font_size", TAB_FONT)
	tab.pressed.connect(_show_tab.bind(index))
	return tab


func _items_of(category: ItemCategory) -> Array[Item]:
	var items: Array[Item] = []
	for item: Item in GameData.get_items():
		if item.item_category_id == category.id and item.for_sale() and item.required_badges <= Session.player.badges:
			items.append(item)
	return items


func _show_tab(index: int) -> void:
	if _buying:
		return
	for tab_index: int in _tab_row.get_child_count():
		var tab := _tab_row.get_child(tab_index) as Button
		HudPage.style_tab(tab, tab_index == index)
	for card: Node in _item_list.get_children():
		_item_list.remove_child(card)
		card.queue_free()
	for item: Item in _items_of(_categories[index]):
		var card: ShopItemCard = CardScene.instantiate()
		card.item = item
		card.buy_pressed.connect(_buy)
		_item_list.add_child(card)
	_scroll.scroll_vertical = 0
	_message.hide()
	_refresh()


func _buy(item_id: int) -> void:
	_buying = true
	_message.hide()
	_back_button.disabled = true
	_refresh()
	var result: Result = await Session.buy_item(item_id)
	_buying = false
	_back_button.disabled = false
	_refresh()
	if result.ok:
		_show_message(PURCHASED_MESSAGE, false)
	else:
		_show_message(result.error, true)


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	_coins.set_coins(player.coins)
	for card: ShopItemCard in _item_list.get_children():
		card.set_state(player.quantity_of(card.item.id), not _buying and player.coins >= card.item.price)


func _show_message(text: String, failed: bool) -> void:
	_message.text = text
	HudPage.style_message(_message, failed)
	_message.show()
