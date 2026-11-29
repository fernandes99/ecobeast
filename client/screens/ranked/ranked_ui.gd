class_name RankedUi
extends RefCounted

## As peças que a tela de Batalha e os painéis dela repetem (competitive/03).

const OUTLINE := 8


static func outlined(text: String, size: int, color := UiPalette.TEXT) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", OUTLINE)
	label.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


static func face(species_id: int, size: int) -> CreatureFace:
	var view := CreatureFace.new()
	view.face_size = size
	view.set_species(species_id)
	return view


## Os 3 rostos com o nível embaixo.
static func team_row(team: Array[Dictionary], size: int, font: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", roundi(size / 5.0))
	for entry: Dictionary in team:
		var column := VBoxContainer.new()
		column.add_theme_constant_override(&"separation", 2)
		column.add_child(face(int(entry["species_id"]), size))
		column.add_child(outlined("Nv. %d" % int(entry["level"]), font))
		row.add_child(column)
	return row


## Um fundo escuro que cobre a tela, com o conteúdo num cartão no meio.
static func overlay(host: Control) -> PanelContainer:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(center)
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.SURFACE
	style.border_color = UiPalette.WARNING
	style.set_border_width_all(4)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(24)
	card.add_theme_stylebox_override(&"panel", style)
	center.add_child(card)
	return card


static func game_button(text: String, color: Color, height: int, font: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, height)
	button.add_theme_font_size_override(&"font_size", font)
	GameButtonStyle.apply(button, color, 20, OUTLINE)
	return button
