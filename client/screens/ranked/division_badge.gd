class_name DivisionBadge
extends Control
## O escudo da divisão (ranked-ladder/03): desenhado na cor da divisão do catálogo, com o aro
## escuro, o brilho no alto e o III, o II ou o I no meio.

const ROMAN: Array[String] = ["", "I", "II", "III"]
const CURVE_STEPS := 10

var _color := Color.WHITE
var _numeral := Label.new()


static func make(division_id: int, step: int, side: float) -> DivisionBadge:
	var badge := DivisionBadge.new()
	badge.custom_minimum_size = Vector2(side, side * 1.12)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge._numeral = RankedStyle.label("", roundi(side * 0.34), Color.WHITE)
	badge._numeral.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge._numeral.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge._numeral.add_theme_constant_override(&"outline_size", maxi(4, roundi(side * 0.07)))
	badge._numeral.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	badge._numeral.offset_bottom = -side * 0.1
	badge.add_child(badge._numeral)
	badge.set_division(division_id, step)
	return badge


func set_division(division_id: int, step: int) -> void:
	var row := GameData.ranked_division(division_id)
	_color = Color.from_string(String(row.get("color_hex", "")), UiPalette.HUD_DIM)
	_numeral.text = ROMAN[clampi(step, 0, ROMAN.size() - 1)]
	_numeral.add_theme_color_override(&"font_outline_color", _color.darkened(0.6))
	queue_redraw()


func _draw() -> void:
	var box := size
	draw_colored_polygon(_shield(box, 0.0), _color.darkened(0.55))
	draw_colored_polygon(_shield(box, box.x * 0.07), _color)
	draw_colored_polygon(_shield(box, box.x * 0.15), _color.lightened(0.18))
	var inset := box.x * 0.15
	var band := box.y * 0.4
	var top := PackedVector2Array()
	for point: Vector2 in _shield(box, inset):
		if point.y < band:
			top.append(point)
	top.append(Vector2(box.x - inset, band))
	top.append(Vector2(inset, band))
	draw_colored_polygon(top, Color(Color.WHITE, 0.2))


## O contorno do escudo, encolhido `inset` pixels para dentro.
static func _shield(box: Vector2, inset: float) -> PackedVector2Array:
	var left := inset
	var right := box.x - inset
	var top := box.y * 0.1 + inset
	var shoulder := box.y * 0.52
	var tip := Vector2(box.x / 2.0, box.y - inset * 1.25)
	var points := PackedVector2Array()
	points.append(Vector2(left, top))
	for i: int in range(1, CURVE_STEPS):
		var t := float(i) / CURVE_STEPS
		points.append(Vector2(lerpf(left, right, t), top - box.y * 0.08 * sin(t * PI)))
	points.append(Vector2(right, top))
	points.append(Vector2(right, shoulder))
	for i: int in range(1, CURVE_STEPS + 1):
		var t := float(i) / CURVE_STEPS
		var control := Vector2(right, box.y * 0.82)
		points.append(Vector2(right, shoulder).lerp(control, t).lerp(control.lerp(tip, t), t))
	for i: int in range(CURVE_STEPS - 1, 0, -1):
		var t := float(i) / CURVE_STEPS
		var control := Vector2(left, box.y * 0.82)
		points.append(Vector2(left, shoulder).lerp(control, t).lerp(control.lerp(tip, t), t))
	points.append(Vector2(left, shoulder))
	return points
