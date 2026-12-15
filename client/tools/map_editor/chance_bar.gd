class_name ChanceBar
extends Control
## Uma barra dividida pela chance de cada Ecobeast (editor-ui/04), com o rosto nos pedaços em que ele cabe.

const GAP := 2.0
const FACE_MARGIN := 2.0

var _parts: Array[Dictionary] = []


func _init(height: float = 6.0) -> void:
	custom_minimum_size.y = height
	mouse_filter = Control.MOUSE_FILTER_PASS


## Cada parte: `color`, `share` (0 a 100) e, opcional, `face` (Texture2D).
func set_parts(parts: Array[Dictionary]) -> void:
	_parts = parts
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiPalette.BACKGROUND_DEEP)
	var x := 0.0
	for part: Dictionary in _parts:
		var width := size.x * float(part.get("share", 0.0)) / 100.0
		if width <= 0.0:
			continue
		var rect := Rect2(x, 0.0, maxf(width - GAP, 1.0), size.y)
		draw_rect(rect, part.get("color", UiPalette.TEXT_SECONDARY))
		var face: Texture2D = part.get("face")
		var side := size.y - FACE_MARGIN * 2.0
		if face != null and side >= 12.0 and rect.size.x >= side + FACE_MARGIN * 2.0:
			draw_texture_rect(face, Rect2(rect.get_center() - Vector2(side, side) / 2.0, Vector2(side, side)), false)
		x += width
