class_name HubProfile
extends Control
## O perfil no topo da Home (.specs/hub-start/13-figma-hud.md): o avatar redondo de aro
## dourado com o busto do Domador e o selo do nível, e, ao lado, o nome, a barra de XP fina
## e o "atual / próximo" embaixo dela, em creme com o contorno marrom, porque o fundo é a
## ilha da Home, e não o céu do protótipo. Tocar abre o Perfil.

signal pressed

const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")

const AVATAR := 122.0
const AVATAR_EDGE := 2.0
const AVATAR_INSET := 8.0
const BADGE := 39.0
const BADGE_AT := 83.0
const BADGE_INSET := 3.4
const TAMER_SCALE := 4.0
const TAMER_TOP := 4.0
const TAMER_FEET_ART := 34.0

const TEXT_X := 144.0
const NAME_Y := 12.0
const NAME_HEIGHT := 44.0
const NAME_FONT := 32
const NAME_GAP := 12.0
const BAR_Y := 69.0
const BAR_HEIGHT := 12.0
const BAR_END := 24.0
const XP_Y := 83.0
const XP_FONT := 15
const LEVEL_FONT := 22
const LEVEL_FONT_SMALL := 18
const NAME_OUTLINE := 8
const XP_OUTLINE := 6
const TRACK_ALPHA := 0.25

var _tamer := TamerSprite.new()
var _name := Label.new()
var _level := Label.new()
var _bar := ProgressBar.new()
var _xp := Label.new()
var _reserve_right := 0.0


func _init() -> void:
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(TEXT_X + 200.0, AVATAR)
	var side := AVATAR - (AVATAR_INSET - 1.0) * 2.0
	# O recorte dos filhos usa só o alfa da textura do pai, e não o do shader do HudShape.
	var inner := TextureRect.new()
	inner.texture = _disc_texture(int(side) * 2, UiPalette.HUD_AVATAR_FILL)
	inner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inner.mouse_filter = MOUSE_FILTER_IGNORE
	inner.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	inner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_place(inner, Rect2(AVATAR_INSET - 1.0, AVATAR_INSET - 1.0, side, side))
	_tamer.position.x = round(side / 2.0)
	inner.add_child(_tamer)
	add_child(HudShape.disc(Rect2(0, 0, AVATAR, AVATAR), UiPalette.HUD_GOLD, AVATAR_EDGE).set_hole(AVATAR_INSET))
	add_child(HudShape.disc(Rect2(BADGE_AT, BADGE_AT, BADGE, BADGE), UiPalette.HUD_GOLD, AVATAR_EDGE))
	var badge_inner := BADGE - BADGE_INSET * 2.0
	add_child(HudShape.disc(Rect2(BADGE_AT + BADGE_INSET, BADGE_AT + BADGE_INSET, badge_inner, badge_inner), UiPalette.HUD_DARK, 1.0))
	_style(_level, LEVEL_FONT, 0, Color.WHITE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place(_level, Rect2(BADGE_AT, BADGE_AT - 1.0, BADGE, BADGE))
	_style(_name, NAME_FONT, NAME_OUTLINE)
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	_place(_name, Rect2(TEXT_X, NAME_Y, 0, NAME_HEIGHT))
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override(&"background", _bar_style(Color(UiPalette.HUD_CREAM, TRACK_ALPHA), 1))
	_bar.add_theme_stylebox_override(&"fill", _bar_style(UiPalette.HUD_CREAM, 0))
	_place(_bar, Rect2(TEXT_X, BAR_Y, 0, BAR_HEIGHT))
	_style(_xp, XP_FONT, XP_OUTLINE)
	_place(_xp, Rect2(TEXT_X, XP_Y, 0, 0))
	resized.connect(_layout)


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_fit_tamer)
	_fit_tamer()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_fit_tamer)


func set_player(player: Player) -> void:
	_name.text = player.name
	_level.text = str(player.level)
	_level.add_theme_font_size_override(&"font_size", LEVEL_FONT if player.level < 10 else LEVEL_FONT_SMALL)
	_bar.value = player.level_ratio()
	_tamer.set_appearance(player.appearance)
	if player.is_max_level():
		_xp.text = "Máx."
	else:
		_xp.text = "%s / %s" % [NumberFormat.thousands(player.xp - player.level_xp), NumberFormat.thousands(player.next_level_xp - player.level_xp)]


## O nome para antes das moedas, que ficam por cima do canto de cima à direita.
func reserve_right(width: float) -> void:
	_reserve_right = width
	_layout()


func _layout() -> void:
	_name.size.x = maxf(size.x - TEXT_X - _reserve_right - NAME_GAP, 0.0)
	_bar.size.x = maxf(size.x - TEXT_X - BAR_END, 0.0)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()


## O busto em pixels reais inteiros (ui-pixel-scale/02).
func _fit_tamer() -> void:
	var zoom := PixelSnap.zoom(self, TAMER_SCALE)
	_tamer.scale = Vector2(zoom, zoom)
	_tamer.position.y = TAMER_TOP + TAMER_FEET_ART * zoom


static func _disc_texture(diameter: int, color: Color) -> ImageTexture:
	var image := Image.create_empty(diameter, diameter, false, Image.FORMAT_RGBA8)
	var radius := diameter / 2.0
	for y: int in diameter:
		for x: int in diameter:
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(radius, radius))
			image.set_pixel(x, y, Color(color, clampf(radius - distance, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


static func _bar_style(color: Color, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = UiPalette.HUD_BROWN
	style.set_border_width_all(border)
	style.set_corner_radius_all(int(BAR_HEIGHT / 2.0))
	style.anti_aliasing = true
	return style


func _style(label: Label, font_size: int, outline: int, color := UiPalette.HUD_CREAM) -> void:
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", BLACK)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_constant_override(&"outline_size", outline)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_BROWN)


func _place(control: Control, rect: Rect2) -> void:
	add_child(control)
	control.position = rect.position
	control.size = rect.size
