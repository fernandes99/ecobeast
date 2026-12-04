class_name ElementIcon
extends PixelArtRect
## O ícone redondo de um Elemento, a arte em alta com o filtro suave (element-icons/04).

const PATH := "res://assets/ui/elements/%s/icon_hd.png"
const FILTER := TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
const DEFAULT_SIZE := 40

@export var icon_size: int = DEFAULT_SIZE:
	set(value):
		icon_size = value
		side = value


static func texture_of(element_id: int) -> Texture2D:
	var element := GameData.get_element(element_id)
	if element == null:
		return null
	var path := PATH % element.slug
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _init() -> void:
	super()
	snap = false
	side = icon_size


func set_element(element_id: int) -> void:
	texture = texture_of(element_id)
