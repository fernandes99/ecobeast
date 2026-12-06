extends Control
## A tela Ecobeasts (.specs/hub-start/20-ecobeasts-screen.md), aberta por cima do Hub: o
## destaque de um Ecobeast da equipe, os 6 cartões (tocar troca o destaque, segurar e arrastar
## muda a ordem, a vaga livre abre o Santuário) e o Santuário e o Bestiário embaixo.

const RowScene := preload("res://screens/team/team_row.tscn")
const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")
const BACK_ICON := preload("res://ui/icons/back.svg")
const HOME_ICON := preload("res://ui/icons/home.svg")
const CODEX_ICON := preload("res://ui/icons/codex.svg")

const LAST_CREATURE_TEXT := "A equipe precisa de ao menos 1 Ecobeast."

const SIDE := 8
const TOP_GAP := 24.0
const BAR := 76.0
const BAR_RADIUS := 22.0
const TITLE_FONT := 44
const PILL := Vector2(142.0, 52.0)
const PILL_FONT := 26
const PILL_ICON := 24.0
const SHOWCASE_GAP := 22.0
const LIST_GAP := 18.0
const ROW_GAP := 12
const MIN_ROW := 88.0
const FOOTER := 84.0
const FOOTER_GAP := 20
const FOOTER_FONT := 28
const FOOTER_ICON := 34
const BOTTOM_GAP := 40.0
const MESSAGE_FONT := 20

var _selected_uid := ""
var _busy: bool = false
var _lifted: TeamRow = null
var _gap := Control.new()
var _origin: int = 0
var _grab_offset: float = 0.0
var _count := Label.new()

@onready var _column: VBoxContainer = %Column
@onready var _top_bar: Control = %TopBar
@onready var _showcase: TeamShowcase = %Showcase
@onready var _list: VBoxContainer = %List
@onready var _message: Label = %Message
@onready var _back_button: Button = %BackButton
@onready var _storage_button: Button = %StorageButton
@onready var _codex_button: Button = %CodexButton


func _ready() -> void:
	_build_background()
	_build_top_bar()
	_style_bar_button(_storage_button, HOME_ICON)
	_style_bar_button(_codex_button, CODEX_ICON)
	_back_button.pressed.connect(Router.back)
	_storage_button.pressed.connect(_open_link.bind(&"storage"))
	_codex_button.pressed.connect(_open_link.bind(&"codex"))
	_showcase.store_pressed.connect(_store)
	_showcase.details_pressed.connect(_open_details)
	_message.add_theme_font_override(&"font", BLACK)
	_message.add_theme_font_size_override(&"font_size", MESSAGE_FONT)
	_message.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN)
	_list.add_theme_constant_override(&"separation", ROW_GAP)
	for index: int in Player.PARTY_SIZE:
		var row: TeamRow = RowScene.instantiate()
		row.tapped.connect(_on_row_tapped.bind(row))
		row.hold_started.connect(_lift.bind(row))
		_list.add_child(row)
	_gap.mouse_filter = MOUSE_FILTER_IGNORE
	_gap.hide()
	_list.add_child(_gap)
	resized.connect(_fit)
	_message.visibility_changed.connect(_fit)
	Session.player_changed.connect(_show_team)
	_show_team()
	_fit()


func handle_back() -> bool:
	if _lifted != null:
		_cancel_drag()
		return true
	return _busy


func _input(event: InputEvent) -> void:
	if _lifted == null:
		return
	var motion := event as InputEventMouseMotion
	if motion != null:
		_follow_finger(motion.position.y)
		return
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		if button.canceled:
			_cancel_drag()
		else:
			_drop()


func _notification(what: int) -> void:
	# O jogo saiu da frente com o dedo na tela: pode nunca chegar o soltar.
	if what == NOTIFICATION_APPLICATION_PAUSED and _lifted != null:
		_cancel_drag()


# --- Montagem ---


func _build_background() -> void:
	var back := TextureRect.new()
	back.name = "Background"
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	move_child(back, 0)


func _build_top_bar() -> void:
	_top_bar.custom_minimum_size = Vector2(0, BAR)
	_back_button.text = ""
	_style_bar_button(_back_button, BACK_ICON)
	_back_button.custom_minimum_size = Vector2(BAR, BAR)
	var title := Label.new()
	TeamRow._text(title, TITLE_FONT, UiPalette.HUD_ICE)
	title.text = "Ecobeasts"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top_bar.add_child(title)
	_top_bar.move_child(title, 0)
	title.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var pill := PanelContainer.new()
	pill.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_COIN_FILL
	style.border_color = UiPalette.HUD_BLUE_BRIGHT
	style.set_border_width_all(2)
	style.set_corner_radius_all(int(PILL.y / 2.0))
	style.content_margin_left = 16
	style.content_margin_right = 18
	style.anti_aliasing = true
	pill.add_theme_stylebox_override(&"panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 10)
	pill.add_child(row)
	var sphere := Control.new()
	sphere.custom_minimum_size = Vector2(PILL_ICON, PILL_ICON)
	sphere.size_flags_vertical = SIZE_SHRINK_CENTER
	sphere.mouse_filter = MOUSE_FILTER_IGNORE
	sphere.draw.connect(func() -> void:
		var center := sphere.size / 2.0
		sphere.draw_arc(center, PILL_ICON / 2.0 - 1.5, 0.0, TAU, 32, UiPalette.HUD_BLUE_BRIGHT, 3.0, true)
		sphere.draw_circle(center, PILL_ICON * 0.18, UiPalette.HUD_BLUE_BRIGHT, true, -1.0, true))
	row.add_child(sphere)
	TeamRow._text(_count, PILL_FONT, Color.WHITE)
	row.add_child(_count)
	pill.custom_minimum_size = PILL
	_top_bar.add_child(pill)
	var place := func() -> void:
		pill.size = pill.get_combined_minimum_size()
		pill.position = Vector2(_top_bar.size.x - pill.size.x, (BAR - pill.size.y) / 2.0)
	_top_bar.resized.connect(place)
	pill.minimum_size_changed.connect(place)


## O quadrado azul do Voltar e dos botões do rodapé: o contorno escuro, o aro azul e o miolo,
## com o ícone e o nome juntos no meio.
func _style_bar_button(button: Button, icon: Texture2D) -> void:
	var content := HBoxContainer.new()
	content.mouse_filter = MOUSE_FILTER_IGNORE
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override(&"separation", 14)
	var picture := TextureRect.new()
	picture.texture = icon
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(FOOTER_ICON, FOOTER_ICON)
	picture.size_flags_vertical = SIZE_SHRINK_CENTER
	picture.modulate = UiPalette.HUD_ICE
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	content.add_child(picture)
	if not button.text.is_empty():
		var label := Label.new()
		TeamRow._text(label, FOOTER_FONT, UiPalette.HUD_ICE)
		label.text = button.text
		content.add_child(label)
	button.text = ""
	button.add_child(content)
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var normal := _bar_box(UiPalette.HUD_BLUE_DISC)
	var pressed := _bar_box(UiPalette.HUD_NAVY)
	pressed.shift = Vector2(0, 2)
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override(&"pressed", pressed)
	button.add_theme_stylebox_override(&"hover_pressed", pressed)


static func _bar_box(body: Color) -> HudStyleBox:
	var box := HudStyleBox.make([body], BAR_RADIUS, 2.0)
	box.outline_color = UiPalette.HUD_NAVY_DEEP
	box.ring = [UiPalette.HUD_BLUE]
	box.ring_width = 3.0
	box.shadow_color = UiPalette.HUD_NAVY_DEEP
	box.shadow_offset = Vector2(0, 5)
	return box.with_margins(18, 8)


## O destaque encolhe nas telas baixas, até o mínimo; abaixo disso, os cartões encolhem.
func _fit() -> void:
	var rows := Player.PARTY_SIZE
	var fixed := TOP_GAP + BAR + SHOWCASE_GAP + LIST_GAP + FOOTER + BOTTOM_GAP + ROW_GAP * (rows - 1)
	if _message.visible:
		fixed += _message.get_combined_minimum_size().y
	var safe := _column.get_parent().get_parent() as SafeArea
	var free := size.y - safe.get_theme_constant(&"margin_top") - safe.get_theme_constant(&"margin_bottom") - fixed
	var row_height := clampf((free - TeamShowcase.MIN_HEIGHT) / rows, MIN_ROW, TeamRow.HEIGHT)
	var showcase := clampf(free - row_height * rows, TeamShowcase.MIN_HEIGHT, TeamShowcase.HEIGHT)
	_showcase.custom_minimum_size.y = showcase
	_gap.custom_minimum_size.y = row_height
	for child: Node in _list.get_children():
		var row := child as TeamRow
		if row != null:
			row.custom_minimum_size.y = row_height


# --- A equipe ---


func _show_team() -> void:
	var player := Session.player
	# Sem jogador só depois de perder a sessão, quando o Router já está trocando de tela.
	if player == null or _lifted != null:
		return
	var party := player.party
	var rows := _rows_in_order()
	for index: int in rows.size():
		var creature: CreatureInstance = party[index] if index < party.size() else null
		rows[index].set_creature(creature)
		rows[index].can_hold = creature != null and party.size() > 1
	_count.text = "%d / %d" % [party.size(), Player.PARTY_SIZE]
	_mark_leader()
	if _find(_selected_uid) == null:
		_selected_uid = _leader_uid()
	_show_selected()


func _find(uid: String) -> CreatureInstance:
	if uid.is_empty() or Session.player == null:
		return null
	for creature: CreatureInstance in Session.player.party:
		if creature.uid == uid:
			return creature
	return null


func _leader_uid() -> String:
	var first := ""
	for row: TeamRow in _rows_in_order():
		if row.creature == null:
			continue
		if first.is_empty():
			first = row.creature.uid
		if row.creature.current_hp > 0:
			return row.creature.uid
	return first


func _show_selected() -> void:
	_showcase.set_creature(_find(_selected_uid))
	for row: TeamRow in _rows_in_order():
		row.set_selected(row.creature != null and row.creature.uid == _selected_uid)


func _rows_in_order() -> Array[TeamRow]:
	var rows: Array[TeamRow] = []
	for child: Node in _list.get_children():
		if child == _gap:
			if _lifted != null:
				rows.append(_lifted)
		elif child != _lifted:
			rows.append(child as TeamRow)
	return rows


func _mark_leader() -> void:
	var is_found := false
	for row: TeamRow in _rows_in_order():
		var is_leader := not is_found and row.creature != null and row.creature.current_hp > 0
		row.set_leader(is_leader)
		is_found = is_found or is_leader


# --- Arrastar ---


func _lift(finger_y: float, row: TeamRow) -> void:
	_message.hide()
	var rect := row.get_global_rect()
	_origin = row.get_index()
	_grab_offset = finger_y - rect.position.y
	_gap.show()
	_list.move_child(_gap, _origin)
	row.top_level = true
	row.global_position = rect.position
	row.size = rect.size
	_list.move_child(row, -1)
	row.set_lifted(true)
	_lifted = row


func _follow_finger(finger_y: float) -> void:
	var top := _list.global_position.y
	var step := _gap.size.y + _list.get_theme_constant(&"separation")
	var bottom := top + step * (Player.PARTY_SIZE - 1)
	_lifted.global_position.y = clampf(finger_y - _grab_offset, top, bottom)
	# Sobre as vagas livres, o Ecobeast fica no último lugar com alguém.
	var last := Session.player.party.size() - 1
	var slot := clampi(roundi((_lifted.global_position.y - top) / step), 0, last)
	if slot != _gap.get_index():
		_list.move_child(_gap, slot)
		_mark_leader()


func _drop() -> void:
	var is_moved := _gap.get_index() != _origin
	_land()
	if not is_moved:
		return
	var uids: Array[String] = []
	for row: TeamRow in _rows_in_order():
		if row.creature != null:
			uids.append(row.creature.uid)
	_set_busy(true)
	var result: Result = await Session.reorder_team(uids)
	_set_busy(false)
	if not result.ok:
		_show_team()
		_show_message(result.error)


func _cancel_drag() -> void:
	_list.move_child(_gap, _origin)
	_land()


func _land() -> void:
	var row := _lifted
	_lifted = null
	row.set_lifted(false)
	row.top_level = false
	_list.move_child(row, _gap.get_index())
	_gap.hide()
	_list.move_child(_gap, -1)
	_mark_leader()
	_show_selected()


func _set_busy(busy: bool) -> void:
	_busy = busy
	_showcase.set_store_enabled(not busy)
	for row: TeamRow in _rows_in_order():
		row.mouse_filter = MOUSE_FILTER_IGNORE if busy else MOUSE_FILTER_PASS


# --- Ações ---


func _on_row_tapped(row: TeamRow) -> void:
	_message.hide()
	if row.creature == null:
		_open_link(&"storage")
		return
	_selected_uid = row.creature.uid
	_show_selected()


func _open_details() -> void:
	if _lifted == null and not _busy and not _selected_uid.is_empty():
		Router.push(&"creature_details", {"uid": _selected_uid})


func _store() -> void:
	if _busy or _lifted != null or _selected_uid.is_empty():
		return
	_message.hide()
	if Session.player.party.size() == 1:
		_show_message(LAST_CREATURE_TEXT)
		return
	if not await LeagueGuard.confirm(self):
		return
	_set_busy(true)
	var result: Result = await Session.send_to_storage(_selected_uid)
	_set_busy(false)
	if result.ok:
		_selected_uid = ""
		_show_team()
	else:
		_show_message(result.error)


func _show_message(text: String) -> void:
	_message.text = text
	_message.show()


func _open_link(screen: StringName) -> void:
	if _lifted == null and not _busy:
		Router.push(screen)
