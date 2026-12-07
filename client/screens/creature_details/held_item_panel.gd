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
const EQUIP_WIDTH := 150.0
const EQUIP_HEIGHT := 60.0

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
	var texts: Array[Label] = [_empty]
	var others: Array[Button] = [_remove_button, _cancel_button]
	DetailsStyle.paint_panel(_dim, $Panel, _title, texts, _message, null, others)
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
	text.add_child(ProfileStyle.label("%s ×%d" % [item.name, quantity], NAME_FONT_SIZE, Color.WHITE))
	var description := ProfileStyle.label(item.description, DESCRIPTION_FONT_SIZE, UiPalette.HUD_DIM, true)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(description)
	var button := Button.new()
	button.text = EQUIP_TEXT
	DetailsStyle.paint_button(button, &"gold")
	button.custom_minimum_size = Vector2(EQUIP_WIDTH, EQUIP_HEIGHT)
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
