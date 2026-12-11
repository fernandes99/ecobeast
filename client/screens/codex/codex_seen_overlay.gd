class_name CodexSeenOverlay
extends Control
## O aviso de Ecobeast novo na luta (codex/04): o cartão da prévia B, com a sombra que se revela.

signal closed

const PortraitScene := preload("res://ui/components/creature_portrait.tscn")
const CODEX_ICON := preload("res://ui/icons/codex.svg")

const TITLE_TEXT := "Um novo Ecobeast apareceu!"
const UNKNOWN_TEXT := "???"
const NAME_TEXT := "#%03d %s"
const COUNT_TEXT := "Bestiário: %d de %d vistos"
const HINT_TEXT := "Toque para continuar"
const CARD_WIDTH := 560.0
const PORTRAIT_SIZE := 250
const STAGE_HEIGHT := 280.0
const GLOW_SIZE := 300.0
const GLOW_ALPHA := 0.5
const BAR_WIDTH := 420.0
const BAR_HEIGHT := 14.0
const DIM_ALPHA := 0.72
const OPEN_SECONDS := 0.2
const OPEN_SCALE := 0.9
const SHADOW_SECONDS := 0.6
const REVEAL_SECONDS := 0.5
const BAR_SECONDS := 0.4

var _dim := ColorRect.new()
var _card := PanelContainer.new()
var _shadow: CreaturePortrait = null
var _art: CreaturePortrait = null
var _glow := TextureRect.new()
var _name_label := Label.new()
var _count_label := Label.new()
var _bar := ProgressBar.new()
var _hint := Label.new()
var _reveal: Tween = null
var _revealed := false
var _species_id := 0
var _seen := 0
var _total := 0


func _ready() -> void:
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.color = Color(UiPalette.OVERLAY, DIM_ALPHA)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_theme_stylebox_override(&"panel", _card_box())
	_card.resized.connect(func() -> void: _card.pivot_offset = _card.size / 2.0)
	center.add_child(_card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	_card.add_child(column)
	column.add_child(_text(TITLE_TEXT, 34, UiPalette.HUD_GOLD))
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0.0, STAGE_HEIGHT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(stage)
	_glow.texture = _glow_gradient(UiPalette.HUD_GOLD)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_in(stage, _glow, GLOW_SIZE)
	_shadow = _portrait(stage, true)
	_art = _portrait(stage, false)
	_name_label = _text("", 44, BattleTheme.TEXT)
	column.add_child(_name_label)
	var count := VBoxContainer.new()
	count.add_theme_constant_override(&"separation", 6)
	count.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(count)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 10)
	count.add_child(row)
	var icon := TextureRect.new()
	icon.texture = CODEX_ICON
	icon.custom_minimum_size = Vector2(30.0, 30.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = UiPalette.HUD_GOLD
	row.add_child(icon)
	_count_label = _text("", 24, BattleTheme.TEXT)
	row.add_child(_count_label)
	_bar.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override(&"background", _bar_box(BattleTheme.PILL_FILL, BattleTheme.PILL_BORDER, 2))
	_bar.add_theme_stylebox_override(&"fill", _bar_box(UiPalette.HUD_GOLD, UiPalette.HUD_GOLD, 0))
	count.add_child(_bar)
	_hint = _text(HINT_TEXT, 22, Color(BattleTheme.TEXT, 0.7))
	column.add_child(_hint)


## No celular, o toque chega também como clique emulado: só o toque conta, para não valer duas vezes.
func _gui_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	var click := event as InputEventMouseButton
	if touch != null and touch.pressed:
		accept_event()
		_tap()
	elif click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if click.device != InputEvent.DEVICE_ID_EMULATION:
			_tap()


func play(species_id: int, seen: int, total: int) -> void:
	_species_id = species_id
	_seen = maxi(seen, 1)
	_total = maxi(total, _seen)
	for portrait: CreaturePortrait in [_shadow, _art]:
		portrait.set_species(species_id)
	_art.modulate.a = 0.0
	_glow.modulate.a = 0.0
	_name_label.text = UNKNOWN_TEXT
	_bar.max_value = _total
	_set_count(_seen - 1)
	_hint.modulate.a = 0.0
	_revealed = false
	_card.scale = Vector2.ONE * OPEN_SCALE
	modulate.a = 0.0
	show()
	_reveal = create_tween()
	_reveal.tween_property(self, ^"modulate:a", 1.0, OPEN_SECONDS)
	_reveal.parallel().tween_property(_card, ^"scale", Vector2.ONE, OPEN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_reveal.tween_interval(SHADOW_SECONDS)
	_reveal.tween_callback(func() -> void: _name_label.text = _species_name())
	_reveal.tween_property(_art, ^"modulate:a", 1.0, REVEAL_SECONDS)
	_reveal.parallel().tween_property(_glow, ^"modulate:a", 1.0, REVEAL_SECONDS)
	_reveal.tween_method(_set_count_smooth, float(_seen - 1), float(_seen), BAR_SECONDS)
	_reveal.tween_property(_hint, ^"modulate:a", 1.0, OPEN_SECONDS)
	_reveal.tween_callback(func() -> void: _revealed = true)
	await closed


## O primeiro toque termina a revelação; o seguinte fecha.
func _tap() -> void:
	if not _revealed:
		_finish_reveal()
	else:
		close()


func close() -> void:
	if not visible:
		return
	if _reveal != null:
		_reveal.kill()
	_revealed = true
	hide()
	closed.emit()


func _finish_reveal() -> void:
	if _reveal != null:
		_reveal.kill()
	modulate.a = 1.0
	_card.scale = Vector2.ONE
	_art.modulate.a = 1.0
	_glow.modulate.a = 1.0
	_hint.modulate.a = 1.0
	_name_label.text = _species_name()
	_set_count(_seen)
	_revealed = true


func _species_name() -> String:
	var species := GameData.get_species(_species_id)
	return NAME_TEXT % [_species_id, species.name if species != null else UNKNOWN_TEXT]


func _set_count(seen: int) -> void:
	_bar.value = seen
	_count_label.text = COUNT_TEXT % [seen, _total]


func _set_count_smooth(value: float) -> void:
	_bar.value = value
	_count_label.text = COUNT_TEXT % [roundi(value), _total]


func _portrait(stage: Control, silhouette: bool) -> CreaturePortrait:
	var portrait: CreaturePortrait = PortraitScene.instantiate()
	portrait.portrait_size = PORTRAIT_SIZE
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.set_silhouette(silhouette)
	_center_in(stage, portrait, PORTRAIT_SIZE)
	return portrait


func _center_in(stage: Control, node: Control, side: float) -> void:
	node.set_anchors_preset(Control.PRESET_CENTER)
	node.offset_left = -side / 2.0
	node.offset_top = -side / 2.0
	node.offset_right = side / 2.0
	node.offset_bottom = side / 2.0
	stage.add_child(node)


func _text(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	ShopStyle.text(label, font_size, color)
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_outline_color", BattleTheme.TEXT_OUTLINE)
	label.add_theme_constant_override(&"outline_size", 8)
	return label


func _card_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = BattleTheme.PANEL_FILL
	box.border_color = BattleTheme.PANEL_BORDER
	box.set_border_width_all(BattleTheme.DIALOG_BORDER_WIDTH)
	box.set_corner_radius_all(BattleTheme.DIALOG_RADIUS)
	box.shadow_color = BattleTheme.PANEL_SHADOW
	box.shadow_size = 10
	box.shadow_offset = Vector2(0.0, 6.0)
	box.content_margin_left = 30.0
	box.content_margin_right = 30.0
	box.content_margin_top = 40.0
	box.content_margin_bottom = 30.0
	return box


func _bar_box(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(int(BAR_HEIGHT / 2.0))
	return box


func _glow_gradient(color: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(color, GLOW_ALPHA))
	gradient.set_color(1, Color(color, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture
