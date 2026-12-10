class_name RankedLeaderboardPanel
extends Control
## O Ranking (ranked-ladder/04), azul, por cima da tela de Batalha: os 50 melhores em Glória,
## com as medalhas nos 3 primeiros, a sua linha presa embaixo com quem está logo à frente e o
## "?" que abre o Como funciona.

signal closed

const FACE := 44
const FACE_OVERLAP := -14
const DISC := 56.0
const BADGE := 40.0
const GAP := 18
const ROW_GAP := 10
const FADE := 60.0
const FOOTER_GAP := 14.0
const BLEED := 4
const HELP := 64.0
const MEDAL_SLUGS: Array[String] = ["gold", "silver", "bronze"]
const NO_TEAM_TEXT := "Monte o seu time de batalha para entrar no ranking."

var _title := RankedStyle.title("Ranking")
var _help := Button.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _fade := TextureRect.new()
var _mine := VBoxContainer.new()
var _footer := HudFooter.new()
var _rules: RankedRulesPanel = null


func open() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	RankedStyle.backdrop(self)
	add_child(_title)
	_help.text = "?"
	_help.custom_minimum_size = Vector2(HELP, HELP)
	HudFooter.style_button(_help)
	_help.add_theme_font_override(&"font", ShopStyle.BLACK)
	_help.add_theme_font_size_override(&"font_size", 34)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_help.add_theme_color_override(state, Color.WHITE)
	_help.pressed.connect(_open_rules)
	add_child(_help)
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
	_mine.add_theme_constant_override(&"separation", 8)
	add_child(_mine)
	_footer.back.pressed.connect(_close)
	add_child(_footer)
	resized.connect(_layout)
	_layout()
	await reload()


## Lê o ranking do servidor; com falha, a mensagem e o Tentar de novo.
func reload() -> void:
	_message("Carregando…")
	_set_mine(null)
	var result: Result = await Session.load_ranked_leaderboard()
	if not is_inside_tree():
		return
	if not result.ok:
		_message(result.error, true)
		return
	fill(result.data as RankedLeaderboard)


## Também usado pela prévia, com um ranking de mentira.
func fill(board: RankedLeaderboard) -> void:
	_clear()
	for entry: Dictionary in board.entries:
		_list.add_child(_row(entry, bool(entry["is_me"])))
	if board.entries.is_empty():
		_message("Ninguém no ranking ainda.")
	_set_mine(board)


## O voltar fecha o Como funciona e, sem ele, o Ranking.
func handle_back() -> bool:
	if _rules != null:
		_rules.queue_free()
		_rules = null
		return true
	_close()
	return true


func _layout() -> void:
	var title := RankedStyle.title_rect(self)
	RankedStyle.place(_title, title)
	var side := RankedStyle.SIDE
	RankedStyle.place(_help, Rect2(size.x - side - HELP, title.position.y + (title.size.y - HELP) / 2.0, HELP, HELP))
	var y := title.end.y + 8.0
	var footer_top := size.y - SafeArea.screen_insets(get_viewport())[3] - HudFooter.BAR_HEIGHT
	_mine.reset_size()
	var mine_height := _mine.get_combined_minimum_size().y
	var mine_y := footer_top - FOOTER_GAP - mine_height
	RankedStyle.place(_mine, Rect2(side, mine_y, size.x - side * 2.0, mine_height))
	var list := Rect2(side - BLEED, y, size.x - side * 2.0 + BLEED * 2.0, mine_y - GAP - y)
	RankedStyle.place(_scroll, list)
	RankedStyle.place(_fade, Rect2(list.position.x, list.end.y - FADE, list.size.x, FADE))


## A sua linha presa embaixo, com quem está logo à frente; sem o time, o convite.
func _set_mine(board: RankedLeaderboard) -> void:
	for child: Node in _mine.get_children():
		_mine.remove_child(child)
		child.queue_free()
	if board == null:
		_layout()
		return
	var line := RankedStyle.label("", 20, UiPalette.HUD_DIM, true)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if board.me.is_empty():
		line.text = NO_TEAM_TEXT
		_mine.add_child(line)
		_layout()
		return
	var me: Dictionary = board.me.duplicate()
	me["name"] = "Você"
	me["team"] = _my_team(board)
	_mine.add_child(_row(me, true))
	var ahead: Dictionary = me["ahead"]
	if ahead.is_empty():
		line.text = "Você é o 1º!"
		line.add_theme_color_override(&"font_color", UiPalette.HUD_GOLD)
	else:
		line.text = "Faltam %s de Glória para passar %s." % [NumberFormat.thousands(int(ahead["glory"]) - int(me["glory"]) + 1), String(ahead["name"])]
	_mine.add_child(line)
	_layout()


## O seu time, da sua linha na lista; fora dos 50, sem os rostos.
func _my_team(board: RankedLeaderboard) -> Array[Dictionary]:
	for entry: Dictionary in board.entries:
		if bool(entry["is_me"]):
			return entry["team"]
	var none: Array[Dictionary] = []
	return none


## A posição (com a medalha nos 3 primeiros), o nome, a divisão, os rostos do time e a Glória.
func _row(entry: Dictionary, mine: bool) -> Control:
	var panel := PanelContainer.new()
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var ring := UiPalette.HUD_GOLD if mine else UiPalette.HUD_BLUE
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(ring, body, 22.0, 6.0).with_margins(14, 10))
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	panel.add_child(row)
	row.add_child(_position_disc(int(entry["position"])))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.mouse_filter = MOUSE_FILTER_IGNORE
	info.add_theme_constant_override(&"separation", 0)
	row.add_child(info)
	var name_label := RankedStyle.label(String(entry["name"]), 26)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.clip_text = true
	name_label.custom_minimum_size.x = 60
	info.add_child(name_label)
	var division := HBoxContainer.new()
	division.mouse_filter = MOUSE_FILTER_IGNORE
	division.add_theme_constant_override(&"separation", 6)
	division.add_child(DivisionBadge.make(int(entry["division_id"]), int(entry["step"]), 24.0))
	division.add_child(RankedStyle.label(RankedStyle.division_name(int(entry["division_id"]), int(entry["step"])), 17, UiPalette.HUD_DIM, true))
	info.add_child(division)
	var faces := HBoxContainer.new()
	faces.mouse_filter = MOUSE_FILTER_IGNORE
	faces.add_theme_constant_override(&"separation", FACE_OVERLAP)
	faces.size_flags_vertical = SIZE_SHRINK_CENTER
	var team: Array = entry.get("team", [])
	for creature: Dictionary in team:
		faces.add_child(RankedStyle.face(int(creature["species_id"]), FACE))
	row.add_child(faces)
	var glory := RankedStyle.label(NumberFormat.thousands(int(entry["glory"])), 28, UiPalette.RANKED_GLORY_TEXT)
	glory.custom_minimum_size.x = 104
	glory.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	glory.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glory.size_flags_vertical = SIZE_FILL
	row.add_child(glory)
	return panel


## O círculo da posição: o 1º, o 2º e o 3º na cor do Ouro, da Prata e do Bronze do catálogo.
func _position_disc(place: int) -> Control:
	var medal := Color.TRANSPARENT
	if place >= 1 and place <= MEDAL_SLUGS.size():
		for row: Dictionary in GameData.ranked_divisions():
			if String(row["slug"]) == MEDAL_SLUGS[place - 1]:
				medal = Color.from_string(String(row["color_hex"]), UiPalette.HUD_GOLD)
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(DISC, DISC)
	disc.size_flags_vertical = SIZE_SHRINK_CENTER
	disc.mouse_filter = MOUSE_FILTER_IGNORE
	var has_medal := medal.a > 0.0
	disc.draw.connect(func() -> void:
		var center := disc.size / 2.0
		if has_medal:
			disc.draw_circle(center, DISC / 2.0, medal.darkened(0.55), true, -1.0, true)
			disc.draw_circle(center, DISC / 2.0 - 4.0, medal, true, -1.0, true)
			disc.draw_circle(center + Vector2(-6, -7), DISC * 0.18, Color(Color.WHITE, 0.3), true, -1.0, true)
		else:
			disc.draw_circle(center, DISC / 2.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true))
	var text := RankedStyle.label(str(place), 26 if place < 100 else 20, Color.WHITE)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if has_medal:
		text.add_theme_color_override(&"font_outline_color", medal.darkened(0.6))
		text.add_theme_constant_override(&"outline_size", 6)
	disc.add_child(text)
	return disc


func _clear() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()


func _message(text: String, retry := false) -> void:
	_clear()
	var label := RankedStyle.label(text, 24, UiPalette.HUD_DOWN if retry else UiPalette.HUD_DIM, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(label)
	if retry:
		var again := RankedStyle.blue_button("Tentar de novo", 72.0)
		again.size_flags_horizontal = SIZE_SHRINK_CENTER
		again.custom_minimum_size.x = 320
		again.pressed.connect(reload)
		_list.add_child(again)


func _open_rules() -> void:
	if _rules != null:
		return
	_rules = RankedRulesPanel.new()
	add_child(_rules)
	_rules.closed.connect(func() -> void: _rules = null)
	_rules.open()


func _close() -> void:
	closed.emit()
	queue_free()
