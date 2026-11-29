class_name ExploreShowcase
extends RefCounted

## Uma paisagem da apresentação do mapa sorteado (explore-intro/01): um mapa do gerador
## recortado, a janela que a câmera atravessa e a parte do dia em que ela aparece.

var slug := ""
var title := ""
## O slug da parte do dia (`day_phases`).
var day_part := ""
## A janela sem a margem, em colunas da tela (`q + floor(r / 2)`) e linhas (`r`).
var window := Rect2i()
var map: ExplorationMap = null


static func from_dict(data: Dictionary) -> ExploreShowcase:
	var showcase := ExploreShowcase.new()
	showcase.slug = DictFields.get_string(data, "slug")
	showcase.title = DictFields.get_string(data, "title")
	showcase.day_part = DictFields.get_string(data, "day_part")
	var rect: Variant = data.get("window")
	if rect is Dictionary:
		showcase.window = Rect2i(
			DictFields.get_int(rect, "col"),
			DictFields.get_int(rect, "row"),
			DictFields.get_int(rect, "cols"),
			DictFields.get_int(rect, "rows"),
		)
	var map_data: Variant = data.get("map")
	if map_data is Dictionary:
		showcase.map = ExplorationMap.from_dict(map_data)
	return showcase


static func list_from(items: Array) -> Array[ExploreShowcase]:
	var showcases: Array[ExploreShowcase] = []
	for item: Variant in items:
		if item is Dictionary:
			var showcase := from_dict(item)
			if showcase.map != null and showcase.window.has_area():
				showcases.append(showcase)
	return showcases
