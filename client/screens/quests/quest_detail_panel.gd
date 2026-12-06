class_name QuestDetailPanel
extends Control
## O detalhe da missão (.specs/hub-start/28-quest-screen.md), por cima da tela de Missões: o
## ícone, a ilha, o título, a fala do NPC, o "Como cumprir", o progresso, as recompensas e a
## continuidade na fila do NPC, com o Fechar.

const DIM_ALPHA := 0.72
const MAX_WIDTH := 656.0
const SIDE := 32.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 30.0
const GAP := 18
const DISC := 104.0
const TAG_FONT := 17
const TAG_RADIUS := 14
const TAG_ALPHA := 0.3
const TITLE_FONT := 34
const HEADING_FONT := 17
const TEXT_FONT := 23
const QUOTE_FONT := 24
const QUOTE_RADIUS := 18
const PROGRESS_FONT := 23
const BAR_HEIGHT := 18.0
const REWARD_FONT := 23
const REWARD_ICON := 34.0
const DOT := 22.0
const BUTTON_HEIGHT := 76.0
const BUTTON_FONT := 28
const CLOSE_WIDTH := 240.0
const QUOTE_TEXT := "“%s”"
const SPEAKER_TEXT := "— %s"
const HOW_TITLE := "COMO CUMPRIR"
const REWARD_TITLE := "RECOMPENSAS"
const RECEIVED_TITLE := "VOCÊ RECEBEU"
const CHAIN_TITLE := "CONTINUIDADE"
const READY_TEXT := "Pronta! Fale com %s em %s para receber."
const CLAIMED_TEXT := "✓ Entregue em %s"
const NEXT_ONE := "Depois: mais 1 missão de %s"
const NEXT_MANY := "Depois: mais %d missões de %s"
const LAST_TEXT := "É a última missão de %s."
const UNLOCK_TEXT := "Conta para abrir a próxima ilha."
const CLOSE_TEXT := "Fechar"

var quest: ActiveQuest = null

var _card := PanelContainer.new()
var _content := VBoxContainer.new()


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	_card.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, RADIUS, STEP).with_margins(PADDING, PADDING))
	center.add_child(_card)
	_content.add_theme_constant_override(&"separation", GAP)
	_card.add_child(_content)
	resized.connect(_fit_width)
	hide()


func open(detail_quest: ActiveQuest) -> void:
	quest = detail_quest
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_build_header()
	if not quest.description.is_empty():
		_content.add_child(_quote())
	if not quest.is_claimed() and not quest.hint.is_empty():
		_content.add_child(_section(HOW_TITLE, _text(quest.hint, TEXT_FONT, UiPalette.HUD_ICE)))
	_content.add_child(_status())
	var rewards := QuestStyle.rewards(quest, REWARD_FONT, REWARD_ICON)
	if rewards.get_child_count() > 0:
		_content.add_child(_section(RECEIVED_TITLE if quest.is_claimed() else REWARD_TITLE, rewards))
	_content.add_child(_section(CHAIN_TITLE, _chain()))
	if quest.counts_for_unlock and not quest.is_claimed():
		_content.add_child(_text(UNLOCK_TEXT, TEXT_FONT, UiPalette.HUD_GOLD))
	var close := Button.new()
	close.text = CLOSE_TEXT
	close.custom_minimum_size = Vector2(CLOSE_WIDTH, BUTTON_HEIGHT)
	close.size_flags_horizontal = SIZE_SHRINK_CENTER
	ShopStyle.bar_button(close)
	close.add_theme_font_override(&"font", ShopStyle.BLACK)
	close.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		close.add_theme_color_override(state, Color.WHITE)
	close.pressed.connect(close_panel)
	_content.add_child(close)
	_fit_width()
	show()


func close_panel() -> void:
	hide()


func _build_header() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	var ring := UiPalette.HUD_UP if quest.done or quest.is_claimed() else UiPalette.HUD_BLUE_BRIGHT
	row.add_child(QuestStyle.icon_disc(quest.type, DISC, ring))
	var column := VBoxContainer.new()
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 8)
	row.add_child(column)
	if not quest.island_name.is_empty():
		column.add_child(_tag(quest.island_name.to_upper()))
	var title := _text(quest.title, TITLE_FONT, Color.WHITE)
	ShopStyle.text(title, TITLE_FONT, Color.WHITE)
	column.add_child(title)
	_content.add_child(row)


func _tag(text: String) -> PanelContainer:
	var tag := PanelContainer.new()
	tag.size_flags_horizontal = SIZE_SHRINK_BEGIN
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_BLUE_BRIGHT, TAG_ALPHA)
	style.set_corner_radius_all(TAG_RADIUS)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	style.anti_aliasing = true
	tag.add_theme_stylebox_override(&"panel", style)
	var label := Label.new()
	ShopStyle.text(label, TAG_FONT, UiPalette.HUD_ICE)
	label.text = text
	tag.add_child(label)
	return tag


func _quote() -> PanelContainer:
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_TRACK, 0.6)
	style.border_color = Color(UiPalette.HUD_BLUE, 0.5)
	style.set_border_width_all(2)
	style.set_corner_radius_all(QUOTE_RADIUS)
	style.set_content_margin_all(18)
	style.anti_aliasing = true
	box.add_theme_stylebox_override(&"panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 6)
	box.add_child(column)
	column.add_child(_text(QUOTE_TEXT % quest.description, QUOTE_FONT, Color.WHITE))
	var speaker := _text(SPEAKER_TEXT % quest.npc_name, TEXT_FONT - 2, UiPalette.HUD_DIM)
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(speaker)
	return box


func _status() -> Control:
	if quest.is_claimed():
		return _text(CLAIMED_TEXT % quest.claimed_day(), PROGRESS_FONT, UiPalette.HUD_UP)
	if quest.done:
		return _text(READY_TEXT % [quest.npc_name, quest.island_name], PROGRESS_FONT, UiPalette.HUD_UP)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	row.add_child(QuestStyle.progress_bar(quest.ratio(), BAR_HEIGHT, UiPalette.HUD_BLUE_BRIGHT))
	var text := Label.new()
	ShopStyle.text(text, PROGRESS_FONT, Color.WHITE)
	text.text = quest.progress_text
	row.add_child(text)
	return row


func _chain() -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	row.add_child(QuestStyle.part_dots(quest, DOT))
	var part := Label.new()
	ShopStyle.text(part, TEXT_FONT, Color.WHITE)
	part.text = QuestStyle.part_text(quest)
	row.add_child(part)
	column.add_child(row)
	var left := quest.parts - quest.part
	var next := LAST_TEXT % quest.npc_name
	if left == 1:
		next = NEXT_ONE % quest.npc_name
	elif left > 1:
		next = NEXT_MANY % [left, quest.npc_name]
	column.add_child(_text(next, TEXT_FONT, UiPalette.HUD_DIM))
	return column


func _section(title: String, body: Control) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	var heading := Label.new()
	ShopStyle.text(heading, HEADING_FONT, UiPalette.HUD_DIM)
	heading.text = title
	column.add_child(heading)
	column.add_child(body)
	return column


func _text(text: String, font: int, color: Color) -> Label:
	var label := Label.new()
	ShopStyle.text(label, font, color, true)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _fit_width() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_panel()
