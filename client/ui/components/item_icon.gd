class_name ItemIcon
extends Control

const SPRITE_PATH := "res://assets/items/%s.png"
const INITIAL_SCALE := 0.45
const PIXEL_ART_MAX_WIDTH := 64

@export var icon_size: int = 128

var _item: Item = null
var _fill_color := Color.TRANSPARENT

@onready var _sprite: PixelArtRect = %Sprite
@onready var _initial: Label = %Initial


func _ready() -> void:
	_sprite.side = icon_size
	_sprite.minimum_size_changed.connect(_fit_to_sprite)
	_initial.add_theme_font_size_override(&"font_size", roundi(icon_size * INITIAL_SCALE))
	_refresh()


func _draw() -> void:
	if _fill_color.a > 0.0:
		draw_circle(size / 2.0, minf(size.x, size.y) / 2.0, _fill_color, true, -1.0, true)


func set_item(item: Item) -> void:
	_item = item
	if is_node_ready():
		_refresh()


func _refresh() -> void:
	_fill_color = Color.TRANSPARENT
	_sprite.visible = false
	_initial.text = ""
	if _item != null:
		var path := SPRITE_PATH % _item.slug
		if ResourceLoader.exists(path):
			var texture := load(path) as Texture2D
			_sprite.snap = texture.get_width() <= PIXEL_ART_MAX_WIDTH
			_sprite.texture = texture
			_sprite.visible = true
		else:
			_show_placeholder()
	_fit_to_sprite()
	queue_redraw()


## O ícone tem o tamanho do desenho em pixels inteiros (ui-pixel-scale/02).
func _fit_to_sprite() -> void:
	custom_minimum_size = _sprite.custom_minimum_size if _sprite.visible else Vector2(icon_size, icon_size)


func _show_placeholder() -> void:
	var category := GameData.get_row("item_categories", _item.item_category_id)
	_fill_color = UiPalette.ITEM_CATEGORY_COLORS.get(category["slug"], UiPalette.SURFACE_RAISED)
	_initial.text = _item.name.left(1).to_upper()
