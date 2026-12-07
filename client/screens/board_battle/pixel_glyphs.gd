class_name PixelGlyphs
extends RefCounted

## As divisas e os ícones dos atributos em pixel (board-battle/50), desenhados por máscara.
const CHEVRON: Array[String] = ["...#...", "..###..", ".##.##.", "##...##"]
const CHEVRON_STEP := 3
const MAX_CHEVRONS := 3
const SHINE := 0.45
const SHADE := 0.3
const ICONS := {
	"atk": [".......##", "......###", ".....###.", "....###..", "#..###...", ".####....", "..##.....", ".#.##....", "#...#...."],
	"def": ["#########", "#########", "#########", "#########", ".#######.", ".#######.", "..#####..", "...###...", "....#...."],
	"sp_atk": ["....#....", "....#....", "...###...", "..#####..", "#########", "..#####..", "...###...", "....#....", "....#...."],
	"sp_def": ["#########", "####.####", "###...###", "####.####", ".#######.", ".#######.", "..#####..", "...###...", "....#...."],
	"spd": [".....###.", "....###..", "...###...", "..######.", ".######..", "....###..", "...###...", "..##.....", ".#......."],
	"accuracy": ["..#####..", ".#.....#.", "#..###..#", "#.#...#.#", "#.#.#.#.#", "#.#...#.#", "#..###..#", ".#.....#.", "..#####.."],
	"evasion": [".........", "####.....", ".........", "..######.", ".........", "######...", ".........", "...####..", "........."],
}
const ICON_CELLS := 9


static func has_icon(slug: String) -> bool:
	return ICONS.has(slug)


static func draw_icon(canvas: CanvasItem, top_left: Vector2, slug: String, color: Color, pixel: float) -> void:
	if ICONS.has(slug):
		draw_mask(canvas, top_left, ICONS[slug], color, pixel, false, false)


## As divisas empilhadas, centradas na altura de `left_middle`; devolve a largura.
static func draw_chevrons(canvas: CanvasItem, left_middle: Vector2, count: int, up: bool, color: Color, pixel: float) -> float:
	var rows := chevron_rows(count, up)
	draw_mask(canvas, Vector2(left_middle.x, left_middle.y - rows.size() * pixel / 2.0), rows, color, pixel, true, true)
	return chevron_width(pixel)


static func chevron_width(pixel: float) -> float:
	return CHEVRON[0].length() * pixel


static func chevron_rows(count: int, up: bool) -> Array[String]:
	var single: Array[String] = CHEVRON.duplicate()
	if not up:
		single.reverse()
	var total := clampi(count, 1, MAX_CHEVRONS)
	var rows: Array[String] = []
	for _row: int in single.size() + CHEVRON_STEP * (total - 1):
		rows.append(".".repeat(single[0].length()))
	for index: int in total:
		for y: int in single.size():
			var line := rows[y + index * CHEVRON_STEP]
			for x: int in single[y].length():
				if single[y][x] == "#":
					line[x] = "#"
			rows[y + index * CHEVRON_STEP] = line
	return rows


## A máscara em pixels: com `outline`, o contorno escuro de 1 pixel; com `shade`, o brilho em cima e a sombra embaixo.
static func draw_mask(canvas: CanvasItem, top_left: Vector2, rows: Array, color: Color, pixel: float, outline: bool, shade: bool) -> void:
	var height := rows.size()
	var width: int = (rows[0] as String).length()
	var cell := Vector2(pixel, pixel)
	if outline:
		var dark := Color(UiPalette.BACKGROUND_DEEP, color.a)
		for y: int in range(-1, height + 1):
			for x: int in range(-1, width + 1):
				if not _filled(rows, x, y) and (_filled(rows, x + 1, y) or _filled(rows, x - 1, y) or _filled(rows, x, y + 1) or _filled(rows, x, y - 1)):
					canvas.draw_rect(Rect2(top_left + Vector2(x, y) * pixel, cell), dark)
	for y: int in height:
		for x: int in width:
			if not _filled(rows, x, y):
				continue
			var tone := color
			if shade and not _filled(rows, x, y - 1):
				tone = color.lightened(SHINE)
			elif shade and not _filled(rows, x, y + 1):
				tone = color.darkened(SHADE)
			canvas.draw_rect(Rect2(top_left + Vector2(x, y) * pixel, cell), tone)


static func _filled(rows: Array, x: int, y: int) -> bool:
	if y < 0 or y >= rows.size():
		return false
	var line: String = rows[y]
	return x >= 0 and x < line.length() and line[x] == "#"
