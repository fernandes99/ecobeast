extends Control
## O Refúgio azul (.specs/hub-start/26-refuge-screen.md), aberto por cima do Hub ou por uma
## construção de Explorar: o título; o banner do descanso, com o Curar todos; a equipe em
## `RefugeRow`, com o HP, o PP, o estado e o selo de pronto; e o rodapé com o Voltar e a tela
## Ecobeasts (HudFooter).

const REFUGE_ICON := preload("res://assets/ui/hud_icons/tab_refuge.png")

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
const GAP := 28.0
const BANNER := 300.0
const BANNER_RADIUS := 32.0
const BANNER_STEP := 8.0
const ICON_CENTER := Vector2(146.0, 150.0)
const ICON := 180.0
const GLOW := 300.0
const RAYS := 16
const RAY_RADIUS := 150.0
const RAY_ALPHA := 0.07
const INFO_LEFT := 300.0
const INFO_RIGHT := 28.0
const TAG_TOP := 34.0
const TAG_FONT := 18
const TAG_RADIUS := 14
const TAG_ALPHA := 0.3
const TAG_LIGHTEN := 0.5
const HEADING_TOP := 72.0
const HEADING_FONT := 38
const TEXT_TOP := 128.0
const TEXT_HEIGHT := 60.0
const TEXT_FONT := 21
const HEAL_HEIGHT := 66.0
const HEAL_BOTTOM := 30.0
const HEAL_RADIUS := 22.0
const HEAL_FONT := 28
const MESSAGE_HEIGHT := 30.0
const MESSAGE_FONT := 22
const SECTION_HEIGHT := 40.0
const SECTION_FONT := 28
const SECTION_HINT_FONT := 20
const SECTION_GAP := 12.0
const LIST_BLEED := 4
const LIST_BLEED_BOTTOM := 12
const ROW_GAP := 14
const FOOTER_GAP := 16.0
const TAG_TEXT := "GRÁTIS"
const HEADING_TEXT := "Descansar"
const BANNER_TEXT := "Recupera o HP, o PP e os estados de toda a equipe."
const HEAL_TEXT := "Curar todos"
const HEALING_TEXT := "Curando..."
const ALREADY_HEALED_TEXT := "Equipe já curada"
const HEALED_MESSAGE := "Equipe curada!"
const ALL_READY := "Todos prontos"
const ONE_TIRED := "1 precisa de cura"
const MANY_TIRED := "%d precisam de cura"
const TEAM := &"team"

var _healing := false

var _title := Label.new()
var _banner := Control.new()
var _heal := Button.new()
var _message := Label.new()
var _section := Label.new()
var _section_hint := Label.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _footer := HudFooter.new()


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Refúgio"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_build_banner()
	add_child(_banner)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_UP)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	add_child(_message)
	ShopStyle.text(_section, SECTION_FONT, UiPalette.HUD_ICE)
	_section.text = "Equipe"
	add_child(_section)
	ShopStyle.text(_section_hint, SECTION_HINT_FONT, UiPalette.HUD_DIM, true)
	_section_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_section_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_section_hint)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, LIST_BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", LIST_BLEED_BOTTOM)
	_list.add_theme_constant_override(&"separation", ROW_GAP)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	bleed.add_child(_list)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_footer.back.pressed.connect(Router.back)
	_footer.add_button("Ecobeasts").pressed.connect(_open_team)
	add_child(_footer)
	resized.connect(_layout)
	Session.player_changed.connect(_refresh)
	_refresh()


func handle_back() -> bool:
	return _healing


# --- Montagem ---


func _build_banner() -> void:
	var color: Color = UiPalette.SHOP_CATEGORY_COLORS["heal"]
	var panel := Panel.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(color, body, BANNER_RADIUS, BANNER_STEP))
	panel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_banner.add_child(panel)
	var glow := TextureRect.new()
	glow.texture = TeamShowcase._radial(color)
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = MOUSE_FILTER_IGNORE
	glow.size = Vector2(GLOW, GLOW)
	glow.position = ICON_CENTER - glow.size / 2.0
	_banner.add_child(glow)
	var rays := Control.new()
	rays.mouse_filter = MOUSE_FILTER_IGNORE
	rays.size = Vector2(GLOW, GLOW)
	rays.draw.connect(_draw_rays.bind(rays))
	_banner.add_child(rays)
	var icon := PixelArtRect.new()
	icon.texture = REFUGE_ICON
	icon.side = ICON
	icon.resized.connect(func() -> void: icon.position = ICON_CENTER - icon.size / 2.0)
	_banner.add_child(icon)
	var tag := PanelContainer.new()
	tag.mouse_filter = MOUSE_FILTER_IGNORE
	var tag_style := StyleBoxFlat.new()
	tag_style.bg_color = Color(color, TAG_ALPHA)
	tag_style.set_corner_radius_all(TAG_RADIUS)
	tag_style.content_margin_left = 14
	tag_style.content_margin_right = 14
	tag_style.content_margin_top = 2
	tag_style.content_margin_bottom = 2
	tag_style.anti_aliasing = true
	tag.add_theme_stylebox_override(&"panel", tag_style)
	var tag_label := Label.new()
	ShopStyle.text(tag_label, TAG_FONT, color.lightened(TAG_LIGHTEN))
	tag_label.text = TAG_TEXT
	tag.add_child(tag_label)
	tag.position = Vector2(INFO_LEFT, TAG_TOP)
	_banner.add_child(tag)
	var heading := Label.new()
	ShopStyle.text(heading, HEADING_FONT, Color.WHITE)
	heading.text = HEADING_TEXT
	heading.position = Vector2(INFO_LEFT, HEADING_TOP)
	_banner.add_child(heading)
	var text := Label.new()
	ShopStyle.text(text, TEXT_FONT, UiPalette.HUD_DIM, true)
	text.text = BANNER_TEXT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.name = "Text"
	_banner.add_child(text)
	ShopStyle.gold_button(_heal, HEAL_RADIUS)
	_heal.add_theme_font_override(&"font", ShopStyle.BLACK)
	_heal.add_theme_font_size_override(&"font_size", HEAL_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_heal.add_theme_color_override(state, UiPalette.HUD_BROWN)
	_heal.add_theme_color_override(&"font_disabled_color", UiPalette.HUD_DARK)
	_heal.pressed.connect(_heal_team)
	_banner.add_child(_heal)


func _draw_rays(canvas: Control) -> void:
	var ray := Color(UiPalette.HUD_ICE, RAY_ALPHA)
	var wedge := TAU / RAYS / 2.0
	for index: int in RAYS:
		var angle := TAU * index / RAYS
		canvas.draw_colored_polygon(PackedVector2Array([
			ICON_CENTER,
			ICON_CENTER + Vector2.from_angle(angle) * RAY_RADIUS,
			ICON_CENTER + Vector2.from_angle(angle + wedge) * RAY_RADIUS,
		]), ray)


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var info := width - INFO_LEFT - INFO_RIGHT
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var y := top + BAR + GAP
	_place(_banner, Rect2(SIDE, y, width, BANNER))
	_place(_banner.get_node("Text") as Control, Rect2(INFO_LEFT, TEXT_TOP, info, TEXT_HEIGHT))
	_place(_heal, Rect2(INFO_LEFT, BANNER - HEAL_BOTTOM - HEAL_HEIGHT, info, HEAL_HEIGHT))
	y += BANNER
	if _message.visible:
		_place(_message, Rect2(SIDE, y + SECTION_GAP / 2.0, width, MESSAGE_HEIGHT))
		y += MESSAGE_HEIGHT
	y += GAP
	_place(_section, Rect2(SIDE + LIST_BLEED, y, width / 2.0, SECTION_HEIGHT))
	_place(_section_hint, Rect2(SIDE + width / 2.0, y, width / 2.0 - LIST_BLEED, SECTION_HEIGHT))
	y += SECTION_HEIGHT + SECTION_GAP - LIST_BLEED
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	_place(_scroll, Rect2(SIDE - LIST_BLEED, y, width + LIST_BLEED * 2.0, footer_top - FOOTER_GAP - y))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Conteúdo ---


## Atualiza os cartões no lugar, para o anel de HP encher depois da cura.
func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	var party := player.party
	while _list.get_child_count() > party.size():
		var extra := _list.get_child(_list.get_child_count() - 1)
		_list.remove_child(extra)
		extra.queue_free()
	while _list.get_child_count() < party.size():
		_list.add_child(RefugeRow.new())
	var tired := 0
	for index: int in party.size():
		(_list.get_child(index) as RefugeRow).set_creature(party[index])
		if RefugeRow.needs_healing(party[index]):
			tired += 1
	if tired == 0:
		_section_hint.text = ALL_READY
	elif tired == 1:
		_section_hint.text = ONE_TIRED
	else:
		_section_hint.text = MANY_TIRED % tired
	if not _healing:
		_heal.text = HEAL_TEXT if tired > 0 else ALREADY_HEALED_TEXT
		_heal.disabled = tired == 0
	_layout()


func _heal_team() -> void:
	if _healing or not await LeagueGuard.confirm(self):
		return
	_healing = true
	_message.hide()
	_heal.text = HEALING_TEXT
	_heal.disabled = true
	_footer.back.disabled = true
	var result: Result = await Session.heal_team()
	_healing = false
	_footer.back.disabled = false
	_refresh()
	_message.text = HEALED_MESSAGE if result.ok else result.error
	_message.add_theme_color_override(&"font_color", UiPalette.HUD_UP if result.ok else UiPalette.HUD_DOWN)
	_message.show()
	_layout()


## Aberto pela tela Ecobeasts, o botão volta para ela em vez de empilhar outra.
func _open_team() -> void:
	if Router.previous_id() == TEAM:
		Router.back()
	else:
		Router.push(TEAM)
