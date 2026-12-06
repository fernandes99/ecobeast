class_name HeldItemPanel
extends Control
## O painel que escolhe o item equipado de um Ecobeast (.specs/held-items/02-held-screen.md):
## os equipáveis da Mochila e, se ele já segura um, o "Tirar o item".

signal item_chosen(item_id: int)

const ItemIconScene := preload("res://ui/components/item_icon.tscn")

const TITLE_TEXT := "Item de %s"
const EMPTY_TEXT := "Nenhum item equipável na Mochila. Compre na Loja."
const EQUIP_TEXT := "Equipar"
const SAVING_TEXT := "Salvando…"
const ICON_SIZE := 64
const NAME_FONT_SIZE := 24
const DESCRIPTION_FONT_SIZE := 18

var _busy: bool = false

@onready var _dim: ColorRect = %Dim
@onready var _title: Label = %Title
@onready var _empty: Label = %Empty
@onready var _rows: VBoxContainer = %Rows
@onready var _message: Label = %Message
@onready var _remove_button: Button = %RemoveButton
@onready var _cancel_button: Button = %CancelButton


func _ready() -> void:
	hide()
	_dim.color = UiPalette.OVERLAY
	_dim.gui_input.connect(_on_dim_input)
	_remove_button.pressed.connect(_choose.bind(0))
	_cancel_button.pressed.connect(close)


func open(creature_name: String, held_item_id: int, inventory: Array[InventorySlot]) -> void:
	_title.text = TITLE_TEXT % creature_name
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	for slot: InventorySlot in inventory:
		var item := GameData.get_item(slot.item_id)
		if item != null and item.can_hold() and slot.quantity > 0:
			_rows.add_child(_row(item, slot.quantity))
	_empty.visible = _rows.get_child_count() == 0
	_remove_button.visible = held_item_id > 0
	_message.hide()
	set_busy(false)
	show()


func close() -> void:
	if not _busy:
		hide()


func set_busy(busy: bool) -> void:
	_busy = busy
	_remove_button.disabled = busy
	_cancel_button.disabled = busy
	for button: Node in _rows.find_children("*", "Button", true, false):
		(button as Button).disabled = busy
		(button as Button).text = SAVING_TEXT if busy else EQUIP_TEXT


func show_error(message: String) -> void:
	_message.text = message
	_message.show()


func _row(item: Item, quantity: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	var icon: ItemIcon = ItemIconScene.instantiate()
	icon.icon_size = ICON_SIZE
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.set_item(item)
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override(&"separation", 0)
	row.add_child(text)
	var name_label := Label.new()
	name_label.theme_type_variation = &"BoldLabel"
	name_label.add_theme_font_size_override(&"font_size", NAME_FONT_SIZE)
	name_label.text = "%s ×%d" % [item.name, quantity]
	text.add_child(name_label)
	var description := Label.new()
	description.theme_type_variation = &"SecondaryLabel"
	description.add_theme_font_size_override(&"font_size", DESCRIPTION_FONT_SIZE)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.text = item.description
	text.add_child(description)
	var button := Button.new()
	button.text = EQUIP_TEXT
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_choose.bind(item.id))
	row.add_child(button)
	return row


func _choose(item_id: int) -> void:
	if not _busy:
		_message.hide()
		item_chosen.emit(item_id)


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		close()
