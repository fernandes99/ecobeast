class_name PixelSnap
## A pixel art da interface em pixels reais inteiros (.specs/ui-pixel-scale/02-pixel-snap.md):
## a tela lógica de 720×1280 raramente cabe inteira na tela do aparelho.


## Quantos pixels reais cabem num pixel da tela lógica do nó.
static func screen_scale(item: CanvasItem) -> float:
	if not item.is_inside_tree():
		return 1.0
	return item.get_viewport().get_final_transform().get_scale().y


## Unidades lógicas por pixel da arte, o mais perto de `wanted`, com cada pixel da arte
## num número inteiro de pixels reais.
static func zoom(item: CanvasItem, wanted: float) -> float:
	var screen := screen_scale(item)
	return maxi(1, roundi(wanted * screen)) / screen
