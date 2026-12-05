class_name PixelNinePatch
extends Control
## Uma peça de pixel art em 9-slice (.specs/hub-start/17-pixel-tab-bar.md): os cantos
## fixos, as bordas esticadas e o miolo esticado ou repetido, com cada pixel da arte em
## `zoom` unidades da tela. O tamanho do nó é o da peça já ampliada.

@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
## As margens do 9-slice em pixels da arte: esquerda, cima, direita e baixo.
@export var margins := Vector4i.ZERO:
	set(value):
		margins = value
		queue_redraw()
@export var zoom := 1.0:
	set(value):
		zoom = value
		queue_redraw()
## Repete o miolo, como a madeira do painel, em vez de esticar.
@export var tile_center := false:
	set(value):
		tile_center = value
		queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if texture == null or zoom <= 0.0:
		return
	var art := Vector2i(texture.get_size())
	var cols: Array[float] = [0.0, margins.x, art.x - margins.z, art.x]
	var rows: Array[float] = [0.0, margins.y, art.y - margins.w, art.y]
	var xs: Array[float] = [0.0, margins.x * zoom, size.x - margins.z * zoom, size.x]
	var ys: Array[float] = [0.0, margins.y * zoom, size.y - margins.w * zoom, size.y]
	for row: int in 3:
		for col: int in 3:
			var source := Rect2(cols[col], rows[row], cols[col + 1] - cols[col], rows[row + 1] - rows[row])
			var target := Rect2(xs[col], ys[row], xs[col + 1] - xs[col], ys[row + 1] - ys[row])
			if source.size.x <= 0.0 or source.size.y <= 0.0 or target.size.x <= 0.0 or target.size.y <= 0.0:
				continue
			if row == 1 and col == 1 and tile_center:
				_tile(source, target)
			else:
				draw_texture_rect_region(texture, target, source)


func _tile(source: Rect2, target: Rect2) -> void:
	var step := source.size * zoom
	var y := target.position.y
	while y < target.end.y:
		var x := target.position.x
		var height := minf(step.y, target.end.y - y)
		while x < target.end.x:
			var width := minf(step.x, target.end.x - x)
			draw_texture_rect_region(texture, Rect2(x, y, width, height), Rect2(source.position, Vector2(width, height) / zoom))
			x += step.x
		y += step.y
