class_name ShopItemCard
extends Button
## O cartão do item na grade da Loja do Figma (.specs/hub-start/16-figma-shop.md): o quadro
## com o ícone, o nome em até 2 linhas e o preço com a moeda. Tocar abre o detalhe.

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")
const BOLD := preload("res://ui/theme/fonts/nunito_bold.tres")
const COIN := preload("res://assets/ui/hud_icons/coin.png")

const SIZE := Vector2(148.0, 218.0)
const RADIUS := 24
const FRAME := Rect2(16.0, 16.0, 116.0, 94.0)
const FRAME_RADIUS := 16
const ICON := 64
const NAME := Rect2(8.0, 114.0, 132.0, 56.0)
const PRICE_TOP := 176.0
const PRICE_HEIGHT := 26.0
const COIN_SIZE := 24.0
const FONT := 18
const PRESSED_DARKEN := 0.05

var item: Item = null

var _price := Label.new()


static func make(shop_item: Item) -> ShopItemCard:
	var card := ShopItemCard.new()
	card.item = shop_item
	card._build()
	return card


static func flat(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	return style


static func ink(label: Label, font_size: int, color := UiPalette.HUD_INK) -> void:
	label.add_theme_font_override(&"font", BOLD)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = MOUSE_FILTER_IGNORE


func _build() -> void:
	custom_minimum_size = SIZE
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var normal := flat(UiPalette.HUD_CREAM, RADIUS)
	var pressed := flat(UiPalette.HUD_CREAM.darkened(PRESSED_DARKEN), RADIUS)
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, normal)
	add_theme_stylebox_override(&"pressed", pressed)
	add_theme_stylebox_override(&"hover_pressed", pressed)
	var frame := Panel.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override(&"panel", flat(UiPalette.HUD_BAR_PANEL, FRAME_RADIUS))
	frame.position = FRAME.position
	frame.size = FRAME.size
	add_child(frame)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	frame.add_child(center)
	var icon: ItemIcon = ICON_SCENE.instantiate()
	icon.icon_size = ICON
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	center.add_child(icon)
	icon.set_item(item)
	var name_label := Label.new()
	ink(name_label, FONT)
	name_label.text = item.name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.max_lines_visible = 2
	name_label.position = NAME.position
	name_label.size = NAME.size
	add_child(name_label)
	var price_row := HBoxContainer.new()
	price_row.mouse_filter = MOUSE_FILTER_IGNORE
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	price_row.add_theme_constant_override(&"separation", 3)
	price_row.position = Vector2(0.0, PRICE_TOP)
	price_row.size = Vector2(SIZE.x, PRICE_HEIGHT)
	add_child(price_row)
	var coin := TextureRect.new()
	coin.texture = COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.custom_minimum_size = Vector2(COIN_SIZE, COIN_SIZE)
	coin.size_flags_vertical = SIZE_SHRINK_CENTER
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	price_row.add_child(coin)
	ink(_price, FONT)
	_price.text = NumberFormat.thousands(item.price)
	price_row.add_child(_price)


## Sem moedas para o item, o preço fica vermelho.
func set_affordable(affordable: bool) -> void:
	_price.add_theme_color_override(&"font_color", UiPalette.HUD_INK if affordable else UiPalette.DANGER)
