extends Control
## O detalhe azul do Ecobeast (.specs/creature-details/04-blue-details.md): o título fixo com o
## lugar na equipe ou no Santuário e, numa página que rola, o cartão do topo, Sobre, Atributos,
## Genes e Treino, Técnicas, Evolução, Origem e o Soltar. O rodapé tem o Voltar, o Anterior e o
## Próximo; deslizar o cartão do topo faz o mesmo.

const NicknamePanelScene := preload("res://screens/creature_details/nickname_panel.tscn")
const ReleasePanelScene := preload("res://screens/creature_details/release_panel.tscn")
const HeldItemPanelScene := preload("res://screens/creature_details/held_item_panel.tscn")
const ItemIconScene := preload("res://ui/components/item_icon.tscn")

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 40
const GAP := 26
const SECTION_GAP := 12
const BLEED := 4
const FADE := 60.0
const FOOTER_GAP := 16.0
const BOTTOM_ROOM := 24.0
const TEXT_FONT := 21
const SMALL_FONT := 19
const RADAR_HEIGHT := 430.0
const ITEM_ICON := 40
const ITEM_BUTTON := Vector2(150.0, 54.0)
const STAT_NAME := 92.0
const STAT_VALUE := 96.0
const STAT_NUMBER := 52.0
const TABLE_ROW := 44.0
const MINI_BAR := 10.0
const GENES_FONT := 54
const STAR := 26.0
const SKILL_ICON := 52
const SKILL_NAME_FONT := 26
const SKILL_HEIGHT := 96.0
const PP_WIDTH := 112.0
const FACE := 104
const ARROW_FONT := 34
const ARROW_WIDTH := 40.0
const MYSTERY_RING := 4.0
const MYSTERY_FONT := 52
const FORM_WIDTH := 132.0
const GENE_MAX := 31
const TRAINING_MAX := 252
const TRAINING_TOTAL := 510
const SKILL_SLOTS := 3
const NONE_TEXT := "—"
const UNKNOWN_TEXT := "???"
const NO_ITEM := "Nenhum"
const GENDERS: Dictionary[String, String] = {"male": "Macho", "female": "Fêmea", "none": "Sem gênero"}
const PLACES: Array[String] = ["Equipe", "Santuário"]
const LAST_HINT := "O último Ecobeast da equipe não pode ser solto."

var _uid := ""
var _codex: Codex = null

var _title := Label.new()
var _scroll := ScrollContainer.new()
var _column := VBoxContainer.new()
var _fade := TextureRect.new()
var _hero := CreatureHeroCard.new()
var _about := ProfileStyle.card()
var _attributes := ProfileStyle.card()
var _radar := StatRadar.new()
var _temperament_note := Label.new()
var _genes := ProfileStyle.card()
var _skills_heading: HBoxContainer = null
var _skills := VBoxContainer.new()
var _evolution := ProfileStyle.card()
var _origin := ProfileStyle.card()
var _release_button := Button.new()
var _release_hint := Label.new()
var _footer := HudFooter.new()
var _previous: Button = null
var _next: Button = null
var _nickname_panel: NicknamePanel = NicknamePanelScene.instantiate()
var _release_panel: ReleasePanel = ReleasePanelScene.instantiate()
var _held_item_panel: HeldItemPanel = HeldItemPanelScene.instantiate()
var _skill_panel := SkillPanel.new()


func setup(params: Dictionary) -> void:
	_uid = params.get("uid", "")


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_build_page()
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_footer.back.pressed.connect(Router.back)
	_previous = _footer.add_button("‹ Anterior")
	_previous.pressed.connect(_step.bind(-1))
	_next = _footer.add_button("Próximo ›")
	_next.pressed.connect(_step.bind(1))
	add_child(_footer)
	for panel: Control in [_nickname_panel, _release_panel, _held_item_panel, _skill_panel]:
		add_child(panel)
	_skill_panel.hide()
	_nickname_panel.save_pressed.connect(_save_nickname)
	_release_panel.release_pressed.connect(_release)
	_held_item_panel.item_chosen.connect(_hold_item)
	_hero.rename_pressed.connect(_open_nickname_panel)
	_hero.swiped.connect(_step)
	resized.connect(_layout)
	Session.player_changed.connect(_refresh)
	_refresh()
	_layout()
	_load_codex()


func handle_back() -> bool:
	if _skill_panel.visible:
		_skill_panel.close_panel()
		return true
	if _nickname_panel.visible:
		_nickname_panel.close()
		return true
	if _release_panel.visible:
		_release_panel.close()
		return true
	if _held_item_panel.visible:
		_held_item_panel.close()
		return true
	return false


# --- Montagem ---


func _build_page() -> void:
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", roundi(BOTTOM_ROOM))
	_column.size_flags_horizontal = SIZE_EXPAND_FILL
	_column.add_theme_constant_override(&"separation", GAP)
	bleed.add_child(_column)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_column.add_child(_hero)
	_column.add_child(_section(ProfileStyle.heading("SOBRE"), _about))
	_radar.custom_minimum_size.y = RADAR_HEIGHT
	_radar.mouse_filter = MOUSE_FILTER_IGNORE
	ShopStyle.text(_temperament_note, TEXT_FONT, UiPalette.HUD_DIM, true)
	_temperament_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var attributes := _body(_attributes)
	attributes.add_child(_radar)
	attributes.add_child(_temperament_note)
	_column.add_child(_section(ProfileStyle.heading("ATRIBUTOS"), _attributes))
	_column.add_child(_section(ProfileStyle.heading("GENES E TREINO"), _genes))
	_skills_heading = ProfileStyle.heading("TÉCNICAS", " ")
	_skills.add_theme_constant_override(&"separation", SECTION_GAP)
	_column.add_child(_section(_skills_heading, _skills))
	_column.add_child(_section(ProfileStyle.heading("EVOLUÇÃO"), _evolution))
	_column.add_child(_section(ProfileStyle.heading("ORIGEM"), _origin))
	_release_button.text = "Soltar"
	DetailsStyle.paint_button(_release_button, &"danger")
	_release_button.pressed.connect(_open_release_panel)
	ShopStyle.text(_release_hint, SMALL_FONT, UiPalette.HUD_DIM, true)
	_release_hint.text = LAST_HINT
	_release_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var release := VBoxContainer.new()
	release.add_theme_constant_override(&"separation", 10)
	release.add_child(_release_button)
	release.add_child(_release_hint)
	_column.add_child(release)


func _section(heading: Control, content: Control) -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override(&"separation", SECTION_GAP)
	section.add_child(heading)
	section.add_child(content)
	return section


## Esvazia o cartão e devolve a coluna nova de dentro dele.
func _body(card: Control, separation := 14) -> VBoxContainer:
	for child: Node in card.get_children():
		card.remove_child(child)
		child.queue_free()
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.add_theme_constant_override(&"separation", separation)
	card.add_child(body)
	return body


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var y := top + BAR + 8.0
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var list := Rect2(SIDE - BLEED, y, size.x - SIDE * 2.0 + BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, list)
	_place(_fade, Rect2(list.position.x, list.end.y - FADE, list.size.x, FADE))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Dados ---


func _creature() -> CreatureInstance:
	if Session.player == null:
		return null
	for creature: CreatureInstance in Session.player.party + Session.storage:
		if creature.uid == _uid:
			return creature
	return null


## A lista onde o Ecobeast está: a equipe ou o Santuário.
func _place_list() -> Array[CreatureInstance]:
	if Session.player != null:
		for creature: CreatureInstance in Session.player.party:
			if creature.uid == _uid:
				return Session.player.party
	return Session.storage


func _step(step: int) -> void:
	var list := _place_list()
	if list.size() < 2:
		return
	var index := -1
	for at: int in list.size():
		if list[at].uid == _uid:
			index = at
	if index < 0:
		return
	_uid = list[posmod(index + step, list.size())].uid
	_refresh()
	_scroll.scroll_vertical = 0


func _load_codex() -> void:
	var result: Result = await Session.load_codex()
	if not is_inside_tree():
		return
	if not result.ok:
		return
	_codex = result.data
	var creature := _creature()
	if creature != null:
		_show_evolution(creature)


func _refresh() -> void:
	var creature := _creature()
	# Sem criatura só enquanto o Router troca de tela (a sessão caiu, por exemplo).
	if creature == null:
		return
	var species := GameData.get_species(creature.species_id)
	var list := _place_list()
	var in_party := Session.player.party.has(creature)
	_title.text = "%s · %d de %d" % [PLACES[0 if in_party else 1], list.find(creature) + 1, list.size()]
	_previous.disabled = list.size() < 2
	_next.disabled = list.size() < 2
	_hero.set_creature(creature)
	_show_about(creature, species)
	_show_attributes(creature)
	_show_genes(creature)
	_show_skills(creature)
	_show_evolution(creature)
	_show_origin(creature, species)
	var is_last := in_party and Session.player.party.size() == 1
	_release_button.disabled = is_last
	_release_hint.visible = is_last


# --- Seções ---


func _show_about(creature: CreatureInstance, species: CreatureSpecies) -> void:
	var body := _body(_about, 0)
	var description := ProfileStyle.label(species.description, TEXT_FONT, UiPalette.HUD_ICE, true)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(description)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10.0
	body.add_child(spacer)
	var creature_trait := GameData.get_trait(creature.trait_id)
	var trait_block := VBoxContainer.new()
	trait_block.add_theme_constant_override(&"separation", -4)
	trait_block.add_child(ProfileStyle.row("Traço", creature_trait.name))
	var trait_text := ProfileStyle.label(creature_trait.description, SMALL_FONT, UiPalette.HUD_DIM, true)
	trait_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trait_block.add_child(trait_text)
	var bottom := Control.new()
	bottom.custom_minimum_size.y = 12.0
	trait_block.add_child(bottom)
	var lines: Array[Control] = [
		ProfileStyle.row("Temperamento", GameData.get_temperament(creature.temperament_id).name),
		trait_block,
		_item_row(creature),
		ProfileStyle.row("Gênero", GENDERS.get(creature.gender, NONE_TEXT)),
	]
	ProfileStyle.add_rows(body, lines)


func _item_row(creature: CreatureInstance) -> HBoxContainer:
	var held := GameData.get_item(creature.held_item_id) if creature.held_item_id > 0 else null
	var line := HBoxContainer.new()
	line.custom_minimum_size.y = ProfileStyle.ROW_HEIGHT + 12.0
	line.add_theme_constant_override(&"separation", 12)
	var title := ProfileStyle.label("Item", ProfileStyle.ROW_FONT, UiPalette.HUD_DIM, true)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size_flags_vertical = SIZE_FILL
	line.add_child(title)
	if held != null:
		var icon: ItemIcon = ItemIconScene.instantiate()
		icon.icon_size = ITEM_ICON
		icon.size_flags_vertical = SIZE_SHRINK_CENTER
		icon.set_item(held)
		line.add_child(icon)
	var item_name := ProfileStyle.label(held.name if held != null else NO_ITEM, ProfileStyle.ROW_VALUE_FONT, Color.WHITE if held != null else UiPalette.HUD_DIM)
	item_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item_name.size_flags_vertical = SIZE_FILL
	line.add_child(item_name)
	var button := Button.new()
	button.text = "Trocar" if held != null else "Equipar"
	DetailsStyle.paint_button(button, &"blue")
	button.custom_minimum_size = ITEM_BUTTON
	button.add_theme_font_size_override(&"font_size", 22)
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.pressed.connect(_open_held_item_panel)
	line.add_child(button)
	return line


func _show_attributes(creature: CreatureInstance) -> void:
	var temperament := GameData.get_temperament(creature.temperament_id)
	if temperament.is_neutral():
		_radar.set_stats(creature.stats, "", "")
		_temperament_note.text = "%s: sem efeito nos atributos" % temperament.name
		return
	_radar.set_stats(creature.stats, temperament.increased_stat_slug, temperament.decreased_stat_slug)
	_temperament_note.text = "%s: +10%% em %s, −10%% em %s" % [
		temperament.name,
		GameData.get_row("stats", temperament.increased_stat_id)["short_name"],
		GameData.get_row("stats", temperament.decreased_stat_id)["short_name"],
	]


func _show_genes(creature: CreatureInstance) -> void:
	var body := _body(_genes, 6)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 14)
	var total := ProfileStyle.label(str(creature.genes_total), GENES_FONT, Color.WHITE)
	top.add_child(total)
	var total_text := VBoxContainer.new()
	total_text.alignment = BoxContainer.ALIGNMENT_CENTER
	total_text.add_theme_constant_override(&"separation", -4)
	total_text.size_flags_horizontal = SIZE_EXPAND_FILL
	total_text.add_child(ProfileStyle.label("de %d" % (GENE_MAX * StatBlock.SLUGS.size()), SMALL_FONT, UiPalette.HUD_DIM, true))
	total_text.add_child(ProfileStyle.label("Genes", TEXT_FONT + 2, UiPalette.HUD_ICE))
	top.add_child(total_text)
	var rank := VBoxContainer.new()
	rank.alignment = BoxContainer.ALIGNMENT_CENTER
	rank.add_theme_constant_override(&"separation", 2)
	rank.add_child(DetailsStyle.stars(UiPalette.GENE_RANK_STARS.get(creature.genes_rank_slug, 0), STAR))
	var rank_name := ProfileStyle.label(creature.genes_rank_name, TEXT_FONT, UiPalette.HUD_GOLD)
	rank_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rank.add_child(rank_name)
	top.add_child(rank)
	body.add_child(top)
	var space := Control.new()
	space.custom_minimum_size.y = 6.0
	body.add_child(space)
	body.add_child(_table_header())
	var temperament := GameData.get_temperament(creature.temperament_id)
	var training_total := 0
	for slug: String in StatBlock.SLUGS:
		training_total += creature.training_points.get_value(slug)
		body.add_child(ProfileStyle.rule())
		body.add_child(_stat_row(creature, slug, temperament))
	body.add_child(ProfileStyle.rule())
	var foot := ProfileStyle.label("Treino somado: %d de %d, ganho ao vencer lutas" % [training_total, TRAINING_TOTAL], SMALL_FONT - 1, UiPalette.HUD_DIM, true)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(foot)


func _table_header() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	var titles: Array[String] = ["", "Valor", "Genes", "Treino"]
	var widths: Array[float] = [STAT_NAME, STAT_VALUE, 0.0, 0.0]
	for index: int in titles.size():
		var label := ProfileStyle.label(titles[index], SMALL_FONT - 2, UiPalette.HUD_DIM)
		label.custom_minimum_size.x = widths[index]
		if widths[index] == 0.0:
			label.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(label)
	return row


func _stat_row(creature: CreatureInstance, slug: String, temperament: Temperament) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = TABLE_ROW
	row.add_theme_constant_override(&"separation", 12)
	var stat_name: String = GameData.get_row("stats", GameData.get_stat_id(slug))["short_name"]
	var name_label := ProfileStyle.label(stat_name, TEXT_FONT, UiPalette.HUD_ICE)
	name_label.custom_minimum_size.x = STAT_NAME
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var color := Color.WHITE
	var mark := ""
	if slug == temperament.increased_stat_slug and not temperament.is_neutral():
		color = UiPalette.HUD_UP
		mark = " ▲"
	elif slug == temperament.decreased_stat_slug and not temperament.is_neutral():
		color = UiPalette.HUD_DOWN
		mark = " ▼"
	var value := ProfileStyle.label(str(creature.stats.get_value(slug)) + mark, TEXT_FONT + 2, color)
	value.custom_minimum_size.x = STAT_VALUE
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value)
	var genes := creature.genes.get_value(slug)
	row.add_child(_mini(genes, GENE_MAX, UiPalette.HUD_GOLD if genes == GENE_MAX else UiPalette.HUD_BLUE_BRIGHT))
	row.add_child(_mini(creature.training_points.get_value(slug), TRAINING_MAX, UiPalette.HUD_UP))
	return row


## A barrinha com o número na frente, de uma coluna da tabela.
func _mini(value: int, maximum: int, color: Color) -> HBoxContainer:
	var cell := HBoxContainer.new()
	cell.size_flags_horizontal = SIZE_EXPAND_FILL
	cell.add_theme_constant_override(&"separation", 8)
	var number := ProfileStyle.label(str(value), SMALL_FONT, Color.WHITE)
	number.custom_minimum_size.x = STAT_NUMBER
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.add_child(number)
	cell.add_child(DetailsStyle.line_bar(float(value) / maximum, color, MINI_BAR))
	return cell


func _show_skills(creature: CreatureInstance) -> void:
	for child: Node in _skills.get_children():
		_skills.remove_child(child)
		child.queue_free()
	(_skills_heading.get_child(1) as Label).text = "%d de %d" % [creature.skills.size(), SKILL_SLOTS]
	for index: int in SKILL_SLOTS:
		_skills.add_child(_skill_card(creature.skills[index]) if index < creature.skills.size() else _empty_skill())


func _skill_card(slot: SkillSlot) -> PanelContainer:
	var skill := GameData.get_skill(slot.skill_id)
	var card := RankedStyle.card(UiPalette.HUD_BLUE, 16.0)
	card.custom_minimum_size.y = SKILL_HEIGHT
	_tappable(card, _skill_panel.open.bind(slot))
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 16)
	card.add_child(row)
	var icon := ElementIcon.new()
	icon.icon_size = SKILL_ICON
	icon.set_element(skill.element_id)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.mouse_filter = MOUSE_FILTER_IGNORE
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override(&"separation", 0)
	var title := ProfileStyle.label(skill.name, SKILL_NAME_FONT, Color.WHITE)
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.add_child(title)
	var parts: Array[String] = [GameData.get_row("skill_categories", skill.skill_category_id)["name"]]
	if skill.power > 0:
		parts.append("Poder %d" % skill.power)
	parts.append("Prec. %d" % skill.accuracy if skill.accuracy > 0 else "Nunca erra")
	text.add_child(ProfileStyle.label(" · ".join(parts), SMALL_FONT - 1, UiPalette.HUD_DIM, true))
	row.add_child(text)
	var pp := VBoxContainer.new()
	pp.mouse_filter = MOUSE_FILTER_IGNORE
	pp.custom_minimum_size.x = PP_WIDTH
	pp.alignment = BoxContainer.ALIGNMENT_CENTER
	pp.add_theme_constant_override(&"separation", 6)
	var ratio := float(slot.current_pp) / maxi(skill.max_pp, 1)
	var pp_text := ProfileStyle.label("PP %d/%d" % [slot.current_pp, skill.max_pp], SMALL_FONT, UiPalette.HUD_DOWN if ratio <= 0.25 else Color.WHITE)
	pp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pp.add_child(pp_text)
	pp.add_child(DetailsStyle.line_bar(ratio, TeamRow.hp_color(ratio), MINI_BAR))
	row.add_child(pp)
	return card


func _empty_skill() -> PanelContainer:
	var card := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UiPalette.HUD_NAVY_DEEP, 0.5)
	box.border_color = Color(UiPalette.HUD_BLUE_BRIGHT, ProfileStyle.RULE_ALPHA)
	box.set_border_width_all(2)
	box.set_corner_radius_all(roundi(ProfileStyle.RADIUS))
	card.add_theme_stylebox_override(&"panel", box)
	card.custom_minimum_size.y = SKILL_HEIGHT * 0.7
	var label := ProfileStyle.label("Vazio", TEXT_FONT, UiPalette.HUD_DIM, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(label)
	return card


## Põe um botão invisível por cima do cartão, que escurece ao apertar.
func _tappable(card: PanelContainer, action: Callable) -> void:
	var tap := Button.new()
	tap.flat = true
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		tap.add_theme_stylebox_override(state, empty)
	tap.focus_mode = FOCUS_NONE
	tap.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	tap.pressed.connect(action)
	tap.button_down.connect(func() -> void: card.modulate = UiPalette.PRESSED_TINT)
	tap.button_up.connect(func() -> void: card.modulate = Color.WHITE)
	card.add_child(tap)


func _show_evolution(creature: CreatureInstance) -> void:
	var body := _body(_evolution)
	var line := GameData.get_evolution_line(creature.species_id)
	if line.size() < 2:
		var single := ProfileStyle.label("Não evolui.", TEXT_FONT, UiPalette.HUD_DIM, true)
		single.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(single)
		return
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 4)
	var previous_id := -1
	for step: Dictionary in line:
		var rule: EvolutionRule = step["rule"]
		if rule != null:
			if rule.species_id != previous_id:
				row.add_child(_center_label("ou", SMALL_FONT, UiPalette.HUD_DIM))
			row.add_child(_arrow())
		previous_id = step["species_id"]
		row.add_child(_form(step["species_id"], step["species_id"] == creature.species_id))
	body.add_child(row)


func _status(species_id: int) -> Codex.Status:
	if _codex == null:
		return Codex.Status.CAUGHT
	return _codex.status(species_id)


func _form(species_id: int, is_current: bool) -> VBoxContainer:
	var form := VBoxContainer.new()
	form.mouse_filter = MOUSE_FILTER_IGNORE
	form.custom_minimum_size.x = FORM_WIDTH
	form.add_theme_constant_override(&"separation", 6)
	var status := _status(species_id) if not is_current else Codex.Status.CAUGHT
	if status == Codex.Status.UNKNOWN:
		form.add_child(_mystery())
		form.add_child(_center_label(UNKNOWN_TEXT, SMALL_FONT, UiPalette.HUD_DIM))
		return form
	var face := CreatureFace.new()
	face.face_size = FACE
	face.size_flags_horizontal = SIZE_SHRINK_CENTER
	face.mouse_filter = MOUSE_FILTER_IGNORE
	face.set_silhouette(status == Codex.Status.SEEN)
	face.set_species(species_id)
	form.add_child(face)
	var species_name := GameData.get_species(species_id).name
	form.add_child(_center_label(species_name, SMALL_FONT, UiPalette.HUD_GOLD if is_current else Color.WHITE))
	if is_current:
		form.add_child(_center_label("você está aqui", SMALL_FONT - 3, UiPalette.HUD_GOLD, true))
	return form


## O lugar da forma nunca vista: o círculo escuro com o aro azul e o "?" claro.
func _mystery() -> Control:
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(FACE, FACE)
	disc.size_flags_horizontal = SIZE_SHRINK_CENTER
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	disc.draw.connect(func() -> void:
		var center := disc.size / 2.0
		disc.draw_circle(center, FACE / 2.0, UiPalette.HUD_BLUE, true, -1.0, true)
		disc.draw_circle(center, FACE / 2.0 - MYSTERY_RING, UiPalette.HUD_NAVY_DEEP, true, -1.0, true))
	var mark := _center_label("?", MYSTERY_FONT, UiPalette.HUD_ICE)
	mark.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	disc.add_child(mark)
	return disc


## Só a seta: o que a evolução pede fica em segredo.
func _arrow() -> Label:
	var arrow := _center_label("›", ARROW_FONT, UiPalette.HUD_BLUE_BRIGHT)
	arrow.custom_minimum_size = Vector2(ARROW_WIDTH, FACE)
	arrow.size_flags_vertical = SIZE_SHRINK_BEGIN
	return arrow


func _center_label(text: String, font: int, color: Color, bold := false) -> Label:
	var label := ProfileStyle.label(text, font, color, bold)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _show_origin(creature: CreatureInstance, species: CreatureSpecies) -> void:
	var body := _body(_origin, 0)
	var mine := creature.original_player_id.is_empty() or creature.original_player_id == Session.player.id
	var habitats := GameData.get_habitat_names(species.id)
	var lines: Array[Control] = [
		ProfileStyle.row("Capturado em", _date_text(creature.caught_at)),
		ProfileStyle.row("Domador original", "Você" if mine else "Outro Domador", null, Color.WHITE if mine else UiPalette.HUD_GOLD),
		_wrapped_row("Onde vive", ", ".join(habitats) if not habitats.is_empty() else NONE_TEXT),
	]
	if creature.is_prismatic:
		lines.append(ProfileStyle.row("Raridade", "Prismático", null, UiPalette.HUD_GOLD))
	ProfileStyle.add_rows(body, lines)


## O nome em cima e o valor embaixo, quebrando a linha, para textos longos.
func _wrapped_row(title: String, value: String) -> VBoxContainer:
	var block := VBoxContainer.new()
	block.add_theme_constant_override(&"separation", 2)
	var top := Control.new()
	top.custom_minimum_size.y = 10.0
	block.add_child(top)
	block.add_child(ProfileStyle.label(title, ProfileStyle.ROW_FONT, UiPalette.HUD_DIM, true))
	var text := ProfileStyle.label(value, TEXT_FONT + 1, Color.WHITE)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	block.add_child(text)
	var bottom := Control.new()
	bottom.custom_minimum_size.y = 10.0
	block.add_child(bottom)
	return block


func _date_text(iso: String) -> String:
	if iso.is_empty():
		return NONE_TEXT
	var unix := Time.get_unix_time_from_datetime_string(iso)
	unix += Time.get_time_zone_from_system().get("bias", 0) * 60
	var date := Time.get_date_dict_from_unix_time(unix)
	return "%02d/%02d/%04d" % [date["day"], date["month"], date["year"]]


# --- Ações ---


func _open_nickname_panel() -> void:
	var creature := _creature()
	if creature != null:
		_nickname_panel.open(creature.nickname)


func _save_nickname(nickname: String) -> void:
	_nickname_panel.set_busy(true)
	var result: Result = await Session.set_nickname(_uid, nickname)
	_nickname_panel.set_busy(false)
	if result.ok:
		_nickname_panel.close()
	else:
		_nickname_panel.show_error(result.error)


func _open_held_item_panel() -> void:
	var creature := _creature()
	if creature != null:
		var creature_name := creature.display_name(GameData.get_species(creature.species_id))
		_held_item_panel.open(creature_name, creature.held_item_id, Session.player.inventory)


func _hold_item(item_id: int) -> void:
	_held_item_panel.set_busy(true)
	var result: Result = await Session.hold_item(_uid, item_id)
	_held_item_panel.set_busy(false)
	if result.ok:
		_held_item_panel.close()
	else:
		_held_item_panel.show_error(result.error)


func _open_release_panel() -> void:
	var creature := _creature()
	if creature != null:
		_release_panel.open(creature.display_name(GameData.get_species(creature.species_id)))


func _release() -> void:
	var creature := _creature()
	if creature != null and Session.player.party.has(creature) and not await LeagueGuard.confirm(self):
		_release_panel.close()
		return
	_release_panel.set_busy(true)
	var result: Result = await Session.release_creature(_uid)
	_release_panel.set_busy(false)
	if result.ok:
		_release_panel.close()
		Router.back()
	else:
		_release_panel.show_error(result.error)
