class_name RankedUi
extends RefCounted

## As peças que a tela de Batalha e os painéis dela repetem (competitive/03 e 05).

const OUTLINE := 8
const ICON_PATH := "res://ui/icons/%s.svg"
const BADGE_PATH := "res://assets/ui/badges/arena.png"
const BACK_SIZE := 72
const BACK_RADIUS := 36
const BLOCK_RADIUS := 28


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


## O fundo escuro do competitivo, de cima para baixo (RF-02).
static func backdrop(host: Control) -> TextureRect:
	return _gradient_rect(host, UiPalette.BACKGROUND, UiPalette.BACKGROUND_DEEP, false)


## O fundo do adversário encontrado: o dourado escuro no meio, sumindo na borda (RF-11).
static func vs_backdrop(host: Control) -> TextureRect:
	return _gradient_rect(host, UiPalette.RANKED_VS_GLOW, UiPalette.BACKGROUND_DEEP, true)


static func gradient(from: Color, to: Color, start: Vector2, end: Vector2, radial := false) -> GradientTexture2D:
	var colors := Gradient.new()
	colors.set_color(0, from)
	colors.set_color(1, to)
	var texture := GradientTexture2D.new()
	texture.gradient = colors
	texture.fill = GradientTexture2D.FILL_RADIAL if radial else GradientTexture2D.FILL_LINEAR
	texture.fill_from = start
	texture.fill_to = end
	return texture


static func _gradient_rect(host: Control, from: Color, to: Color, radial: bool) -> TextureRect:
	var rect := TextureRect.new()
	if radial:
		rect.texture = gradient(from, to, Vector2(0.5, 0.5), Vector2(1.1, 0.5), true)
	else:
		rect.texture = gradient(from, to, Vector2(0.5, 0.0), Vector2(0.5, 1.0))
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(rect)
	return rect


## O botão redondo de voltar e o título, lado a lado.
static func header(title: String, on_back: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 18)
	var back := Button.new()
	back.icon = load(ICON_PATH % "back") as Texture2D
	back.custom_minimum_size = Vector2(BACK_SIZE, BACK_SIZE)
	back.expand_icon = true
	GameButtonStyle.apply(back, UiPalette.SURFACE_RAISED, BACK_RADIUS, OUTLINE)
	back.pressed.connect(on_back)
	row.add_child(back)
	var label := outlined(title, 44)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	return row


## Um ícone branco da interface, tingido.
static func icon(slug: String, size: int, color := UiPalette.TEXT) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(ICON_PATH % slug) as Texture2D
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(size, size)
	rect.modulate = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func flat(color: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style


## Um painel arredondado com um degradê dentro, recortado pelos cantos.
static func gradient_panel(texture: GradientTexture2D, radius: int, border: Color, margin: int) -> Array[Control]:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	var fill := Panel.new()
	fill.add_theme_stylebox_override(&"panel", flat(Color.WHITE, radius, 0))
	fill.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(fill)
	var shine := TextureRect.new()
	shine.texture = texture
	shine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shine.stretch_mode = TextureRect.STRETCH_SCALE
	shine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fill.add_child(shine)
	var frame := PanelContainer.new()
	var frame_style := flat(Color.TRANSPARENT, radius, margin)
	if border.a > 0.0:
		frame_style.border_color = border
		frame_style.set_border_width_all(4)
	frame.add_theme_stylebox_override(&"panel", frame_style)
	panel.add_child(frame)
	return [panel, frame]


## O bloco dourado da Glória (RF-04). Devolve o painel e os rótulos para a tela preencher.
static func glory_block() -> Dictionary:
	var texture := gradient(UiPalette.RANKED_GLORY_FROM, UiPalette.RANKED_GLORY_TO, Vector2.ZERO, Vector2.ONE)
	var parts := gradient_panel(texture, BLOCK_RADIUS, UiPalette.RANKED_GLORY_BORDER, 22)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 22)
	parts[1].add_child(row)
	var shield := TextureRect.new()
	shield.texture = load(BADGE_PATH) as Texture2D
	shield.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shield.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shield.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shield.custom_minimum_size = Vector2(128, 128)
	row.add_child(shield)
	var middle := VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override(&"separation", -6)
	row.add_child(middle)
	var glory := outlined("", 72, UiPalette.RANKED_GLORY_TEXT)
	glory.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	middle.add_child(glory)
	var caption := outlined("GLÓRIA", 22, UiPalette.RANKED_GLORY_LABEL)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	middle.add_child(caption)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override(&"separation", -4)
	row.add_child(right)
	var wins := _stat(right, "Vitórias")
	var defenses := _stat(right, "Defesas")
	return {"panel": parts[0], "glory": glory, "wins": wins, "defenses": defenses}


static func _stat(column: VBoxContainer, caption: String) -> Label:
	var title := outlined(caption, 22, UiPalette.RANKED_GLORY_LABEL)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(title)
	var value := outlined("", 34)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(value)
	return value


## A faixa de um lado no adversário encontrado (RF-12): a cor sumindo para a direita, o nome
## (e "Domador sombra" embaixo) e a Glória.
static func banner(title: String, glory: int, color: Color, is_shadow: bool) -> Control:
	var texture := gradient(color, Color(color, 0.15), Vector2(0, 0.5), Vector2(1, 0.5))
	var parts := gradient_panel(texture, 20, Color.TRANSPARENT, 18)
	var row := HBoxContainer.new()
	parts[1].add_child(row)
	var names := VBoxContainer.new()
	names.add_theme_constant_override(&"separation", -4)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(names)
	var name_label := outlined(title, 38)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	names.add_child(name_label)
	if is_shadow:
		var shadow := outlined("Domador sombra", 20, UiPalette.TEXT_SECONDARY)
		shadow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		names.add_child(shadow)
	var points := outlined("%s Glória" % NumberFormat.thousands(glory), 26, UiPalette.RANKED_GLORY_TEXT)
	points.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(points)
	return parts[0]
