class_name ShopItemCard
extends Button
## O cartão do item na grade da Loja azul (.specs/hub-start/22-shop-screen.md): o contorno e
## o degradê na cor da categoria, o ícone grande sobre um brilho, o nome em até 2 linhas, o
## preço na pílula escura e o "×N" de quantos o Domador tem. Tocar abre o detalhe. Um item
## com preço nas duas moedas mostra o das Pérolas numa etiqueta no canto (premium-currency/03).

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")

const HEIGHT := 320.0
const RADIUS := 26.0
const STEP := 7.0
const TINT := 0.42
const ICON := 128
const ICON_CENTER := 96.0
const GLOW := 160.0
const NAME_TOP := 166.0
const NAME_HEIGHT := 58.0
const NAME_SIDE := 10.0
const NAME_FONT := 24
const PRICE_HEIGHT := 50.0
const PRICE_SIDE := 18.0
const PRICE_BOTTOM := 22.0
const PRICE_FONT := 26
const COIN_SIZE := 32.0
const OWNED_FONT := 17
const OWNED_HEIGHT := 30.0
const OWNED_INSET := 12.0
const OWNED_TEXT := "×%d"
const PEARL_CHIP_ICON := 24.0

var item: Item = null
## A moeda do preço da pílula de baixo.
var currency := &"coins"

var _glow := TextureRect.new()
var _icon_box := CenterContainer.new()
var _name := Label.new()
var _price_pill := PanelContainer.new()
var _price := Label.new()
var _owned_pill := PanelContainer.new()
var _owned := Label.new()
var _pearl_chip := PanelContainer.new()
var _pearl_price := Label.new()


static func make(shop_item: Item, pearls_first := false) -> ShopItemCard:
	var card := ShopItemCard.new()
	card.item = shop_item
	card.currency = &"pearls" if shop_item.for_pearls() and (pearls_first or not shop_item.for_sale()) else &"coins"
	card._build()
	return card


func _build() -> void:
	custom_minimum_size.y = HEIGHT
	size_flags_horizontal = SIZE_EXPAND_FILL
	var color := ShopStyle.category_color(item.item_category_id)
	var body: Array[Color] = [UiPalette.HUD_NAVY.lerp(color, TINT), UiPalette.HUD_NAVY, UiPalette.HUD_NAVY]
	var normal := ShopStyle.card_box(color, body, RADIUS, STEP)
	var down := ShopStyle.card_box(color, body, RADIUS, STEP)
	down.shift = Vector2(0, 2)
	ShopStyle.style_button(self, normal, down)
	_glow.texture = TeamShowcase._radial(color)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_glow)
	_icon_box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_icon_box)
	var picture: ItemIcon = ICON_SCENE.instantiate()
	picture.icon_size = ICON
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	_icon_box.add_child(picture)
	picture.set_item(item)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	_name.text = item.name
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.max_lines_visible = 2
	add_child(_name)
	_price_pill.mouse_filter = MOUSE_FILTER_IGNORE
	_price_pill.add_theme_stylebox_override(&"panel", _pill_style(UiPalette.HUD_TRACK, PRICE_HEIGHT))
	var price_row := ShopStyle.row(8)
	price_row.add_child(ShopStyle.coin(COIN_SIZE, ShopStyle.currency_icon(currency)))
	ShopStyle.text(_price, PRICE_FONT, Color.WHITE)
	_price.text = NumberFormat.thousands(price())
	price_row.add_child(_price)
	_price_pill.add_child(price_row)
	add_child(_price_pill)
	_owned_pill.mouse_filter = MOUSE_FILTER_IGNORE
	var owned_style := _pill_style(UiPalette.HUD_COIN_FILL, OWNED_HEIGHT)
	owned_style.content_margin_left = 9
	owned_style.content_margin_right = 9
	_owned_pill.add_theme_stylebox_override(&"panel", owned_style)
	ShopStyle.text(_owned, OWNED_FONT, UiPalette.HUD_ICE)
	_owned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_owned_pill.add_child(_owned)
	_owned_pill.hide()
	add_child(_owned_pill)
	_pearl_chip.mouse_filter = MOUSE_FILTER_IGNORE
	var chip_style := _pill_style(UiPalette.HUD_COIN_FILL, OWNED_HEIGHT)
	chip_style.content_margin_left = 6
	chip_style.content_margin_right = 10
	_pearl_chip.add_theme_stylebox_override(&"panel", chip_style)
	var chip_row := ShopStyle.row(4)
	chip_row.add_child(ShopStyle.coin(PEARL_CHIP_ICON, ShopStyle.PEARL))
	ShopStyle.text(_pearl_price, OWNED_FONT, UiPalette.HUD_ICE)
	_pearl_price.text = NumberFormat.thousands(item.pearl_price)
	chip_row.add_child(_pearl_price)
	_pearl_chip.add_child(chip_row)
	_pearl_chip.visible = currency == &"coins" and item.for_pearls()
	add_child(_pearl_chip)
	resized.connect(_layout)


func price() -> int:
	return item.pearl_price if currency == &"pearls" else item.price


## O "×N" some sem nenhum; sem saldo para o item, o preço fica vermelho.
func set_state(owned: int, affordable: bool) -> void:
	_owned.text = OWNED_TEXT % owned
	_owned_pill.visible = owned > 0
	_price.add_theme_color_override(&"font_color", Color.WHITE if affordable else UiPalette.HUD_DOWN)
	_layout()


func _layout() -> void:
	var width := size.x
	_glow.size = Vector2(GLOW, GLOW)
	_glow.position = Vector2(width / 2.0, ICON_CENTER) - _glow.size / 2.0
	_icon_box.position = Vector2(0.0, ICON_CENTER - ICON / 2.0)
	_icon_box.size = Vector2(width, ICON)
	_name.position = Vector2(NAME_SIDE, NAME_TOP)
	_name.size = Vector2(width - NAME_SIDE * 2.0, NAME_HEIGHT)
	_price_pill.position = Vector2(PRICE_SIDE, size.y - PRICE_BOTTOM - PRICE_HEIGHT)
	_price_pill.size = Vector2(width - PRICE_SIDE * 2.0, PRICE_HEIGHT)
	var owned := _owned_pill.get_combined_minimum_size()
	_owned_pill.size = Vector2(owned.x, OWNED_HEIGHT)
	_owned_pill.position = Vector2(width - OWNED_INSET - _owned_pill.size.x, OWNED_INSET)
	var chip := _pearl_chip.get_combined_minimum_size()
	_pearl_chip.size = Vector2(chip.x, OWNED_HEIGHT)
	_pearl_chip.position = Vector2(OWNED_INSET, OWNED_INSET)


static func _pill_style(color: Color, height: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(roundi(height / 2.0))
	style.anti_aliasing = true
	return style
