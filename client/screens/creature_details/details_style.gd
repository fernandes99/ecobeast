class_name DetailsStyle
extends RefCounted
## As peças do detalhe azul do Ecobeast (creature-details/04): a barra fina com o número, o
## coração do Vínculo, as estrelas dos Genes, o botão redondo e a pintura azul dos painéis por
## cima (Apelido, Item e Soltar), que continuam nas cenas deles.

const DIM_ALPHA := 0.72
const PANEL_RADIUS := 32.0
const PANEL_STEP := 10.0
const PANEL_PADDING := 28.0
const BUTTON_HEIGHT := 72.0
const TITLE_FONT := 32
const TEXT_FONT := 21
const ROUND := 52.0
const STARS := 5
const EMPTY_STAR_ALPHA := 0.7
const EMPTY_STAR_EDGE := 1.5
const EMPTY_STAR_EDGE_ALPHA := 0.75


## Uma barra fina que se desenha com a razão e a cor dadas.
static func line_bar(ratio: float, color: Color, height: float) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size.y = height
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func() -> void:
		var track := Rect2(Vector2.ZERO, bar.size)
		TeamRow.draw_bar(bar, track, UiPalette.HUD_TRACK, 1.0)
		TeamRow.draw_bar(bar, track, color, clampf(ratio, 0.0, 1.0)))
	return bar


static func heart(side: float) -> Control:
	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(side, side)
	canvas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		var s := canvas.size.x
		var r := s * 0.27
		var color := UiPalette.HUD_BOND
		canvas.draw_circle(Vector2(s * 0.29, s * 0.36), r, color, true, -1.0, true)
		canvas.draw_circle(Vector2(s * 0.71, s * 0.36), r, color, true, -1.0, true)
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(s * 0.04, s * 0.44), Vector2(s * 0.96, s * 0.44), Vector2(s * 0.5, s * 0.94)]), color))
	return canvas


static func stars(count: int, side: float) -> Control:
	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(side * STARS, side)
	canvas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		for index: int in STARS:
			var center := Vector2(side * index + side / 2.0, side / 2.0)
			if index < count:
				TeamRow.draw_star(canvas, center, side * 0.5, UiPalette.HUD_GOLD)
			else:
				_empty_star(canvas, center, side * 0.46))
	return canvas


## A estrela apagada: o miolo escuro com o contorno claro, para se ver no fundo azul.
static func _empty_star(canvas: Control, center: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for index: int in 10:
		var angle := -PI / 2.0 + index * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * (radius if index % 2 == 0 else radius * 0.45))
	canvas.draw_colored_polygon(points, Color(UiPalette.HUD_NAVY_DEEP, EMPTY_STAR_ALPHA))
	points.append(points[0])
	canvas.draw_polyline(points, Color(UiPalette.HUD_DIM, EMPTY_STAR_EDGE_ALPHA), EMPTY_STAR_EDGE, true)


## O botão redondo azul com um ícone branco (o lápis do apelido).
static func round_button(icon: Texture2D, side := ROUND) -> Button:
	var button := Button.new()
	button.icon = icon
	button.custom_minimum_size = Vector2(side, side)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_constant_override(&"icon_max_width", roundi(side * 0.46))
	ShopStyle.bar_button(button, side / 2.0)
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	return button


## Pinta de azul um painel por cima das cenas antigas: o fundo, o cartão, o título, os textos
## e os botões. `main` é o botão principal (dourado, ou vermelho com `danger`).
static func paint_panel(dim: ColorRect, panel: PanelContainer, title: Label, texts: Array[Label], error: Label, main: Button, others: Array[Button], danger := false) -> void:
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, PANEL_RADIUS, PANEL_STEP).with_margins(PANEL_PADDING, PANEL_PADDING))
	title.theme_type_variation = &""
	ShopStyle.text(title, TITLE_FONT, Color.WHITE)
	for label: Label in texts:
		label.theme_type_variation = &""
		ShopStyle.text(label, TEXT_FONT, UiPalette.HUD_DIM, true)
	error.theme_type_variation = &""
	ShopStyle.text(error, TEXT_FONT, UiPalette.HUD_DOWN, true)
	if main != null:
		paint_button(main, &"danger" if danger else &"gold")
	for button: Button in others:
		paint_button(button, &"blue")


static func paint_edit(edit: LineEdit) -> void:
	edit.theme_type_variation = &""
	edit.custom_minimum_size.y = BUTTON_HEIGHT
	edit.add_theme_font_override(&"font", ShopStyle.BOLD)
	edit.add_theme_font_size_override(&"font_size", 26)
	edit.add_theme_color_override(&"font_color", Color.WHITE)
	edit.add_theme_color_override(&"font_placeholder_color", UiPalette.HUD_DIM)
	edit.add_theme_color_override(&"caret_color", UiPalette.HUD_GOLD)
	for state: StringName in [&"normal", &"focus", &"read_only"]:
		var box := StyleBoxFlat.new()
		box.bg_color = UiPalette.HUD_TRACK
		box.border_color = UiPalette.HUD_BLUE_BRIGHT if state == &"focus" else UiPalette.HUD_BLUE
		box.set_border_width_all(3)
		box.set_corner_radius_all(18)
		box.anti_aliasing = true
		box.content_margin_left = 18
		box.content_margin_right = 18
		edit.add_theme_stylebox_override(state, box)


static func paint_button(button: Button, kind: StringName) -> void:
	button.theme_type_variation = &""
	button.custom_minimum_size.y = BUTTON_HEIGHT
	button.add_theme_font_override(&"font", ShopStyle.BLACK)
	button.add_theme_font_size_override(&"font_size", 26)
	var color := Color.WHITE
	match kind:
		&"gold":
			ShopStyle.gold_button(button, 22.0)
			color = UiPalette.HUD_BROWN
		&"danger":
			var fill: Array[Color] = [UiPalette.HUD_ALERT[1]]
			var normal := ShopStyle.card_box(UiPalette.HUD_ALERT[0], fill, 22.0, ShopStyle.SHADOW).with_margins(18, 6)
			var pressed := ShopStyle.card_box(UiPalette.HUD_ALERT[0], fill, 22.0, 2.0).with_margins(18, 6)
			ShopStyle.style_button(button, normal, pressed)
		_:
			ShopStyle.bar_button(button)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, color)
	button.add_theme_color_override(&"font_disabled_color", Color(color, ShopStyle.DISABLED_ALPHA))
