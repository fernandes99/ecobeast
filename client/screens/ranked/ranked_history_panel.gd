class_name RankedHistoryPanel
extends Control

## O histórico competitivo (competitive/03, RF-08 e RF-09): ataques e defesas, da luta mais
## nova para a mais velha.

signal closed

const FACE := 44


func open() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var card := RankedUi.overlay(self)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	column.custom_minimum_size = Vector2(600, 0)
	card.add_child(column)
	column.add_child(RankedUi.outlined("Histórico", 36))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 760)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override(&"separation", 10)
	scroll.add_child(list)
	var message := RankedUi.outlined("Carregando...", 24, UiPalette.TEXT_SECONDARY)
	list.add_child(message)
	var close := RankedUi.game_button("Fechar", UiPalette.SURFACE_RAISED, 76, 28)
	close.pressed.connect(_close)
	column.add_child(close)
	var result: Result = await Session.load_ranked_history()
	if not is_inside_tree():
		return
	if not result.ok:
		message.text = result.error
		return
	var records: Array[RankedMatchRecord] = result.data
	if records.is_empty():
		message.text = "Nenhuma batalha ainda."
		return
	message.queue_free()
	var now := int(Time.get_unix_time_from_system())
	for record: RankedMatchRecord in records:
		list.add_child(_row(record, now))


func _row(record: RankedMatchRecord, now: int) -> Control:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.BACKGROUND_DEEP
	style.set_corner_radius_all(12)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override(&"panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	panel.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.add_theme_constant_override(&"separation", 2)
	row.add_child(info)
	var side := "Ataque" if record.is_attack else "Defesa"
	var head := RankedUi.outlined("%s · %s" % [side, record.opponent_name], 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(head)
	if record.is_shadow:
		var shadow := RankedUi.outlined("Domador sombra", 18, UiPalette.TEXT_SECONDARY)
		shadow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		info.add_child(shadow)
	var result := RankedUi.outlined("%s · %s" % ["Vitória" if record.won else "Derrota", ago_text(now - record.finished_at)], 18, UiPalette.TEXT_SECONDARY)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.add_child(result)
	row.add_child(RankedUi.team_row(record.opponent_team, FACE, 14))
	var delta := RankedUi.outlined(delta_text(record.glory_delta), 28, delta_color(record.glory_delta))
	delta.custom_minimum_size = Vector2(76, 0)
	delta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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
