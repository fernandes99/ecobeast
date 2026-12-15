class_name TutorialSkip
extends Control

## O Pular do tutorial (tutorial/04): o botão no canto de cima à direita e a pergunta, da chegada
## do bando ao fim da despedida.

signal confirmed

const TEXT := "Pular"
const QUESTION := "Pular o tutorial?"
const MARGIN := 24.0
const BUTTON_SIZE := Vector2(140.0, 64.0)
const BUTTON_FONT := 26
const QUESTION_FONT := 36
const ANSWER_HEIGHT := 76.0

var button := RankedStyle.blue_button(TEXT, BUTTON_SIZE.y, BUTTON_FONT)
var _modal := Control.new()
var _answers: Array[Button] = []


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	button.focus_mode = FOCUS_NONE
	button.custom_minimum_size = BUTTON_SIZE
	button.pressed.connect(open)
	add_child(button)
	_modal.set_anchors_preset(PRESET_FULL_RECT)
	_modal.hide()
	add_child(_modal)
	var column := RankedStyle.modal(_modal)
	var question := RankedStyle.label(QUESTION, QUESTION_FONT, Color.WHITE, true)
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(question)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 18)
	column.add_child(row)
	var no := RankedStyle.blue_button("Não", ANSWER_HEIGHT)
	no.pressed.connect(close)
	var yes := RankedStyle.gold_button("Sim", ANSWER_HEIGHT, RankedStyle.BUTTON_FONT, false)
	yes.pressed.connect(_confirm)
	for answer: Button in [no, yes] as Array[Button]:
		answer.focus_mode = FOCUS_NONE
		answer.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(answer)
		_answers.append(answer)


func _ready() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	button.set_anchors_preset(PRESET_TOP_RIGHT)
	button.offset_right = -(MARGIN + insets[2])
	button.offset_left = button.offset_right - BUTTON_SIZE.x
	button.offset_top = MARGIN + insets[1]
	button.offset_bottom = button.offset_top + BUTTON_SIZE.y


func open() -> void:
	_modal.show()


func close() -> void:
	_modal.hide()


## Fecha a pergunta e religa as respostas, para quem usa o Pular mais de uma vez.
func reset() -> void:
	close()
	for answer: Button in _answers:
		answer.disabled = false


func is_open() -> bool:
	return _modal.visible


## O toque no botão ou, com a pergunta aberta, em qualquer lugar é do Pular.
func covers(point: Vector2) -> bool:
	return is_visible_in_tree() and (is_open() or button.get_global_rect().has_point(point))


func handle_back() -> bool:
	if not is_open():
		return false
	close()
	return true


func _confirm() -> void:
	for answer: Button in _answers:
		answer.disabled = true
	confirmed.emit()
