class_name RankedHistoryPanel
extends Control
## O histórico competitivo (competitive/03 e 06), azul: o resumo em 3 blocos, as pílulas Todas,
## Ataques e Defesas, e cada luta num cartão, da mais nova para a mais velha. As defesas que o
## Domador ainda não tinha visto levam a etiqueta "NOVA".

signal closed

const FACE := 50
const FACE_OVERLAP := -16
const DISC := 60.0
const GAP := 18
const ROW_GAP := 12
const FADE := 60.0
const FOOTER_GAP := 16.0
const BLEED := 4
const TABS: Array[String] = ["Todas", "Ataques", "Defesas"]
const EMPTY_TEXTS: Array[String] = ["Nenhuma batalha ainda.", "Nenhum ataque ainda.", "Nenhuma defesa ainda."]
const NEW_TEXT := "NOVA"

var _records: Array[RankedMatchRecord] = []
var _unseen := 0
var _preset := false
var _tab := 0
var _pills: Array[Button] = []
var _title := RankedStyle.title("Histórico")
var _top := VBoxContainer.new()
var _summary := HBoxContainer.new()
var _summary_note := RankedStyle.label("", 19, UiPalette.HUD_DIM, true)
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _fade := TextureRect.new()
var _footer := HudFooter.new()


## As lutas já lidas pela tela de Batalha: abrir não chama o servidor de novo.
func preset(records: Array[RankedMatchRecord], unseen: int) -> void:
	_records = records
	_unseen = unseen
	_preset = true


func open(tab := 0) -> void:
	_tab = tab
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	RankedStyle.backdrop(self)
	add_child(_title)
	_top.add_theme_constant_override(&"separation", 14)
	add_child(_top)
	_summary.add_theme_constant_override(&"separation", 12)
	_top.add_child(_summary)
	_summary_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top.add_child(_summary_note)
	var pills := HBoxContainer.new()
	pills.add_theme_constant_override(&"separation", 10)
	for index: int in TABS.size():
		var pill := Button.new()
		pill.text = TABS[index]
		ProfileStyle.build_pill(pill)
		pill.pressed.connect(_show_tab.bind(index))
		pills.add_child(pill)
		_pills.append(pill)
	_top.add_child(pills)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", 24)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", ROW_GAP)
	bleed.add_child(_list)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_footer.back.pressed.connect(_close)
	add_child(_footer)
	resized.connect(_layout)
	_layout()
	if _preset:
		_fill()
		return
	_message("Carregando…")
	var result: Result = await Session.load_ranked_history()
	if not is_inside_tree():
		return
	if not result.ok:
		_message(result.error)
		return
	_records = result.data
	_fill()


func _layout() -> void:
	var title := RankedStyle.title_rect(self)
	RankedStyle.place(_title, title)
	var side := RankedStyle.SIDE
	var y := title.end.y + 8.0
	_top.reset_size()
	var top_height := _top.get_combined_minimum_size().y
	RankedStyle.place(_top, Rect2(side, y, size.x - side * 2.0, top_height))
	y += top_height + GAP
	var footer_top := size.y - SafeArea.screen_insets(get_viewport())[3] - HudFooter.BAR_HEIGHT
	var list := Rect2(side - BLEED, y, size.x - side * 2.0 + BLEED * 2.0, footer_top - FOOTER_GAP - y)
	RankedStyle.place(_scroll, list)
	RankedStyle.place(_fade, Rect2(list.position.x, list.end.y - FADE, list.size.x, FADE))


func _fill() -> void:
	_fill_summary()
	_show_tab(_tab)


## O que o servidor mandou, somado.
func _fill_summary() -> void:
	var wins := 0
	var glory := 0
	for record: RankedMatchRecord in _records:
		wins += 1 if record.won else 0
		glory += record.glory_delta
	_summary.add_child(_summary_box(str(wins), "Vitórias", Color.WHITE))
	_summary.add_child(_summary_box(str(_records.size() - wins), "Derrotas", Color.WHITE))
	_summary.add_child(_summary_box(RankedStyle.delta_text(glory), "Glória", RankedStyle.delta_color(glory)))
	_summary_note.text = "Nas últimas %d luta%s." % [_records.size(), "" if _records.size() == 1 else "s"]
	_layout()


func _summary_box(value: String, caption: String, color: Color) -> PanelContainer:
	var box := RankedStyle.card(UiPalette.HUD_BLUE, 12.0)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", -2)
	box.add_child(column)
	var big := RankedStyle.label(value, 40, color)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(big)
	var small := RankedStyle.label(caption, 18, UiPalette.HUD_DIM, true)
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(small)
	return box


## As pílulas filtram no jogo, sem chamar o servidor.
func _show_tab(index: int) -> void:
	_tab = index
	for i: int in _pills.size():
		ProfileStyle.paint_pill(_pills[i], i == index)
	_clear()
	var now := int(Time.get_unix_time_from_system())
	var shown := 0
	var defenses := 0
	for record: RankedMatchRecord in _records:
		var fresh := false
		if not record.is_attack:
			fresh = defenses < _unseen
			defenses += 1
		if index == 1 and not record.is_attack or index == 2 and record.is_attack:
			continue
		_list.add_child(_row(record, now, fresh))
		shown += 1
	if shown == 0:
		_message(EMPTY_TEXTS[index])


func _clear() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()


func _message(text: String) -> void:
	_clear()
	var label := RankedStyle.label(text, 24, UiPalette.HUD_DIM, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(label)


## O círculo do lado (espadas no ataque, escudo na defesa) na cor do resultado, o nome com o
## lado e a hora, os rostos do outro time e o delta.
func _row(record: RankedMatchRecord, now: int, fresh: bool) -> Control:
	var panel := PanelContainer.new()
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var ring := UiPalette.HUD_GOLD if fresh else UiPalette.HUD_BLUE
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, 22.0, 6.0).with_margins(16, 12))
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 14)
	panel.add_child(row)
	var fill := UiPalette.HUD_UP.darkened(0.45) if record.won else UiPalette.HUD_DOWN.darkened(0.45)
	var texture: Texture2D = RankedStyle.SWORDS if record.is_attack else RankedStyle.SHIELD
	row.add_child(RankedStyle.icon_disc(texture, DISC, fill))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.mouse_filter = MOUSE_FILTER_IGNORE
	info.add_theme_constant_override(&"separation", 0)
	row.add_child(info)
	var head := HBoxContainer.new()
	head.mouse_filter = MOUSE_FILTER_IGNORE
	head.add_theme_constant_override(&"separation", 10)
	info.add_child(head)
	var name_label := RankedStyle.label(record.opponent_name, 26)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.clip_text = true
	name_label.custom_minimum_size.x = 60
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL if not fresh else SIZE_FILL
	head.add_child(name_label)
	if fresh:
		var tag := PanelContainer.new()
		tag.size_flags_vertical = SIZE_SHRINK_CENTER
		tag.mouse_filter = MOUSE_FILTER_IGNORE
		tag.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_GOLD, UiPalette.HUD_COIN_EDGE, 26.0, 10))
		tag.add_child(RankedStyle.label(NEW_TEXT, 14, UiPalette.HUD_BROWN))
		head.add_child(tag)
	var parts: Array[String] = [("Vitória" if record.won else "Derrota") + (" no ataque" if record.is_attack else " na defesa")]
	if record.is_shadow:
		parts.append("sombra")
	parts.append(ago_text(now - record.finished_at))
	info.add_child(RankedStyle.label(" · ".join(parts), 17, UiPalette.HUD_DIM, true))
	var faces := HBoxContainer.new()
	faces.mouse_filter = MOUSE_FILTER_IGNORE
	faces.add_theme_constant_override(&"separation", FACE_OVERLAP)
	faces.size_flags_vertical = SIZE_SHRINK_CENTER
	for entry: Dictionary in record.opponent_team:
		faces.add_child(RankedStyle.face(int(entry["species_id"]), FACE))
	row.add_child(faces)
	var delta := RankedStyle.label(RankedStyle.delta_text(record.glory_delta), 30, RankedStyle.delta_color(record.glory_delta))
	delta.custom_minimum_size.x = 70
	delta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	delta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	delta.size_flags_vertical = SIZE_FILL
	row.add_child(delta)
	return panel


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
