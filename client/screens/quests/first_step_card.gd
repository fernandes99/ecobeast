class_name FirstStepCard
extends PanelContainer
## Um Primeiro passo na tela de Missões (hub-tour/04, RF-05): o presente num disco, o título,
## "Passo N de M", a barra (ou o "Pronto!" com o "Pegar", ou o "✓ Presente pego") e o presente.

signal claim_pressed

const RING_READY := UiPalette.HUD_GOLD
const TAKE_SIZE := Vector2(150.0, 52.0)
const TAKE_RADIUS := 18.0
const TAKE_FONT := 24
const ERROR_FONT := 19
const STEP_TEXT := "Passo %d de %d"
const READY_TEXT := "Pronto!"
const TAKE_TEXT := "Pegar"
const CLAIMED_TEXT := "✓ Presente pego"

var step: FirstStep = null

var _take: Button = null
var _error := Label.new()


static func make(card_step: FirstStep, count: int) -> FirstStepCard:
	var card := FirstStepCard.new()
	card.step = card_step
	card._build(count)
	return card


func set_busy(busy: bool) -> void:
	if _take != null:
		_take.disabled = busy
	if busy:
		_error.hide()


func show_error(text: String) -> void:
	_error.text = text
	_error.show()


func _build(count: int) -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	var ring := UiPalette.HUD_BLUE
	if step.is_ready():
		ring = RING_READY
	elif step.claimed:
		ring = UiPalette.HUD_STAR_OFF
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, QuestCard.RADIUS, QuestCard.STEP).with_margins(QuestCard.PADDING, QuestCard.PADDING))
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", QuestCard.GAP)
	add_child(row)
	row.add_child(QuestStyle.icon_disc(QuestStyle.FIRST_STEP, QuestCard.DISC, ring))
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 8)
	row.add_child(column)
	var title := Label.new()
	ShopStyle.text(title, QuestCard.TITLE_FONT, Color.WHITE)
	title.text = step.title
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	var sub := Label.new()
	ShopStyle.text(sub, QuestCard.SUB_FONT, UiPalette.HUD_DIM, true)
	sub.text = STEP_TEXT % [step.position, maxi(count, step.position)]
	column.add_child(sub)
	column.add_child(_status())
	ShopStyle.text(_error, ERROR_FONT, UiPalette.HUD_DOWN, true)
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.hide()
	column.add_child(_error)
	var gifts := QuestStyle.gifts(step.coins, step.pearls, 0, step.item_id, step.item_quantity, QuestCard.REWARD_FONT, QuestCard.REWARD_ICON)
	if gifts.get_child_count() > 0:
		column.add_child(gifts)
	if step.claimed:
		modulate = Color(1.0, 1.0, 1.0, QuestCard.CLAIMED_ALPHA)


func _status() -> Control:
	if step.claimed:
		var label := Label.new()
		ShopStyle.text(label, QuestCard.PROGRESS_FONT, UiPalette.HUD_UP)
		label.text = CLAIMED_TEXT
		return label
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	var text := Label.new()
	ShopStyle.text(text, QuestCard.PROGRESS_FONT, Color.WHITE)
	if step.is_ready():
		text.text = READY_TEXT
		text.add_theme_color_override(&"font_color", UiPalette.HUD_UP)
		text.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(text)
		_take = Button.new()
		_take.text = TAKE_TEXT
		_take.custom_minimum_size = TAKE_SIZE
		_take.focus_mode = FOCUS_NONE
		_take.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		ShopStyle.gold_button(_take, TAKE_RADIUS)
		_take.add_theme_font_override(&"font", ShopStyle.BLACK)
		_take.add_theme_font_size_override(&"font_size", TAKE_FONT)
		for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
			_take.add_theme_color_override(state, UiPalette.HUD_BROWN)
		_take.pressed.connect(_on_take)
		row.add_child(_take)
		return row
	row.add_child(QuestStyle.progress_bar(float(step.progress) / step.amount, QuestCard.BAR_HEIGHT, UiPalette.HUD_BLUE_BRIGHT))
	text.text = "%d/%d" % [mini(step.progress, step.amount), step.amount]
	row.add_child(text)
	return row


func _on_take() -> void:
	if _take.disabled:
		return
	set_busy(true)
	claim_pressed.emit()
