class_name BadgeCasePanel
extends Control
## O Estojo de Insígnias por cima do Perfil (.specs/hub-start/30-profile-screen.md), no estilo do
## detalhe das Missões: a barra até a Liga, a grade das Arenas com as casas secretas, os marcos
## e o Hall da Fama, com o Fechar.

const DIM_ALPHA := 0.72
const MAX_WIDTH := 656.0
const SIDE := 32.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 28.0
const GAP := 18
const VERTICAL_ROOM := 120.0
const TITLE_FONT := 34
const HEADING_FONT := 17
const TEXT_FONT := 22
const COLUMNS := 4
const ICON := 92.0
const CELL_FONT := 18
const ISLAND_FONT := 15
const HALL_FACE := 56.0
const HALL_FONT := 15
const BUTTON_HEIGHT := 76.0
const BUTTON_FONT := 28
const CLOSE_WIDTH := 240.0
const TITLE_TEXT := "Estojo de Insígnias"
const MILESTONES_TITLE := "MARCOS"
const HALL_TITLE := "HALL DA FAMA"
const UNKNOWN := "???"
const SECRET := "Secreta"
const CLOSE_TEXT := "Fechar"

var _card := PanelContainer.new()
var _scroll := ScrollContainer.new()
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
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	_card.add_child(column)
	var title := ProfileStyle.label(TITLE_TEXT, TITLE_FONT, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_content.size_flags_horizontal = SIZE_EXPAND_FILL
	_content.add_theme_constant_override(&"separation", GAP)
	_scroll.add_child(_content)
	column.add_child(_scroll)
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
	column.add_child(close)
	resized.connect(_fit)
	hide()


func open(case: ArenaBadges) -> void:
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_content.add_child(progress(case, TEXT_FONT))
	_content.add_child(_grid(case))
	if not case.milestones.is_empty():
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override(&"separation", 6)
		for milestone: Dictionary in case.milestones:
			var granted := bool(milestone.get("granted", false))
			var prefix := "✓ " if granted else "• "
			var line := ProfileStyle.label(prefix + milestone_text(milestone), TEXT_FONT, UiPalette.HUD_UP if granted else UiPalette.HUD_DIM, true)
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lines.add_child(line)
		_content.add_child(_section(MILESTONES_TITLE, lines))
	var wins: Array = case.league.get("wins", []) as Array
	if not wins.is_empty():
		_content.add_child(_section(HALL_TITLE, _hall(wins)))
	show()
	_fit.call_deferred()


func close_panel() -> void:
	hide()


## "N de 12 para a Liga" e a barra, ou "Liga aberta!".
static func progress(case: ArenaBadges, font: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 10)
	var needed := case.league_badges
	var text := "%d de %d para abrir a Liga" % [mini(case.badges, needed), needed] if case.badges < needed else "Liga aberta! %d insígnias" % case.badges
	column.add_child(ProfileStyle.label(text, font, Color.WHITE))
	column.add_child(ProfileStyle.bar(float(mini(case.badges, needed)) / maxi(needed, 1), UiPalette.HUD_GOLD))
	return column


## As casas do Estojo, em ordem: as Arenas e, no fim, as secretas.
static func cells(case: ArenaBadges) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for arena: Dictionary in case.arenas:
		var title: Variant = arena.get("name")
		var island: Variant = arena.get("island_name")
		var won := bool(arena.get("won", false))
		var known := title != null
		found.append({
			"slug": str(arena.get("badge_slug", "")) if known or won else "",
			"color": ArenaBadges.color_of(arena),
			"won": won,
			"title": str(title) if known else UNKNOWN,
			"island": str(island) if island != null else "",
		})
	for _index: int in case.secret_slots:
		found.append({"slug": "", "color": UiPalette.SURFACE_RAISED, "won": false, "title": UNKNOWN, "island": SECRET})
	return found


static func badge(cell: Dictionary, side: float) -> BadgeIcon:
	var icon := BadgeIcon.new()
	icon.custom_minimum_size = Vector2(side, side)
	icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.set_badge(cell["slug"], cell["color"], cell["won"])
	return icon


## "3 insígnias: +500 moedas e 3 Semente Reforçada" (arenas-league/03).
static func milestone_text(milestone: Dictionary) -> String:
	var gifts: Array[String] = []
	var coins := int(milestone.get("coins", 0))
	if coins > 0:
		gifts.append("+%s moedas" % NumberFormat.thousands(coins))
	var item_id: Variant = milestone.get("item_id")
	if item_id != null:
		var item := GameData.get_item(int(item_id))
		gifts.append("%d %s" % [int(milestone.get("item_quantity", 1)), item.name if item != null else "?"])
	return "%d insígnias: %s" % [int(milestone.get("badges", 0)), " e ".join(gifts)]


func _grid(case: ArenaBadges) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 16)
	for cell: Dictionary in cells(case):
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_theme_constant_override(&"separation", 2)
		column.add_child(badge(cell, ICON))
		var won: bool = cell["won"]
		var title := ProfileStyle.label(cell["title"], CELL_FONT, Color.WHITE if won else UiPalette.HUD_DIM)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(title)
		var island: String = cell["island"]
		if not island.is_empty():
			var under := ProfileStyle.label(island, ISLAND_FONT, UiPalette.HUD_DIM, true)
			under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			under.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			column.add_child(under)
		grid.add_child(column)
	return grid


func _hall(wins: Array) -> VBoxContainer:
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 10)
	for win: Variant in wins:
		if not win is Dictionary:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 8)
		var date := ProfileStyle.label(_day(str(win.get("won_at", ""))), HALL_FONT, UiPalette.HUD_DIM, true)
		date.custom_minimum_size.x = 64
		date.size_flags_vertical = SIZE_SHRINK_CENTER
		row.add_child(date)
		for member: Variant in win.get("team", []):
			if member is Dictionary:
				var face := CreatureFace.new()
				face.custom_minimum_size = Vector2(HALL_FACE, HALL_FACE)
				face.set_species(int(member.get("species_id", 0)))
				row.add_child(face)
		lines.add_child(row)
	return lines


func _section(title: String, body: Control) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	column.add_child(ProfileStyle.label(title, HEADING_FONT, UiPalette.HUD_DIM))
	column.add_child(body)
	return column


static func _day(iso: String) -> String:
	var parts := iso.left(10).split("-")
	return "%s/%s" % [parts[2], parts[1]] if parts.size() == 3 else iso


func _fit() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)
	var room := size.y - VERTICAL_ROOM * 2.0 - BUTTON_HEIGHT - TITLE_FONT * 2.0
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, maxf(room, 200.0))


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_panel()
