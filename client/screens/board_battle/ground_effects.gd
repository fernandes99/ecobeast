class_name GroundEffects
extends Node2D

## O efeito animado de cada marca no chão, por cima da cor do hexágono (board-battle/35 e 54).

const PATH := "res://assets/effects/ground/%s.png"
## As tiras do PVFX Foundry de cada marca, cortadas pelo art-source/pvfx/exportar_marcas.py, já na ordem em que tocam.
const FX: Dictionary[String, Dictionary] = {
	"fire": {"size": Vector2i(64, 40), "pivot": Vector2(32, 33), "ms": 75},
	"feathers": {"size": Vector2i(56, 80), "pivot": Vector2(28, 74), "ms": 75},
	"whirlwind": {"size": Vector2i(48, 72), "pivot": Vector2(24, 68), "ms": 65},
	"thorns": {"size": Vector2i(58, 32), "pivot": Vector2(29, 27), "ms": 110},
	"electric_tide": {"size": Vector2i(81, 84), "pivot": Vector2(40, 62), "ms": 60},
	"mud": {"size": Vector2i(80, 64), "pivot": Vector2(40, 50), "ms": 120},
	"frost": {"size": Vector2i(40, 48), "pivot": Vector2(20, 42), "ms": 70},
	"toxic_pool": {"size": Vector2i(64, 48), "pivot": Vector2(32, 45), "ms": 80},
	"quicksand": {"size": Vector2i(67, 36), "pivot": Vector2(34, 17), "ms": 80},
	"garden": {"size": Vector2i(64, 64), "pivot": Vector2(32, 32), "ms": 80},
	"puddle": {"size": Vector2i(56, 36), "pivot": Vector2(28, 19), "ms": 75},
}
const SQUASH := 0.6
const HONEY_BLOBS: Array[Vector3] = [Vector3(-16, -4, 11), Vector3(14, 6, 13), Vector3(-2, 20, 9), Vector3(6, -18, 8)]
const HONEY_STRANDS: Array[Vector2] = [Vector2(-20, 2), Vector2(18, 14), Vector2(2, -14)]

var board: BoardView = null
var kinds: Dictionary[Vector2i, String] = {}:
	set(value):
		kinds = value
		set_process(not kinds.is_empty())
		queue_redraw()

var _time := 0.0
var _textures: Dictionary[String, Texture2D] = {}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(not kinds.is_empty())


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var cells: Array[Vector2i] = kinds.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return board.cell_center(a).y < board.cell_center(b).y)
	for cell: Vector2i in cells:
		var slug := kinds[cell]
		var at := board.cell_center(cell)
		var t := _time + _random(cell, 0) * 10.0
		if FX.has(slug):
			_draw_strip(slug, at, t)
		elif slug == "honey":
			_draw_honey(at, t)


func _draw_strip(slug: String, at: Vector2, t: float) -> void:
	var texture := _texture(slug)
	var fx := FX[slug]
	var size := Vector2(fx["size"] as Vector2i)
	var count := roundi(texture.get_width() / size.x)
	var frame := int(t * 1000.0 / (fx["ms"] as int)) % count
	var corner := (at - (fx["pivot"] as Vector2)).round()
	draw_texture_rect_region(texture, Rect2(corner, size), Rect2(Vector2(frame * size.x, 0.0), size))


func _texture(slug: String) -> Texture2D:
	if not _textures.has(slug):
		_textures[slug] = load(PATH % slug)
	return _textures[slug]


func _draw_honey(at: Vector2, t: float) -> void:
	for index: int in HONEY_BLOBS.size():
		var blob := HONEY_BLOBS[index]
		var spot := at + Vector2(blob.x, blob.y)
		var size := Vector2(blob.z, blob.z * SQUASH) * (1.0 + 0.06 * sin(t * 1.2 + index * 1.7))
		draw_colored_polygon(_ellipse(spot + Vector2(0.0, 1.5), size), Color(UiPalette.GROUND_HONEY_DARK, 0.85))
		draw_colored_polygon(_ellipse(spot, size), Color(UiPalette.GROUND_HONEY, 0.9))
		draw_colored_polygon(_ellipse(spot - size * 0.35, size * 0.3), Color(UiPalette.GROUND_HONEY_SHINE, 0.8))
	for index: int in 3:
		var stretch := fposmod(t * 0.35 + index / 3.0, 1.0)
		var top := at + HONEY_STRANDS[index]
		var bottom := top + Vector2(0.0, lerpf(2.0, 9.0, stretch))
		var alpha := sin(stretch * PI)
		draw_line(top, bottom, Color(UiPalette.GROUND_HONEY, alpha), 1.5, true)
		draw_circle(bottom, 1.8, Color(UiPalette.GROUND_HONEY, alpha))


static func _ellipse(at: Vector2, radius: Vector2, steps: int = 16) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in steps:
		var turn := index * TAU / steps
		points.append(at + Vector2(cos(turn) * radius.x, sin(turn) * radius.y))
	return points


## Um número de 0 a 1 que só depende do hexágono e de `salt`.
static func _random(cell: Vector2i, salt: int) -> float:
	return posmod(hash([cell.x, cell.y, salt]), 10000) / 10000.0
