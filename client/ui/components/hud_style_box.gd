class_name HudStyleBox
extends StyleBox
## Uma caixa da HUD desenhada por código (.specs/hub-start/11-hud-code.md): a sombra sólida,
## o contorno, o anel em degradê, o corpo em degradê vertical e o filete claro em cima.
## O corpo é desenhado em faixas horizontais, para o degradê de várias cores valer por
## inteiro, e a borda passa uma linha suavizada por fora. Os cantos são redondos ou
## chanfrados (cortados a 45°).

const ARC_STEPS := 8
## Quanto o chanfro encolhe a cada pixel para dentro, para o corte ficar paralelo: 2 - √2.
const CHAMFER_SHRINK := 0.5858

var body: Array[Color] = [Color.WHITE]
var outline_color := UiPalette.HUD_OUTLINE
var outline_width := 2.0
var radius := 12.0
## Com `chamfer`, o `radius` é o tamanho do corte do canto, e não o raio.
var chamfer := false
var ring: Array[Color] = []
var ring_width := 0.0
## O filete escuro entre o anel e o corpo; sem cor própria, é a do contorno.
var ring_outline := 0.0
var ring_outline_color := Color.TRANSPARENT
var highlight_color := Color.TRANSPARENT
var highlight_width := 0.0
var shadow_color := Color.TRANSPARENT
var shadow_offset := Vector2.ZERO
## Encolhe o desenho dentro do retângulo (o preenchimento da barra dentro do trilho).
var inset := 0.0
## Desloca o desenho (a face do botão apertado desce sobre a lateral).
var shift := Vector2.ZERO


static func make(colors: Array[Color], corner: float, outline: float = 2.0) -> HudStyleBox:
	var style := HudStyleBox.new()
	style.body = colors
	style.radius = corner
	style.outline_width = outline
	return style


func with_margins(horizontal: float, vertical: float) -> HudStyleBox:
	content_margin_left = horizontal
	content_margin_right = horizontal
	content_margin_top = vertical
	content_margin_bottom = vertical
	return self


func _draw(to_canvas_item: RID, area: Rect2) -> void:
	var rect := Rect2(area.position + shift, area.size).grow(-inset)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	if shadow_color.a > 0.0:
		_fill(to_canvas_item, Rect2(rect.position + shadow_offset, rect.size), radius, [shadow_color])
	var depth := 0.0
	if outline_width > 0.0:
		_fill(to_canvas_item, rect, radius, [outline_color])
		depth = outline_width
	if not ring.is_empty() and ring_width > 0.0:
		_fill(to_canvas_item, rect.grow(-depth), _corner_at(depth), ring)
		depth += ring_width
		if ring_outline > 0.0:
			var line := ring_outline_color if ring_outline_color.a > 0.0 else outline_color
			_fill(to_canvas_item, rect.grow(-depth), _corner_at(depth), [line])
			depth += ring_outline
	var inner := rect.grow(-depth)
	_fill(to_canvas_item, inner, _corner_at(depth), body)
	if highlight_width > 0.0 and highlight_color.a > 0.0:
		_top_line(to_canvas_item, inner, _corner_at(depth))


## O canto de uma camada `depth` pixels para dentro.
func _corner_at(depth: float) -> float:
	return radius - depth * (CHAMFER_SHRINK if chamfer else 1.0)


static func _corner(rect: Rect2, corner: float) -> float:
	return clampf(corner, 0.0, minf(rect.size.x, rect.size.y) / 2.0)


static func _sample(colors: Array[Color], t: float) -> Color:
	if colors.size() == 1:
		return colors[0]
	var at := clampf(t, 0.0, 1.0) * (colors.size() - 1)
	var index := mini(int(at), colors.size() - 2)
	return colors[index].lerp(colors[index + 1], at - index)


## A largura que o canto come em cada altura: 0 fora dos cantos.
func _indent(rect: Rect2, corner: float, y: float) -> float:
	var from_top := y - rect.position.y
	var from_bottom := rect.end.y - y
	var into := corner - minf(from_top, from_bottom)
	if into <= 0.0:
		return 0.0
	if chamfer:
		return into
	return corner - sqrt(maxf(corner * corner - into * into, 0.0))


static func _levels(rect: Rect2, corner: float, stops: int) -> PackedFloat32Array:
	var levels := PackedFloat32Array()
	for step: int in ARC_STEPS + 1:
		var offset := corner * (1.0 - cos(PI / 2.0 * step / ARC_STEPS))
		levels.append(rect.position.y + offset)
		levels.append(rect.end.y - offset)
	for stop: int in stops:
		levels.append(rect.position.y + rect.size.y * stop / maxf(stops - 1, 1))
	levels.sort()
	var unique := PackedFloat32Array()
	for y: float in levels:
		if unique.is_empty() or y - unique[-1] > 0.01:
			unique.append(clampf(y, rect.position.y, rect.end.y))
	return unique


func _fill(to: RID, rect: Rect2, corner: float, colors: Array[Color]) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var r := _corner(rect, corner)
	var levels := _levels(rect, r, colors.size())
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var tints := PackedColorArray()
	for y: float in levels:
		var indent := _indent(rect, r, y)
		left.append(Vector2(rect.position.x + indent, y))
		right.append(Vector2(rect.end.x - indent, y))
		tints.append(_sample(colors, (y - rect.position.y) / rect.size.y))
	for index: int in levels.size() - 1:
		var quad := PackedVector2Array([left[index], right[index], right[index + 1], left[index + 1]])
		var quad_colors := PackedColorArray([tints[index], tints[index], tints[index + 1], tints[index + 1]])
		RenderingServer.canvas_item_add_polygon(to, quad, quad_colors)
	var edge := PackedVector2Array()
	var edge_colors := PackedColorArray()
	for index: int in levels.size():
		edge.append(right[index])
		edge_colors.append(tints[index])
	for index: int in range(levels.size() - 1, -1, -1):
		edge.append(left[index])
		edge_colors.append(tints[index])
	edge.append(edge[0])
	edge_colors.append(edge_colors[0])
	RenderingServer.canvas_item_add_polyline(to, edge, edge_colors, 1.0, true)


## O filete claro do lado de dentro, de um canto de cima ao outro.
func _top_line(to: RID, rect: Rect2, corner: float) -> void:
	var half := highlight_width / 2.0
	var line := rect.grow(-half)
	var points := PackedVector2Array()
	if chamfer:
		var cut := maxf(_corner(rect, corner) - half * CHAMFER_SHRINK, 0.0)
		points.append_array([Vector2(line.position.x, line.position.y + cut), Vector2(line.position.x + cut, line.position.y),
				Vector2(line.end.x - cut, line.position.y), Vector2(line.end.x, line.position.y + cut)])
		RenderingServer.canvas_item_add_polyline(to, points, PackedColorArray([highlight_color]), highlight_width, true)
		return
	var r := maxf(_corner(rect, corner) - half, 0.0)
	var left_center := line.position + Vector2(r, r)
	var right_center := Vector2(line.end.x - r, line.position.y + r)
	for step: int in ARC_STEPS + 1:
		var angle := PI + PI / 2.0 * step / ARC_STEPS
		points.append(left_center + Vector2(cos(angle), sin(angle)) * r)
	for step: int in ARC_STEPS + 1:
		var angle := PI * 1.5 + PI / 2.0 * step / ARC_STEPS
		points.append(right_center + Vector2(cos(angle), sin(angle)) * r)
	RenderingServer.canvas_item_add_polyline(to, points, PackedColorArray([highlight_color]), highlight_width, true)
