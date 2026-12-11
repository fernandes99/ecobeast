class_name EnergyPanel
extends Control
## O painel da energia (.specs/energy/02-energy-hud.md e 03-energy-refill.md), por cima da
## tela, no azul da Loja: o raio, o saldo, o relógio do próximo ponto e o Recarregar com
## Pérolas. Abre pelo toque na pílula da Home e, com o título "Sem energia", quando o
## Explorar ou uma luta ficam sem energia. Quem abre o põe na árvore e chama `open`.

const ENERGY := preload("res://assets/ui/hud_icons/energy.png")
const PEARL := preload("res://assets/ui/hud_icons/pearl.png")

const DIM_ALPHA := 0.72
const MAX_WIDTH := 600.0
const SIDE := 32.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 34.0
const GAP := 10
const ICON := 112.0
const TITLE_FONT := 40
const VALUE_FONT := 56
const TEXT_FONT := 24
const MESSAGE_FONT := 22
const BUTTON_HEIGHT := 76.0
const BUTTON_RADIUS := 24.0
const BUTTON_FONT := 28
const REFILL_FONT := 26
const PEARL_SIZE := 34.0
const CLOSE_WIDTH := 180.0
const DISABLED_ALPHA := 0.45

const TITLE := "Energia"
const EMPTY_TITLE := "Sem energia"
const HINT := "Cada luta contra um Ecobeast ou um Domador gasta %d. A recarga dá +%d."
const NEXT_TEXT := "+1 de energia em %s"
const FULL_TEXT := "Energia cheia"
const SHORT_TEXT := "Faltam %d Pérolas"
const CAP_TEXT := "A energia já está no máximo."
const DONE_TEXT := "+%d de energia!"

var _card := PanelContainer.new()
var _title := Label.new()
var _value := Label.new()
var _next := Label.new()
var _hint := Label.new()
var _message := Label.new()
var _close := Button.new()
var _refill := Button.new()
var _price := Label.new()
var _clock := Timer.new()
var _empty := false
var _busy := false


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	center.add_child(_card)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var style := ShopStyle.card_box(UiPalette.HUD_GOLD, body, RADIUS, STEP)
	_card.add_theme_stylebox_override(&"panel", style.with_margins(PADDING, PADDING))
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	_card.add_child(column)
	var icon := _picture(ENERGY, ICON)
	icon.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(icon)
	for label: Label in [_title, _value, _next, _hint, _message]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
	ShopStyle.text(_title, TITLE_FONT, Color.WHITE)
	ShopStyle.text(_value, VALUE_FONT, UiPalette.HUD_GOLD)
	ShopStyle.text(_next, TEXT_FONT, UiPalette.HUD_ICE)
	ShopStyle.text(_hint, TEXT_FONT, UiPalette.HUD_DIM, true)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_UP)
	_message.hide()
	column.add_child(_build_buttons())
	_clock.wait_time = 1.0
	_clock.timeout.connect(_tick)
	add_child(_clock)
	resized.connect(_fit_width)
	hide()


## `empty` abre com o título "Sem energia", para quem tentou lutar ou explorar.
func open(empty := false) -> void:
	_empty = empty
	_message.hide()
	_busy = false
	if not Session.player_changed.is_connected(_show):
		Session.player_changed.connect(_show)
	_show()
	_fit_width()
	show()
	_clock.start()


func close() -> void:
	_clock.stop()
	if Session.player_changed.is_connected(_show):
		Session.player_changed.disconnect(_show)
	hide()


## O voltar do aparelho fecha o painel antes da tela.
func handle_back() -> bool:
	if not visible:
		return false
	if not _busy:
		close()
	return true


func _show() -> void:
	var player := Session.player
	if player == null:
		return
	var rules := GameData.energy_rules()
	var max_energy := int(rules.get("max_energy", 10))
	_title.text = EMPTY_TITLE if _empty and not Session.has_battle_energy() else TITLE
	_value.text = "%d/%d" % [player.energy, max_energy] if player.energy <= max_energy else str(player.energy)
	var refill_energy := int(rules.get("refill_energy", 10))
	_hint.text = HINT % [Session.battle_energy_cost(), refill_energy]
	_show_next()
	var price := int(rules.get("refill_pearl_price", 20))
	_price.text = NumberFormat.thousands(price)
	var over_cap := player.energy + refill_energy > int(rules.get("energy_cap", 99))
	var short := price - player.pearls
	var can_refill := not over_cap and short <= 0 and not _busy
	_refill.disabled = not can_refill
	_refill.modulate.a = 1.0 if can_refill else DISABLED_ALPHA
	_close.disabled = _busy
	if not _busy and (not _message.visible or _message.get_meta(&"auto", false)):
		if over_cap:
			_say(CAP_TEXT, true, true)
		elif short > 0:
			_say(SHORT_TEXT % short, true, true)
		else:
			_message.hide()


func _show_next() -> void:
	var left := Session.player.energy_seconds_left() if Session.player != null else -1
	_next.text = FULL_TEXT if left < 0 else NEXT_TEXT % _clock_text(left)


func _tick() -> void:
	_show_next()
	Session.refresh_energy_if_due()


static func _clock_text(seconds: int) -> String:
	@warning_ignore("integer_division")
	return "%02d:%02d" % [seconds / 60, seconds % 60]


func _on_refill() -> void:
	if _busy:
		return
	_busy = true
	_show()
	var before := Session.player.energy
	var result := await Session.refill_energy()
	_busy = false
	if result.ok:
		_empty = false
		_say(DONE_TEXT % (Session.player.energy - before), false, false)
	else:
		_say(result.error, true, false)
	_show()


func _say(text: String, failed: bool, auto: bool) -> void:
	_message.text = text
	_message.set_meta(&"auto", auto)
	_message.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN if failed else UiPalette.HUD_UP)
	_message.show()


func _fit_width() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)


func _build_buttons() -> HBoxContainer:
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	_close.text = "Fechar"
	_close.custom_minimum_size = Vector2(CLOSE_WIDTH, BUTTON_HEIGHT)
	ShopStyle.bar_button(_close, BUTTON_RADIUS)
	_close.add_theme_font_override(&"font", ShopStyle.BLACK)
	_close.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		_close.add_theme_color_override(state, UiPalette.HUD_ICE)
	_close.pressed.connect(close)
	buttons.add_child(_close)
	_refill.custom_minimum_size.y = BUTTON_HEIGHT
	_refill.size_flags_horizontal = SIZE_EXPAND_FILL
	ShopStyle.gold_button(_refill, BUTTON_RADIUS)
	var row := ShopStyle.row(8)
	var label := Label.new()
	ShopStyle.text(label, REFILL_FONT, UiPalette.HUD_BROWN)
	label.text = "Recarregar"
	row.add_child(label)
	row.add_child(_picture(PEARL, PEARL_SIZE))
	ShopStyle.text(_price, REFILL_FONT, UiPalette.HUD_BROWN)
	row.add_child(_price)
	_refill.add_child(row)
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_refill.pressed.connect(_on_refill)
	buttons.add_child(_refill)
	return buttons


static func _picture(texture: Texture2D, side: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.custom_minimum_size = Vector2(side, side)
	picture.size_flags_vertical = SIZE_SHRINK_CENTER
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	return picture


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and not _busy:
		close()
