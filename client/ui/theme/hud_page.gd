class_name HudPage
extends RefCounted
## As peças da linguagem do protótipo do Figma nas abas do Hub
## (.specs/hub-start/14-tab-pages.md): o fundo da página, o título creme de contorno
## marrom, o cartão creme com o degrau, a pílula de aba, o botão de ação e os textos.

const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")

const TITLE_FONT := 44
const BUTTON_OUTLINE := 6
const MESSAGE_FONT := 22
const BORDER := 3
const STEP := 7
const CARD_RADIUS := 24
const PILL_RADIUS := 32
const CARD_MARGIN := 16
const PILL_MARGIN := 16
const ICON_RING := 2.0
const ICON_INSET := 6.0
const BADGE_INSET := 3.0
const BADGE_EDGE := 2.0
const BAR_RADIUS := 8


## A mensagem embaixo da lista (compra feita, equipe curada ou o erro em vermelho).
static func style_message(label: Label, failed: bool) -> void:
	style_text(label, MESSAGE_FONT, UiPalette.DANGER if failed else UiPalette.HUD_BROWN)


## O fundo creme da página (o do painel da barra), atrás de tudo, o primeiro filho dela.
static func add_background(page: Control) -> void:
	var back := ColorRect.new()
	back.name = "HudBackground"
	back.color = UiPalette.HUD_BAR_PANEL
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(back)
	page.move_child(back, 0)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## No fundo creme, o título é marrom e sem contorno (o creme sumia nele).
static func style_title(label: Label) -> void:
	style_text(label, TITLE_FONT, UiPalette.HUD_BROWN)
	label.theme_type_variation = &""
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## Sem `black`, fica a fonte do tema (a Nunito comum), para os textos longos.
static func style_text(label: Label, font_size: int, color: Color, outline := 0, black := true) -> void:
	if black:
		label.add_theme_font_override(&"font", BLACK)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", outline)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_BROWN)


static func style_card(panel: PanelContainer) -> void:
	var style := _box(UiPalette.HUD_CREAM, CARD_RADIUS, STEP)
	style.set_content_margin_all(CARD_MARGIN)
	style.content_margin_bottom = CARD_MARGIN + STEP - BORDER
	panel.add_theme_stylebox_override(&"panel", style)


## A pílula de aba: dourada quando aberta, creme quando não.
static func style_tab(button: Button, on: bool) -> void:
	var fill := UiPalette.HUD_GOLD[2] if on else UiPalette.HUD_BAR_PANEL
	var text := UiPalette.HUD_CREAM if on else UiPalette.HUD_BROWN
	_style_button(button, fill, fill, text, BUTTON_OUTLINE if on else 0)


## O botão de jogo na cor da ação, com o degrau que some ao apertar; desligado, cinza.
static func style_action(button: Button, color: Color) -> void:
	_style_button(button, color, UiPalette.HUD_DISABLED, UiPalette.HUD_CREAM, BUTTON_OUTLINE)


## O disco dourado com o miolo claro atrás de um ícone de `side` px, como o avatar da Home.
static func add_icon_disc(icon: Control, side: float, extra := 8.0) -> void:
	var outer := side + extra * 2.0
	var ring := HudShape.disc(Rect2(-extra, -extra, outer, outer), UiPalette.HUD_GOLD, ICON_RING)
	var inner_side := outer - ICON_INSET * 2.0
	var inner := HudShape.disc(Rect2(-extra + ICON_INSET, -extra + ICON_INSET, inner_side, inner_side), UiPalette.HUD_TAB_ON, ICON_RING)
	icon.add_child(ring)
	icon.move_child(ring, 0)
	icon.add_child(inner)
	icon.move_child(inner, 1)
	ring.show_behind_parent = true
	inner.show_behind_parent = true


## O selo dourado do nível, o mesmo das bolinhas da equipe da Home, de `side` px com o
## canto de cima à esquerda em `at`; devolve o texto, para trocar o número.
static func add_level_badge(parent: Control, at: Vector2, side: float, level: int) -> Label:
	parent.add_child(HudShape.disc(Rect2(at, Vector2(side, side)), UiPalette.HUD_GOLD, BADGE_EDGE))
	var inner := side - BADGE_INSET * 2.0
	parent.add_child(HudShape.disc(Rect2(at + Vector2(BADGE_INSET, BADGE_INSET), Vector2(inner, inner)), UiPalette.HUD_DARK, 1.0))
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	style_text(label, roundi(side / 2.0), Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = at + Vector2(0, -1)
	label.size = Vector2(side, side)
	label.text = str(level)
	parent.add_child(label)
	return label


## A barra de HP no creme: o trilho claro de borda marrom e os números escuros.
static func style_hp_bar(bar: HpBar) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = UiPalette.HUD_TAB_ON
	track.border_color = UiPalette.HUD_BAR_LINE
	track.set_border_width_all(2)
	track.set_corner_radius_all(BAR_RADIUS)
	track.anti_aliasing = true
	(bar.get_node("Bar") as ProgressBar).add_theme_stylebox_override(&"background", track)
	style_text(bar.get_node("Numbers") as Label, 18, UiPalette.HUD_DARK)


static func _style_button(button: Button, fill: Color, disabled_fill: Color, text: Color, outline: int) -> void:
	var normal := _box(fill, PILL_RADIUS, STEP)
	normal.content_margin_left = PILL_MARGIN
	normal.content_margin_right = PILL_MARGIN
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.border_width_bottom = BORDER
	pressed.content_margin_top = normal.content_margin_top + STEP - BORDER
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = disabled_fill
	for state: StringName in [&"normal", &"hover", &"focus"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override(&"pressed", pressed)
	button.add_theme_stylebox_override(&"hover_pressed", pressed)
	button.add_theme_stylebox_override(&"disabled", disabled)
	button.add_theme_font_override(&"font", BLACK)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		button.add_theme_color_override(state, text)
	button.add_theme_constant_override(&"outline_size", outline)
	button.add_theme_color_override(&"font_outline_color", UiPalette.HUD_BROWN)
	button.focus_mode = Control.FOCUS_NONE


static func _box(fill: Color, radius: int, bottom: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = UiPalette.HUD_BAR_LINE
	style.set_border_width_all(BORDER)
	style.border_width_bottom = bottom
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	return style
