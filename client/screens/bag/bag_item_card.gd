class_name BagItemCard
extends Button
## O cartão do item na grade da Mochila azul (.specs/hub-start/25-bag-screen.md): o cartão da
## Loja, com o "×N" na pílula escura embaixo no lugar do preço. Tocar abre o detalhe.

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")

const HEIGHT := 304.0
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
const COUNT_HEIGHT := 46.0
const COUNT_SIDE := 34.0
const COUNT_BOTTOM := 20.0
const COUNT_FONT := 28
const COUNT_EDGE_ALPHA := 0.55
const COUNT_TEXT := "×%d"

var item: Item = null

var _glow := TextureRect.new()
var _icon_box := CenterContainer.new()
var _name := Label.new()
var _count_pill := PanelContainer.new()
var _count := Label.new()


static func make(bag_item: Item, quantity: int) -> BagItemCard:
	var card := BagItemCard.new()
	card.item = bag_item
	card._build(quantity)
	return card


func _build(quantity: int) -> void:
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
	_count_pill.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_TRACK
	style.border_color = Color(color, COUNT_EDGE_ALPHA)
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(COUNT_HEIGHT / 2.0))
	style.anti_aliasing = true
	_count_pill.add_theme_stylebox_override(&"panel", style)
	ShopStyle.text(_count, COUNT_FONT, Color.WHITE)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.text = COUNT_TEXT % quantity
	_count_pill.add_child(_count)
	add_child(_count_pill)
	resized.connect(_layout)


func _layout() -> void:
	var width := size.x
	_glow.size = Vector2(GLOW, GLOW)
	_glow.position = Vector2(width / 2.0, ICON_CENTER) - _glow.size / 2.0
	_icon_box.position = Vector2(0.0, ICON_CENTER - ICON / 2.0)
	_icon_box.size = Vector2(width, ICON)
	_name.position = Vector2(NAME_SIDE, NAME_TOP)
	_name.size = Vector2(width - NAME_SIDE * 2.0, NAME_HEIGHT)
	_count_pill.position = Vector2(COUNT_SIDE, size.y - COUNT_BOTTOM - COUNT_HEIGHT)
	_count_pill.size = Vector2(width - COUNT_SIDE * 2.0, COUNT_HEIGHT)
