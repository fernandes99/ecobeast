extends Control

## A tela de Batalha (competitive/03, 04 e 05): o bloco da Glória, o time de batalha sobre o
## degradê da cor do Elemento, a troca do time, o Buscar batalha com o adversário encontrado e
## o histórico.

const LOADING_TEXT := "Carregando..."
const SEARCHING_TEXT := "Procurando..."
const SEARCH_TEXT := "Buscar batalha"
const NOTICE_SECONDS := 3.0
const SLOT_ART := 196
const NO_VALUE := "–"

var _profile: RankedProfile = null
var _overlay: Control = null
var _searching := false

var _glory: Label
var _wins: Label
var _defenses: Label
var _team_box := HBoxContainer.new()
var _average := RankedUi.outlined("", 24, UiPalette.TEXT_SECONDARY)
var _change := Button.new()
var _search: Button
var _history: Button
var _badge := PanelContainer.new()
var _badge_label := RankedUi.outlined("", 20)
var _notice := RankedUi.outlined("", 24, UiPalette.DANGER)
var _notice_tween: Tween = null


func _ready() -> void:
	_build()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_load())
	_load()


## O voltar fecha a tela aberta por cima antes; com o adversário encontrado, não faz nada.
func handle_back() -> bool:
	if _overlay is RankedMatchCard:
		return true
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
		return true
	return false


func _build() -> void:
	RankedUi.backdrop(self)
	var safe := SafeArea.new()
	safe.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(safe)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 18)
	safe.add_child(column)

	column.add_child(RankedUi.header("Batalha", Router.back))
	var block := RankedUi.glory_block()
	_glory = block["glory"]
	_wins = block["wins"]
	_defenses = block["defenses"]
	column.add_child(block["panel"])

	var section := HBoxContainer.new()
	column.add_child(section)
	var title := RankedUi.outlined("TIME DE BATALHA", 24, UiPalette.TEXT_SECONDARY)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	section.add_child(title)
	_change.text = "Trocar"
	_change.icon = load(RankedUi.ICON_PATH % "pencil") as Texture2D
	_change.flat = true
	_change.add_theme_font_size_override(&"font_size", 26)
	_change.add_theme_constant_override(&"icon_max_width", 26)
	_change.add_theme_color_override(&"font_color", UiPalette.ACCENT)
	_change.add_theme_color_override(&"icon_normal_color", UiPalette.ACCENT)
	_change.pressed.connect(_open_picker)
	section.add_child(_change)

	_team_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_team_box.add_theme_constant_override(&"separation", 0)
	_team_box.custom_minimum_size.y = SLOT_ART + 90
	column.add_child(_team_box)
	column.add_child(_average)
	column.add_child(_spacer())

	column.add_child(_notice)
	_search = RankedUi.game_button(SEARCH_TEXT, UiPalette.RANKED_ATTACKER, 116, 44)
	_search.icon = load(RankedUi.ICON_PATH % "challenge") as Texture2D
	_search.add_theme_constant_override(&"icon_max_width", 56)
	_search.pressed.connect(_on_search)
	column.add_child(_search)
	_history = RankedUi.game_button("Histórico", UiPalette.SURFACE_RAISED, 84, 30)
	_history.icon = load(RankedUi.ICON_PATH % "book") as Texture2D
	_history.add_theme_constant_override(&"icon_max_width", 36)
	_history.pressed.connect(_open_history)
	column.add_child(_history)
	var badge_style := RankedUi.flat(UiPalette.DANGER, 18, 0)
	badge_style.content_margin_left = 12
	badge_style.content_margin_right = 12
	_badge.add_theme_stylebox_override(&"panel", badge_style)
	_badge.add_child(_badge_label)
	_badge.anchor_left = 1.0
	_badge.anchor_right = 1.0
	_badge.offset_left = -24
	_badge.offset_top = -14
	_badge.grow_horizontal = GROW_DIRECTION_BEGIN
	_badge.hide()
	_history.add_child(_badge)
	_notice.hide()


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	return spacer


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


func _fill(profile: RankedProfile) -> void:
	_profile = profile
	_glory.text = NumberFormat.thousands(profile.glory)
	_wins.text = NumberFormat.thousands(profile.wins)
	_defenses.text = NumberFormat.thousands(profile.defenses_held)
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
	_badge.visible = profile.unseen_defenses > 0
	_badge_label.text = str(profile.unseen_defenses)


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
	var label := RankedUi.outlined(text, 26)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(560, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_team_box.add_child(label)
	_average.text = ""
	_change.disabled = true
	_search.disabled = true
	_history.disabled = _profile == null
	_badge.hide()


func _clear_team() -> void:
	for child: Node in _team_box.get_children():
		child.queue_free()


func _open_picker() -> void:
	if _profile == null or _overlay != null:
		return
	var picker := RankedTeamPicker.new()
	_overlay = picker
	add_child(picker)
	picker.saved.connect(_fill)
	picker.closed.connect(_overlay_closed)
	picker.open(_profile.team_uids())


func _open_history() -> void:
	if _overlay != null:
		return
	var panel := RankedHistoryPanel.new()
	_overlay = panel
	add_child(panel)
	panel.closed.connect(_overlay_closed)
	panel.open()
	_badge.hide()


func _overlay_closed() -> void:
	_overlay = null


func _on_search() -> void:
	if _overlay != null or _searching:
		return
	if not await LeagueGuard.confirm(self):
		return
	_searching = true
	_search.disabled = true
	_search.text = SEARCHING_TEXT
	var result: Result = await Session.find_ranked_match()
	if not is_inside_tree():
		return
	_search.text = SEARCH_TEXT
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


func _start_battle(card: RankedMatchCard) -> void:
	card.queue_free()
	_overlay = null
	_searching = false
	Router.push(&"board_battle", {"ranked": true})


func _notify(text: String) -> void:
	_notice.text = text
	_notice.show()
	if _notice_tween != null:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(NOTICE_SECONDS)
	_notice_tween.tween_callback(_notice.hide)
