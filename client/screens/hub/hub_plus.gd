class_name HubPlus
extends Control
## O "+" dourado das cápsulas do topo da Home (hub-start/32, RF-04): a cruz é desenhada com
## duas barras, e não com a letra, para ficar no meio exato do círculo.

signal pressed

const SIDE := 32.0
const BORDER := 2
const BAR := Vector2(14.0, 4.0)
const PRESSED_DARKEN := 0.25


func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	size = custom_minimum_size
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for bar: Vector2 in [BAR, Vector2(BAR.y, BAR.x)]:
		var rect := ColorRect.new()
		rect.color = UiPalette.HUD_BROWN
		rect.size = bar
		rect.position = (custom_minimum_size - bar) / 2.0
		rect.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(rect)


## Desenhado à mão: o StyleBoxFlat redondo clareia a borda nos pontos de 90°.
func _draw() -> void:
	var center := Vector2.ONE * SIDE / 2.0
	draw_circle(center, SIDE / 2.0 - BORDER / 2.0, UiPalette.HUD_GOLD, true, -1.0, true)
	draw_circle(center, (SIDE - BORDER) / 2.0, UiPalette.HUD_COIN_EDGE, false, BORDER, true)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	modulate = Color.WHITE.darkened(PRESSED_DARKEN) if button.pressed else Color.WHITE
	if not button.pressed:
		accept_event()
		pressed.emit()
