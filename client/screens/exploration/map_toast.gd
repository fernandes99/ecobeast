class_name MapToast
extends TapPanel

## O aviso de Explorar (explore-hud/02, explore-ui/02): o cartão escuro da Home no meio de
## baixo, que aparece crescendo e some sozinho ou ao ser tocado. O fixo (o "Chegando..." e
## o erro da entrada) fica até ser trocado.

const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")

const SECONDS := 3.0
const DANGER_SECONDS := 5.0
const FADE_SECONDS := 0.2
const IN_SECONDS := 0.15
const IN_SCALE := 0.96
const CARD_ALPHA := 0.72
const FONT_SIZE := 22
const OUTLINE := 0
const MAX_WIDTH_RATIO := 0.8

var _label := Label.new()
var _timer := Timer.new()
var _fade: Tween = null


func _init() -> void:
	visible = false
	size_flags_horizontal = SIZE_SHRINK_CENTER
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var style := ExplorePlates.card_style(CARD_ALPHA)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	add_theme_stylebox_override(&"panel", style)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_override(&"font", EXTRA_BOLD)
	_label.add_theme_font_size_override(&"font_size", FONT_SIZE)
	_label.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_label)
	_timer.one_shot = true
	_timer.timeout.connect(_fade_out)
	add_child(_timer)
	pressed.connect(hide_now)


## `variation` é o estilo do texto do tema (`SecondaryLabel` ou `DangerLabel`).
func show_text(text: String, variation: StringName, sticky := false) -> void:
	if _fade != null:
		_fade.kill()
	_label.text = text
	_label.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN if variation == &"DangerLabel" else UiPalette.HUD_ICE)
	var font := _label.get_theme_font(&"font")
	var wanted := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x + OUTLINE
	var room := get_parent_area_size().x * MAX_WIDTH_RATIO - get_theme_stylebox(&"panel").get_minimum_size().x
	_label.custom_minimum_size.x = minf(ceilf(wanted), maxf(room, 0.0))
	if not visible:
		modulate.a = 0.0
		scale = Vector2.ONE * IN_SCALE
		show()
		resized.connect(func() -> void: pivot_offset = size / 2.0, CONNECT_ONE_SHOT)
		pivot_offset = size / 2.0
		_fade = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_fade.tween_property(self, "modulate:a", 1.0, IN_SECONDS)
		_fade.tween_property(self, "scale", Vector2.ONE, IN_SECONDS)
	else:
		modulate.a = 1.0
		scale = Vector2.ONE
	_timer.stop()
	if not sticky:
		_timer.start(DANGER_SECONDS if variation == &"DangerLabel" else SECONDS)


func hide_now() -> void:
	_timer.stop()
	if _fade != null:
		_fade.kill()
	scale = Vector2.ONE
	hide()


func _fade_out() -> void:
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	_fade.tween_callback(hide)

