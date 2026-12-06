class_name HudFooter
extends Control
## O rodapé das telas azuis abertas por cima do Hub (.specs/hub-start/23-blue-footer.md): a
## faixa de ponta a ponta, presa ao pé da tela, com o Voltar quadrado na esquerda e até 2
## botões com nome na direita, no estilo do Figma do dono.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")

const MAX_BUTTONS := 2
const BAR_RADIUS := 24
const PAD_TOP := 21.0
const PAD_BOTTOM := 20.0
const SIDE := 24.0
## O botão de 64 com o aro escuro de 4 px por fora.
const BUTTON := 72.0
const BUTTON_RADIUS := 20.0
const EDGE := 4.0
const SHEEN := 0.3
const PRESSED_DARKEN := 0.15
const WIDE := 211.0
const GAP := 8
const FONT := 30
const ARROW := Vector2(30.0, 25.0)
const ARROW_WIDTH := 5.0
## A altura acima da área segura de baixo.
const BAR_HEIGHT := PAD_TOP + BUTTON + PAD_BOTTOM

var back := Button.new()

var _row := HBoxContainer.new()
var _buttons := 0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var bar := Panel.new()
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_FOOTER
	style.corner_radius_top_left = BAR_RADIUS
	style.corner_radius_top_right = BAR_RADIUS
	style.anti_aliasing = true
	bar.add_theme_stylebox_override(&"panel", style)
	bar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bar)
	_row.add_theme_constant_override(&"separation", GAP)
	add_child(_row)
	back.custom_minimum_size = Vector2(BUTTON, BUTTON)
	style_button(back)
	var arrow := Control.new()
	arrow.mouse_filter = MOUSE_FILTER_IGNORE
	arrow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	arrow.draw.connect(_draw_arrow.bind(arrow))
	back.add_child(arrow)
	_row.add_child(back)
	var spacer := Control.new()
	spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	spacer.mouse_filter = MOUSE_FILTER_IGNORE
	_row.add_child(spacer)


func _ready() -> void:
	var inset := SafeArea.screen_insets(get_viewport())[3]
	set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	offset_top = -(BAR_HEIGHT + inset)
	_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_row.offset_left = SIDE
	_row.offset_right = -SIDE
	_row.offset_top = PAD_TOP
	_row.offset_bottom = -(PAD_BOTTOM + inset)


## Um botão com nome à direita do Voltar, na ordem em que entra; no máximo 2.
func add_button(text: String) -> Button:
	assert(_buttons < MAX_BUTTONS, "O rodapé tem no máximo %d botões além do Voltar." % MAX_BUTTONS)
	_buttons += 1
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(WIDE, BUTTON)
	style_button(button)
	button.add_theme_font_override(&"font", BLACK)
	button.add_theme_font_size_override(&"font_size", FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.add_theme_color_override(&"font_disabled_color", UiPalette.HUD_DIM)
	_row.add_child(button)
	return button


## O botão do Figma: o miolo `HUD_BUTTON`, o contorno de dentro do branco a 30% no alto até
## sumir embaixo, e o aro escuro por fora.
static func style_button(button: Button) -> void:
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var normal := _box(UiPalette.HUD_BUTTON)
	var pressed := _box(UiPalette.HUD_BUTTON.darkened(PRESSED_DARKEN))
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override(&"pressed", pressed)
	button.add_theme_stylebox_override(&"hover_pressed", pressed)


static func _box(fill: Color) -> HudStyleBox:
	var box := HudStyleBox.make([fill], BUTTON_RADIUS, EDGE)
	box.outline_color = UiPalette.HUD_BUTTON_EDGE
	box.ring = [fill.lerp(Color.WHITE, SHEEN), fill]
	box.ring_width = EDGE
	return box.with_margins(24, 6)


## A seta com a haste, desenhada: o ícone do Voltar do jogo é só o "<".
func _draw_arrow(canvas: Control) -> void:
	var center := canvas.size / 2.0
	var tip := center - Vector2(ARROW.x / 2.0, 0.0)
	var wing := Vector2(ARROW.y / 2.0, ARROW.y / 2.0)
	canvas.draw_line(tip, center + Vector2(ARROW.x / 2.0, 0.0), UiPalette.HUD_ARROW, ARROW_WIDTH, true)
	canvas.draw_polyline(PackedVector2Array([tip + Vector2(wing.x, -wing.y), tip, tip + wing]), UiPalette.HUD_ARROW, ARROW_WIDTH, true)
