class_name QuestScreen
extends Control
## A tela de Missões azul (.specs/hub-start/28-quest-screen.md), aberta por cima da Home e de
## Explorar: o título, as pílulas Em andamento, Concluídas e Primeiros passos (hub-tour/04), a
## lista de cartões, que rola, e o rodapé com o Voltar. Tocar num cartão abre o detalhe.

const ACTIVE_TAB := &"active"
const DONE_TAB := &"done"
const FIRST_STEPS_TAB := &"first_steps"
const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
const GAP := 28.0
const PILL_HEIGHT := 56.0
const PILL_GAP := 12
const PILL_FONT := 20
const PILL_GLOW := 8
const LIST_GAP := 16
const ISLAND_FONT := 22
const ISLAND_GAP := 8.0
const BLEED := 4
const BLEED_BOTTOM := 14
const FADE := 60.0
const FOOTER_GAP := 16.0
const EMPTY_RING := 200.0
const EMPTY_ICON := 120.0
const EMPTY_TITLE_FONT := 32
const EMPTY_TEXT_FONT := 24
const EMPTY_GAP := 16
const SCROLL_ICON := preload("res://assets/ui/hud_icons/scroll.png")
const ACTIVE_TEXT := "Em andamento (%d)"
const DONE_TEXT := "Concluídas (%d)"
const STEPS_TEXT := "Primeiros passos"
const STEPS_INTRO := "Cumpra as metas e ganhe presentes da Lupa."
const STEPS_INTRO_FONT := 22
const EMPTY_ACTIVE_TITLE := "Nenhuma missão em andamento"
const EMPTY_ACTIVE_TEXT := "Fale com quem tem o ! na cabeça para pegar uma."
const EMPTY_DONE_TITLE := "Nenhuma missão concluída"
const EMPTY_DONE_TEXT := "As missões entregues aparecem aqui."

var _island_id := -1
var _tab := ACTIVE_TAB

var _title := Label.new()
var _pill_row := HBoxContainer.new()
var _active_pill := Button.new()
var _done_pill := Button.new()
var _steps_pill := Button.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _fade := TextureRect.new()
var _empty := VBoxContainer.new()
var _empty_title := Label.new()
var _empty_text := Label.new()
var _footer := HudFooter.new()
var _detail := QuestDetailPanel.new()


## `island_id`: a ilha aberta em Explorar, cujas missões vêm primeiro.
func setup(params: Dictionary) -> void:
	_island_id = params.get("island_id", -1)
	_tab = StringName(params.get("tab", ACTIVE_TAB))


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Missões"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_pill_row.add_theme_constant_override(&"separation", PILL_GAP)
	for pill: Button in [_active_pill, _done_pill, _steps_pill]:
		_build_pill(pill)
		_pill_row.add_child(pill)
	_steps_pill.text = STEPS_TEXT
	_active_pill.pressed.connect(_show.bind(ACTIVE_TAB))
	_done_pill.pressed.connect(_show.bind(DONE_TAB))
	_steps_pill.pressed.connect(_show.bind(FIRST_STEPS_TAB))
	add_child(_pill_row)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", BLEED_BOTTOM)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", LIST_GAP)
	bleed.add_child(_list)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_build_empty()
	_footer.back.pressed.connect(Router.back)
	add_child(_footer)
	add_child(_detail)
	resized.connect(_layout)
	Session.quests_changed.connect(_refresh)
	Session.first_steps_changed.connect(_refresh)
	_refresh()
	Session.load_quests()


func handle_back() -> bool:
	if _detail.visible:
		_detail.close_panel()
		return true
	return false


# --- Montagem ---


func _build_pill(pill: Button) -> void:
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = SIZE_EXPAND_FILL
	pill.focus_mode = FOCUS_NONE
	pill.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	pill.add_theme_font_override(&"font", ShopStyle.BLACK)
	pill.add_theme_font_size_override(&"font_size", PILL_FONT)


func _paint_pill(pill: Button, on: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_BRIGHT if on else UiPalette.HUD_BLUE_DISC
	style.border_color = UiPalette.HUD_ICE if on else UiPalette.HUD_BLUE
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(PILL_HEIGHT / 2.0))
	style.anti_aliasing = true
	if on:
		style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, UiPalette.HUD_GLOW_ALPHA)
		style.shadow_size = PILL_GLOW
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		pill.add_theme_stylebox_override(state, style)
	var color := Color.WHITE if on else UiPalette.HUD_DIM
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		pill.add_theme_color_override(state, color)


func _build_empty() -> void:
	_empty.alignment = BoxContainer.ALIGNMENT_CENTER
	_empty.mouse_filter = MOUSE_FILTER_IGNORE
	_empty.add_theme_constant_override(&"separation", EMPTY_GAP)
	var ring := PanelContainer.new()
	ring.custom_minimum_size = Vector2(EMPTY_RING, EMPTY_RING)
	ring.size_flags_horizontal = SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_DISC
	style.border_color = UiPalette.HUD_BLUE
	style.set_border_width_all(3)
	style.set_corner_radius_all(roundi(EMPTY_RING / 2.0))
	style.anti_aliasing = true
	ring.add_theme_stylebox_override(&"panel", style)
	var picture := TextureRect.new()
	picture.texture = SCROLL_ICON
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.custom_minimum_size = Vector2(EMPTY_ICON, EMPTY_ICON)
	picture.size_flags_horizontal = SIZE_SHRINK_CENTER
	picture.size_flags_vertical = SIZE_SHRINK_CENTER
	ring.add_child(picture)
	_empty.add_child(ring)
	ShopStyle.text(_empty_title, EMPTY_TITLE_FONT, Color.WHITE)
	_empty_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.add_child(_empty_title)
	ShopStyle.text(_empty_text, EMPTY_TEXT_FONT, UiPalette.HUD_DIM, true)
	_empty_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.add_child(_empty_text)
	add_child(_empty)


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var y := top + BAR + GAP
	_place(_pill_row, Rect2(SIDE, y, width, PILL_HEIGHT))
	y += PILL_HEIGHT + GAP - BLEED
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var list := Rect2(SIDE - BLEED, y, width + BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, list)
	_place(_fade, Rect2(list.position.x, list.end.y - FADE, list.size.x, FADE))
	_place(_empty, Rect2(SIDE, y, width, list.size.y))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Conteúdo ---


## A aba pedida fica guardada: a dos Primeiros passos sem a lista mostra a de andamento até ela chegar.
func shown_tab() -> StringName:
	return ACTIVE_TAB if _tab == FIRST_STEPS_TAB and Session.first_steps.is_empty() else _tab


func _show(tab: StringName) -> void:
	_tab = tab
	_scroll.scroll_vertical = 0
	_refresh()


func _refresh() -> void:
	_steps_pill.visible = not Session.first_steps.is_empty()
	var tab := shown_tab()
	var show_done := tab == DONE_TAB
	_active_pill.text = ACTIVE_TEXT % Session.quests.size()
	_done_pill.text = DONE_TEXT % Session.completed_quests.size()
	_paint_pill(_active_pill, tab == ACTIVE_TAB)
	_paint_pill(_done_pill, show_done)
	_paint_pill(_steps_pill, tab == FIRST_STEPS_TAB)
	var scroll_position := _scroll.scroll_vertical
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if tab == FIRST_STEPS_TAB:
		_fill_first_steps()
		_scroll.set_deferred(&"scroll_vertical", scroll_position)
		_empty.hide()
		_layout()
		return
	var quests := Session.completed_quests if show_done else ActiveQuest.ordered(Session.quests, _island_id)
	var island := -2
	for quest: ActiveQuest in quests:
		if not show_done and quest.island_id != island:
			island = quest.island_id
			_list.add_child(_island_header(quest.island_name, _list.get_child_count() > 0))
		var card := QuestCard.make(quest)
		card.pressed.connect(_detail.open.bind(quest))
		_list.add_child(card)
	_scroll.set_deferred(&"scroll_vertical", scroll_position)
	_empty.visible = quests.is_empty()
	_empty_title.text = EMPTY_DONE_TITLE if show_done else EMPTY_ACTIVE_TITLE
	_empty_text.text = EMPTY_DONE_TEXT if show_done else EMPTY_ACTIVE_TEXT
	if _detail.visible and _detail.quest != null:
		for quest: ActiveQuest in quests:
			if quest.id == _detail.quest.id:
				_detail.open(quest)
	_layout()


## Os prontos primeiro, depois os que faltam e por fim os pegos, cada grupo na ordem da lista.
func _fill_first_steps() -> void:
	var intro := Label.new()
	ShopStyle.text(intro, STEPS_INTRO_FONT, UiPalette.HUD_DIM, true)
	intro.text = STEPS_INTRO
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(intro)
	var steps := Session.first_steps.duplicate()
	steps.sort_custom(func(a: FirstStep, b: FirstStep) -> bool:
		var rank_a := _step_rank(a)
		var rank_b := _step_rank(b)
		return rank_a < rank_b if rank_a != rank_b else a.position < b.position)
	for step: FirstStep in steps:
		var card := FirstStepCard.make(step, Session.first_steps.size())
		card.claim_pressed.connect(_claim_first_step.bind(card))
		_list.add_child(card)


static func _step_rank(step: FirstStep) -> int:
	if step.is_ready():
		return 0
	return 2 if step.claimed else 1


func _claim_first_step(card: FirstStepCard) -> void:
	var result: Result = await Session.claim_first_step(card.step.id)
	if not result.ok and is_instance_valid(card):
		card.set_busy(false)
		card.show_error(result.error)


func _island_header(island_name: String, spaced: bool) -> Control:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 6)
	margin.add_theme_constant_override(&"margin_top", roundi(ISLAND_GAP) if spaced else 0)
	var label := Label.new()
	ShopStyle.text(label, ISLAND_FONT, UiPalette.HUD_DIM)
	label.text = island_name.to_upper()
	margin.add_child(label)
	return margin
