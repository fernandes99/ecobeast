class_name SkillPanel
extends Control
## O detalhe de uma Técnica por cima do detalhe do Ecobeast (creature-details/04): o ícone do
## Elemento, o nome, a categoria, a descrição, os números em blocos e o Fechar.

const ICON := 64
const TILE_COLUMNS := 3
const NEVER_MISSES := "Sempre"
const NONE := "—"

var _column: VBoxContainer = null


func open(slot: SkillSlot) -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_column = RankedStyle.modal(self)
	var skill := GameData.get_skill(slot.skill_id)
	var element := GameData.get_element(skill.element_id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 16)
	var icon := ElementIcon.new()
	icon.icon_size = ICON
	icon.set_element(skill.element_id)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	head.add_child(icon)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	names.add_theme_constant_override(&"separation", -2)
	names.add_child(ProfileStyle.label(skill.name, 32, Color.WHITE))
	var category: String = GameData.get_row("skill_categories", skill.skill_category_id)["name"]
	names.add_child(ProfileStyle.label("%s · %s" % [element.name, category], 20, element.color.lightened(0.2), true))
	head.add_child(names)
	_column.add_child(head)
	if not skill.description.is_empty():
		var text := ProfileStyle.label(skill.description, 21, UiPalette.HUD_ICE, true)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_column.add_child(text)
	var grid := GridContainer.new()
	grid.columns = TILE_COLUMNS
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 10)
	var target: String = GameData.get_row("skill_targets", skill.skill_target_id)["name"] if skill.skill_target_id > 0 else NONE
	var tiles: Array[Array] = [
		["Poder", str(skill.power) if skill.power > 0 else NONE],
		["Precisão", "%d%%" % skill.accuracy if skill.accuracy > 0 else NEVER_MISSES],
		["PP", "%d/%d" % [slot.current_pp, skill.max_pp]],
		["Recarga", ("%d turno%s" % [skill.cooldown, "s" if skill.cooldown > 1 else ""]) if skill.cooldown > 0 else NONE],
		["Alcance", "%d hex" % skill.area_range],
		["Alvo", target],
	]
	for tile: Array in tiles:
		grid.add_child(_tile(tile[0], tile[1]))
	_column.add_child(grid)
	if slot.cooldown_left > 0:
		var wait := ProfileStyle.label("Recarregando: pronta em %d turno%s." % [slot.cooldown_left, "s" if slot.cooldown_left > 1 else ""], 20, UiPalette.HUD_GOLD, true)
		wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_column.add_child(wait)
	var close := RankedStyle.blue_button("Fechar")
	close.custom_minimum_size.x = 240
	close.size_flags_horizontal = SIZE_SHRINK_CENTER
	close.pressed.connect(close_panel)
	_column.add_child(close)
	show()


func close_panel() -> void:
	hide()


func _tile(title: String, value: String) -> PanelContainer:
	var panel := RankedStyle.card(UiPalette.HUD_BLUE, 12.0)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 0)
	panel.add_child(column)
	var big := ProfileStyle.label(value, 26, Color.WHITE)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	big.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	big.clip_text = true
	column.add_child(big)
	var small := ProfileStyle.label(title, 17, UiPalette.HUD_DIM, true)
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(small)
	return panel
