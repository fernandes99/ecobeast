class_name ShopFeature
extends Control
## O banner de destaque da Loja azul (.specs/hub-start/22-shop-screen.md): um item à venda,
## com o ícone grande sobre os raios e o brilho da categoria, a etiqueta "DESTAQUE", o nome,
## a descrição e o botão dourado com o preço. Tocar no banner ou no botão abre o detalhe.
## Quando houver ofertas, elas usam o mesmo banner.

signal opened(item: Item)

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")

const HEIGHT := 300.0
const RADIUS := 32.0
const STEP := 8.0
const ICON := 160
const ICON_CENTER := Vector2(146.0, 150.0)
const GLOW := 300.0
const RAYS := 16
const RAY_RADIUS := 150.0
const RAY_ALPHA := 0.07
const SPARKS: Array[Vector3] = [
	Vector3(-96.0, -100.0, 15.0), Vector3(90.0, -74.0, 11.0),
	Vector3(80.0, 76.0, 13.0), Vector3(-78.0, 84.0, 9.0),
]
const SPARK_WAIST := 0.28
const INFO_LEFT := 300.0
const INFO_RIGHT := 28.0
const TAG_TOP := 34.0
const TAG_HEIGHT := 32.0
const TAG_FONT := 18
const TAG_TEXT := "DESTAQUE"
const NAME_TOP := 74.0
const NAME_FONT := 40
const NAME_HEIGHT := 56.0
const TEXT_TOP := 132.0
const TEXT_FONT := 21
const BUY_HEIGHT := 66.0
const BUY_BOTTOM := 30.0
const BUY_RADIUS := 22.0
const BUY_FONT := 30
const COIN_SIZE := 40.0

var item: Item = null

var _rays := Control.new()
var _glow := TextureRect.new()
var _icon_box := CenterContainer.new()
var _icon: ItemIcon = ICON_SCENE.instantiate()
var _tag := PanelContainer.new()
var _name := Label.new()
var _description := Label.new()
var _buy := Button.new()
var _price := Label.new()
var _press_position := Vector2.ZERO
var _is_pressing := false


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var back := Panel.new()
	back.mouse_filter = MOUSE_FILTER_IGNORE
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	back.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_GOLD, body, RADIUS, STEP))
	back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(back)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_glow)
	_rays.mouse_filter = MOUSE_FILTER_IGNORE
	_rays.draw.connect(_draw_rays)
	add_child(_rays)
	_icon_box.mouse_filter = MOUSE_FILTER_IGNORE
	_icon.icon_size = ICON
	_icon.mouse_filter = MOUSE_FILTER_IGNORE
	_icon_box.add_child(_icon)
	add_child(_icon_box)
	_build_tag()
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_name)
	ShopStyle.text(_description, TEXT_FONT, UiPalette.HUD_DIM, true)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.max_lines_visible = 2
	add_child(_description)
	ShopStyle.gold_button(_buy, BUY_RADIUS)
	var buy_row := ShopStyle.row(12)
	buy_row.add_child(ShopStyle.coin(COIN_SIZE))
	ShopStyle.text(_price, BUY_FONT, UiPalette.HUD_BROWN)
	buy_row.add_child(_price)
	_buy.add_child(buy_row)
	buy_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_buy.pressed.connect(func() -> void: opened.emit(item))
	add_child(_buy)
	resized.connect(_layout)


func set_item(shop_item: Item) -> void:
	item = shop_item
	_icon.set_item(item)
	_glow.texture = TeamShowcase._radial(ShopStyle.category_color(item.item_category_id))
	_name.text = item.name
	_description.text = item.description
	_price.text = NumberFormat.thousands(item.price)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_is_pressing = true
		_press_position = button.position
	elif _is_pressing:
		_is_pressing = false
		if not button.canceled and button.position.distance_to(_press_position) <= TapPanel.TAP_SLOP and item != null:
			opened.emit(item)


func _build_tag() -> void:
	_tag.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_GOLD
	style.set_corner_radius_all(roundi(TAG_HEIGHT / 2.0))
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.anti_aliasing = true
	_tag.add_theme_stylebox_override(&"panel", style)
	var label := Label.new()
	ShopStyle.text(label, TAG_FONT, UiPalette.HUD_BROWN)
	label.text = TAG_TEXT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tag.add_child(label)
	add_child(_tag)


func _layout() -> void:
	var info_width := size.x - INFO_LEFT - INFO_RIGHT
	_rays.position = Vector2.ZERO
	_rays.size = size
	_glow.size = Vector2(GLOW, GLOW)
	_glow.position = ICON_CENTER - _glow.size / 2.0
	_icon_box.size = Vector2(ICON, ICON)
	_icon_box.position = ICON_CENTER - _icon_box.size / 2.0
	_tag.size = Vector2(_tag.get_combined_minimum_size().x, TAG_HEIGHT)
	_tag.position = Vector2(INFO_LEFT, TAG_TOP)
	_name.position = Vector2(INFO_LEFT, NAME_TOP)
	_name.size = Vector2(info_width, NAME_HEIGHT)
	_description.position = Vector2(INFO_LEFT, TEXT_TOP)
	_description.size = Vector2(info_width, size.y - TEXT_TOP - BUY_BOTTOM - BUY_HEIGHT)
	_buy.position = Vector2(INFO_LEFT, size.y - BUY_BOTTOM - BUY_HEIGHT)
	_buy.size = Vector2(info_width, BUY_HEIGHT)


func _draw_rays() -> void:
	var ray := Color(UiPalette.HUD_ICE, RAY_ALPHA)
	var wedge := TAU / RAYS / 2.0
	for index: int in RAYS:
		var angle := TAU * index / RAYS
		_rays.draw_colored_polygon(PackedVector2Array([
			ICON_CENTER,
			ICON_CENTER + Vector2.from_angle(angle) * RAY_RADIUS,
			ICON_CENTER + Vector2.from_angle(angle + wedge) * RAY_RADIUS,
		]), ray)
	for spark: Vector3 in SPARKS:
		_draw_spark(ICON_CENTER + Vector2(spark.x, spark.y), spark.z)


## A faísca de 4 pontas, dourada.
func _draw_spark(center: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for index: int in 8:
		var reach := radius if index % 2 == 0 else radius * SPARK_WAIST
		points.append(center + Vector2.from_angle(TAU * index / 8.0 - PI / 2.0) * reach)
	_rays.draw_colored_polygon(points, UiPalette.HUD_COIN[0])
