class_name TamerEffectsRow
extends VBoxContainer
## Os efeitos do Domador ligados (new-items/07, RF-02): um disco por efeito, com o ícone do
## item e os minutos que faltam. Some sozinho quando o tempo acaba; tocar mostra o que faz.

const ITEM_ICON := preload("res://ui/components/item_icon.tscn")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const CHIP_SIZE := Vector2(92.0, 36.0)
const ICON_SIZE := 28
const FILL_ALPHA := 0.6
const TEXT_FONT := 16
const MINUTES_TEXT := "%d min"
const REFRESH_SECONDS := 15.0
const DETAIL_SECONDS := 4.0
const DETAIL_WIDTH := 300.0
const DETAIL_FONT := 15
const DETAIL_TEXT := "%s: %s"

var _effects: Array[Dictionary] = []
var _chips := HBoxContainer.new()
var _detail := PanelContainer.new()
var _detail_text := Label.new()
var _detail_timer := Timer.new()


## `end` alinha à direita (a Home); sem ele, à esquerda (Explorar).
func _init(end := false) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 6)
	_chips.add_theme_constant_override(&"separation", 6)
	_chips.mouse_filter = MOUSE_FILTER_IGNORE
	_chips.alignment = BoxContainer.ALIGNMENT_END if end else BoxContainer.ALIGNMENT_BEGIN
	add_child(_chips)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, 0.85)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(10.0)
	style.anti_aliasing = true
	_detail.add_theme_stylebox_override(&"panel", style)
	_detail.custom_minimum_size.x = DETAIL_WIDTH
	_detail.size_flags_horizontal = SIZE_SHRINK_END if end else SIZE_SHRINK_BEGIN
	_detail.mouse_filter = MOUSE_FILTER_IGNORE
	_detail.hide()
	_detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_text.add_theme_font_size_override(&"font_size", DETAIL_FONT)
	_detail_text.add_theme_color_override(&"font_color", Color.WHITE)
	_detail.add_child(_detail_text)
	add_child(_detail)
	_detail_timer.one_shot = true
	_detail_timer.wait_time = DETAIL_SECONDS
	_detail_timer.timeout.connect(_detail.hide)
	add_child(_detail_timer)


func _ready() -> void:
	var timer := Timer.new()
	timer.wait_time = REFRESH_SECONDS
	timer.autostart = true
	timer.timeout.connect(_rebuild)
	add_child(timer)


## Cada efeito é {tamer_effect_id, value, ends_at} como no `Player.tamer_effects`.
func set_effects(effects: Array[Dictionary]) -> void:
	_effects = effects
	_rebuild()


func _rebuild() -> void:
	for child: Node in _chips.get_children():
		child.queue_free()
	var now := Time.get_unix_time_from_system()
	var shown := 0
	for effect: Dictionary in _effects:
		var left: float = effect["ends_at"] - now
		var item := _item_for(effect["tamer_effect_id"])
		if left <= 0.0 or item == null:
			continue
		_chips.add_child(_chip(item, ceili(left / 60.0)))
		shown += 1
	visible = shown > 0
	if shown == 0:
		_detail.hide()


func _item_for(tamer_effect_id: int) -> Item:
	for item: Item in GameData.get_items():
		if item.tamer_effect_id == tamer_effect_id:
			return item
	return null


func _chip(item: Item, minutes: int) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.custom_minimum_size = CHIP_SIZE
	chip.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	style.set_corner_radius_all(int(CHIP_SIZE.y / 2.0))
	style.content_margin_left = 4.0
	style.content_margin_right = 10.0
	style.anti_aliasing = true
	chip.add_theme_stylebox_override(&"panel", style)
	var line := HBoxContainer.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 4)
	chip.add_child(line)
	var icon: ItemIcon = ITEM_ICON.instantiate()
	icon.icon_size = ICON_SIZE
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.set_item(item)
	line.add_child(icon)
	var text := Label.new()
	text.text = MINUTES_TEXT % minutes
	text.mouse_filter = MOUSE_FILTER_IGNORE
	text.add_theme_font_override(&"font", EXTRA_BOLD)
	text.add_theme_font_size_override(&"font_size", TEXT_FONT)
	text.add_theme_color_override(&"font_color", Color.WHITE)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(text)
	chip.gui_input.connect(func(event: InputEvent) -> void:
		var button := event as InputEventMouseButton
		if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
			_show_detail(item))
	return chip


func _show_detail(item: Item) -> void:
	_detail_text.text = DETAIL_TEXT % [item.name, item.description]
	_detail.show()
	_detail_timer.start()
