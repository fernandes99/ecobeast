class_name ElementBadge
extends PanelContainer

const LIGHT_LUMINANCE := 0.6
const EDGE_DARKEN := 0.45
const EDGE_WIDTH := 2

@export var show_icon: bool = true

var _element_id: int = -1
var _style: StyleBoxFlat

@onready var _icon_slot: Control = %IconSlot
@onready var _icon: ElementIcon = %Icon
@onready var _name_label: Label = %NameLabel


func _ready() -> void:
	_style = (get_theme_stylebox(&"panel") as StyleBoxFlat).duplicate()
	if show_icon:
		# O ícone encosta na ponta redonda e sai 4 px da altura dela (element-icons/04).
		_style.content_margin_left = 0.0
		_style.content_margin_top = 0.0
		_style.content_margin_bottom = 0.0
	add_theme_stylebox_override(&"panel", _style)
	_style.set_border_width_all(EDGE_WIDTH)
	_icon_slot.visible = show_icon
	_refresh()


func set_element(element_id: int) -> void:
	_element_id = element_id
	if is_node_ready():
		_refresh()


func _refresh() -> void:
	if _element_id < 0:
		return
	var element := GameData.get_element(_element_id)
	if element == null:
		return
	_style.bg_color = element.color
	_style.border_color = element.color.darkened(EDGE_DARKEN)
	_name_label.text = element.name
	var is_light := element.color.get_luminance() > LIGHT_LUMINANCE
	_name_label.add_theme_color_override(&"font_color", UiPalette.BACKGROUND if is_light else UiPalette.TEXT)
	if show_icon:
		_icon.set_element(_element_id)
