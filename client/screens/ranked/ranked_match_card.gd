class_name RankedMatchCard
extends Control

## O adversário encontrado (competitive/04 e 05): a faixa e o time dele em cima, a medalha VS
## com a barra dos 5 s no meio, e o seu time e a sua faixa embaixo. Sem botões: 5 s depois, a luta.

signal finished

const MATCH_CARD_SECONDS := 5.0
const DOTS_SECONDS := 0.4
const SLOT_ART := 150
const MEDAL := 132
const BAR_HEIGHT := 14
const SLIDE := 0.3
const POP := 0.18
const POP_GAP := 0.05

var _timer: SceneTreeTimer = null
var _dots: Label
var _dot_time := 0.0
var _banners: Array[Control] = []
var _slots: Array[RankedSlot] = []
var _medal: Control
var _fill := Panel.new()


func open(opponent: RankedOpponent, profile: RankedProfile) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	RankedUi.vs_backdrop(self)
	var safe := SafeArea.new()
	safe.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(safe)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	safe.add_child(column)

	_add_banner(column, RankedUi.banner(opponent.name, opponent.glory, UiPalette.RANKED_ATTACKER, opponent.is_shadow))
	column.add_child(_team_row(opponent.team))
	column.add_child(_spacer())
	column.add_child(_middle())
	column.add_child(_spacer())
	column.add_child(_team_row(profile.team if profile != null else []))
	var me := Session.player.name if Session.player != null else ""
	_add_banner(column, RankedUi.banner(me, profile.glory if profile != null else 0, UiPalette.RANKED_DEFENDER, false))

	_timer = get_tree().create_timer(MATCH_CARD_SECONDS)
	_timer.timeout.connect(_on_timeout)
	_play_entry.call_deferred()


func _add_banner(column: VBoxContainer, banner: Control) -> void:
	_banners.append(banner)
	column.add_child(banner)


func _team_row(team: Array[Dictionary]) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 10)
	for entry: Dictionary in team:
		var slot := RankedSlot.make(int(entry["species_id"]), int(entry["level"]), 0, false, SLOT_ART)
		_slots.append(slot)
		row.add_child(slot)
	return row


func _middle() -> VBoxContainer:
	var middle := VBoxContainer.new()
	middle.add_theme_constant_override(&"separation", 18)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 20)
	middle.add_child(row)
	var left := RankedUi.outlined("Iniciando", 28, UiPalette.RANKED_GLORY_LABEL)
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	left.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(left)
	_medal = _make_medal()
	row.add_child(_medal)
	_dots = RankedUi.outlined("batalha", 28, UiPalette.RANKED_GLORY_LABEL)
	_dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_dots.size_flags_horizontal = SIZE_EXPAND_FILL
	_dots.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(_dots)
	var track := Panel.new()
	track.add_theme_stylebox_override(&"panel", RankedUi.flat(Color(UiPalette.TEXT, 0.15), BAR_HEIGHT / 2, 0))
	track.custom_minimum_size = Vector2(440, BAR_HEIGHT)
	track.size_flags_horizontal = SIZE_SHRINK_CENTER
	middle.add_child(track)
	_fill.add_theme_stylebox_override(&"panel", RankedUi.flat(UiPalette.RANKED_GLORY_BORDER, BAR_HEIGHT / 2, 0))
	_fill.anchor_bottom = 1.0
	_fill.anchor_right = 0.0
	track.add_child(_fill)
	return middle


func _make_medal() -> Control:
	var medal := Control.new()
	medal.custom_minimum_size = Vector2(MEDAL, MEDAL)
	medal.pivot_offset = Vector2(MEDAL, MEDAL) / 2.0
	medal.draw.connect(func() -> void:
		var center := medal.size / 2.0
		var radius := MEDAL / 2.0
		medal.draw_circle(center, radius + 10, Color(UiPalette.RANKED_GLORY_BORDER, 0.25), true, -1.0, true)
		medal.draw_circle(center, radius, UiPalette.RANKED_MEDAL_EDGE, true, -1.0, true)
		medal.draw_circle(center, radius - 8, UiPalette.RANKED_MEDAL, true, -1.0, true)
		medal.draw_circle(center + Vector2(-8, -10), radius - 30, Color(UiPalette.RANKED_MEDAL_LIGHT, 0.6), true, -1.0, true))
	var label := RankedUi.outlined("VS", 52, UiPalette.RANKED_GLORY_TEXT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	medal.add_child(label)
	return medal


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	return spacer


## As faixas deslizam dos lados, os Ecobeasts crescem um depois do outro e a medalha pula (RF-13).
func _play_entry() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var tween := create_tween().set_parallel(true)
	for index: int in _banners.size():
		var banner := _banners[index]
		var rest := banner.position.x
		banner.position.x = rest + (-size.x if index == 0 else size.x)
		tween.tween_property(banner, ^"position:x", rest, SLIDE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for index: int in _slots.size():
		var slot := _slots[index]
		slot.scale = Vector2.ZERO
		tween.tween_property(slot, ^"scale", Vector2.ONE, POP).set_delay(SLIDE * 0.5 + index * POP_GAP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_medal.scale = Vector2.ZERO
	tween.tween_property(_medal, ^"scale", Vector2.ONE, POP).set_delay(SLIDE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var bar := create_tween()
	bar.tween_property(_fill, ^"anchor_right", 1.0, MATCH_CARD_SECONDS)


func _process(delta: float) -> void:
	if _dots == null:
		return
	_dot_time += delta
	var count := int(_dot_time / DOTS_SECONDS) % 4
	_dots.text = "batalha" + ".".repeat(count)


func _on_timeout() -> void:
	if is_inside_tree():
		finished.emit()


func _exit_tree() -> void:
	if _timer != null and _timer.timeout.is_connected(_on_timeout):
		_timer.timeout.disconnect(_on_timeout)
