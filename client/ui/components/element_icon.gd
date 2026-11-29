class_name ElementIcon
extends TextureRect

const PATH := "res://assets/ui/elements/%s/icon.png"
const ART_SIZE := 40

@export var icon_size: int = ART_SIZE:
	set(value):
		icon_size = value
		_apply_size()


static func texture_of(element_id: int) -> Texture2D:
	var element := GameData.get_element(element_id)
	if element == null or not ResourceLoader.exists(PATH % element.slug):
		return null
	return load(PATH % element.slug) as Texture2D


static func filter_for(display_size: int) -> TextureFilter:
	return TEXTURE_FILTER_NEAREST if display_size % ART_SIZE == 0 else TEXTURE_FILTER_LINEAR


func _init() -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = MOUSE_FILTER_IGNORE
	_apply_size()


func set_element(element_id: int) -> void:
	texture = texture_of(element_id)


func _apply_size() -> void:
	custom_minimum_size = Vector2(icon_size, icon_size)
	texture_filter = filter_for(icon_size)
