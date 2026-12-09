class_name HubProfile
extends Control
## O perfil no topo da Home (.specs/hub-start/31-home-showcase.md, RF-07): o avatar redondo,
## sem aro, com o busto do Domador sobre o degradê azul e a pílula do nível no pé, e, ao
## lado, o nome, a barra de XP fina e o "atual / próximo XP". Tocar abre o Perfil.

signal pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")

const HEIGHT := 131.0
const AVATAR := 112.0
const AVATAR_TOP := 15.0
const RIM := 2
const RIM_ALPHA := 0.18
const LEVEL := Vector2(60.0, 28.0)
const LEVEL_ALPHA := 0.86
const LEVEL_FONT := 16
const TAMER_SCALE := 4.0
const TAMER_FEET_BELOW := 34.0

const TEXT_X := 138.0
const NAME_BASELINE := 45.0
const NAME_FONT := 32
const NAME_GAP := 12.0
const BAR_Y := 70.0
const BAR_HEIGHT := 8.0
const BAR_END := 8.0
const XP_TOP := 87.0
const BAR_TRACK := Color(1.0, 1.0, 1.0, 0.15)
const XP_FONT := 20

var _tamer := TamerSprite.new()
var _name := Label.new()
var _level := Label.new()
var _bar := ProgressBar.new()
var _xp := Label.new()
var _reserve_right := 0.0


func _init() -> void:
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(TEXT_X + 200.0, HEIGHT)
	# O recorte dos filhos usa só o alfa da textura do pai.
	var inner := TextureRect.new()
	inner.texture = _disc_texture(int(AVATAR) * 2, UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY)
	inner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inner.mouse_filter = MOUSE_FILTER_IGNORE
	inner.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_place(inner, Rect2(0, AVATAR_TOP, AVATAR, AVATAR))
	_tamer.position.x = AVATAR / 2.0
	inner.add_child(_tamer)
	var rim := Panel.new()
	var rim_style := StyleBoxFlat.new()
	rim_style.draw_center = false
	rim_style.border_color = Color(Color.WHITE, RIM_ALPHA)
	rim_style.set_border_width_all(RIM)
	rim_style.set_corner_radius_all(int(AVATAR / 2.0))
	rim_style.anti_aliasing = true
	rim.add_theme_stylebox_override(&"panel", rim_style)
	rim.mouse_filter = MOUSE_FILTER_IGNORE
	_place(rim, Rect2(0, AVATAR_TOP, AVATAR, AVATAR))
	var pill := Panel.new()
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, LEVEL_ALPHA)
	pill_style.set_corner_radius_all(int(LEVEL.y / 2.0))
	pill_style.anti_aliasing = true
	pill.add_theme_stylebox_override(&"panel", pill_style)
	pill.mouse_filter = MOUSE_FILTER_IGNORE
	var pill_rect := Rect2((AVATAR - LEVEL.x) / 2.0, AVATAR_TOP + AVATAR - LEVEL.y / 2.0, LEVEL.x, LEVEL.y)
	_place(pill, pill_rect)
	_style(_level, EXTRA_BOLD, LEVEL_FONT, UiPalette.HUD_ICE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place(_level, pill_rect)
	_style(_name, BLACK, NAME_FONT, UiPalette.HUD_ICE)
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	add_child(_name)
	_name.reset_size()
	_name.position = Vector2(TEXT_X, NAME_BASELINE - _ascent_top(_name))
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override(&"background", _bar_style(BAR_TRACK))
	_bar.add_theme_stylebox_override(&"fill", _bar_style(UiPalette.HUD_BLUE_BRIGHT))
	_place(_bar, Rect2(TEXT_X, BAR_Y, 0, BAR_HEIGHT))
	_style(_xp, EXTRA_BOLD, XP_FONT, UiPalette.HUD_GEAR)
	_place(_xp, Rect2(TEXT_X, XP_TOP, 0, 0))
	resized.connect(_layout)


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_fit_tamer)
	_fit_tamer()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_fit_tamer)


func set_player(player: Player) -> void:
	_name.text = player.name
	_level.text = "Nv. %d" % player.level
	_bar.value = player.level_ratio()
	_tamer.set_appearance(player.appearance)
	if player.is_max_level():
		_xp.text = "Máx."
	else:
		_xp.text = "%s / %s XP" % [NumberFormat.thousands(player.xp - player.level_xp), NumberFormat.thousands(player.next_level_xp - player.level_xp)]


## O nome para antes das moedas, que ficam por cima do canto de cima à direita.
func reserve_right(width: float) -> void:
	_reserve_right = width
	_layout()


func _layout() -> void:
	_name.size.x = maxf(size.x - TEXT_X - _reserve_right - NAME_GAP, 0.0)
	_bar.size.x = maxf(size.x - TEXT_X - BAR_END, 0.0)


## O avatar é tocável inteiro.
func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(point) or Rect2(0, AVATAR_TOP, AVATAR, AVATAR + LEVEL.y / 2.0).has_point(point)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()


## O busto em pixels reais inteiros (ui-pixel-scale/02), com o pé abaixo do círculo.
func _fit_tamer() -> void:
	var zoom := PixelSnap.zoom(self, TAMER_SCALE)
	_tamer.scale = Vector2(zoom, zoom)
	_tamer.position.y = AVATAR + TAMER_FEET_BELOW


## Do alto do rótulo até a linha de base do texto.
static func _ascent_top(label: Label) -> float:
	var font := label.get_theme_font(&"font")
	var font_size := label.get_theme_font_size(&"font_size")
	return (label.size.y - font.get_height(font_size)) / 2.0 + font.get_ascent(font_size)


## O disco com o degradê de cima a baixo, para o recorte do busto.
static func _disc_texture(diameter: int, top: Color, bottom: Color) -> ImageTexture:
	var image := Image.create_empty(diameter, diameter, false, Image.FORMAT_RGBA8)
	var radius := diameter / 2.0
	for y: int in diameter:
		var color := top.lerp(bottom, float(y) / diameter)
		for x: int in diameter:
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(radius, radius))
			image.set_pixel(x, y, Color(color, clampf(radius - distance, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


static func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(BAR_HEIGHT / 2.0))
	style.anti_aliasing = true
	return style


static func _style(label: Label, font: Font, font_size: int, color: Color) -> void:
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)


func _place(control: Control, rect: Rect2) -> void:
	add_child(control)
	control.position = rect.position
	control.size = rect.size
