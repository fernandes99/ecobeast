class_name RankedHistoryPanel
extends Control

## O histórico competitivo (competitive/03 e 05): o resumo, as abas Todas, Ataques e Defesas,
## e cada luta com a faixa da vitória ou da derrota, da mais nova para a mais velha.

signal closed

const FACE := 48
const FACE_OVERLAP := -14
const STRIPE := 10
const ICON_BOX := 56
const TABS: Array[String] = ["Todas", "Ataques", "Defesas"]
const EMPTY_TEXTS: Array[String] = ["Nenhuma batalha ainda.", "Nenhum ataque ainda.", "Nenhuma defesa ainda."]

var _records: Array[RankedMatchRecord] = []
var _tab := 0
var _tab_buttons: Array[Button] = []
var _summary := HBoxContainer.new()
var _summary_note := RankedUi.outlined("", 20, UiPalette.TEXT_SECONDARY)
var _list := VBoxContainer.new()


func open() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	RankedUi.backdrop(self)
	var safe := SafeArea.new()
	safe.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(safe)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	safe.add_child(column)
	column.add_child(RankedUi.header("Histórico", _close))
	_summary.add_theme_constant_override(&"separation", 12)
	column.add_child(_summary)
	column.add_child(_summary_note)
	column.add_child(_tabs())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", 12)
	scroll.add_child(_list)
	_message("Carregando...")
	var result: Result = await Session.load_ranked_history()
	if not is_inside_tree():
		return
	if not result.ok:
		_message(result.error)
		return
	_records = result.data
	_fill_summary()
	_show_tab(_tab)


## O que o servidor mandou, somado (RF-15).
func _fill_summary() -> void:
	var wins := 0
	var glory := 0
	for record: RankedMatchRecord in _records:
		wins += 1 if record.won else 0
		glory += record.glory_delta
	_summary.add_child(_summary_box(str(wins), "VITÓRIAS", UiPalette.TEXT))
	_summary.add_child(_summary_box(str(_records.size() - wins), "DERROTAS", UiPalette.TEXT))
	_summary.add_child(_summary_box(delta_text(glory), "GLÓRIA", delta_color(glory)))
	_summary_note.text = "Nas últimas %d luta%s." % [_records.size(), "" if _records.size() == 1 else "s"]


func _summary_box(value: String, caption: String, color: Color) -> PanelContainer:
	var box := PanelContainer.new()
	box.size_flags_horizontal = SIZE_EXPAND_FILL
	box.add_theme_stylebox_override(&"panel", RankedUi.flat(UiPalette.RANKED_ROW, 18, 12))
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", -4)
	box.add_child(column)
	column.add_child(RankedUi.outlined(value, 38, color))
	column.add_child(RankedUi.outlined(caption, 18, UiPalette.TEXT_SECONDARY))
	return box


func _tabs() -> PanelContainer:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override(&"panel", RankedUi.flat(UiPalette.RANKED_ICON_BOX, 18, 6))
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	bar.add_child(row)
	for index: int in TABS.size():
		var button := Button.new()
		button.text = TABS[index]
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 60
		button.add_theme_font_size_override(&"font_size", 24)
		button.pressed.connect(_show_tab.bind(index))
		row.add_child(button)
		_tab_buttons.append(button)
	return bar


## As abas filtram no jogo, sem chamar o servidor (RF-16).
func _show_tab(index: int) -> void:
	_tab = index
	for i: int in _tab_buttons.size():
		var on := i == index
		var style := RankedUi.flat(UiPalette.RANKED_DEFENDER if on else Color.TRANSPARENT, 14, 0)
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
			_tab_buttons[i].add_theme_stylebox_override(state, style)
		var color := UiPalette.TEXT if on else UiPalette.TEXT_SECONDARY
		_tab_buttons[i].add_theme_color_override(&"font_color", color)
		_tab_buttons[i].add_theme_color_override(&"font_hover_color", color)
	_clear()
	var now := int(Time.get_unix_time_from_system())
	var shown := 0
	for record: RankedMatchRecord in _records:
		if index == 1 and not record.is_attack or index == 2 and record.is_attack:
			continue
		_list.add_child(_row(record, now))
		shown += 1
	if shown == 0:
		_message(EMPTY_TEXTS[index])


func _clear() -> void:
	for child: Node in _list.get_children():
		child.queue_free()


func _message(text: String) -> void:
	_clear()
	_list.add_child(RankedUi.outlined(text, 26, UiPalette.TEXT_SECONDARY))


## A faixa, o ícone, o nome com o lado e a hora, os rostos e o delta (RF-17).
func _row(record: RankedMatchRecord, now: int) -> Control:
	var panel := PanelContainer.new()
	var style := RankedUi.flat(UiPalette.RANKED_ROW, 18, 0)
	style.content_margin_right = 16
	panel.add_theme_stylebox_override(&"panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	panel.add_child(row)
	var stripe := Panel.new()
	var stripe_style := RankedUi.flat(UiPalette.HP_HIGH if record.won else UiPalette.DANGER, 0, 0)
	stripe_style.corner_radius_top_left = 18
	stripe_style.corner_radius_bottom_left = 18
	stripe.add_theme_stylebox_override(&"panel", stripe_style)
	stripe.custom_minimum_size = Vector2(STRIPE, 0)
	row.add_child(stripe)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override(&"panel", RankedUi.flat(UiPalette.RANKED_ICON_BOX, 14, 10))
	box.size_flags_vertical = SIZE_SHRINK_CENTER
	box.add_child(RankedUi.icon("challenge" if record.is_attack else "shield", ICON_BOX - 20))
	row.add_child(box)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override(&"separation", -2)
	row.add_child(info)
	var head := RankedUi.outlined(record.opponent_name, 28)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.custom_minimum_size.x = 120
	info.add_child(head)
	var parts: Array[String] = ["Ataque" if record.is_attack else "Defesa"]
	if record.is_shadow:
		parts.append("Domador sombra")
	parts.append(ago_text(now - record.finished_at))
	var detail := RankedUi.outlined(" · ".join(parts), 18, UiPalette.TEXT_SECONDARY)
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(detail)
	var faces := HBoxContainer.new()
	faces.add_theme_constant_override(&"separation", FACE_OVERLAP)
	faces.size_flags_vertical = SIZE_SHRINK_CENTER
	for entry: Dictionary in record.opponent_team:
		faces.add_child(RankedUi.face(int(entry["species_id"]), FACE))
	row.add_child(faces)
	var delta := RankedUi.outlined(delta_text(record.glory_delta), 30, delta_color(record.glory_delta))
	delta.custom_minimum_size = Vector2(80, 88)
	delta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	delta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(delta)
	return panel


static func delta_text(delta: int) -> String:
	if delta > 0:
		return "+%d" % delta
	if delta < 0:
		return "−%d" % -delta
	return "0"


static func delta_color(delta: int) -> Color:
	if delta > 0:
		return UiPalette.HP_HIGH
	if delta < 0:
		return UiPalette.DANGER
	return UiPalette.TEXT_SECONDARY


## "agora", "há 5 min", "há 2 h", "há 3 dias".
static func ago_text(seconds: int) -> String:
	if seconds < 60:
		return "agora"
	if seconds < 3600:
		return "há %d min" % floori(seconds / 60.0)
	if seconds < 86400:
		return "há %d h" % floori(seconds / 3600.0)
	var days := floori(seconds / 86400.0)
	return "há %d dia%s" % [days, "" if days == 1 else "s"]


func _close() -> void:
	closed.emit()
	queue_free()
