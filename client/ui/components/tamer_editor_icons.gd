class_name TamerEditorIcons
extends RefCounted
## Os ícones em pixel do editor do Domador (.specs/tamer-appearance/06-blue-editor.md): um por
## lugar do corpo, o girar e o dado. Cada um é um desenho de 12×12 com o contorno escuro em
## volta: "#" é o claro, "-" o meio-tom e "+" o escuro.

const BODY := "body"
const TURN := "turn"
const DICE := "dice"
const ICON_SHARE := 0.55

const ART: Dictionary[String, Array] = {
	"body": [
		"....####....",
		"...######...",
		"...######...",
		"....####....",
		"..########..",
		".##########.",
		".#.######.#.",
		".#.######.#.",
		"...######...",
		"...##..##...",
		"...##..##...",
		"...##..##...",
	],
	"face": [
		"............",
		"...######...",
		"..########..",
		".##########.",
		".##########.",
		".##+####+##.",
		".##+####+##.",
		".##########.",
		".##-####-##.",
		"..##----##..",
		"...######...",
		"............",
	],
	"hair": [
		"..#..#..#...",
		"..##.##.##..",
		".##########.",
		"############",
		"############",
		"###------###",
		"##--------##",
		"##-+----+-##",
		"##-+----+-##",
		"##--------##",
		"#.--------.#",
		"...------...",
	],
	"headwear": [
		"............",
		"............",
		"....####....",
		"..########..",
		".####--####.",
		".##########.",
		".##########.",
		"############",
		"############",
		".-----------",
		"............",
		"............",
	],
	"top": [
		"............",
		"..###..###..",
		".####--####.",
		"############",
		"############",
		"##.######.##",
		"...######...",
		"...######...",
		"...######...",
		"...######...",
		"...------...",
		"............",
	],
	"bottom": [
		"............",
		".##########.",
		".----------.",
		".##########.",
		".####..####.",
		".####..####.",
		".####..####.",
		".####..####.",
		".####..####.",
		".####..####.",
		".####..####.",
		"............",
	],
	"shoes": [
		"............",
		"............",
		"............",
		"..####......",
		"..####......",
		"..#####.....",
		"..#-######..",
		".##-#######.",
		"############",
		"############",
		"------------",
		"............",
	],
	"turn": [
		"...######...",
		"..##....##..",
		".##......#.#",
		".#.......###",
		".#......####",
		"............",
		"............",
		"####......#.",
		"###.......#.",
		"#.#......##.",
		"..##....##..",
		"...######...",
	],
	"dice": [
		".##########.",
		"############",
		"##++####++##",
		"##++####++##",
		"############",
		"#####++#####",
		"#####++#####",
		"############",
		"##++####++##",
		"##++####++##",
		"############",
		".##########.",
	],
}

static var _cache: Dictionary[String, ImageTexture] = {}


## O ícone pelo slug do lugar (`face`, `hair`, `headwear`, `top`, `bottom`, `shoes`), o
## `BODY`, o `TURN` ou o `DICE`; null quando não há desenho.
static func texture(key: String) -> ImageTexture:
	if _cache.has(key):
		return _cache[key]
	if not ART.has(key):
		return null
	var rows: Array = ART[key]
	var image := Image.create_empty(14, 14, false, Image.FORMAT_RGBA8)
	var colors: Dictionary[String, Color] = {"#": UiPalette.HUD_ICE, "-": UiPalette.HUD_DIM, "+": UiPalette.HUD_NAVY}
	for y: int in rows.size():
		var line: String = rows[y]
		for x: int in mini(line.length(), 12):
			var mark := line[x]
			if colors.has(mark):
				image.set_pixel(x + 1, y + 1, colors[mark])
	_outline(image)
	var result := ImageTexture.create_from_image(image)
	_cache[key] = result
	return result


static func _outline(image: Image) -> void:
	var edge: Array[Vector2i] = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var near := Vector2i(x, y) + step
				if Rect2i(Vector2i.ZERO, image.get_size()).has_point(near) and image.get_pixelv(near).a > 0.0 and image.get_pixelv(near) != UiPalette.HUD_NAVY_DEEP:
					edge.append(Vector2i(x, y))
					break
	for point: Vector2i in edge:
		image.set_pixelv(point, UiPalette.HUD_NAVY_DEEP)


## O botão quadrado do rodapé azul (o `HudFooter`) com um destes ícones no meio.
static func button(key: String, side: float) -> Button:
	var result := Button.new()
	result.custom_minimum_size = Vector2(side, side)
	HudFooter.style_button(result)
	var icon := PixelArtRect.new()
	icon.texture = texture(key)
	icon.side = side * ICON_SHARE
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result.add_child(icon)
	return result
