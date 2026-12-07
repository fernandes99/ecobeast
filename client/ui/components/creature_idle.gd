class_name CreatureIdle
extends Control
## Um Ecobeast parado de frente (competitive/06): o idle da folha da luta, animado e em pixels
## inteiros, com os pés no pé do retângulo. Sem a folha, o front.png: a folha do mapa, ampliada,
## não dá para reconhecer.

const MAX_ZOOM := 14.0

var _holder := Control.new()
var _sprite := AnimatedSprite2D.new()
var _art := Rect2i()
var _front := TextureRect.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_holder.mouse_filter = MOUSE_FILTER_IGNORE
	_holder.texture_filter = TEXTURE_FILTER_NEAREST
	_sprite.centered = false
	_holder.add_child(_sprite)
	_holder.hide()
	add_child(_holder)
	_front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_front.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_front.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_front.mouse_filter = MOUSE_FILTER_IGNORE
	_front.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_front.hide()
	add_child(_front)
	resized.connect(_layout)


func _ready() -> void:
	_layout()


func set_species(species_id: int) -> void:
	var species := GameData.get_species(species_id)
	_holder.hide()
	_front.hide()
	if species == null:
		return
	if _load_idle(species.slug):
		_holder.show()
	else:
		var path := CreaturePortrait.SPRITE_PATH % species.slug
		_front.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
		_front.show()
	_layout()


func _load_idle(slug: String) -> bool:
	var sheets := BattleSheets.for_slug(slug)
	if sheets == null:
		return false
	var texture := sheets.textures[BattleSheets.IDLE]
	var cell := sheets.cell
	var image := texture.get_image()
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 1.0 / BattleSheets.FRAME_SECONDS[BattleSheets.IDLE])
	_art = Rect2i()
	for column: int in sheets.frame_count(BattleSheets.IDLE, BattleSheets.IDLE_SOUTH):
		var region := Rect2i(column * cell, 0, cell, cell)
		var used := image.get_region(region).get_used_rect()
		if used.size != Vector2i.ZERO:
			_art = used if _art.size == Vector2i.ZERO else _art.merge(used)
		var frame := AtlasTexture.new()
		frame.atlas = texture
		frame.region = region
		frames.add_frame(&"default", frame)
	_sprite.sprite_frames = frames
	_sprite.offset = -Vector2(roundf(_art.get_center().x), _art.end.y)
	_sprite.play(&"default")
	return true


func _layout() -> void:
	_holder.position = Vector2(roundf(size.x / 2.0), roundf(size.y))
	if _art.size.y <= 0 or size.y <= 0.0:
		return
	var fit := minf(size.x / _art.size.x, size.y / _art.size.y)
	var screen := PixelSnap.screen_scale(self)
	var zoom := maxi(1, floori(minf(fit, MAX_ZOOM) * screen)) / screen
	_sprite.scale = Vector2(zoom, zoom)
