class_name AlertMarker
extends Node2D

## O ícone em cima do Ecobeast hostil (hostile-creatures/02): o "!" amarelo do aviso, o
## "!" vermelho da perseguição e o "?" da desistência, em pixels da arte, subindo e
## descendo 1 pixel como o `QuestMarker`.

enum Kind { WARN, CHASE, LOST }

const BOB_SECONDS := 1.2
const BOB_PIXELS := 1.0
const POP_SECONDS := 0.15
const POP_PIXELS := 2.0
const BANG: Array[String] = ["XX", "XX", "XX", "XX", "XX", "..", "XX", "XX"]
const QUESTION: Array[String] = [".XXX.", "XX.XX", "...XX", "..XX.", "..XX.", ".....", "..XX.", "..XX."]

var _kind := Kind.WARN
var _time := 0.0
var _pop_left := 0.0
var _base_y := 0.0
var _top := 0.0


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func glyph_of(kind: Kind) -> Array[String]:
	return QUESTION if kind == Kind.LOST else BANG


## Com o contorno de 1 pixel em volta.
static func size_of(kind: Kind) -> Vector2i:
	var glyph := glyph_of(kind)
	return Vector2i(glyph[0].length() + 2, glyph.size() + 2)


func set_kind(kind: Kind) -> void:
	if kind == _kind:
		return
	_kind = kind
	_pop_left = POP_SECONDS
	_place()
	queue_redraw()


## `top` é a distância do pé ao topo do desenho, em pixels da arte.
func set_top(top: float) -> void:
	_top = top
	_place()


func _place() -> void:
	var size := size_of(_kind)
	_base_y = -roundf(_top) - size.y - 2.0
	position = Vector2(-floorf(size.x / 2.0), _base_y)


func _process(delta: float) -> void:
	_time = fmod(_time + delta, BOB_SECONDS)
	_pop_left = maxf(0.0, _pop_left - delta)
	var pop := roundf(POP_PIXELS * _pop_left / POP_SECONDS)
	position.y = _base_y + roundf(sin(_time / BOB_SECONDS * TAU) * BOB_PIXELS) - pop


func _draw() -> void:
	var glyph := glyph_of(_kind)
	var colors := _colors()
	var cells: Array[Vector2i] = []
	for row: int in glyph.size():
		for column: int in glyph[row].length():
			if glyph[row][column] == "X":
				cells.append(Vector2i(column + 1, row + 1))
	for cell: Vector2i in cells:
		draw_rect(Rect2(cell - Vector2i.ONE, Vector2(3, 3)), colors[0])
	for cell: Vector2i in cells:
		var right := cell.x < glyph[cell.y - 1].length() and glyph[cell.y - 1][cell.x] == "X"
		draw_rect(Rect2(cell, Vector2.ONE), colors[1] if right else colors[2])


## Contorno, preenchimento e sombra, que fica na coluna da direita de cada traço.
func _colors() -> Array[Color]:
	match _kind:
		Kind.CHASE:
			return [UiPalette.ALERT_OUTLINE, UiPalette.ALERT_CHASE_FILL, UiPalette.ALERT_CHASE_SHADE]
		Kind.LOST:
			return [UiPalette.ALERT_LOST_OUTLINE, UiPalette.ALERT_LOST_FILL, UiPalette.ALERT_LOST_SHADE]
	return [UiPalette.ALERT_OUTLINE, UiPalette.ALERT_WARN_FILL, UiPalette.ALERT_WARN_SHADE]
