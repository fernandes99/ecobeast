class_name ElementIcon
extends TextureRect

const PATH := "res://assets/ui/elements/%s/icon.png"
const SMALL_PATH := "res://assets/ui/elements/%s/icon_small.png"
const ART_SIZE := 40
const SMALL_SIZE := 32

@export var icon_size: int = ART_SIZE:
	set(value):
		icon_size = value
		_apply_size()

var _element_id := -1


## Abaixo de 40 px, ou em múltiplos de 32 que não são de 40, vale a versão de 32×32 (element-icons/03).
static func texture_of(element_id: int, display_size: int = ART_SIZE) -> Texture2D:
	var element := GameData.get_element(element_id)
	if element == null:
		return null
	var path := (SMALL_PATH if _uses_small(display_size) else PATH) % element.slug
	if not ResourceLoader.exists(path):
		path = PATH % element.slug
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func filter_for(display_size: int) -> TextureFilter:
	var art := SMALL_SIZE if _uses_small(display_size) else ART_SIZE
	return TEXTURE_FILTER_NEAREST if display_size % art == 0 else TEXTURE_FILTER_LINEAR


static func _uses_small(display_size: int) -> bool:
	return display_size < ART_SIZE or (display_size % ART_SIZE != 0 and display_size % SMALL_SIZE == 0)


func _init() -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = MOUSE_FILTER_IGNORE
	_apply_size()


func set_element(element_id: int) -> void:
	_element_id = element_id
	texture = texture_of(element_id, icon_size)


func _apply_size() -> void:
	custom_minimum_size = Vector2(icon_size, icon_size)
	texture_filter = filter_for(icon_size)
	if _element_id >= 0:
		texture = texture_of(_element_id, icon_size)
