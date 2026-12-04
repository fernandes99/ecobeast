class_name ElementIcon
extends PixelArtRect

const PATH := "res://assets/ui/elements/%s/icon.png"
const SMALL_PATH := "res://assets/ui/elements/%s/icon_small.png"
const ART_SIZE := 40
const SMALL_SIZE := 32

@export var icon_size: int = ART_SIZE:
	set(value):
		icon_size = value
		side = value

var _element_id := -1


## Para os botões do F1 e do F2: abaixo de 40 px, ou em múltiplos de 32 que não são de 40,
## vale a versão de 32×32 (element-icons/03).
static func texture_of(element_id: int, display_size: int = ART_SIZE) -> Texture2D:
	var element := GameData.get_element(element_id)
	if element == null:
		return null
	return _load_variant(element.slug, _uses_small(display_size))


static func filter_for(display_size: int) -> TextureFilter:
	var art := SMALL_SIZE if _uses_small(display_size) else ART_SIZE
	return TEXTURE_FILTER_NEAREST if display_size % art == 0 else TEXTURE_FILTER_LINEAR


static func _uses_small(display_size: int) -> bool:
	return display_size < ART_SIZE or (display_size % ART_SIZE != 0 and display_size % SMALL_SIZE == 0)


static func _load_variant(slug: String, small: bool) -> Texture2D:
	var path := (SMALL_PATH if small else PATH) % slug
	if not ResourceLoader.exists(path):
		path = PATH % slug
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _init() -> void:
	super()
	side = icon_size


func set_element(element_id: int) -> void:
	_element_id = element_id
	refit()


## A versão (40 ou 32) que, em pixels inteiros, fica mais perto do tamanho pedido (ui-pixel-scale/02).
func refit() -> void:
	var element := GameData.get_element(_element_id) if _element_id >= 0 else null
	var wanted: Texture2D = null
	if element != null:
		var big_error := absf(PixelSnap.zoom(self, float(icon_size) / ART_SIZE) * ART_SIZE - icon_size)
		var small_error := absf(PixelSnap.zoom(self, float(icon_size) / SMALL_SIZE) * SMALL_SIZE - icon_size)
		wanted = _load_variant(element.slug, small_error < big_error)
	if wanted != texture:
		texture = wanted
		return
	super()
