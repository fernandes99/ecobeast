class_name StageChips
extends Node2D

## Os atributos mudados embaixo do Ecobeast, em pílulas com o ícone e as divisas (board-battle/50).
const FONT := preload("res://ui/theme/fonts/figtree_black.tres")
const FONT_SIZE := 13
const PIXEL := 1.5
const PER_ROW := 2
const PAD := 5.0
const INNER_GAP := 3.0
const GAP := 3.0
const HEIGHT := 20.0
const BORDER := 2
const FILL_ALPHA := 0.88

var stages: Dictionary = {}:
	set(value):
		stages = value
		queue_redraw()


static func short_name(slug: String) -> String:
	for row: Dictionary in GameData.get_rows("stats"):
		if str(row["slug"]) == slug:
			return str(row["short_name"])
	return slug


static func color_of(level: int) -> Color:
	return UiPalette.STAT_UP if level > 0 else UiPalette.STAT_DOWN


## Sem `slug` com ícone e com `level` 0, a pílula só tem o texto (o aviso do estado).
static func chip_width(slug: String, text: String, level: int) -> float:
	var width := PAD * 2.0 + FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	if PixelGlyphs.has_icon(slug):
		width += PixelGlyphs.ICON_CELLS * PIXEL + INNER_GAP
	if level != 0:
		width += INNER_GAP + PixelGlyphs.chevron_width(PIXEL)
	if absi(level) > PixelGlyphs.MAX_CHEVRONS:
		width += INNER_GAP + FONT.get_string_size(str(absi(level)), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	return width


static func draw_chip(canvas: CanvasItem, rect: Rect2, slug: String, text: String, level: int, color: Color) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UiPalette.BACKGROUND_DEEP, FILL_ALPHA * color.a)
	box.border_color = color
	box.set_border_width_all(BORDER)
	box.set_corner_radius_all(int(HEIGHT / 2.0))
	canvas.draw_style_box(box, rect)
	var middle := rect.position.y + rect.size.y / 2.0
	var x := rect.position.x + PAD
	var white := Color(UiPalette.TEXT, color.a)
	if PixelGlyphs.has_icon(slug):
		var icon := PixelGlyphs.ICON_CELLS * PIXEL
		PixelGlyphs.draw_icon(canvas, Vector2(x, middle - icon / 2.0), slug, white, PIXEL)
		x += icon + INNER_GAP
	var baseline := middle + (FONT.get_ascent(FONT_SIZE) - FONT.get_descent(FONT_SIZE)) / 2.0
	canvas.draw_string(FONT, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, white)
	x += FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + INNER_GAP
	if level == 0:
		return
	x += PixelGlyphs.draw_chevrons(canvas, Vector2(x, middle), absi(level), level > 0, color, PIXEL) + INNER_GAP
	if absi(level) > PixelGlyphs.MAX_CHEVRONS:
		canvas.draw_string(FONT, Vector2(x, baseline), str(absi(level)), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


func _draw() -> void:
	var chips: Array[Array] = []
	var rows := GameData.get_rows("stats").duplicate()
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["id"]) < int(b["id"]))
	for row: Dictionary in rows:
		var level: int = stages.get(row["slug"], 0)
		if level != 0:
			chips.append([str(row["slug"]), str(row["short_name"]), level])
	var y := 0.0
	for start: int in range(0, chips.size(), PER_ROW):
		var line := chips.slice(start, start + PER_ROW)
		var widths: Array[float] = []
		var total := 0.0
		for chip: Array in line:
			widths.append(chip_width(chip[0], chip[1], chip[2]))
			total += widths[-1]
		total += GAP * (line.size() - 1)
		var x := -total / 2.0
		for index: int in line.size():
			var chip: Array = line[index]
			draw_chip(self, Rect2(x, y, widths[index], HEIGHT), chip[0], chip[1], chip[2], color_of(chip[2]))
			x += widths[index] + GAP
		y += HEIGHT + GAP
