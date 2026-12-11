class_name StoryChoicePanel
extends MarginContainer

## As opções de uma escolha da cena, num menu logo acima da caixa de fala, à direita
## (story/02, dialogue-box/02).

signal chosen(index: int)

const FONT_SIZE := 30
const OUTLINE_SIZE := 6
const ROW_MIN_HEIGHT := 72.0
const ROW_SEPARATION := 8
const ARROW_SEPARATION := 14
## O recuo da esquerda, para o menu parecer a resposta a quem fala.
const LEFT_INDENT := 110
const TAP_SLOP := 24.0
const ARROW_SIZE := Vector2(18.0, 22.0)
const ARROW_OUTLINE := 3.0

const TEXT_FONT := preload("res://ui/theme/fonts/figtree_bold.tres")

var _rows := VBoxContainer.new()


func _init() -> void:
	theme = BattleTheme.get_theme()
	visible = false
	add_theme_constant_override(&"margin_left", LEFT_INDENT)
	var menu := PanelContainer.new()
	menu.theme_type_variation = BattleTheme.CHOICE_MENU
	add_child(menu)
	_rows.add_theme_constant_override(&"separation", ROW_SEPARATION)
	menu.add_child(_rows)


func show_options(texts: Array[String]) -> void:
	for child: Node in _rows.get_children():
		child.queue_free()
	for index: int in texts.size():
		var row := ChoiceRow.new(texts[index])
		row.pressed.connect(_choose.bind(index))
		_rows.add_child(row)
	show()


func close() -> void:
	hide()


func _choose(index: int) -> void:
	hide()
	chosen.emit(index)


## Uma opção: acende enquanto o dedo está nela e escolhe ao soltar no lugar.
class ChoiceRow extends PanelContainer:
	signal pressed

	var _press_position := Vector2.ZERO
	var _is_pressing := false

	func _init(text: String) -> void:
		theme_type_variation = BattleTheme.CHOICE_ROW
		custom_minimum_size.y = ROW_MIN_HEIGHT
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var line := HBoxContainer.new()
		line.add_theme_constant_override(&"separation", ARROW_SEPARATION)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(line)
		var arrow := ChoiceArrow.new()
		arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(arrow)
		var label := Label.new()
		label.text = text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override(&"font", TEXT_FONT)
		label.add_theme_font_size_override(&"font_size", FONT_SIZE)
		label.add_theme_color_override(&"font_color", BattleTheme.TEXT)
		label.add_theme_color_override(&"font_outline_color", BattleTheme.TEXT_OUTLINE)
		label.add_theme_constant_override(&"outline_size", OUTLINE_SIZE)
		line.add_child(label)

	func _gui_input(event: InputEvent) -> void:
		var button := event as InputEventMouseButton
		if button == null or button.button_index != MOUSE_BUTTON_LEFT:
			return
		if button.pressed:
			_set_pressing(true)
			_press_position = button.position
		elif _is_pressing:
			_set_pressing(false)
			var is_tap := button.position.distance_to(_press_position) <= TAP_SLOP
			if is_tap and Rect2(Vector2.ZERO, size).has_point(button.position):
				pressed.emit()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT and _is_pressing:
			_set_pressing(false)

	func _set_pressing(on: bool) -> void:
		_is_pressing = on
		theme_type_variation = BattleTheme.CHOICE_ROW_PRESSED if on else BattleTheme.CHOICE_ROW


## A setinha dourada da opção, desenhada para não depender de um caractere da fonte.
class ChoiceArrow extends Control:
	func _init() -> void:
		custom_minimum_size = ARROW_SIZE
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var points := PackedVector2Array([Vector2.ZERO, Vector2(ARROW_SIZE.x, ARROW_SIZE.y / 2.0), Vector2(0.0, ARROW_SIZE.y)])
		draw_colored_polygon(points, BattleTheme.FOCUS_RING)
		points.append(points[0])
		draw_polyline(points, BattleTheme.TEXT_OUTLINE, ARROW_OUTLINE, true)
