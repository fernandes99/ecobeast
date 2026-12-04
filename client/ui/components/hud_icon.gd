class_name HudIcon
extends Control
## Um ícone da HUD desenhado por código (.specs/hub-start/11-hud-code.md), sem o contorno
## preto grosso dos pacotes: cada parte tem só uma borda fina na própria cor. Cada ícone é
## desenhado no tamanho de base dele e esticado para o tamanho do nó.

enum Kind { COIN, PLUS, GEAR, CLIPBOARD, ALERT }

const BASE: Dictionary[Kind, float] = {
	Kind.COIN: 36.0,
	Kind.PLUS: 36.0,
	Kind.GEAR: 40.0,
	Kind.CLIPBOARD: 46.0,
	Kind.ALERT: 40.0,
}
const GEAR_TEETH := 8

var kind := Kind.COIN


static func make(icon_kind: Kind, side: float) -> HudIcon:
	var icon := HudIcon.new()
	icon.kind = icon_kind
	icon.custom_minimum_size = Vector2(side, side)
	icon.size = Vector2(side, side)
	icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var base := BASE[kind]
	var zoom := minf(size.x, size.y) / base
	var origin := (size - Vector2(base, base) * zoom) / 2.0
	draw_set_transform(origin, 0.0, Vector2(zoom, zoom))
	match kind:
		Kind.COIN:
			_draw_coin(base)
		Kind.PLUS:
			_draw_plus(base)
		Kind.GEAR:
			_draw_gear(base)
		Kind.CLIPBOARD:
			_draw_clipboard(origin, zoom)
		Kind.ALERT:
			_draw_alert(base)


func _box(colors: Array[Color], rect: Rect2, corner: float, outline: float, edge: Color) -> void:
	var style := HudStyleBox.make(colors, corner, outline)
	style.outline_color = edge
	style.draw(get_canvas_item(), rect)


## O aro dourado e o miolo com o degradê invertido, que parece afundado, e um brilho.
func _draw_coin(base: float) -> void:
	var r := base / 2.0
	_box(UiPalette.HUD_COIN, Rect2(0, 0, base, base), r, 1.5, UiPalette.HUD_COIN_EDGE)
	var inner := r - 7.0
	_box(UiPalette.HUD_COIN_INNER, Rect2(Vector2(7, 7), Vector2(inner, inner) * 2.0), inner, 0.0, Color.TRANSPARENT)
	draw_arc(Vector2(r, r), r - 12.0, PI * 1.1, PI * 1.55, 12, Color(1, 1, 1, 0.75), 3.0, true)


## O "+" branco com a sombra leve embaixo.
func _draw_plus(base: float) -> void:
	var center := Vector2(base, base) / 2.0
	var arm := 8.0
	for shadow: bool in [true, false]:
		var at := center + (Vector2(0, 2) if shadow else Vector2.ZERO)
		var color := UiPalette.HUD_PLUS_SHADOW if shadow else Color.WHITE
		draw_line(at - Vector2(arm, 0), at + Vector2(arm, 0), color, 5.0, true)
		draw_line(at - Vector2(0, arm), at + Vector2(0, arm), color, 5.0, true)
		for end: Vector2 in [Vector2(arm, 0), Vector2(-arm, 0), Vector2(0, arm), Vector2(0, -arm)]:
			draw_circle(at + end, 2.5, color, true, -1.0, true)


## Os dentes em cinza-azulado, mais escuros embaixo, e o furo do meio na cor do botão.
func _draw_gear(base: float) -> void:
	var center := Vector2(base, base) / 2.0
	var outer := 16.0
	var inner := 12.0
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for tooth: int in GEAR_TEETH:
		var angle_base := TAU * tooth / GEAR_TEETH
		for step: Vector2 in [Vector2(-0.30, inner), Vector2(-0.20, outer), Vector2(0.20, outer), Vector2(0.30, inner)]:
			var angle := angle_base + step.x * TAU / GEAR_TEETH * 1.2
			var point := center + Vector2(cos(angle), sin(angle)) * step.y
			points.append(point)
			colors.append(UiPalette.HUD_GEAR_TOP.lerp(UiPalette.HUD_GEAR_BOTTOM, (point.y - center.y + outer) / (outer * 2.0)))
	draw_polygon(points, colors)
	var edge := points.duplicate()
	edge.append(points[0])
	draw_polyline(edge, UiPalette.HUD_GEAR_EDGE, 1.5, true)
	draw_circle(center, 5.5, UiPalette.HUD_BODY[1], true, -1.0, true)
	draw_circle(center, 5.5, UiPalette.HUD_GEAR_EDGE, false, 1.5, true)


## A prancha, a folha clara com as linhas, o prendedor em cima e o visto verde. O desenho
## é de 60 px, reduzido e centralizado nos 46 da base.
func _draw_clipboard(origin: Vector2, zoom: float) -> void:
	draw_set_transform(origin + Vector2(-1.4, -0.6) * zoom, 0.0, Vector2.ONE * 0.8 * zoom)
	_box(UiPalette.HUD_BOARD, Rect2(9, 6, 42, 52), 7.0, 1.5, UiPalette.HUD_BOARD_EDGE)
	_box(UiPalette.HUD_PAPER, Rect2(14, 13, 32, 40), 4.0, 0.0, Color.TRANSPARENT)
	for line: int in 3:
		var y := 24.0 + line * 8.0
		draw_line(Vector2(19, y), Vector2(41 - line * 5, y), UiPalette.HUD_PAPER_LINE, 3.0, true)
	_box(UiPalette.HUD_CLIP, Rect2(20, 1, 20, 12), 4.0, 1.5, UiPalette.HUD_GEAR_EDGE)
	var check := PackedVector2Array([Vector2(34, 46), Vector2(40, 52), Vector2(52, 37)])
	draw_polyline(check, UiPalette.HUD_CHECK_EDGE, 7.0, true)
	draw_polyline(check, UiPalette.HUD_CHECK, 4.0, true)


## O círculo vermelho com a borda branca e o ponto de exclamação.
func _draw_alert(base: float) -> void:
	var r := base / 2.0
	_box(UiPalette.HUD_ALERT, Rect2(0, 0, base, base), r, 2.5, Color.WHITE)
	draw_line(Vector2(r, r - 9.0), Vector2(r, r + 2.0), Color.WHITE, 5.0, true)
	draw_circle(Vector2(r, r - 9.0), 2.5, Color.WHITE, true, -1.0, true)
	draw_circle(Vector2(r, r + 8.0), 3.0, Color.WHITE, true, -1.0, true)
