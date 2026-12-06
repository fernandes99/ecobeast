class_name DestinationBanner
extends PanelContainer
## Um destino do Explorar (.specs/hub-start/29-explore-hub.md): a ilustração no banner
## inteiro, a etiqueta, o nome, a descrição, as pílulas de informação e a seta.

signal pressed

const RADIUS := 30.0
const STEP := 8.0
const FRAME := 6.0
const PADDING := 22
const TAG_FONT := 17
const TAG_RADIUS := 14
const TITLE_FONT := 46
const TEXT_FONT := 22
const PILL_FONT := 20
const PILL_ICON := 28.0
const PILL_HEIGHT := 44.0
const PILL_GAP := 10
const SHADE_START := 0.3
const SHADE_ALPHA := 0.96
const TITLE_SHADOW := 4
const PRESSED_DARKEN := 0.15

var _art := TextureRect.new()
var _tag := Label.new()
var _title := Label.new()
var _text := Label.new()
var _pills := HBoxContainer.new()


static func make(art: Texture2D, tag: String, title: String, text: String) -> DestinationBanner:
	var banner := DestinationBanner.new()
	banner._art.texture = art
	banner._tag.text = tag
	banner._title.text = title
	banner._text.text = text
	return banner


func _init() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	var body: Array[Color] = [UiPalette.HUD_NAVY]
	add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE_BRIGHT, body, RADIUS, STEP).with_margins(FRAME, FRAME))
	var tap := Button.new()
	tap.flat = true
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		tap.add_theme_stylebox_override(state, empty)
	tap.focus_mode = FOCUS_NONE
	tap.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	tap.pressed.connect(pressed.emit)
	tap.button_down.connect(func() -> void: modulate = Color.WHITE.darkened(PRESSED_DARKEN))
	tap.button_up.connect(func() -> void: modulate = Color.WHITE)
	add_child(tap)
	var clip := Panel.new()
	clip.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	clip.mouse_filter = MOUSE_FILTER_IGNORE
	var mask := StyleBoxFlat.new()
	mask.bg_color = UiPalette.HUD_NAVY
	mask.set_corner_radius_all(roundi(RADIUS - FRAME))
	mask.anti_aliasing = true
	clip.add_theme_stylebox_override(&"panel", mask)
	add_child(clip)
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	clip.add_child(_art)
	var shade := TextureRect.new()
	shade.texture = TeamShowcase._vertical(
		[Color(UiPalette.HUD_NAVY_DEEP, 0.0), Color(UiPalette.HUD_NAVY_DEEP, 0.0), Color(UiPalette.HUD_NAVY_DEEP, SHADE_ALPHA)],
		[0.0, SHADE_START, 1.0])
	TeamShowcase._stretch(shade)
	clip.add_child(shade)
	var margin := MarginContainer.new()
	margin.mouse_filter = MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, PADDING)
	clip.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 10)
	margin.add_child(column)
	column.add_child(_tag_box())
	var spacer := Control.new()
	spacer.mouse_filter = MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(spacer)
	var words := VBoxContainer.new()
	words.mouse_filter = MOUSE_FILTER_IGNORE
	words.add_theme_constant_override(&"separation", 4)
	column.add_child(words)
	ShopStyle.text(_title, TITLE_FONT, Color.WHITE)
	_title.add_theme_color_override(&"font_shadow_color", Color(UiPalette.HUD_NAVY_DEEP, 0.8))
	_title.add_theme_constant_override(&"shadow_offset_y", TITLE_SHADOW)
	_title.add_theme_constant_override(&"shadow_offset_x", 0)
	words.add_child(_title)
	ShopStyle.text(_text, TEXT_FONT, UiPalette.HUD_ICE, true)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_text)
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override(&"separation", PILL_GAP)
	column.add_child(bottom)
	_pills.mouse_filter = MOUSE_FILTER_IGNORE
	_pills.add_theme_constant_override(&"separation", PILL_GAP)
	_pills.size_flags_horizontal = SIZE_EXPAND_FILL
	_pills.size_flags_vertical = SIZE_SHRINK_END
	bottom.add_child(_pills)
	bottom.add_child(_go_button())


## Cada pílula: `icon` (Texture2D), `text` e, opcional, `tint` (a cor do ícone).
func set_pills(pills: Array[Dictionary]) -> void:
	for child: Node in _pills.get_children():
		_pills.remove_child(child)
		child.queue_free()
	for pill: Dictionary in pills:
		_pills.add_child(_pill(pill))


func _tag_box() -> PanelContainer:
	var box := PanelContainer.new()
	box.mouse_filter = MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = SIZE_SHRINK_BEGIN
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, 0.7)
	style.border_color = Color(UiPalette.HUD_ICE, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(TAG_RADIUS)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	style.anti_aliasing = true
	box.add_theme_stylebox_override(&"panel", style)
	ShopStyle.text(_tag, TAG_FONT, UiPalette.HUD_ICE)
	box.add_child(_tag)
	return box


func _pill(pill: Dictionary) -> PanelContainer:
	var box := PanelContainer.new()
	box.mouse_filter = MOUSE_FILTER_IGNORE
	box.custom_minimum_size.y = PILL_HEIGHT
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, 0.75)
	style.border_color = Color(UiPalette.HUD_BLUE_BRIGHT, 0.6)
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(PILL_HEIGHT / 2.0))
	style.content_margin_left = 10
	style.content_margin_right = 16
	style.anti_aliasing = true
	box.add_theme_stylebox_override(&"panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 8)
	box.add_child(row)
	var icon := TextureRect.new()
	icon.texture = pill.get("icon") as Texture2D
	icon.custom_minimum_size = Vector2.ONE * PILL_ICON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	icon.modulate = pill.get("tint", Color.WHITE)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label := Label.new()
	ShopStyle.text(label, PILL_FONT, Color.WHITE)
	label.text = str(pill.get("text", ""))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return box


## O botão do rodapé (`HudFooter`), com a seta para a direita.
func _go_button() -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(HudFooter.BUTTON, HudFooter.BUTTON)
	button.size_flags_vertical = SIZE_SHRINK_END
	HudFooter.style_button(button)
	var arrow := Control.new()
	arrow.mouse_filter = MOUSE_FILTER_IGNORE
	arrow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	arrow.draw.connect(func() -> void:
		var center := arrow.size / 2.0
		var tip := center + Vector2(HudFooter.ARROW.x / 2.0, 0.0)
		var wing := Vector2(HudFooter.ARROW.y / 2.0, HudFooter.ARROW.y / 2.0)
		arrow.draw_line(center - Vector2(HudFooter.ARROW.x / 2.0, 0.0), tip, UiPalette.HUD_ARROW, HudFooter.ARROW_WIDTH, true)
		arrow.draw_polyline(PackedVector2Array([tip - wing, tip, tip + Vector2(-wing.x, wing.y)]), UiPalette.HUD_ARROW, HudFooter.ARROW_WIDTH, true))
	button.add_child(arrow)
	button.pressed.connect(pressed.emit)
	return button
