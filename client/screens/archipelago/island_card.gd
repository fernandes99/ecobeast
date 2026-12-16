class_name ArchipelagoCard
extends PanelContainer
## O cartão de uma ilha no Arquipélago (.specs/hub-tour/02-archipelago-progress.md): o disco, o
## número, o nome e o estado; na ilha da vez, o que falta para abrir a próxima. Tocar numa
## aberta entra nela.

signal pressed
signal unlock_pressed

const MAP_ICON := preload("res://assets/ui/hud_icons/map.png")
const LOCK_ICON := preload("res://ui/icons/lock.svg")
const TAMER_ICON := preload("res://assets/ui/hud_icons/swords.png")
const ARENA_ICON := preload("res://ui/icons/arenas.svg")
const QUEST_ICON := preload("res://assets/ui/hud_icons/scroll.png")
const RADIUS := 26.0
const STEP := 7.0
const PADDING := 20.0
const GAP := 18
const DISC := 92.0
const DISC_EDGE := 3
const ICON_RATIO := 0.66
const LOCK_RATIO := 0.42
const TAG_FONT := 18
const NAME_FONT := 30
const TEXT_FONT := 21
const ROW_ICON := 30.0
const ROW_LABEL := 130.0
const COUNT_WIDTH := 64.0
const BAR_HEIGHT := 14.0
const HIDDEN_ALPHA := 0.6
const PRESSED_DARKEN := 0.15
const TAG_TEXT := "ILHA %d"
const HIDDEN_NAME := "???"
const OPEN_TEXT := "Toque para explorar"
const DONE_TEXT := "✓ Completa · toque para explorar"
const NEXT_TEXT := "Abre quando %s estiver completa"
const NEXT_FALLBACK := "Abre quando a ilha anterior estiver completa"
const HIDDEN_TEXT := "Ilha desconhecida"
const PROGRESS_HEAD := "PARA ABRIR A PRÓXIMA ILHA"
const NO_CHALLENGE := "Esta ilha ainda não tem desafios."
const COUNT_TEXT := "%d/%d"
const DONE_COUNT := "✓ %d/%d"
const DEBUG_UNLOCK_TEXT := "Abrir (depuração)"

var island: ArchipelagoIsland = null
## O bloco do que falta, alvo do tour; nulo fora da ilha da vez ou sem condição.
var progress_block: Control = null

var _base := Color.WHITE


## `completed`: uma ilha depois desta já abriu, então esta está completa.
static func make(card_island: ArchipelagoIsland, number: int, previous_name: String, completed: bool) -> ArchipelagoCard:
	var card := ArchipelagoCard.new()
	card.island = card_island
	card._build(number, previous_name, completed)
	return card


func _build(number: int, previous_name: String, completed: bool) -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	var open := island.state == ArchipelagoIsland.OPEN
	var current := open and island.has_progress
	var ring := UiPalette.HUD_STAR_OFF
	var body: Array[Color] = [UiPalette.HUD_BLUE_DISC, UiPalette.HUD_NAVY]
	if open:
		ring = UiPalette.HUD_UP if completed and not current else UiPalette.HUD_BLUE_BRIGHT
		body = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, RADIUS, STEP).with_margins(PADDING, PADDING))
	if open:
		add_child(_tap())
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", GAP)
	add_child(row)
	row.add_child(_disc(open, ring))
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 8)
	row.add_child(column)
	column.add_child(_label(TAG_TEXT % number, TAG_FONT, UiPalette.HUD_DIM))
	var hidden := island.state == ArchipelagoIsland.HIDDEN
	column.add_child(_label(HIDDEN_NAME if hidden else island.name, NAME_FONT, UiPalette.HUD_DIM if hidden else Color.WHITE))
	match island.state:
		ArchipelagoIsland.OPEN:
			if completed and not current:
				column.add_child(_label(DONE_TEXT, TEXT_FONT, UiPalette.HUD_UP))
			else:
				column.add_child(_label(OPEN_TEXT, TEXT_FONT, UiPalette.HUD_DIM, true))
				if current:
					column.add_child(_progress())
		ArchipelagoIsland.NEXT:
			var text := NEXT_FALLBACK if previous_name.is_empty() else NEXT_TEXT % previous_name
			column.add_child(_label(text, TEXT_FONT, UiPalette.HUD_DIM, true))
			if OS.is_debug_build():
				column.add_child(_debug_unlock())
		_:
			column.add_child(_label(HIDDEN_TEXT, TEXT_FONT, UiPalette.HUD_DIM, true))
			_base = Color(1.0, 1.0, 1.0, HIDDEN_ALPHA)
			modulate = _base


func _tap() -> Button:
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
	return tap


func _disc(open: bool, ring: Color) -> PanelContainer:
	var disc := PanelContainer.new()
	disc.custom_minimum_size = Vector2(DISC, DISC)
	disc.size_flags_vertical = SIZE_SHRINK_BEGIN
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_DISC
	style.border_color = ring
	style.set_border_width_all(DISC_EDGE)
	style.set_corner_radius_all(roundi(DISC / 2.0))
	style.anti_aliasing = true
	disc.add_theme_stylebox_override(&"panel", style)
	var picture := _icon(MAP_ICON if open else LOCK_ICON, roundf(DISC * (ICON_RATIO if open else LOCK_RATIO)))
	picture.size_flags_horizontal = SIZE_SHRINK_CENTER
	picture.size_flags_vertical = SIZE_SHRINK_CENTER
	if not open:
		picture.modulate = UiPalette.HUD_DIM
	disc.add_child(picture)
	return disc


func _progress() -> Control:
	var conditions: Array[Dictionary] = []
	for entry: Array in [[TAMER_ICON, "Domadores", island.tamers, false], [ARENA_ICON, "Arenas", island.arenas, true], [QUEST_ICON, "Missões", island.quests, false]]:
		if (entry[2] as Vector2i).y > 0:
			conditions.append({"icon": entry[0], "name": entry[1], "count": entry[2], "gold": entry[3]})
	if conditions.is_empty():
		return _label(NO_CHALLENGE, TEXT_FONT, UiPalette.HUD_DIM, true)
	var box := VBoxContainer.new()
	box.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_theme_constant_override(&"separation", 10)
	box.add_child(_label(PROGRESS_HEAD, TAG_FONT, UiPalette.HUD_GOLD))
	for condition: Dictionary in conditions:
		box.add_child(_condition_row(condition))
	progress_block = box
	return box


func _condition_row(condition: Dictionary) -> HBoxContainer:
	var count: Vector2i = condition["count"]
	var done := count.x >= count.y
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	var icon := _icon(condition["icon"], ROW_ICON)
	if condition["gold"]:
		icon.modulate = UiPalette.HUD_GOLD
	row.add_child(icon)
	var name_label := _label(condition["name"], TEXT_FONT, Color.WHITE)
	name_label.custom_minimum_size.x = ROW_LABEL
	row.add_child(name_label)
	row.add_child(QuestStyle.progress_bar(float(count.x) / count.y, BAR_HEIGHT, UiPalette.HUD_UP if done else UiPalette.HUD_BLUE_BRIGHT))
	var number := _label((DONE_COUNT if done else COUNT_TEXT) % [count.x, count.y], TEXT_FONT, UiPalette.HUD_UP if done else Color.WHITE)
	number.custom_minimum_size.x = COUNT_WIDTH
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(number)
	return row


func _debug_unlock() -> Button:
	var button := Button.new()
	button.text = DEBUG_UNLOCK_TEXT
	button.theme_type_variation = &"OutlineButton"
	button.size_flags_horizontal = SIZE_SHRINK_BEGIN
	button.focus_mode = FOCUS_NONE
	button.pressed.connect(unlock_pressed.emit)
	return button


static func _icon(texture: Texture2D, side: float) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2.ONE * side
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	return icon


static func _label(text: String, font: int, color: Color, bold := false) -> Label:
	var label := Label.new()
	ShopStyle.text(label, font, color, bold)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = MOUSE_FILTER_IGNORE
	return label
