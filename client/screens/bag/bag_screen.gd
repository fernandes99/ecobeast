extends Control
## A Mochila azul (.specs/hub-start/25-bag-screen.md), aberta por cima do Hub, de Explorar, de
## uma sala, da Liga ou da Loja: o título e as moedas; o filtro em pílulas; a grade de 3
## colunas, que rola; e o rodapé com o Voltar e a Loja (HudFooter). Tocar num item abre o
## detalhe, onde um item de Cura é usado num Ecobeast da equipe.

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
const COINS_HEIGHT := 52.0
const COINS_FONT := 26
const COINS_ICON := 38.0
const GAP := 32.0
const PILL_HEIGHT := 56.0
const PILL_GAP := 12
const PILL_FONT := 24
const PILL_DOT := 14.0
const PILL_GLOW := 8
const COLUMNS := 3
const GRID_GAP := 16
## O contorno e o degrau dos cartões passam da borda: a rolagem tem essa folga.
const GRID_BLEED := 4
const GRID_BLEED_BOTTOM := 12
const FADE := 60.0
const FOOTER_GAP := 16.0
const EMPTY_RING := 200.0
const EMPTY_ICON := 128.0
const EMPTY_TITLE_FONT := 34
const EMPTY_TEXT_FONT := 24
const EMPTY_GAP := 16
const ALL_TEXT := "Todos"
const EMPTY_TITLE := "A Mochila está vazia"
const EMPTY_TEXT := "Sementes e Tônicos comprados na Loja aparecem aqui."
const USED_MESSAGE := "%s usado em %s."
const TAMER_MESSAGE := "%s ligado: mais %d minutos."
const LEVEL_MESSAGE := "%s subiu para o nível %d!"
const TEMPERAMENT_MESSAGE := "%s mudou de Temperamento: %s → %s."
const DONE_MESSAGE := "Pronto! %s mudou."
const BAG_ICON := preload("res://assets/ui/hud_icons/tab_bag.png")
const SHOP := &"shop"

## Os filtros: null é a Todos.
var _filters: Array[ItemCategory] = []
var _filter: ItemCategory = null
var _using := false

var _title := Label.new()
var _coins := PanelContainer.new()
var _coins_label := Label.new()
var _pill_row := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _grid := GridContainer.new()
var _fade := TextureRect.new()
var _empty := VBoxContainer.new()
var _footer := HudFooter.new()
var _detail := BagItemPanel.new()
## Os itens de cuidado (new-items/04) mostram a Evolução e as Técnicas como no fim da luta.
var _evolution_overlay: EvolutionOverlay = preload("res://screens/board_battle/evolution_overlay.tscn").instantiate()
var _skill_overlay: SkillLearnOverlay = preload("res://screens/board_battle/skill_learn_overlay.tscn").instantiate()


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	_build_top_bar()
	_pill_row.add_theme_constant_override(&"separation", PILL_GAP)
	add_child(_pill_row)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, GRID_BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", GRID_BLEED_BOTTOM)
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override(&"h_separation", GRID_GAP)
	_grid.add_theme_constant_override(&"v_separation", GRID_GAP)
	bleed.add_child(_grid)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_build_empty()
	_footer.back.pressed.connect(Router.back)
	_footer.add_button("Loja").pressed.connect(_open_shop)
	add_child(_footer)
	_detail.chosen.connect(_use)
	add_child(_detail)
	add_child(_evolution_overlay)
	add_child(_skill_overlay)
	resized.connect(_layout)
	Session.player_changed.connect(_refresh)
	_refresh()


func handle_back() -> bool:
	if _evolution_overlay.visible:
		_evolution_overlay.go_back()
		return true
	if _skill_overlay.visible:
		_skill_overlay.go_back()
		return true
	if _using:
		return true
	if _detail.visible:
		_detail.step_back()
		return true
	return false


# --- Montagem ---


func _build_top_bar() -> void:
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Mochila"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_coins.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_COIN_FILL
	style.border_color = UiPalette.HUD_BLUE_BRIGHT
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(COINS_HEIGHT / 2.0))
	style.content_margin_left = 8
	style.content_margin_right = 20
	style.anti_aliasing = true
	_coins.add_theme_stylebox_override(&"panel", style)
	var row := ShopStyle.row(10)
	row.add_child(ShopStyle.coin(COINS_ICON))
	ShopStyle.text(_coins_label, COINS_FONT, Color.WHITE)
	row.add_child(_coins_label)
	_coins.add_child(row)
	add_child(_coins)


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
	var center := CenterContainer.new()
	ring.add_child(center)
	var bag := PixelArtRect.new()
	bag.texture = BAG_ICON
	bag.side = EMPTY_ICON
	center.add_child(bag)
	_empty.add_child(ring)
	var title := Label.new()
	ShopStyle.text(title, EMPTY_TITLE_FONT, Color.WHITE)
	title.text = EMPTY_TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.add_child(title)
	var hint := Label.new()
	ShopStyle.text(hint, EMPTY_TEXT_FONT, UiPalette.HUD_DIM, true)
	hint.text = EMPTY_TEXT
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.add_child(hint)
	add_child(_empty)


func _make_pill(category: ItemCategory) -> Button:
	var pill := Button.new()
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = SIZE_EXPAND_FILL
	pill.focus_mode = FOCUS_NONE
	pill.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var content := ShopStyle.row(8)
	if category != null:
		var dot := Control.new()
		dot.custom_minimum_size = Vector2(PILL_DOT, PILL_DOT)
		dot.size_flags_vertical = SIZE_SHRINK_CENTER
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		var color := ShopStyle.category_color(category.id)
		dot.draw.connect(func() -> void: dot.draw_circle(dot.size / 2.0, PILL_DOT / 2.0, color, true, -1.0, true))
		content.add_child(dot)
	var label := Label.new()
	label.name = "Text"
	ShopStyle.text(label, PILL_FONT, UiPalette.HUD_DIM)
	label.text = ALL_TEXT if category == null else category.name
	content.add_child(label)
	pill.add_child(content)
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pill.pressed.connect(_show_filter.bind(category))
	_paint_pill(pill, category == _filter)
	return pill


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
	var label := pill.find_child("Text", true, false) as Label
	label.add_theme_color_override(&"font_color", Color.WHITE if on else UiPalette.HUD_DIM)


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var coins := Vector2(_coins.get_combined_minimum_size().x, COINS_HEIGHT)
	_place(_coins, Rect2(Vector2(size.x - SIDE - coins.x, top + (BAR - COINS_HEIGHT) / 2.0), coins))
	var y := top + BAR + GAP
	_place(_pill_row, Rect2(SIDE, y, width, PILL_HEIGHT))
	y += PILL_HEIGHT + GAP - GRID_BLEED
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var grid := Rect2(SIDE - GRID_BLEED, y, width + GRID_BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, grid)
	_place(_fade, Rect2(grid.position.x, grid.end.y - FADE, grid.size.x, FADE))
	_place(_empty, Rect2(SIDE, top + BAR, width, footer_top - top - BAR))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Conteúdo ---


func _owned_items(category: ItemCategory) -> Array[Item]:
	var items: Array[Item] = []
	for item: Item in GameData.get_items():
		if (category == null or item.item_category_id == category.id) and Session.player.quantity_of(item.id) > 0:
			items.append(item)
	return items


func _show_filter(category: ItemCategory) -> void:
	_filter = category
	_scroll.scroll_vertical = 0
	_refresh()


## Remonta as pílulas e a grade: a quantidade muda depois de usar e na volta da Loja.
func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	_coins_label.text = NumberFormat.thousands(player.coins)
	_filters = [null]
	for category: ItemCategory in GameData.get_item_categories():
		if not _owned_items(category).is_empty():
			_filters.append(category)
	if not _filters.has(_filter):
		_filter = null
	var scroll_position := _scroll.scroll_vertical
	for node: Node in _pill_row.get_children() + _grid.get_children():
		node.get_parent().remove_child(node)
		node.queue_free()
	for category: ItemCategory in _filters:
		_pill_row.add_child(_make_pill(category))
	for item: Item in _owned_items(_filter):
		var card := BagItemCard.make(item, player.quantity_of(item.id))
		card.pressed.connect(_open_detail.bind(item))
		_grid.add_child(card)
	_scroll.set_deferred(&"scroll_vertical", scroll_position)
	var empty := _filters.size() == 1
	_empty.visible = empty
	_pill_row.visible = not empty
	_layout()
	if _detail.item != null:
		_detail.set_state(player.quantity_of(_detail.item.id), _using)


func _open_detail(item: Item) -> void:
	_detail.open(item)
	_refresh()


func _use(item_id: int, uid: String, extra: Dictionary) -> void:
	if _using:
		return
	var item := _detail.item
	var target := _creature_name(uid)
	_using = true
	_footer.back.disabled = true
	_refresh()
	var result: Result = await Session.use_item(item_id, uid, extra)
	if result.ok:
		var care: Dictionary = result.data
		if item.is_tamer_item():
			_detail.show_used(TAMER_MESSAGE % [item.name, item.effect_minutes])
		else:
			_detail.show_used(_care_message(care, target) if not care.is_empty() else USED_MESSAGE % [item.name, target])
		if not care.is_empty():
			await _celebrate(care, uid, target)
	_using = false
	_footer.back.disabled = false
	_refresh()
	if not result.ok:
		_detail.show_error(result.error)


func _care_message(care: Dictionary, target: String) -> String:
	var before := DictFields.get_int(care, "level_before")
	var after := DictFields.get_int(care, "level_after")
	if after > before:
		return LEVEL_MESSAGE % [target, after]
	var old_temperament := DictFields.get_int(care, "temperament_before_id", -1)
	if old_temperament >= 0:
		var creature := _party_creature(DictFields.get_string(care, "creature_uid"))
		if creature != null:
			return TEMPERAMENT_MESSAGE % [target, GameData.get_temperament(old_temperament).name, GameData.get_temperament(creature.temperament_id).name]
	return DONE_MESSAGE % target


## A Evolução e as Técnicas da Bala, da Flor e do Pergaminho, com as telas da luta.
func _celebrate(care: Dictionary, uid: String, target: String) -> void:
	var creature := _party_creature(uid)
	if creature == null:
		return
	var learned: Array[int] = []
	var pending: Array[int] = []
	for id: Variant in DictFields.get_array(care, "learned_skill_ids"):
		learned.append(int(id))
	for id: Variant in DictFields.get_array(care, "pending_skill_ids"):
		pending.append(int(id))
	var evolved_from := DictFields.get_int(care, "evolved_from_species_id", -1)
	if evolved_from > 0:
		var now := _party_creature(uid)
		if now != null:
			await _evolution_overlay.play_done(evolved_from, now.species_id, target)
			target = now.display_name(GameData.get_species(now.species_id))
			creature = now
	var evolution := DictFields.get_int(care, "evolution_species_id", -1)
	if evolution > 0:
		var evolved := await _evolution_overlay.play(uid, creature.species_id, evolution, target)
		if evolved != null:
			learned = evolved.learned_skill_ids
			pending = evolved.pending_skill_ids
			target = evolved.creature.display_name(GameData.get_species(evolved.creature.species_id))
	for skill_id: int in learned:
		await _skill_overlay.play_learned(target, skill_id)
	var known := creature.skills
	for skill_id: int in pending:
		var chosen := await _skill_overlay.play_choice(uid, target, skill_id, known)
		if chosen != null:
			known = chosen.creature.skills
	if evolution > 0 or not pending.is_empty():
		await Session.load_player()


func _party_creature(uid: String) -> CreatureInstance:
	for creature: CreatureInstance in Session.player.party:
		if creature.uid == uid:
			return creature
	return null


func _creature_name(uid: String) -> String:
	for creature: CreatureInstance in Session.player.party:
		if creature.uid == uid:
			return creature.display_name(GameData.get_species(creature.species_id))
	return ""


## Aberta pela Loja, a Loja do rodapé volta para ela em vez de empilhar outra.
func _open_shop() -> void:
	if Router.previous_id() == SHOP:
		Router.back()
	else:
		Router.push(SHOP)
