class_name ShopItemCard
extends PanelContainer

signal buy_pressed(item_id: int)

const OWNED_TEXT := "Você tem %d"
const NAME_FONT := 26
const TEXT_FONT := 19
const PRICE_FONT := 24
const BUY_FONT := 24

var item: Item = null

@onready var _icon: ItemIcon = %Icon
@onready var _name_label: Label = %NameLabel
@onready var _description_label: Label = %DescriptionLabel
@onready var _price_label: Label = %PriceLabel
@onready var _owned_label: Label = %OwnedLabel
@onready var _buy_button: Button = %BuyButton


func _ready() -> void:
	HudPage.style_card(self)
	HudPage.add_icon_disc(_icon, _icon.icon_size)
	HudPage.style_text(_name_label, NAME_FONT, UiPalette.HUD_BROWN)
	HudPage.style_text(_description_label, TEXT_FONT, UiPalette.HUD_DARK, 0, false)
	HudPage.style_text(_price_label, PRICE_FONT, UiPalette.HUD_DARK)
	HudPage.style_text(_owned_label, TEXT_FONT, UiPalette.HUD_DARK, 0, false)
	HudPage.style_action(_buy_button, UiPalette.ACTION_COLORS[&"explore"][0])
	_buy_button.add_theme_font_size_override(&"font_size", BUY_FONT)
	_buy_button.pressed.connect(func() -> void: buy_pressed.emit(item.id))
	_icon.set_item(item)
	_name_label.text = item.name
	_description_label.text = item.description
	_price_label.text = str(item.price)


func set_state(owned: int, can_buy: bool) -> void:
	_owned_label.text = OWNED_TEXT % owned
	_buy_button.disabled = not can_buy
