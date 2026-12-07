class_name ReleasePanel
extends Control

signal release_pressed

const TITLE_TEXT := "Soltar %s?"
const RELEASE_TEXT := "Soltar"
const RELEASING_TEXT := "Soltando…"

var _busy: bool = false

@onready var _dim: ColorRect = %Dim
@onready var _title: Label = %Title
@onready var _message: Label = %Message
@onready var _release_button: Button = %ReleaseButton
@onready var _cancel_button: Button = %CancelButton


func _ready() -> void:
	hide()
	var texts: Array[Label] = [$Panel/Content/Hint]
	var others: Array[Button] = [_cancel_button]
	DetailsStyle.paint_panel(_dim, $Panel, _title, texts, _message, _release_button, others, true)
	_dim.gui_input.connect(_on_dim_input)
	_release_button.pressed.connect(_submit)
	_cancel_button.pressed.connect(close)


func open(creature_name: String) -> void:
	_title.text = TITLE_TEXT % creature_name
	_message.hide()
	set_busy(false)
	show()


func close() -> void:
	if not _busy:
		hide()


func set_busy(busy: bool) -> void:
	_busy = busy
	_release_button.disabled = busy
	_cancel_button.disabled = busy
	_release_button.text = RELEASING_TEXT if busy else RELEASE_TEXT


func show_error(message: String) -> void:
	_message.text = message
	_message.show()


func _submit() -> void:
	if not _busy:
		_message.hide()
		release_pressed.emit()


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		close()
