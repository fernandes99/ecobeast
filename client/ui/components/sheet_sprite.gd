class_name SheetSprite
extends AnimatedSprite2D

const CELL_SIZE := Vector2i(32, 32)
const SHEET_ROWS := 5
const FRONT_ROW := 0
const LOWER_ROW := 1
const SIDE_ROW := 2
const UPPER_ROW := 3
const BACK_ROW := 4

var _row := FRONT_ROW
var _sheet := ""


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = false
	sprite_frames = SpriteFrames.new()
	sprite_frames.remove_animation(&"default")
	_fit_offset()
	frame_changed.connect(_fit_offset)
	animation_changed.connect(_fit_offset)
	sprite_frames_changed.connect(_fit_offset)


## O quadro mostrado agora: 32×32 nos Ecobeasts e 48×48 no Domador do PixelLab (tamer-looks/07).
func cell_size() -> Vector2i:
	if sprite_frames != null and sprite_frames.has_animation(animation) and frame < sprite_frames.get_frame_count(animation):
		var texture := sprite_frames.get_frame_texture(animation, frame)
		if texture != null:
			return Vector2i(texture.get_size())
	return CELL_SIZE


static func cell_of(texture: Texture2D) -> Vector2i:
	var side := floori(texture.get_height() / float(SHEET_ROWS))
	return Vector2i(side, side)


func _fit_offset() -> void:
	var cell := cell_size()
	offset = -Vector2(cell.x / 2.0, cell.y)


func play_sheet(sheet: String) -> void:
	_sheet = sheet
	play(_animation_name(sheet, _row))


## Vira para outra linha da folha sem recomeçar o ciclo: quem corre continua o passo.
func turn_to_row(row: int) -> void:
	_row = row
	if _sheet.is_empty() or sprite_frames == null:
		return
	var clip := _animation_name(_sheet, row)
	if clip == animation or not sprite_frames.has_animation(clip):
		return
	var at := frame
	var progress := frame_progress
	if is_playing():
		play(clip)
	else:
		animation = clip
	set_frame_and_progress(at, progress)


func _add_sheet(sheet: String, path: String, cycle_seconds: float) -> void:
	add_sheet_to(sprite_frames, sheet, load(path), cycle_seconds)


static func add_sheet_to(frames: SpriteFrames, sheet: String, texture: Texture2D, cycle_seconds: float) -> void:
	var size := cell_of(texture)
	var columns := floori(texture.get_size().x / size.x)
	for row: int in SHEET_ROWS:
		var clip := _animation_name(sheet, row)
		frames.add_animation(clip)
		frames.set_animation_speed(clip, columns / cycle_seconds)
		for column: int in columns:
			var cell := AtlasTexture.new()
			cell.atlas = texture
			cell.region = Rect2(Vector2i(column, row) * size, size)
			frames.add_frame(clip, cell)


static func _animation_name(sheet: String, row: int) -> StringName:
	return StringName("%s_%d" % [sheet, row])
