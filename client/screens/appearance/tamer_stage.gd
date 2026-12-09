class_name TamerStage
extends Control
## O palco da tela Aparência (.specs/tamer-appearance/06-blue-editor.md), no estilo do cartão
## do Perfil: o Domador grande sobre o brilho azul e a sombra no chão, as setas que giram,
## o arrasto que também gira e o dado no canto.

signal randomize_pressed

## As linhas da folha, na ordem do giro, e se cada uma é espelhada.
const TURNS: Array[Array] = [
	[SheetSprite.FRONT_ROW, false],
	[SheetSprite.LOWER_ROW, false],
	[SheetSprite.SIDE_ROW, false],
	[SheetSprite.UPPER_ROW, false],
	[SheetSprite.BACK_ROW, false],
	[SheetSprite.UPPER_ROW, true],
	[SheetSprite.SIDE_ROW, true],
	[SheetSprite.LOWER_ROW, true],
]
const RADIUS := 32
const EDGE := 3
const STEP := 8
const FLOOR_Y := 0.86
const TAMER_SCALE := 7.0
const GLOW := Vector2(420.0, 420.0)
const FLOOR_SHADOW := Vector2(86.0, 16.0)
const SHADOW_ALPHA := 0.45
const BUTTON := 64.0
const INSET := 18.0
const ARROW := Vector2(14.0, 26.0)
const ARROW_WIDTH := 5.0
## Quantos pixels de arrasto viram uma direção.
const DRAG_STEP := 48.0

var _fill := Panel.new()
var _base := TextureRect.new()
var _glow := TextureRect.new()
var _shadow := Control.new()
var _holder := Control.new()
var _tamer := TamerSprite.new()
var _frame := Panel.new()
var _left := Button.new()
var _right := Button.new()
var _dice := TamerEditorIcons.button(TamerEditorIcons.DICE, BUTTON)
var _turn := 0
var _drag := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var mask := StyleBoxFlat.new()
	mask.bg_color = Color.WHITE
	mask.set_corner_radius_all(RADIUS)
	mask.anti_aliasing = true
	_fill.add_theme_stylebox_override(&"panel", mask)
	_fill.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fill)
	_base.texture = TeamShowcase._vertical([UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(_base)
	_fill.add_child(_base)
	_glow.texture = TeamShowcase._radial(UiPalette.HUD_BLUE_BRIGHT)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.add_child(_glow)
	_shadow.mouse_filter = MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	_fill.add_child(_shadow)
	_holder.mouse_filter = MOUSE_FILTER_IGNORE
	_holder.texture_filter = TEXTURE_FILTER_NEAREST
	_holder.add_child(_tamer)
	_fill.add_child(_holder)
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = UiPalette.HUD_NAVY_DEEP
	frame.set_border_width_all(EDGE)
	frame.border_width_bottom = STEP
	frame.set_corner_radius_all(RADIUS)
	frame.anti_aliasing = true
	_frame.add_theme_stylebox_override(&"panel", frame)
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_frame)
	for pair: Array in [[_left, -1], [_right, 1]]:
		var button: Button = pair[0]
		var way: int = pair[1]
		button.custom_minimum_size = Vector2(BUTTON, BUTTON)
		HudFooter.style_button(button)
		var arrow := Control.new()
		arrow.mouse_filter = MOUSE_FILTER_IGNORE
		arrow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		arrow.draw.connect(_draw_arrow.bind(arrow, way))
		button.add_child(arrow)
		button.pressed.connect(turn.bind(way))
		add_child(button)
	_dice.tooltip_text = "Sortear"
	_dice.pressed.connect(randomize_pressed.emit)
	add_child(_dice)
	resized.connect(_layout)


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_layout)


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_layout)


func set_appearance(appearance: TamerAppearance) -> void:
	_tamer.set_appearance(appearance)


## Gira uma direção para um lado (1) ou para o outro (-1).
func turn(way: int) -> void:
	_turn = posmod(_turn + way, TURNS.size())
	_tamer.face_row(TURNS[_turn][0], TURNS[_turn][1])


func _gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	if press != null and press.button_index == MOUSE_BUTTON_LEFT:
		_drag = 0.0
		return
	var motion := event as InputEventMouseMotion
	if motion == null or (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		return
	_drag += motion.relative.x
	while absf(_drag) >= DRAG_STEP:
		var way := 1 if _drag < 0.0 else -1
		turn(way)
		_drag += DRAG_STEP * way


func _layout() -> void:
	var box := Rect2(Vector2.ZERO, size)
	for node: Control in [_fill, _frame, _base, _shadow]:
		node.position = Vector2.ZERO
		node.size = size
	var floor_y := roundf(size.y * FLOOR_Y)
	_glow.size = GLOW
	_glow.position = Vector2(size.x / 2.0, floor_y - GLOW.y * 0.45) - GLOW / 2.0
	var zoom := PixelSnap.zoom(self, TAMER_SCALE)
	_tamer.scale = Vector2(zoom, zoom)
	_holder.position = Vector2(roundf(size.x / 2.0), floor_y)
	var middle := roundf((box.size.y - BUTTON) / 2.0)
	_left.position = Vector2(INSET, middle)
	_right.position = Vector2(size.x - INSET - BUTTON, middle)
	_dice.position = Vector2(size.x - INSET - BUTTON, INSET)
	for button: Button in [_left, _right, _dice]:
		button.size = Vector2(BUTTON, BUTTON)
	_shadow.queue_redraw()


func _draw_shadow() -> void:
	var center := Vector2(size.x / 2.0, roundf(size.y * FLOOR_Y))
	var points := PackedVector2Array()
	for step: int in 48:
		var angle := TAU * step / 48.0
		points.append(center + Vector2(cos(angle) * FLOOR_SHADOW.x, sin(angle) * FLOOR_SHADOW.y))
	_shadow.draw_colored_polygon(points, Color(UiPalette.HUD_NAVY_DEEP, SHADOW_ALPHA))


func _draw_arrow(canvas: Control, way: int) -> void:
	var center := canvas.size / 2.0
	var tip := center + Vector2(ARROW.x / 2.0 * way, 0.0)
	var back := center - Vector2(ARROW.x / 2.0 * way, 0.0)
	var points := PackedVector2Array([back + Vector2(0.0, -ARROW.y / 2.0), tip, back + Vector2(0.0, ARROW.y / 2.0)])
	canvas.draw_polyline(points, UiPalette.HUD_ARROW, ARROW_WIDTH, true)
