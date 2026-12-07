class_name QuestMarker
extends Node2D

## O "!" em cima de um NPC com uma missão para oferecer (quest-markers/01), em pixels
## da arte, subindo e descendo 1 pixel por vez.

const FILL := UiPalette.ALERT_WARN_FILL
const SHADE := UiPalette.ALERT_WARN_SHADE
const OUTLINE := UiPalette.ALERT_OUTLINE
const BOB_SECONDS := 1.2
const BOB_PIXELS := 1.0
## Coluna, linha, largura e altura de cada parte do "!", com o contorno de 1 pixel em volta.
const BAR := Rect2i(1, 1, 2, 5)
const DOT := Rect2i(1, 7, 2, 2)
const SIZE := Vector2i(4, 10)

var _time := 0.0
var _base_y := 0.0


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## `top` é a distância do pé ao topo do desenho, em pixels da arte.
func set_top(top: float) -> void:
	_base_y = -roundf(top) - SIZE.y - 2.0
	position = Vector2(-SIZE.x / 2.0, _base_y)


func _process(delta: float) -> void:
	_time = fmod(_time + delta, BOB_SECONDS)
	position.y = _base_y + roundf(sin(_time / BOB_SECONDS * TAU) * BOB_PIXELS)


func _draw() -> void:
	for part: Rect2i in [BAR, DOT]:
		draw_rect(Rect2(part.grow(1)), OUTLINE)
	for part: Rect2i in [BAR, DOT]:
		draw_rect(Rect2(part), FILL)
		draw_rect(Rect2(part.position.x + 1, part.position.y, 1, part.size.y), SHADE)
