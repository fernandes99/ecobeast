class_name HubQuestCard
extends TapPanel
## O cartão da missão na Home (.specs/hub-start/31-home-showcase.md, RF-08): o pergaminho,
## "Missão", o título e a barra do progresso da primeira missão aceita, sem borda. Pronta,
## a barra enche e o número vira "Pronta!". Tocar abre a tela de Missões.

const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const SCROLL := preload("res://assets/ui/hud_icons/scroll_pixel.png")

const SIZE := Vector2(300.0, 92.0)
const RADIUS := 20
const FILL_ALPHA := 0.6
const ICON := 44.0
const ICON_CENTER := Vector2(36.0, 46.0)
const TEXT_X := 68.0
const LABEL := "Missão"
const LABEL_FONT := 17
const LABEL_BASELINE := 30.0
const TITLE_FONT := 23
const TITLE_BASELINE := 56.0
const TITLE_RIGHT := 16.0
const BAR_Y := 66.0
const BAR_GAP := 10.0
const BAR_HEIGHT := 8.0
const BAR_TRACK_ALPHA := 0.15
const COUNT_FONT := 17
const COUNT_RIGHT := 282.0
const COUNT_BASELINE := 71.0
const READY := "Pronta!"
const BUMP_SCALE := 1.04
const BUMP_SECONDS := 0.25

var _label := Label.new()
var _title := Label.new()
var _count := Label.new()
var _bar := ProgressBar.new()
var _icon := TextureRect.new()
var _style := StyleBoxFlat.new()


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	_style.set_corner_radius_all(RADIUS)
	_style.anti_aliasing = true
	add_theme_stylebox_override(&"panel", _style)
	var inside := Control.new()
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(inside)
	_icon.texture = SCROLL
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon.mouse_filter = MOUSE_FILTER_IGNORE
	_icon.size = Vector2(ICON, ICON)
	_icon.position = ICON_CENTER - _icon.size / 2.0
	inside.add_child(_icon)
	_text(_label, LABEL_FONT, UiPalette.HUD_DIM)
	_label.text = LABEL
	inside.add_child(_label)
	_at_baseline(_label, TEXT_X, LABEL_BASELINE)
	_text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	inside.add_child(_title)
	_at_baseline(_title, TEXT_X, TITLE_BASELINE)
	_title.size.x = SIZE.x - TEXT_X - TITLE_RIGHT
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override(&"background", _bar_style(Color(Color.WHITE, BAR_TRACK_ALPHA)))
	_bar.add_theme_stylebox_override(&"fill", _bar_style(UiPalette.HP_HIGH))
	_bar.position = Vector2(TEXT_X, BAR_Y)
	inside.add_child(_bar)
	_text(_count, COUNT_FONT, UiPalette.HUD_ICE)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inside.add_child(_count)


func set_quest(quest: ActiveQuest) -> void:
	_title.text = quest.title
	_bar.value = 1.0 if quest.done else clampf(float(quest.progress) / maxi(quest.target, 1), 0.0, 1.0)
	_count.text = READY if quest.done else "%d/%d" % [quest.progress, quest.target]
	_count.reset_size()
	_at_baseline(_count, COUNT_RIGHT - _count.size.x, COUNT_BASELINE)
	_bar.size = Vector2(_count.position.x - BAR_GAP - TEXT_X, BAR_HEIGHT)


## Um pulo curto, quando a missão avança (explore-ui/02 RF-07).
func bump() -> void:
	pivot_offset = size / 2.0
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "scale", Vector2.ONE * BUMP_SCALE, BUMP_SECONDS / 2.0).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, BUMP_SECONDS / 2.0).set_ease(Tween.EASE_IN)


static func _at_baseline(label: Label, x: float, baseline: float) -> void:
	label.reset_size()
	var font := label.get_theme_font(&"font")
	var font_size := label.get_theme_font_size(&"font_size")
	var ascent := (label.size.y - font.get_height(font_size)) / 2.0 + font.get_ascent(font_size)
	label.position = Vector2(x, baseline - ascent).round()


static func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(BAR_HEIGHT / 2.0))
	style.anti_aliasing = true
	return style


static func _text(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_override(&"font", EXTRA_BOLD)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = MOUSE_FILTER_IGNORE
