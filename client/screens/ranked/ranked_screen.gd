extends Control

## A tela de Batalha (competitive/03 e 04): a Glória, o time de batalha num pedestal, a
## troca do time, o Buscar batalha com o cartão do adversário e o histórico.

const ICON_PATH := "res://ui/icons/%s.svg"
const LOADING_TEXT := "Carregando..."
const SEARCHING_TEXT := "Procurando..."
const SEARCH_TEXT := "Buscar batalha"
const NOTICE_SECONDS := 3.0
const FACE := 120
const BACK_SIZE := 72
const BACK_RADIUS := 36

var _profile: RankedProfile = null
var _overlay: Control = null
var _searching := false

var _sky := TextureRect.new()
var _glory := RankedUi.outlined("", 32, UiPalette.WARNING)
var _pedestal := PanelContainer.new()
var _team_box := VBoxContainer.new()
var _average := RankedUi.outlined("", 24)
var _change := Button.new()
var _search: Button
var _history: Button
var _badge := PanelContainer.new()
var _badge_label := RankedUi.outlined("", 20)
var _notice := RankedUi.outlined("", 24, UiPalette.DANGER)
var _notice_tween: Tween = null


func _ready() -> void:
	_build()
	_paint_sky()
	WorldClock.phase_changed.connect(_paint_sky.unbind(1))
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_load())
	_load()


## O voltar fecha o painel aberto antes; com o cartão do adversário, não faz nada.
func handle_back() -> bool:
	if _overlay is RankedMatchCard:
		return true
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
		return true
	return false


func _build() -> void:
	_sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_sky.stretch_mode = TextureRect.STRETCH_SCALE
	_sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_sky)
	var safe := SafeArea.new()
	safe.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(safe)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 18)
	safe.add_child(column)

	var top := HBoxContainer.new()
	column.add_child(top)
	var back := Button.new()
	back.icon = load(ICON_PATH % "back") as Texture2D
	back.custom_minimum_size = Vector2(BACK_SIZE, BACK_SIZE)
	back.expand_icon = true
	GameButtonStyle.apply(back, UiPalette.SURFACE_RAISED, BACK_RADIUS, RankedUi.OUTLINE)
	back.pressed.connect(Router.back)
	top.add_child(back)
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(gap)
	_glory.size_flags_vertical = SIZE_SHRINK_CENTER
	top.add_child(_glory)

	column.add_child(RankedUi.outlined("Batalha", 56))
	column.add_child(_spacer())

	var pedestal_style := StyleBoxFlat.new()
	pedestal_style.bg_color = Color("#8A6A3A")
	pedestal_style.border_color = Color("#5A4020")
	pedestal_style.set_border_width_all(6)
	pedestal_style.set_corner_radius_all(140)
	pedestal_style.content_margin_left = 40
	pedestal_style.content_margin_right = 40
	pedestal_style.content_margin_top = 36
	pedestal_style.content_margin_bottom = 30
	_pedestal.add_theme_stylebox_override(&"panel", pedestal_style)
	_pedestal.size_flags_horizontal = SIZE_SHRINK_CENTER
	column.add_child(_pedestal)
	_team_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_pedestal.add_child(_team_box)
	column.add_child(_average)

	_change.text = "Trocar o time de batalha"
	_change.icon = load(ICON_PATH % "pencil") as Texture2D
	_change.flat = true
	_change.size_flags_horizontal = SIZE_SHRINK_CENTER
	_change.add_theme_font_size_override(&"font_size", 26)
	_change.add_theme_constant_override(&"icon_max_width", 28)
	_change.add_theme_constant_override(&"outline_size", RankedUi.OUTLINE)
	_change.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)
	_change.pressed.connect(_open_picker)
	column.add_child(_change)
	column.add_child(_spacer())

	column.add_child(_notice)
	_search = RankedUi.game_button(SEARCH_TEXT, UiPalette.ACTION_COLORS[&"challenge"][0], 116, 44)
	_search.icon = load(ICON_PATH % "challenge") as Texture2D
	_search.add_theme_constant_override(&"icon_max_width", 56)
	_search.pressed.connect(_on_search)
	column.add_child(_search)
	_history = RankedUi.game_button("Histórico", UiPalette.SURFACE_RAISED, 80, 30)
	_history.icon = load(ICON_PATH % "book") as Texture2D
	_history.add_theme_constant_override(&"icon_max_width", 36)
	_history.custom_minimum_size.x = 320
	_history.size_flags_horizontal = SIZE_SHRINK_CENTER
	_history.pressed.connect(_open_history)
	column.add_child(_history)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = UiPalette.DANGER
	badge_style.set_corner_radius_all(18)
	badge_style.content_margin_left = 10
	badge_style.content_margin_right = 10
	_badge.add_theme_stylebox_override(&"panel", badge_style)
	_badge.add_child(_badge_label)
	_badge.position = Vector2(300, -10)
	_badge.hide()
	_history.add_child(_badge)
	_notice.hide()


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	return spacer


func _paint_sky() -> void:
	var phase := WorldClock.phase()
	var colors: Array = UiPalette.HUB_SKY.get(phase.slug if phase != null else "", UiPalette.HUB_SKY["afternoon"])
	var gradient := Gradient.new()
	gradient.set_color(0, colors[0])
	gradient.set_color(1, colors[1])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	_sky.texture = texture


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
	_glory.text = "%s Glória" % NumberFormat.thousands(profile.glory)
	_clear_team()
	_team_box.add_child(RankedUi.team_row(profile.team, FACE, 28))
	_average.text = "Média Nv. %s" % average_text(profile.team_level_average) if profile.team_complete else "Escolha 3 Ecobeasts."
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
	var label := RankedUi.outlined(text, 26)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(3 * FACE + 40, FACE)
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
	card.open(result.data as RankedOpponent)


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
