class_name AreaSummary
extends PanelContainer
## O "Quem nasce aqui" da ferramenta Área (editor-ui/04 RF-02 e RF-03): a chance de cada Ecobeast,
## quem nasce em cada parte do dia e os avisos.

const BAR_HEIGHT := 24.0
const PHASE_FACE := 22
const PHASE_FACES := 4
const DOMINANT := 80.0

var _header: Label
var _bar: ChanceBar
var _phases: GridContainer
var _hints: VBoxContainer


func _init() -> void:
	theme_type_variation = &"SectionPanel"
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 6)
	add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var title := Label.new()
	title.text = "Quem nasce aqui"
	title.theme_type_variation = &"BoldLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	_header = AreaSpeciesCard.small_label("")
	top.add_child(_header)
	_bar = ChanceBar.new(BAR_HEIGHT)
	column.add_child(_bar)
	var caption := AreaSpeciesCard.small_label("A chance de cada um a cada sorteio: o peso dividido pela soma dos pesos.")
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(caption)
	_phases = GridContainer.new()
	_phases.columns = 4
	_phases.add_theme_constant_override(&"h_separation", 6)
	column.add_child(_phases)
	_hints = VBoxContainer.new()
	_hints.add_theme_constant_override(&"separation", 2)
	column.add_child(_hints)


func show_area(area: Dictionary, hex_count: int) -> void:
	var entries: Array = area.get("species", [])
	var chances := AreaSpeciesFacts.chances(entries)
	var parts: Array[Dictionary] = []
	var lowest := 0
	var highest := 0
	for index: int in entries.size():
		var species_id := int(entries[index].get("species_id", 0))
		parts.append({"color": AreaSpeciesFacts.element_color(species_id), "share": chances[index], "face": AreaSpeciesFacts.face(species_id)})
		var low := int(entries[index].get("min_level", 0))
		var high := int(entries[index].get("max_level", 0))
		lowest = low if index == 0 else mini(lowest, low)
		highest = maxi(highest, high)
	_bar.set_parts(parts)
	_header.text = "%d hex" % hex_count + ("  ·  Níveis %d–%d" % [lowest, highest] if not entries.is_empty() else "")

	for child: Node in _phases.get_children():
		_phases.remove_child(child)
		child.queue_free()
	for child: Node in _hints.get_children():
		_hints.remove_child(child)
		child.queue_free()
	var phases_of := AreaSpeciesFacts.phases_by_species()
	for phase: DayPhase in GameData.get_day_phases():
		var here: Array = entries.filter(func(entry: Variant) -> bool: return (phases_of.get(int(entry.get("species_id", 0)), []) as Array).has(phase.id))
		_phases.add_child(_phase_box(phase, here))
		if here.is_empty() and not entries.is_empty():
			_hint("%s: nenhum Ecobeast nasce aqui nessa hora." % phase.name, UiPalette.DANGER)

	if entries.is_empty():
		_hint("Nenhum Ecobeast: a área fica vazia no jogo.", UiPalette.DANGER)
	if hex_count == 0:
		_hint("A área não tem hexágonos pintados.", UiPalette.DANGER)
	for index: int in entries.size():
		var entry: Dictionary = entries[index]
		var species_name := _name(int(entry.get("species_id", 0)))
		if chances[index] >= DOMINANT and entries.size() > 1:
			_hint("%s é %s dos sorteios; os outros quase não aparecem." % [species_name, AreaSpeciesFacts.percent(chances[index])], UiPalette.WARNING)
		if int(entry.get("min_level", 0)) > int(entry.get("max_level", 0)):
			_hint("%s: o nível mínimo passa do máximo." % species_name, UiPalette.DANGER)
	_hints.visible = _hints.get_child_count() > 0


func _phase_box(phase: DayPhase, here: Array) -> PanelContainer:
	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.BACKGROUND_DEEP
	style.set_corner_radius_all(8)
	style.set_content_margin_all(5)
	style.set_border_width_all(1)
	style.border_color = UiPalette.DANGER if here.is_empty() else UiPalette.BACKGROUND_DEEP
	box.add_theme_stylebox_override(&"panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 4)
	box.add_child(column)
	var title := AreaSpeciesCard.small_label(phase.name)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override(&"font_color", UiPalette.HUD_PHASE_COLORS.get(phase.slug, UiPalette.TEXT))
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.clip_text = true
	column.add_child(title)
	var faces := HBoxContainer.new()
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.add_theme_constant_override(&"separation", -6)
	faces.custom_minimum_size.y = PHASE_FACE
	column.add_child(faces)
	if here.is_empty():
		var nobody := AreaSpeciesCard.small_label("ninguém")
		nobody.add_theme_color_override(&"font_color", UiPalette.DANGER)
		faces.add_child(nobody)
		box.tooltip_text = "%s: nenhum Ecobeast" % phase.name
		return box
	var chances := AreaSpeciesFacts.chances(here)
	var lines: Array[String] = []
	for index: int in here.size():
		var species_id := int(here[index].get("species_id", 0))
		lines.append("%s  %s" % [AreaSpeciesFacts.percent(chances[index]), _name(species_id)])
		if index < PHASE_FACES:
			var face := CreatureFace.new()
			face.face_size = PHASE_FACE
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			face.set_species(species_id)
			faces.add_child(face)
	if here.size() > PHASE_FACES:
		var more := AreaSpeciesCard.small_label(" +%d" % (here.size() - PHASE_FACES))
		faces.add_child(more)
	box.tooltip_text = "%s (chance só entre os que nascem nessa hora):\n%s" % [phase.name, "\n".join(lines)]
	return box


func _hint(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = "• " + text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", AreaSpeciesCard.SMALL_FONT)
	label.add_theme_color_override(&"font_color", color)
	_hints.add_child(label)


func _name(species_id: int) -> String:
	var species := GameData.get_species(species_id)
	return species.name if species != null else AreaSpeciesFacts.number(species_id)
