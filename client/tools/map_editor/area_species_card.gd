class_name AreaSpeciesCard
extends PanelContainer
## Um Ecobeast de uma área na ferramenta Área (editor-ui/04 RF-04): os dados dele, a chance e o Peso e o Nível.

signal number_changed(field: EditorNumberField, key: String)
signal remove_requested

const FACE_SIZE := 44
const ELEMENT_SIZE := 18
const CHANCE_FONT := 22
const SMALL_FONT := 12
const NUMBER_WIDTH := 52.0
const PHASE_SIDE := 16.0

var species_id := 0
var _chance: Label
var _bar: ChanceBar


func setup(entry: Dictionary, max_weight: int, max_level: int) -> void:
	species_id = int(entry.get("species_id", 0))
	theme_type_variation = &"SectionPanel"
	var species := GameData.get_species(species_id)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 6)
	add_child(lines)

	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 10)
	lines.add_child(top)
	var face := CreatureFace.new()
	face.face_size = FACE_SIZE
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	face.set_species(species_id)
	top.add_child(face)
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override(&"separation", 4)
	top.add_child(middle)
	var name_label := Label.new()
	name_label.text = "%s  %s" % [AreaSpeciesFacts.number(species_id), species.name if species != null else "?"]
	name_label.theme_type_variation = &"BoldLabel"
	name_label.clip_text = true
	middle.add_child(name_label)
	var tags := HFlowContainer.new()
	tags.add_theme_constant_override(&"h_separation", 4)
	tags.add_theme_constant_override(&"v_separation", 4)
	middle.add_child(tags)
	if species != null:
		for element_id: int in species.element_ids:
			var icon := ElementIcon.new()
			icon.icon_size = ELEMENT_SIZE
			icon.set_element(element_id)
			icon.tooltip_text = GameData.get_element(element_id).name
			icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tags.add_child(icon)
		tags.add_child(rarity_tag(species))
	tags.add_child(phase_letters(AreaSpeciesFacts.phase_ids(species_id)))
	var herd := small_label("grupo %s" % AreaSpeciesFacts.herd_text(species_id))
	herd.tooltip_text = "Quantos nascem juntos em cada grupo"
	herd.mouse_filter = Control.MOUSE_FILTER_PASS
	tags.add_child(herd)
	var right := VBoxContainer.new()
	right.add_theme_constant_override(&"separation", 0)
	right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(right)
	_chance = Label.new()
	_chance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_chance.add_theme_font_size_override(&"font_size", CHANCE_FONT)
	_chance.theme_type_variation = &"BoldLabel"
	right.add_child(_chance)
	var caption := small_label("de chance")
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(caption)

	_bar = ChanceBar.new(4.0)
	lines.add_child(_bar)

	var numbers := HBoxContainer.new()
	numbers.add_theme_constant_override(&"separation", 6)
	lines.add_child(numbers)
	for key: String in ["weight", "min_level", "max_level"]:
		var caption_label := Label.new()
		caption_label.text = {"weight": "Peso", "min_level": "Nível", "max_level": "a"}[key]
		caption_label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
		numbers.add_child(caption_label)
		var field := EditorNumberField.new(1, max_weight if key == "weight" else max_level, true, false)
		field.set_field_width(NUMBER_WIDTH)
		field.set_value(int(entry.get(key, 1)))
		field.changed.connect(func() -> void: number_changed.emit(field, key))
		numbers.add_child(field)
	var remove := Button.new()
	remove.flat = true
	remove.text = "×"
	remove.tooltip_text = "Tirar o Ecobeast da área"
	remove.focus_mode = Control.FOCUS_NONE
	remove.add_theme_color_override(&"font_color", UiPalette.DANGER)
	remove.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	remove.pressed.connect(func() -> void: remove_requested.emit())
	top.add_child(remove)


func set_chance(value: float) -> void:
	_chance.text = AreaSpeciesFacts.percent(value)
	_bar.set_parts([{"color": AreaSpeciesFacts.element_color(species_id), "share": value}])


static func rarity_tag(species: CreatureSpecies) -> PanelContainer:
	var color := AreaSpeciesFacts.rarity_color(species)
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color, 0.2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	panel.add_theme_stylebox_override(&"panel", style)
	var label := small_label(str(AreaSpeciesFacts.rarity(species).get("name", "?")).to_upper())
	label.add_theme_color_override(&"font_color", color)
	panel.add_child(label)
	return panel


## As letras das partes do dia (M, T, F, N), acesas nas que estão em `on`.
static func phase_letters(on: Array[int]) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 2)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for phase: DayPhase in GameData.get_day_phases():
		var lit := on.has(phase.id)
		var box := PanelContainer.new()
		box.custom_minimum_size = Vector2(PHASE_SIDE, PHASE_SIDE)
		box.tooltip_text = "%s: %s" % [phase.name, "nasce" if lit else "não nasce"]
		var style := StyleBoxFlat.new()
		style.bg_color = UiPalette.SURFACE_RAISED if lit else UiPalette.BACKGROUND_DEEP
		style.set_corner_radius_all(4)
		box.add_theme_stylebox_override(&"panel", style)
		var letter := small_label(phase.name.left(1))
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.add_theme_color_override(&"font_color", UiPalette.HUD_PHASE_COLORS.get(phase.slug, UiPalette.TEXT) if lit else UiPalette.TEXT_MUTED)
		box.add_child(letter)
		row.add_child(box)
	return row


static func small_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", SMALL_FONT)
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	return label
