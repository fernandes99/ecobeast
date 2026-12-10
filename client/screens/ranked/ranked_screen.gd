extends Control
## A tela de Batalha azul (competitive/03, 04 e 06): o cartão dourado da Glória, o aviso das
## defesas novas, o time de batalha, o Buscar batalha com a busca animada e o adversário
## encontrado, e o rodapé com o Histórico.

const LOADING_TEXT := "Carregando…"
const NO_VALUE := "—"
const SLOT_ART := 176
const NOTICE_SECONDS := 3.0
const MIN_SEARCH_SECONDS := 1.6
const SEARCH_HEIGHT := 112.0
const SEARCH_FONT := 40
const GAP := 22
const FOOTER_GAP := 18.0
const BADGE_HEIGHT := 34.0
const DISC := 64.0
const TEAM_TITLE := "TIME DE BATALHA"
const HINT_TEXT := "O seu time também defende: outros Domadores podem desafiá-lo enquanto você está fora."

var _profile: RankedProfile = null
var _records: Array[RankedMatchRecord] = []
var _unseen := 0
var _overlay: Control = null
var _searching := false
var _search_id := 0

var _title := RankedStyle.title("Batalha")
var _column := VBoxContainer.new()
var _glory_block: Dictionary = {}
var _glory: Label
var _wins: Label
var _defenses: Label
var _defense_card := PanelContainer.new()
var _defense_title := RankedStyle.label("", 23)
var _defense_sub := RankedStyle.label("", 18, UiPalette.HUD_DIM, true)
var _defense_delta := RankedStyle.label("", 34)
var _change := Button.new()
var _team_box := HBoxContainer.new()
var _average := RankedStyle.label("", 20, UiPalette.HUD_DIM, true)
var _toast := RankedStyle.label("", 22, UiPalette.HUD_DOWN, true)
var _toast_tween: Tween = null
var _search: Button
var _footer := HudFooter.new()
var _history: Button
var _badge := PanelContainer.new()
var _badge_label := RankedStyle.label("", 18)


func _ready() -> void:
	_build()
	resized.connect(_layout)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_load())
	_layout()
	_load()


## O voltar cancela a busca ou fecha o painel aberto; com o adversário encontrado, não faz nada.
func handle_back() -> bool:
	if _overlay is RankedMatchCard:
		return true
	if _overlay is RankedLeaderboardPanel:
		return (_overlay as RankedLeaderboardPanel).handle_back()
	if _overlay is RankedSearch:
		(_overlay as RankedSearch).cancel()
		return true
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
		return true
	return false


# --- Montagem ---


func _build() -> void:
	RankedStyle.backdrop(self)
	add_child(_title)
	_column.add_theme_constant_override(&"separation", GAP)
	add_child(_column)
	var block := RankedStyle.glory_card()
	_glory_block = block
	_glory = block["glory"]
	_wins = block["wins"]
	_defenses = block["defenses"]
	var glory_panel: PanelContainer = block["panel"]
	glory_panel.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	glory_panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_open_leaderboard())
	_column.add_child(glory_panel)
	_column.add_child(_build_defense_card())
	var team := VBoxContainer.new()
	team.add_theme_constant_override(&"separation", 12)
	team.add_child(_build_team_heading())
	team.add_child(_build_team_card())
	_column.add_child(team)
	var hint := RankedStyle.label(HINT_TEXT, 19, UiPalette.HUD_DIM, true)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_column.add_child(hint)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.hide()
	add_child(_toast)
	_search = RankedStyle.gold_button("Buscar batalha", SEARCH_HEIGHT, SEARCH_FONT)
	_search.pressed.connect(_on_search)
	add_child(_search)
	_footer.back.pressed.connect(Router.back)
	var ranking := _footer.add_button("Ranking")
	ranking.pressed.connect(_open_leaderboard)
	_history = _footer.add_button("Histórico")
	_history.pressed.connect(_open_history.bind(0))
	_badge.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_ALERT[1], UiPalette.HUD_NAVY_DEEP, BADGE_HEIGHT, 10))
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.add_child(_badge_label)
	_badge.anchor_left = 1.0
	_badge.anchor_right = 1.0
	_badge.offset_left = -26
	_badge.offset_right = 0
	_badge.offset_top = -14
	_badge.grow_horizontal = GROW_DIRECTION_BOTH
	_badge.hide()
	_history.add_child(_badge)
	add_child(_footer)


func _build_defense_card() -> PanelContainer:
	_defense_card = RankedStyle.card(UiPalette.HUD_BLUE_BRIGHT, 18.0)
	var tap := Button.new()
	tap.flat = true
	tap.focus_mode = FOCUS_NONE
	tap.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		tap.add_theme_stylebox_override(state, empty)
	tap.pressed.connect(_open_history.bind(2))
	tap.button_down.connect(func() -> void: _defense_card.modulate = UiPalette.PRESSED_TINT)
	tap.button_up.connect(func() -> void: _defense_card.modulate = Color.WHITE)
	_defense_card.add_child(tap)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 16)
	_defense_card.add_child(row)
	row.add_child(RankedStyle.icon_disc(RankedStyle.SHIELD, DISC, UiPalette.HUD_BLUE))
	var texts := VBoxContainer.new()
	texts.mouse_filter = MOUSE_FILTER_IGNORE
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.add_theme_constant_override(&"separation", 2)
	texts.add_child(_defense_title)
	texts.add_child(_defense_sub)
	row.add_child(texts)
	_defense_delta.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(_defense_delta)
	var arrow := RankedStyle.label("›", 40, UiPalette.HUD_BLUE_BRIGHT)
	arrow.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(arrow)
	_defense_card.hide()
	return _defense_card


func _build_team_heading() -> HBoxContainer:
	var row := HBoxContainer.new()
	var title := RankedStyle.label(TEAM_TITLE, ProfileStyle.HEADING_FONT, UiPalette.HUD_DIM)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	title.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(title)
	_change.text = "Trocar ›"
	_change.flat = true
	_change.focus_mode = FOCUS_NONE
	_change.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_change.add_theme_font_override(&"font", ShopStyle.BLACK)
	_change.add_theme_font_size_override(&"font_size", 23)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_change.add_theme_color_override(state, UiPalette.HUD_BLUE_BRIGHT)
	_change.add_theme_color_override(&"font_disabled_color", UiPalette.HUD_DIM)
	_change.pressed.connect(_open_picker)
	row.add_child(_change)
	return row


func _build_team_card() -> PanelContainer:
	var card := RankedStyle.card(UiPalette.HUD_BLUE, 18.0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	card.add_child(column)
	_team_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_team_box.add_theme_constant_override(&"separation", 0)
	_team_box.custom_minimum_size.y = SLOT_ART + 78
	column.add_child(_team_box)
	column.add_child(ProfileStyle.rule())
	_average.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_average)
	return card


func _layout() -> void:
	var title := RankedStyle.title_rect(self)
	RankedStyle.place(_title, title)
	var side := RankedStyle.SIDE
	var footer_top := size.y - SafeArea.screen_insets(get_viewport())[3] - HudFooter.BAR_HEIGHT
	var search_y := footer_top - FOOTER_GAP - SEARCH_HEIGHT - ShopStyle.SHADOW
	RankedStyle.place(_search, Rect2(side, search_y, size.x - side * 2.0, SEARCH_HEIGHT))
	_toast.reset_size()
	var toast_height := _toast.get_combined_minimum_size().y
	RankedStyle.place(_toast, Rect2(side, search_y - 14.0 - toast_height, size.x - side * 2.0, toast_height))
	var top := title.end.y + 8.0
	RankedStyle.place(_column, Rect2(side, top, size.x - side * 2.0, search_y - 20.0 - top))


# --- Dados ---


func _load() -> void:
	_show_message(LOADING_TEXT)
	var result: Result = await Session.load_ranked()
	if not is_inside_tree():
		return
	if not result.ok:
		_profile = null
		_show_message(result.error)
		return
	_fill(result.data as RankedProfile)
	await _load_defenses()
	if RankedResult.search_again and is_inside_tree():
		RankedResult.search_again = false
		_on_search()


func _fill(profile: RankedProfile) -> void:
	_profile = profile
	_glory.text = NumberFormat.thousands(profile.glory)
	_wins.text = NumberFormat.thousands(profile.wins)
	_defenses.text = NumberFormat.thousands(profile.defenses_held)
	RankedStyle.fill_division(_glory_block, profile)
	_clear_team()
	for index: int in profile.team.size():
		var entry := profile.team[index]
		var slot := RankedSlot.make(int(entry["species_id"]), int(entry["level"]), index + 1, true, SLOT_ART)
		slot.make_tappable()
		slot.pressed.connect(_open_picker)
		_team_box.add_child(slot)
	_average.text = "Média Nv. %s · 3×3" % average_text(profile.team_level_average) if profile.team_complete else "Escolha 3 Ecobeasts."
	_change.disabled = false
	_search.disabled = _searching or not profile.team_complete
	_history.disabled = false
	_set_unseen(profile.unseen_defenses)


## Com defesas novas, lê o histórico (o servidor as dá por vistas aí) e mostra o resumo delas.
func _load_defenses() -> void:
	_records = []
	_defense_card.hide()
	if _unseen <= 0:
		return
	var result: Result = await Session.load_ranked_history()
	if not is_inside_tree() or not result.ok:
		return
	_records = result.data
	var held := 0
	var lost := 0
	var glory := 0
	for record: RankedMatchRecord in _records:
		if record.is_attack:
			continue
		if held + lost >= _unseen:
			break
		held += 1 if record.won else 0
		lost += 0 if record.won else 1
		glory += record.glory_delta
	show_defenses(held, lost, glory)


## O aviso das defesas novas; a prévia também chama.
func show_defenses(held: int, lost: int, glory: int) -> void:
	var total := held + lost
	_defense_title.text = "%d defesa%s enquanto você estava fora" % [total, "" if total == 1 else "s"]
	var parts: Array[String] = []
	if held > 0:
		parts.append("%d segurada%s" % [held, "" if held == 1 else "s"])
	if lost > 0:
		parts.append("%d perdida%s" % [lost, "" if lost == 1 else "s"])
	_defense_sub.text = " · ".join(parts)
	_defense_delta.text = RankedStyle.delta_text(glory)
	_defense_delta.add_theme_color_override(&"font_color", RankedStyle.delta_color(glory))
	_defense_card.visible = total > 0


func _set_unseen(count: int) -> void:
	_unseen = count
	_badge.visible = count > 0
	_badge_label.text = str(count)


## "31" ou "30,7".
static func average_text(average: float) -> String:
	if is_equal_approx(average, roundf(average)):
		return str(roundi(average))
	return String.num(average, 1).replace(".", ",")


func _show_message(text: String) -> void:
	_clear_team()
	if _profile == null:
		_glory.text = NO_VALUE
		_wins.text = NO_VALUE
		_defenses.text = NO_VALUE
	var label := RankedStyle.label(text, 24, UiPalette.HUD_DIM, true)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(560, 0)
	_team_box.add_child(label)
	_average.text = ""
	_change.disabled = true
	_search.disabled = true
	_history.disabled = _profile == null


func _clear_team() -> void:
	for child: Node in _team_box.get_children():
		_team_box.remove_child(child)
		child.queue_free()


# --- Painéis ---


func _open_picker() -> void:
	if _profile == null or _overlay != null:
		return
	var picker := RankedTeamPicker.new()
	_overlay = picker
	add_child(picker)
	picker.saved.connect(_fill)
	picker.closed.connect(_overlay_closed)
	picker.open(_profile.team_uids())


func _open_history(tab: int) -> void:
	if _overlay != null:
		return
	var panel := RankedHistoryPanel.new()
	_overlay = panel
	add_child(panel)
	panel.closed.connect(_overlay_closed)
	if not _records.is_empty():
		panel.preset(_records, _unseen)
	panel.open(tab)
	_set_unseen(0)
	_defense_card.hide()


func _open_leaderboard() -> void:
	if _overlay != null or _searching:
		return
	var panel := RankedLeaderboardPanel.new()
	_overlay = panel
	add_child(panel)
	panel.closed.connect(_overlay_closed)
	panel.open()


func _overlay_closed() -> void:
	_overlay = null


# --- Busca ---


func _on_search() -> void:
	if _overlay != null or _searching or _profile == null or not _profile.team_complete:
		return
	if not await LeagueGuard.confirm(self):
		return
	_searching = true
	_search.disabled = true
	_search_id += 1
	var id := _search_id
	var search := RankedSearch.new()
	_overlay = search
	add_child(search)
	search.canceled.connect(_on_search_canceled)
	search.open(_profile.glory)
	var started := Time.get_ticks_msec()
	var result: Result = await Session.find_ranked_match()
	var left := MIN_SEARCH_SECONDS - (Time.get_ticks_msec() - started) / 1000.0
	if left > 0.0 and is_inside_tree():
		await get_tree().create_timer(left).timeout
	if not is_inside_tree() or id != _search_id:
		return
	search.queue_free()
	_overlay = null
	if not result.ok:
		_searching = false
		_search.disabled = false
		_notify(result.error)
		return
	var card := RankedMatchCard.new()
	_overlay = card
	add_child(card)
	card.finished.connect(_start_battle.bind(card))
	card.open(result.data as RankedOpponent, _profile)


## O servidor guarda o adversário achado: a próxima busca devolve o mesmo.
func _on_search_canceled() -> void:
	_search_id += 1
	_overlay = null
	_searching = false
	_search.disabled = _profile == null or not _profile.team_complete


func _start_battle(card: RankedMatchCard) -> void:
	card.queue_free()
	_overlay = null
	_searching = false
	Router.push(&"board_battle", {"ranked": true, "ranked_team": _profile.team})


func _notify(text: String) -> void:
	_toast.text = text
	_toast.show()
	_layout()
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(NOTICE_SECONDS)
	_toast_tween.tween_callback(_toast.hide)
