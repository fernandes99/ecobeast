class_name RankedResult
extends Control
## O fim da luta competitiva (competitive/06), por cima do tabuleiro: a faixa VITÓRIA ou DERROTA,
## quem venceu, o seu time, a Glória contando até o número novo com o "+28" e os botões Voltar e
## Buscar outra. Buscar outra volta à tela de Batalha, que busca sozinha.

signal back_pressed
signal again_pressed

const DIM_ALPHA := 0.88
const RIBBON := Vector2(560.0, 116.0)
const RIBBON_FONT := 64
const SLOT_ART := 150
const COUNT_SECONDS := 1.2
const COUNT_DELAY := 0.5
const POP := 0.25
const BUTTON_HEIGHT := 84.0
const VICTORY_TEXT := "VITÓRIA"
const DEFEAT_TEXT := "DERROTA"

## Pedido do Buscar outra: a tela de Batalha lê e apaga quando volta a aparecer.
static var search_again := false

var _won := false
var _ribbon := Control.new()
var _glory := Label.new()
var _delta := PanelContainer.new()
var _delta_label := Label.new()
var _from := 0
var _to := 0
var _buttons: Array[Button] = []
var _error := Label.new()


func open(won: bool, headline: String, delta: int, glory: int, team: Array[Dictionary], extra: Array[String], animate := true) -> void:
	_won = won
	_from = glory - delta
	_to = glory
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var glow := TextureRect.new()
	glow.texture = TeamShowcase._radial(UiPalette.HUD_GOLD if won else UiPalette.HUD_DOWN)
	TeamShowcase._stretch(glow)
	glow.anchor_bottom = 0.6
	add_child(glow)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 22)
	column.custom_minimum_size.x = 656
	center.add_child(column)

	_ribbon.custom_minimum_size = RIBBON
	_ribbon.size_flags_horizontal = SIZE_SHRINK_CENTER
	_ribbon.pivot_offset = RIBBON / 2.0
	_ribbon.draw.connect(func() -> void: draw_ribbon(_ribbon, _won))
	var word := RankedStyle.label(VICTORY_TEXT if won else DEFEAT_TEXT, RIBBON_FONT, UiPalette.HUD_BROWN if won else Color.WHITE)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	word.offset_bottom = -10
	_ribbon.add_child(word)
	column.add_child(_ribbon)
	var head := RankedStyle.label(headline, 28, UiPalette.HUD_ICE)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(head)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 4)
	for entry: Dictionary in team:
		row.add_child(RankedSlot.make(int(entry["species_id"]), int(entry["level"]), 0, false, SLOT_ART))
	column.add_child(row)

	column.add_child(_glory_card(delta))
	for line: String in extra:
		var label := RankedStyle.label(line, 21, UiPalette.HUD_DIM, true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)

	var gap := Control.new()
	gap.custom_minimum_size.y = 6
	column.add_child(gap)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	column.add_child(buttons)
	var back := RankedStyle.blue_button("Voltar", BUTTON_HEIGHT, 30)
	back.size_flags_horizontal = SIZE_EXPAND_FILL
	back.pressed.connect(back_pressed.emit)
	buttons.add_child(back)
	var again := RankedStyle.gold_button("Buscar outra", BUTTON_HEIGHT, 30)
	again.size_flags_horizontal = SIZE_EXPAND_FILL
	again.size_flags_stretch_ratio = 1.4
	again.pressed.connect(func() -> void:
		search_again = true
		again_pressed.emit())
	buttons.add_child(again)
	_buttons = [back, again]
	ShopStyle.text(_error, 21, UiPalette.HUD_DOWN, true)
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.hide()
	column.add_child(_error)

	if animate:
		_glory.text = NumberFormat.thousands(_from)
		_delta.modulate.a = 0.0
		_play.call_deferred()
	else:
		_glory.text = NumberFormat.thousands(_to)


func set_busy(busy: bool) -> void:
	for button: Button in _buttons:
		button.disabled = busy


func set_error(text: String) -> void:
	_error.text = text
	_error.visible = not text.is_empty()


func _glory_card(delta: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = SIZE_SHRINK_CENTER
	panel.custom_minimum_size.x = 460
	var body: Array[Color] = [UiPalette.RANKED_GLORY_TO, UiPalette.RANKED_GLORY_FROM]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.RANKED_GLORY_BORDER, body, RankedStyle.CARD_RADIUS, RankedStyle.CARD_STEP).with_margins(24, 18))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 18)
	panel.add_child(row)
	var shield := PixelArtRect.new()
	shield.side = 96.0
	shield.texture = RankedStyle.BADGE
	row.add_child(shield)
	var middle := VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override(&"separation", -8)
	row.add_child(middle)
	ShopStyle.text(_glory, 64, UiPalette.RANKED_GLORY_TEXT)
	_glory.custom_minimum_size.x = 190
	middle.add_child(_glory)
	middle.add_child(RankedStyle.label("GLÓRIA", 19, UiPalette.RANKED_GLORY_LABEL))
	_delta.size_flags_vertical = SIZE_SHRINK_CENTER
	_delta.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_COIN_FILL, RankedStyle.delta_color(delta), 50.0, 16))
	ShopStyle.text(_delta_label, 32, RankedStyle.delta_color(delta))
	_delta_label.text = RankedStyle.delta_text(delta)
	_delta.add_child(_delta_label)
	row.add_child(_delta)
	return panel


## A faixa dourada da vitória ou vermelha da derrota, desenhada no `canvas` (também a da VictoryResult).
static func draw_ribbon(canvas: Control, won: bool) -> void:
	var box := canvas.size
	var fill: Color = UiPalette.HUD_COIN[1] if won else UiPalette.HUD_DOWN.darkened(0.25)
	var edge := UiPalette.HUD_COIN_EDGE if won else UiPalette.HUD_DOWN.darkened(0.6)
	var tail := 46.0
	var body := Rect2(tail * 0.6, 0.0, box.x - tail * 1.2, box.y - 18.0)
	for side: float in [-1.0, 1.0]:
		var x := 0.0 if side < 0.0 else box.x
		var inner := body.position.x + 20.0 if side < 0.0 else body.end.x - 20.0
		var points := PackedVector2Array([
			Vector2(inner, 22.0), Vector2(x, 22.0), Vector2(x + side * -18.0, (box.y + 4.0) / 2.0 + 11.0),
			Vector2(x, box.y), Vector2(inner, box.y)])
		canvas.draw_colored_polygon(points, edge)
	var outline := StyleBoxFlat.new()
	outline.bg_color = edge
	outline.set_corner_radius_all(18)
	outline.anti_aliasing = true
	canvas.draw_style_box(outline, body.grow(4.0))
	var front := StyleBoxFlat.new()
	front.bg_color = fill
	front.set_corner_radius_all(16)
	front.anti_aliasing = true
	canvas.draw_style_box(front, body)
	var shine := StyleBoxFlat.new()
	shine.bg_color = Color(Color.WHITE, 0.22)
	shine.set_corner_radius_all(12)
	shine.anti_aliasing = true
	canvas.draw_style_box(shine, Rect2(body.position + Vector2(10, 8), Vector2(body.size.x - 20, body.size.y * 0.36)))


## A faixa pula, a Glória conta do número velho até o novo e o "+28" aparece.
func _play() -> void:
	_ribbon.scale = Vector2(0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(_ribbon, ^"scale", Vector2.ONE, POP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(COUNT_DELAY)
	tween.tween_method(func(value: float) -> void: _glory.text = NumberFormat.thousands(roundi(value)), float(_from), float(_to), COUNT_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_delta, ^"modulate:a", 1.0, POP)
