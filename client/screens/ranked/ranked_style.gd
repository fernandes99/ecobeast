class_name RankedStyle
extends RefCounted
## As peças azuis do competitivo (competitive/06): o fundo, o título, o cartão dourado da Glória,
## a pílula da Glória, os botões, o painel por cima e o "+28" colorido.

const SWORDS := preload("res://assets/ui/hud_icons/swords.png")
const SHIELD := preload("res://ui/icons/shield.svg")
const BADGE := preload("res://assets/ui/badges/arena.png")

const TITLE_FONT := 44
const TITLE_BAR := 76.0
const TOP_GAP := 24.0
const SIDE := 32.0
const CARD_RADIUS := 28.0
const CARD_STEP := 8.0
const GLORY_PILL := 46.0
const DIM_ALPHA := 0.72
const MODAL_RADIUS := 32.0
const MODAL_STEP := 10.0
const MODAL_PADDING := 28.0
const MODAL_WIDTH := 656.0
const BUTTON_FONT := 28


static func label(text: String, font: int, color := Color.WHITE, bold := false) -> Label:
	return ProfileStyle.label(text, font, color, bold)


## O degradê da tela azul, que também segura o toque quando a tela está por cima de outra.
static func backdrop(host: Control) -> TextureRect:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(back)
	return back


static func title(text: String) -> Label:
	var result := label(text, TITLE_FONT, UiPalette.HUD_ICE)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return result


## O retângulo do título fixo, embaixo da área segura de cima.
static func title_rect(host: Control) -> Rect2:
	var top := SafeArea.screen_insets(host.get_viewport())[1] + TOP_GAP
	return Rect2(0.0, top, host.size.x, TITLE_BAR)


static func card(ring := UiPalette.HUD_BLUE, padding := ProfileStyle.PADDING) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, CARD_RADIUS, CARD_STEP).with_margins(padding, padding))
	return panel


## O cartão dourado da Glória: o escudo, o número grande e, à direita, Vitórias e Defesas.
static func glory_card() -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var body: Array[Color] = [UiPalette.RANKED_GLORY_TO, UiPalette.RANKED_GLORY_FROM]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.RANKED_GLORY_BORDER, body, CARD_RADIUS, CARD_STEP).with_margins(24, 20))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 20)
	panel.add_child(row)
	var shield := PixelArtRect.new()
	shield.side = 120.0
	shield.texture = BADGE
	shield.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(shield)
	var middle := VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	middle.add_theme_constant_override(&"separation", -8)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(middle)
	var glory := label("…", 74, UiPalette.RANKED_GLORY_TEXT)
	middle.add_child(glory)
	middle.add_child(label("GLÓRIA", 21, UiPalette.RANKED_GLORY_LABEL))
	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_theme_constant_override(&"separation", 6)
	row.add_child(right)
	var wins := _stat(right, "Vitórias")
	var defenses := _stat(right, "Defesas")
	return {"panel": panel, "glory": glory, "wins": wins, "defenses": defenses}


static func _stat(column: VBoxContainer, caption: String) -> Label:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 10)
	line.alignment = BoxContainer.ALIGNMENT_END
	var name_label := label(caption, 20, UiPalette.RANKED_GLORY_LABEL, true)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(name_label)
	var value := label("…", 32)
	value.custom_minimum_size.x = 64
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(value)
	column.add_child(line)
	return value


## A pílula escura com o escudo dourado e a Glória.
static func glory_pill(glory: int, font := 24) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_COIN_FILL, UiPalette.RANKED_GLORY_BORDER, GLORY_PILL, 16))
	var row := ShopStyle.row(8)
	var shield := ProfileStyle.picture(SHIELD, font + 2)
	shield.modulate = UiPalette.RANKED_GLORY_BORDER
	row.add_child(shield)
	row.add_child(label(NumberFormat.thousands(glory), font, UiPalette.RANKED_GLORY_TEXT))
	pill.add_child(row)
	return pill


## O botão dourado grande, com as espadas.
static func gold_button(text: String, height: float, font: int, icon := true) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = height
	ShopStyle.gold_button(button, 26.0)
	button.add_theme_font_override(&"font", ShopStyle.BLACK)
	button.add_theme_font_size_override(&"font_size", font)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, UiPalette.HUD_BROWN)
	button.add_theme_color_override(&"font_disabled_color", Color(UiPalette.HUD_BROWN, ShopStyle.DISABLED_ALPHA))
	if icon:
		button.icon = SWORDS
		button.expand_icon = false
		button.add_theme_constant_override(&"icon_max_width", roundi(font * 1.6))
		button.add_theme_constant_override(&"h_separation", 16)
	return button


static func blue_button(text: String, height := 76.0, font := BUTTON_FONT) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = height
	ShopStyle.bar_button(button)
	button.add_theme_font_override(&"font", ShopStyle.BLACK)
	button.add_theme_font_size_override(&"font_size", font)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.add_theme_color_override(&"font_disabled_color", UiPalette.HUD_DIM)
	return button


## O fundo escurecido e o cartão no meio, no estilo do Estojo. Devolve a coluna do cartão.
static func modal(host: Control) -> VBoxContainer:
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(center)
	var panel := PanelContainer.new()
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, MODAL_RADIUS, MODAL_STEP).with_margins(MODAL_PADDING, MODAL_PADDING))
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = MODAL_WIDTH - MODAL_PADDING * 2.0
	column.add_theme_constant_override(&"separation", 18)
	panel.add_child(column)
	return column


static func face(species_id: int, side: int) -> CreatureFace:
	var view := CreatureFace.new()
	view.face_size = side
	view.set_species(species_id)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view


## Um círculo com o ícone dentro: o lado da luta no histórico e o aviso das defesas.
static func icon_disc(texture: Texture2D, side: float, fill: Color, tint := Color.WHITE) -> Control:
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(side, side)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.draw.connect(func() -> void:
		var center := disc.size / 2.0
		disc.draw_circle(center, side / 2.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
		disc.draw_circle(center, side / 2.0 - 3.0, fill, true, -1.0, true))
	var inner := roundf(side * 0.55)
	var picture := ProfileStyle.picture(texture, inner)
	picture.modulate = tint
	picture.position = Vector2(side - inner, side - inner) / 2.0
	picture.size = Vector2(inner, inner)
	disc.add_child(picture)
	return disc


static func delta_text(delta: int) -> String:
	if delta > 0:
		return "+%d" % delta
	if delta < 0:
		return "−%d" % -delta
	return "0"


static func delta_color(delta: int) -> Color:
	if delta > 0:
		return UiPalette.HUD_UP
	if delta < 0:
		return UiPalette.HUD_DOWN
	return UiPalette.HUD_DIM


static func place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size
