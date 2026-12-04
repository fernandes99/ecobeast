class_name BadgeIcon
extends Control

## A insígnia de uma Arena (arenas-league/01): o símbolo de 32×32 num círculo da cor
## dela, em pixels reais inteiros (ui-pixel-scale/02). A que falta fica em silhueta, e a
## secreta (slug vazio), "???".

const PATH := "res://assets/ui/badges/%s.png"
const RING := 3.0
const MISSING_ALPHA := 0.55

var badge_slug := ""
var badge_color := UiPalette.SURFACE_RAISED
var won := false
var _texture: Texture2D = null


func _init() -> void:
	custom_minimum_size = Vector2(72, 72)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _enter_tree() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(queue_redraw)


func set_badge(slug: String, color: Color, is_won: bool) -> void:
	badge_slug = slug
	badge_color = color
	won = is_won
	var path := PATH % slug
	_texture = load(path) as Texture2D if not slug.is_empty() and ResourceLoader.exists(path) else null
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) / 2.0
	draw_circle(center, radius, UiPalette.SILHOUETTE)
	var fill := badge_color if won else UiPalette.SURFACE_RAISED
	draw_circle(center, radius - RING, fill)
	if _texture == null:
		var font := get_theme_default_font()
		var font_size := int(radius * 0.7)
		var text := "???"
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, center + Vector2(-width / 2.0, font_size * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, UiPalette.TEXT_MUTED)
		return
	var zoom := PixelSnap.zoom(self, (radius - RING) * 2.0 * 0.8 / _texture.get_width())
	var art := Vector2(_texture.get_size()) * zoom
	var tint := Color.WHITE if won else Color(UiPalette.SILHOUETTE, MISSING_ALPHA)
	draw_texture_rect(_texture, Rect2(center - art / 2.0, art), false, tint)
