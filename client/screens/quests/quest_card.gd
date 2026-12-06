class_name QuestCard
extends PanelContainer
## O cartão de uma missão na tela de Missões (.specs/hub-start/28-quest-screen.md): o ícone do
## tipo, o título, a parte e o NPC, a barra (ou o "Pronta!" e o "Entregue em") e as recompensas.
## Tocar abre o detalhe.

signal pressed

const RADIUS := 26.0
const STEP := 7.0
const PADDING := 20.0
const GAP := 18
const DISC := 92.0
const TITLE_FONT := 27
const SUB_FONT := 20
const PROGRESS_FONT := 21
const REWARD_FONT := 20
const REWARD_ICON := 28.0
const BAR_HEIGHT := 14.0
const CLAIMED_ALPHA := 0.75
const PRESSED_DARKEN := 0.15
const SUB_TEXT := "%s · %s"
const READY_TEXT := "Pronta! Fale com %s"
const CLAIMED_TEXT := "✓ Entregue em %s"

var quest: ActiveQuest = null

var _base := Color.WHITE


static func make(card_quest: ActiveQuest) -> QuestCard:
	var card := QuestCard.new()
	card.quest = card_quest
	card._build()
	return card


func _build() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	var ring := UiPalette.HUD_UP if quest.done else UiPalette.HUD_BLUE
	if quest.is_claimed():
		ring = UiPalette.HUD_STAR_OFF
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, RADIUS, STEP).with_margins(PADDING, PADDING))
	var tap := Button.new()
	tap.flat = true
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		tap.add_theme_stylebox_override(state, empty)
	tap.focus_mode = FOCUS_NONE
	tap.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	tap.pressed.connect(pressed.emit)
	tap.button_down.connect(func() -> void: modulate = _base.darkened(PRESSED_DARKEN))
	tap.button_up.connect(func() -> void: modulate = _base)
	add_child(tap)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", GAP)
	add_child(row)
	row.add_child(QuestStyle.icon_disc(quest.type, DISC, ring))
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 8)
	row.add_child(column)
	var title := Label.new()
	ShopStyle.text(title, TITLE_FONT, Color.WHITE)
	title.text = quest.title
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	var sub := Label.new()
	ShopStyle.text(sub, SUB_FONT, UiPalette.HUD_DIM, true)
	sub.text = SUB_TEXT % [QuestStyle.part_text(quest), quest.npc_name]
	if quest.is_claimed():
		sub.text += " · " + quest.island_name
	column.add_child(sub)
	column.add_child(_status())
	var rewards := QuestStyle.rewards(quest, REWARD_FONT, REWARD_ICON)
	if rewards.get_child_count() > 0:
		column.add_child(rewards)
	if quest.is_claimed():
		_base = Color(1.0, 1.0, 1.0, CLAIMED_ALPHA)
		modulate = _base


func _status() -> Control:
	if quest.is_claimed() or quest.done:
		var label := Label.new()
		ShopStyle.text(label, PROGRESS_FONT, UiPalette.HUD_UP)
		label.text = CLAIMED_TEXT % quest.claimed_day() if quest.is_claimed() else READY_TEXT % quest.npc_name
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return label
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	row.add_child(QuestStyle.progress_bar(quest.ratio(), BAR_HEIGHT, UiPalette.HUD_BLUE_BRIGHT))
	var text := Label.new()
	ShopStyle.text(text, PROGRESS_FONT, Color.WHITE)
	text.text = quest.progress_text
	row.add_child(text)
	return row
