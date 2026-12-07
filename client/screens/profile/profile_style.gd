class_name ProfileStyle
extends RefCounted
## As peças do Perfil azul (.specs/hub-start/30-profile-screen.md): o cartão, o título da seção,
## as pílulas, a linha "nome … valor", a barra, o anel da taxa de vitória, o destaque e os
## ícones desenhados do livro e do relógio.

const RADIUS := 26.0
const STEP := 7.0
const PADDING := 22.0
const HEADING_FONT := 19
const HEADING_RIGHT_FONT := 21
const ROW_FONT := 23
const ROW_VALUE_FONT := 25
const ROW_HEIGHT := 54.0
const ROW_ICON := 34.0
const RULE := 2.0
const RULE_ALPHA := 0.22
const BAR_HEIGHT := 14.0
const PILL_HEIGHT := 56.0
const PILL_FONT := 23
const PILL_GLOW := 8
const TILE_ICON := 52.0
const TILE_FONT := 34
const TILE_SMALL_FONT := 28
const TILE_LABEL_FONT := 18
const RING_WIDTH := 16.0
const RING_FONT := 40
const RING_LABEL_FONT := 17
const OUTLINE := 3.0


static func label(text: String, font: int, color: Color, bold := false) -> Label:
	var result := Label.new()
	ShopStyle.text(result, font, color, bold)
	result.text = text
	return result


static func card(ring := UiPalette.HUD_BLUE) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, RADIUS, STEP).with_margins(PADDING, PADDING))
	return panel


## O título da seção em maiúsculas, com um texto azul opcional à direita.
static func heading(title: String, right := "") -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left := label(title, HEADING_FONT, UiPalette.HUD_DIM)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	if not right.is_empty():
		row.add_child(label(right, HEADING_RIGHT_FONT, UiPalette.HUD_BLUE_BRIGHT))
	return row


static func build_pill(pill: Button) -> void:
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pill.focus_mode = Control.FOCUS_NONE
	pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pill.add_theme_font_override(&"font", ShopStyle.BLACK)
	pill.add_theme_font_size_override(&"font_size", PILL_FONT)


static func paint_pill(pill: Button, on: bool) -> void:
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


## Uma linha "nome … valor", com o ícone opcional na frente do nome.
static func row(title: String, value: String, icon: Control = null, value_color := Color.WHITE) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.custom_minimum_size.y = ROW_HEIGHT
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 12)
	if icon != null:
		icon.custom_minimum_size = Vector2(ROW_ICON, ROW_ICON)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(icon)
	var name_label := label(title, ROW_FONT, UiPalette.HUD_DIM, true)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.size_flags_vertical = Control.SIZE_FILL
	line.add_child(name_label)
	var shown := label(value, ROW_VALUE_FONT, value_color)
	shown.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shown.size_flags_vertical = Control.SIZE_FILL
	line.add_child(shown)
	return line


## Põe as linhas na coluna com o filete entre elas.
static func add_rows(column: VBoxContainer, lines: Array[Control]) -> void:
	for index: int in lines.size():
		if index > 0 or column.get_child_count() > 0:
			column.add_child(rule())
		column.add_child(lines[index])


static func rule() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(UiPalette.HUD_BLUE_BRIGHT, RULE_ALPHA)
	line.custom_minimum_size.y = RULE
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func bar(ratio: float, color: Color, height := BAR_HEIGHT) -> Control:
	return QuestStyle.progress_bar(ratio, height, color)


static func picture(texture: Texture2D, side: float, pixel := false) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.custom_minimum_size = Vector2(side, side)
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## Um destaque: o ícone, o número grande e o nome. Devolve o rótulo do número.
static func tile(icon: Control, title: String) -> Array[Control]:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, 22.0, 6.0).with_margins(8, 16))
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 4)
	panel.add_child(column)
	icon.custom_minimum_size = Vector2(TILE_ICON, TILE_ICON)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(icon)
	var value := label("…", TILE_FONT, Color.WHITE)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(value)
	var name_label := label(title, TILE_LABEL_FONT, UiPalette.HUD_DIM, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(name_label)
	return [panel, value]


## O anel da taxa de vitória: o trilho escuro, o arco verde e o texto no meio.
static func ring(ratio: float, text: String, caption: String, side: float) -> Control:
	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(side, side)
	canvas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		var center := canvas.size / 2.0
		var radius := minf(canvas.size.x, canvas.size.y) / 2.0 - RING_WIDTH / 2.0
		canvas.draw_arc(center, radius, 0.0, TAU, 96, UiPalette.HUD_TRACK, RING_WIDTH, true)
		if ratio > 0.0:
			canvas.draw_arc(center, radius, -PI / 2.0, -PI / 2.0 + TAU * clampf(ratio, 0.0, 1.0), 96, UiPalette.HUD_UP, RING_WIDTH, true))
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", -4)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(column)
	var value := label(text, RING_FONT, Color.WHITE)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(value)
	var under := label(caption, RING_LABEL_FONT, UiPalette.HUD_DIM, true)
	under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(under)
	return canvas


## O livro do Bestiário, no estilo dos ícones da HUD: a capa azul, as folhas e a pedra dourada.
static func book_icon() -> Control:
	var canvas := Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		var s := minf(canvas.size.x, canvas.size.y)
		var origin := (canvas.size - Vector2(s, s)) / 2.0
		var cover := Rect2(origin + Vector2(s * 0.16, s * 0.08), Vector2(s * 0.66, s * 0.84))
		var pages := Rect2(cover.position + Vector2(s * 0.1, s * 0.06), cover.size - Vector2(s * 0.04, s * 0.04))
		_rounded(canvas, pages.grow(OUTLINE), s * 0.08, UiPalette.HUD_OUTLINE)
		_rounded(canvas, pages, s * 0.06, UiPalette.PROFILE_BOOK_PAGES)
		_rounded(canvas, cover.grow(OUTLINE), s * 0.1, UiPalette.HUD_OUTLINE)
		_rounded(canvas, cover, s * 0.08, UiPalette.PROFILE_BOOK_COVER)
		canvas.draw_rect(Rect2(cover.position, Vector2(s * 0.12, cover.size.y)), UiPalette.PROFILE_BOOK_SPINE)
		var gem := cover.get_center() + Vector2(s * 0.06, 0.0)
		canvas.draw_circle(gem, s * 0.16, UiPalette.HUD_OUTLINE, true, -1.0, true)
		canvas.draw_circle(gem, s * 0.16 - OUTLINE, UiPalette.HUD_GOLD, true, -1.0, true)
		canvas.draw_circle(gem + Vector2(-s * 0.04, -s * 0.04), s * 0.04, Color.WHITE, true, -1.0, true))
	return canvas


## O relógio do tempo jogado: o aro dourado, o mostrador claro e os ponteiros.
static func clock_icon() -> Control:
	var canvas := Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		var s := minf(canvas.size.x, canvas.size.y)
		var center := canvas.size / 2.0
		var radius := s * 0.44
		canvas.draw_circle(center, radius + OUTLINE, UiPalette.HUD_OUTLINE, true, -1.0, true)
		canvas.draw_circle(center, radius, UiPalette.HUD_COIN[2], true, -1.0, true)
		canvas.draw_circle(center + Vector2(0, -s * 0.03), radius * 0.92, UiPalette.HUD_COIN[0], true, -1.0, true)
		canvas.draw_circle(center, radius * 0.74, UiPalette.HUD_OUTLINE, true, -1.0, true)
		canvas.draw_circle(center, radius * 0.74 - OUTLINE * 0.7, UiPalette.PROFILE_CLOCK_FACE, true, -1.0, true)
		for step: int in 4:
			var angle := TAU * step / 4.0
			var direction := Vector2(cos(angle), sin(angle))
			canvas.draw_line(center + direction * radius * 0.5, center + direction * radius * 0.62, UiPalette.PROFILE_CLOCK_HAND, s * 0.04, true)
		canvas.draw_line(center, center + Vector2(0, -radius * 0.5), UiPalette.PROFILE_CLOCK_HAND, s * 0.07, true)
		canvas.draw_line(center, center + Vector2(radius * 0.36, radius * 0.12), UiPalette.PROFILE_CLOCK_HAND, s * 0.07, true)
		canvas.draw_circle(center, s * 0.06, UiPalette.PROFILE_CLOCK_HAND, true, -1.0, true))
	return canvas


static func _rounded(canvas: Control, rect: Rect2, radius: float, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(roundi(radius))
	style.anti_aliasing = true
	canvas.draw_style_box(style, rect)
