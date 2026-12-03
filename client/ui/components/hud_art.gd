class_name HudArt
extends RefCounted

## As peças de pixel art da HUD da Home (hub-start/10), de `assets/ui/hud/`: cada uma é
## aumentada SCALE vezes pelo vizinho mais próximo e esticada pelo 9-slice das MARGINS
## (esquerda, cima, direita, baixo, em pixels da arte).

const DIR := "res://assets/ui/hud/%s.png"
const SCALE := 3
const PRESS_DROP := 2

const MARGINS: Dictionary[String, Vector4i] = {
	"avatar_frame": Vector4i(8, 8, 8, 8),
	"name_plate": Vector4i(9, 8, 9, 8),
	"xp_slot": Vector4i(6, 5, 6, 5),
	"coin_pill": Vector4i(10, 6, 10, 6),
	"square_button": Vector4i(7, 7, 7, 7),
	"day_pill": Vector4i(9, 6, 9, 6),
	"shortcut_button": Vector4i(8, 8, 8, 8),
	"button_green": Vector4i(18, 9, 18, 12),
	"button_wood": Vector4i(15, 12, 15, 12),
	"label_plate": Vector4i(7, 7, 7, 7),
	"level_pill": Vector4i(5, 5, 5, 5),
	"tab": Vector4i(7, 7, 7, 7),
	"tab_active": Vector4i(9, 8, 9, 8),
	"tab_bar": Vector4i(10, 6, 10, 6),
}

static var _cache: Dictionary[String, Texture2D] = {}


## A peça aumentada `times` vezes; guardada para as próximas.
static func texture(slug: String, times: int = SCALE) -> Texture2D:
	var key := "%s@%d" % [slug, times]
	if _cache.has(key):
		return _cache[key]
	var image := (load(DIR % slug) as Texture2D).get_image()
	image.decompress()
	image.resize(image.get_width() * times, image.get_height() * times, Image.INTERPOLATE_NEAREST)
	var made := ImageTexture.create_from_image(image)
	_cache[key] = made
	return made


## O painel da peça, com o 9-slice; `padding` é a folga do conteúdo, em pixels da arte,
## além da margem (negativa entra na margem).
static func box(slug: String, padding: Vector4i = Vector4i.ZERO) -> StyleBoxTexture:
	var margins: Vector4i = MARGINS[slug]
	var style := StyleBoxTexture.new()
	style.texture = texture(slug)
	style.texture_margin_left = margins.x * SCALE
	style.texture_margin_top = margins.y * SCALE
	style.texture_margin_right = margins.z * SCALE
	style.texture_margin_bottom = margins.w * SCALE
	style.content_margin_left = (margins.x + padding.x) * SCALE
	style.content_margin_top = (margins.y + padding.y) * SCALE
	style.content_margin_right = (margins.z + padding.z) * SCALE
	style.content_margin_bottom = (margins.w + padding.w) * SCALE
	return style


## Um botão com a peça: apertado, escurece e o conteúdo desce; desligado, fica apagado.
static func button(target: Button, slug: String, padding: Vector4i = Vector4i.ZERO) -> void:
	var normal := box(slug, padding)
	var pressed := normal.duplicate() as StyleBoxTexture
	pressed.modulate_color = UiPalette.HUD_PRESSED
	pressed.content_margin_top += PRESS_DROP * SCALE
	pressed.content_margin_bottom -= PRESS_DROP * SCALE
	var disabled := normal.duplicate() as StyleBoxTexture
	disabled.modulate_color = UiPalette.HUD_DISABLED
	target.add_theme_stylebox_override(&"normal", normal)
	target.add_theme_stylebox_override(&"hover", normal)
	target.add_theme_stylebox_override(&"pressed", pressed)
	target.add_theme_stylebox_override(&"hover_pressed", pressed)
	target.add_theme_stylebox_override(&"disabled", disabled)
	target.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	target.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## A largura de um ícone da HUD aumentado `times` vezes.
static func icon_width(slug: String, times: int) -> int:
	return (load(DIR % slug) as Texture2D).get_width() * times
