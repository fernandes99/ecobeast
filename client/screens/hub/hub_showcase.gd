class_name HubShowcase
extends Control
## A vitrine da Home (.specs/hub-start/31-home-showcase.md): o fundo pintado desfocado, o
## brilho do Elemento, a sombra e o front.png do Ecobeast em destaque, respirando em pé no
## pedestal. Só desenha: o toque fica com a Home, pelo `art_rect()`.

signal art_changed

const BACKGROUND := preload("res://assets/backgrounds/hub_showcase.webp")
const BLUR := preload("res://screens/hub/hub_showcase_blur.gdshader")

## A arte a 75% do tamanho, com o meio do pedestal (1720 px da arte) logo acima dos pés.
const BACKGROUND_SCALE := 0.75
const PEDESTAL_CENTER := 1720.0
const FEET_BELOW_PEDESTAL := 15.0
const DARKEN := 0.35
const TOP_SHADE := 300.0
const TOP_SHADE_STOPS: Array[Vector2] = [Vector2(0.0, 0.85), Vector2(0.35, 0.6), Vector2(1.0, 0.0)]
const BOTTOM_SHADE := 330.0
const BOTTOM_SHADE_STOPS: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.45, 0.97), Vector2(1.0, 0.97)]

## Os pés ficam a 315 px do pé da tela, como os 965 px da prévia de 1280.
const FEET_FROM_BOTTOM := 315.0
const ART_HEIGHT := 380.0
const GLOW_SIDE := 620.0
const GLOW_ALPHA := 0.6
const GLOW_SPREAD := 0.22
const SHADOW := Vector2(300.0, 60.0)
const SHADOW_ALPHA := 0.47
const SHADOW_RINGS := 8
const BREATH_SCALE := 1.02
const BREATH_SECONDS := 1.2
## A troca: o Ecobeast sai deslizando para um lado e o novo entra do outro, em 0,2 s.
const SWAP_SHIFT := 80.0
const SWAP_SECONDS := 0.1

var _base := ColorRect.new()
var _background := TextureRect.new()
var _darken := ColorRect.new()
var _top_shade := TextureRect.new()
var _bottom_shade := TextureRect.new()
var _glows: Array[TextureRect] = []
var _shadow := Control.new()
var _art := TextureRect.new()
var _figure := Control.new()
var _breath: Tween = null
var _swap: Tween = null
var _species_id := -1


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_base.color = UiPalette.HUD_NAVY_DEEP
	_background.texture = BACKGROUND
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_background.material = ShaderMaterial.new()
	(_background.material as ShaderMaterial).shader = BLUR
	_darken.color = Color(UiPalette.HUD_NAVY_DEEP, DARKEN)
	_top_shade.texture = _vertical(UiPalette.HUD_NAVY_DEEP, TOP_SHADE_STOPS)
	_bottom_shade.texture = _vertical(UiPalette.HUD_NAVY_DEEP, BOTTOM_SHADE_STOPS)
	for shade: TextureRect in [_top_shade, _bottom_shade]:
		shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.stretch_mode = TextureRect.STRETCH_SCALE
	for control: Control in [_base, _background, _darken, _top_shade, _bottom_shade]:
		control.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(control)
	_figure.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_figure)
	for index: int in 2:
		var glow := TextureRect.new()
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.mouse_filter = MOUSE_FILTER_IGNORE
		glow.hide()
		_figure.add_child(glow)
		_glows.append(glow)
	_shadow.mouse_filter = MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	_figure.add_child(_shadow)
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_SCALE
	_art.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_figure.add_child(_art)
	resized.connect(_layout)
	visibility_changed.connect(_breathe)


## `direction` diz para que lado a troca anda (1, -1); 0 troca sem animar.
func set_creature(creature: CreatureInstance, direction := 0) -> void:
	var species_id := creature.species_id if creature != null else -1
	if direction == 0 or not is_visible_in_tree():
		if species_id != _species_id:
			_show(species_id)
		return
	if _swap != null:
		_swap.kill()
	_swap = create_tween()
	_swap.set_parallel()
	_swap.tween_property(_figure, "position:x", -SWAP_SHIFT * direction, SWAP_SECONDS).set_ease(Tween.EASE_IN)
	_swap.tween_property(_figure, "modulate:a", 0.0, SWAP_SECONDS)
	_swap.chain().tween_callback(func() -> void:
		_show(species_id)
		_figure.position.x = SWAP_SHIFT * direction)
	_swap.tween_property(_figure, "position:x", 0.0, SWAP_SECONDS).set_ease(Tween.EASE_OUT)
	_swap.tween_property(_figure, "modulate:a", 1.0, SWAP_SECONDS)


func _show(species_id: int) -> void:
	_species_id = species_id
	_art.texture = null
	for glow: TextureRect in _glows:
		glow.hide()
	if species_id >= 0:
		var species := GameData.get_species(species_id)
		_art.texture = _trimmed(CreaturePortrait.SPRITE_PATH % species.slug)
		for index: int in mini(species.element_ids.size(), _glows.size()):
			_glows[index].texture = _radial(GameData.get_element(species.element_ids[index]).color)
			_glows[index].show()
	_layout()
	art_changed.emit()


## Onde o Ecobeast está, na tela, para a Home pôr o toque em cima.
func art_rect() -> Rect2:
	return _art.get_global_rect() if _art.texture != null else Rect2()


func feet_y() -> float:
	return size.y - FEET_FROM_BOTTOM


## Os pés do Ecobeast, na tela.
func feet_global() -> Vector2:
	return get_global_transform_with_canvas() * Vector2(size.x / 2.0, feet_y())


func _layout() -> void:
	var feet := feet_y()
	var background_scale := maxf(BACKGROUND_SCALE, size.x / float(BACKGROUND.get_width()))
	var background_size := Vector2(BACKGROUND.get_size()) * background_scale
	_background.size = background_size
	_background.position = Vector2((size.x - background_size.x) / 2.0, feet - FEET_BELOW_PEDESTAL - PEDESTAL_CENTER * background_scale)
	for control: Control in [_base, _darken, _figure]:
		control.position = Vector2.ZERO
		control.size = size
	_top_shade.position = Vector2.ZERO
	_top_shade.size = Vector2(size.x, TOP_SHADE)
	_bottom_shade.position = Vector2(0.0, size.y - BOTTOM_SHADE)
	_bottom_shade.size = Vector2(size.x, BOTTOM_SHADE)
	var art_size := Vector2.ZERO
	if _art.texture != null:
		art_size = Vector2(_art.texture.get_width() * ART_HEIGHT / _art.texture.get_height(), ART_HEIGHT)
	_art.size = art_size
	_art.position = Vector2((size.x - art_size.x) / 2.0, feet - art_size.y)
	_art.pivot_offset = Vector2(art_size.x / 2.0, art_size.y)
	var center := Vector2(size.x / 2.0, feet - ART_HEIGHT * 0.45)
	var two := _glows[1].visible
	for index: int in _glows.size():
		var offset := (index * 2 - 1) * GLOW_SPREAD * size.x if two else 0.0
		var side := GLOW_SIDE * (0.8 if two else 1.0)
		_glows[index].size = Vector2(side, side)
		_glows[index].position = center + Vector2(offset, 0.0) - Vector2(side, side) / 2.0
	_shadow.size = SHADOW
	_shadow.position = Vector2((size.x - SHADOW.x) / 2.0, feet - SHADOW.y / 2.0)
	_shadow.queue_redraw()


## A sombra oval, em anéis cada vez menores para a borda sumir.
func _draw_shadow() -> void:
	if _art.texture == null:
		return
	var center := _shadow.size / 2.0
	for ring: int in SHADOW_RINGS:
		var t := 1.0 - float(ring) / SHADOW_RINGS
		var radius := _shadow.size / 2.0 * t
		var points := PackedVector2Array()
		for step: int in 40:
			var angle := TAU * step / 40.0
			points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
		_shadow.draw_colored_polygon(points, Color(Color.BLACK, SHADOW_ALPHA / SHADOW_RINGS))


func _breathe() -> void:
	if _breath != null:
		_breath.kill()
		_breath = null
	_art.scale = Vector2.ONE
	if not is_visible_in_tree():
		return
	_breath = create_tween().set_loops()
	_breath.tween_property(_art, "scale:y", BREATH_SCALE, BREATH_SECONDS).set_trans(Tween.TRANS_SINE)
	_breath.tween_property(_art, "scale:y", 1.0, BREATH_SECONDS).set_trans(Tween.TRANS_SINE)


## O front.png sem a margem transparente, para os pés ficarem no pedestal.
static func _trimmed(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var texture := load(path) as Texture2D
	var used := texture.get_image().get_used_rect()
	if used.size == Vector2i.ZERO:
		return texture
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(used)
	return atlas


static func _radial(color: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(color, GLOW_ALPHA), Color(color, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


static func _vertical(color: Color, stops: Array[Vector2]) -> GradientTexture2D:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	var colors := PackedColorArray()
	for stop: Vector2 in stops:
		offsets.append(stop.x)
		colors.append(Color(color, stop.y))
	gradient.offsets = offsets
	gradient.colors = colors
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 4
	texture.height = 256
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	return texture
