class_name BadgeCaseView
extends VBoxContainer

## O Estojo de Insígnias (arenas-league/01): a barra até a Liga e a grade das Arenas,
## com as casas secretas no fim.

const COLUMNS := 4
const ICON_SIZE := 72.0
const NAME_FONT := 18
const ISLAND_FONT := 15
const UNKNOWN := "???"

var _progress_label: Label
var _progress: ProgressBar
var _grid: GridContainer
var _milestones: VBoxContainer
var _hall: VBoxContainer


func _init() -> void:
	add_theme_constant_override(&"separation", 12)
	_progress_label = Label.new()
	_progress_label.theme_type_variation = &"BoldLabel"
	add_child(_progress_label)
	_progress = ProgressBar.new()
	_progress.theme_type_variation = &"XpBar"
	_progress.show_percentage = false
	_progress.custom_minimum_size.y = 14
	add_child(_progress)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override(&"h_separation", 10)
	_grid.add_theme_constant_override(&"v_separation", 14)
	add_child(_grid)
	_milestones = VBoxContainer.new()
	_milestones.add_theme_constant_override(&"separation", 4)
	add_child(_milestones)
	_hall = VBoxContainer.new()
	_hall.add_theme_constant_override(&"separation", 8)
	add_child(_hall)


func set_case(case: ArenaBadges) -> void:
	var needed := case.league_badges
	_progress_label.text = "%d de %d para a Liga" % [mini(case.badges, needed), needed] if case.badges < needed else "Liga aberta! %d insígnias" % case.badges
	_progress.max_value = needed
	_progress.value = mini(case.badges, needed)
	for child: Node in _grid.get_children():
		child.queue_free()
	for arena: Dictionary in case.arenas:
		var title: Variant = arena.get("name")
		var island: Variant = arena.get("island_name")
		var known := title != null
		_grid.add_child(_cell(str(arena.get("badge_slug", "")) if known or bool(arena.get("won", false)) else "", ArenaBadges.color_of(arena), bool(arena.get("won", false)), str(title) if known else UNKNOWN, str(island) if island != null else ""))
	for _index in case.secret_slots:
		_grid.add_child(_cell("", UiPalette.SURFACE_RAISED, false, UNKNOWN, "Secreta"))
	for child: Node in _milestones.get_children():
		child.queue_free()
	if not case.milestones.is_empty():
		var header := Label.new()
		header.text = "Marcos"
		header.theme_type_variation = &"BoldLabel"
		_milestones.add_child(header)
	for milestone: Dictionary in case.milestones:
		var granted := bool(milestone.get("granted", false))
		var prefix := "✓ " if granted else "• "
		_milestones.add_child(_text(prefix + milestone_text(milestone), NAME_FONT, UiPalette.HP_HIGH if granted else UiPalette.TEXT_SECONDARY))
	_fill_hall(case.league.get("wins", []) as Array)


## O Hall da Fama (arenas-league/06): cada vitória contra o Campeão, com a equipe.
func _fill_hall(wins: Array) -> void:
	for child: Node in _hall.get_children():
		child.queue_free()
	if wins.is_empty():
		return
	var header := Label.new()
	header.text = "Hall da Fama"
	header.theme_type_variation = &"BoldLabel"
	_hall.add_child(header)
	for win: Variant in wins:
		if not win is Dictionary:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 8)
		_hall.add_child(row)
		var date := _text(str(win.get("won_at", "")).left(10), ISLAND_FONT, UiPalette.TEXT_SECONDARY)
		date.custom_minimum_size.x = 110
		row.add_child(date)
		for member: Variant in win.get("team", []):
			if member is Dictionary:
				var column := VBoxContainer.new()
				var face := CreatureFace.new()
				face.custom_minimum_size = Vector2(52, 52)
				face.set_species(int(member.get("species_id", 0)))
				column.add_child(face)
				column.add_child(_text("Nv %d" % int(member.get("level", 0)), ISLAND_FONT, UiPalette.TEXT_MUTED))
				row.add_child(column)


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


static func _cell(slug: String, color: Color, won: bool, title: String, island: String) -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 2)
	var icon := BadgeIcon.new()
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.set_badge(slug, color, won)
	column.add_child(icon)
	column.add_child(_text(title, NAME_FONT, UiPalette.TEXT if won else UiPalette.TEXT_SECONDARY))
	if not island.is_empty():
		column.add_child(_text(island, ISLAND_FONT, UiPalette.TEXT_MUTED))
	return column


static func _text(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label
