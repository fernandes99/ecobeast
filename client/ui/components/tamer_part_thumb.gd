class_name TamerPartThumb
extends Control
## A miniatura de uma peça (.specs/tamer-appearance/06-blue-editor.md): o Domador parado de
## frente, vestindo a aparência dada, recortado na parte do corpo do lugar, no maior zoom
## inteiro que cabe.

## O recorte no quadro de 48×48, com o pé do Domador em (24, 48).
const REGIONS: Dictionary[String, Rect2i] = {
	"body": Rect2i(11, 8, 26, 41),
	"face": Rect2i(12, 12, 24, 22),
	"hair": Rect2i(11, 8, 26, 26),
	"headwear": Rect2i(11, 8, 26, 26),
	"top": Rect2i(14, 29, 20, 16),
	"bottom": Rect2i(15, 36, 18, 12),
	"shoes": Rect2i(15, 41, 18, 8),
}
const FOOT := Vector2(24.0, 48.0)
const MAX_ZOOM := 5.0

var _region := REGIONS["body"]
var _tamer := TamerSprite.new()


func _init() -> void:
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	_tamer.stop()
	add_child(_tamer)
	resized.connect(_fit)


func set_look(appearance: TamerAppearance, region_key: String) -> void:
	_region = REGIONS.get(region_key, REGIONS["body"])
	_tamer.set_appearance(appearance)
	_tamer.stop()
	_fit()


func _enter_tree() -> void:
	_fit()


func _fit() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var wanted := minf(floorf(minf(size.x / _region.size.x, size.y / _region.size.y)), MAX_ZOOM)
	var zoom := PixelSnap.zoom(self, maxf(wanted, 1.0))
	_tamer.scale = Vector2(zoom, zoom)
	var center := Vector2(_region.position) + Vector2(_region.size) / 2.0
	_tamer.position = (size / 2.0 - (center - FOOT) * zoom).round()
