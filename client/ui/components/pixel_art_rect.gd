class_name PixelArtRect
extends Control
## Uma textura de pixel art centrada, com cada pixel da arte num número inteiro de pixels
## reais (.specs/ui-pixel-scale/02-pixel-snap.md). O lado maior da arte fica no múltiplo
## mais perto de `side`, e o tamanho mínimo é o do desenho. Com `snap` desligado, a
## textura só cabe em `side`, com o filtro suave, para a arte que não é pixel art.

@export var texture: Texture2D:
	set(value):
		texture = value
		refit()
@export var side := 32.0:
	set(value):
		side = value
		refit()
@export var snap := true:
	set(value):
		snap = value
		refit()

var _zoom := 1.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST


func _enter_tree() -> void:
	get_viewport().size_changed.connect(refit)
	refit()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(refit)


func refit() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST if snap else TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if texture == null:
		custom_minimum_size = Vector2(side, side)
		queue_redraw()
		return
	var art := texture.get_size()
	var wanted := side / maxf(art.x, art.y)
	_zoom = PixelSnap.zoom(self, wanted) if snap else wanted
	custom_minimum_size = art * _zoom
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var drawn := texture.get_size() * _zoom
	draw_texture_rect(texture, Rect2((size - drawn) / 2.0, drawn), false)
