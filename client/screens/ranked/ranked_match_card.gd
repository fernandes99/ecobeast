class_name RankedMatchCard
extends Control
## O adversário encontrado (competitive/04 e 06): a faixa vermelha e o time dele em cima, a
## medalha VS com "Iniciando batalha..." e a barra dos 5 s no meio, e o seu time e a sua faixa
## azul embaixo. Sem botões: 5 s depois, a luta.

signal finished

const MATCH_CARD_SECONDS := 5.0
const DOTS_SECONDS := 0.4
const SLOT_ART := 168
const MEDAL := 150.0
const BAR_HEIGHT := 16.0
const BAR_WIDTH := 460.0
const SLIDE := 0.3
const POP := 0.18
const POP_GAP := 0.05
const TOP_SHADE := 0.6
const BOTTOM_SHADE := 0.45

var _timer: SceneTreeTimer = null
var _dots: Label
var _dot_time := 0.0
var _banners: Array[Control] = []
var _slots: Array[RankedSlot] = []
var _medal: Control
var _bar := Control.new()
var _ratio := 0.0
var _stake_win := 0
var _stake_loss := 0


func open(opponent: RankedOpponent, profile: RankedProfile, start := true) -> void:
	_stake_win = opponent.stake_win
	_stake_loss = opponent.stake_loss
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var back := RankedStyle.backdrop(self)
	var top := UiPalette.RANKED_ATTACKER.darkened(TOP_SHADE)
	var bottom := UiPalette.HUD_BLUE.darkened(BOTTOM_SHADE)
	back.texture = TeamShowcase._vertical([top, UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY_DEEP, bottom], [0.0, 0.44, 0.56, 1.0])
	var safe := SafeArea.new()
	safe.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(safe)
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right"]:
		margin.add_theme_constant_override(side, roundi(RankedStyle.SIDE))
	for side: StringName in [&"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 24)
	safe.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	margin.add_child(column)

	var shadow_text := "Domador sombra" if opponent.is_shadow else "Domador"
	_add_banner(column, _banner(opponent.name, shadow_text, opponent.glory, UiPalette.RANKED_ATTACKER))
	column.add_child(_team_row(opponent.team))
	column.add_child(_spacer())
	column.add_child(_middle())
	column.add_child(_spacer())
	column.add_child(_team_row(profile.team if profile != null else []))
	var me := Session.player.name if Session.player != null else ""
	_add_banner(column, _banner(me, "Você", profile.glory if profile != null else 0, UiPalette.HUD_BLUE_BRIGHT))

	if start:
		_timer = get_tree().create_timer(MATCH_CARD_SECONDS)
		_timer.timeout.connect(_on_timeout)
		_play_entry.call_deferred()


## Para a prévia: a barra parada no meio.
func freeze_at(seconds: float) -> void:
	set_process(false)
	_dot_time = seconds
	_ratio = seconds / MATCH_CARD_SECONDS
	_dots.text = "Iniciando batalha" + ".".repeat(int(seconds / DOTS_SECONDS) % 4)
	_bar.queue_redraw()


func _banner(title: String, caption: String, glory: int, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var body: Array[Color] = [color.darkened(0.2), color.darkened(0.55)]
	panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(color.lightened(0.25), body, 24.0, 7.0).with_margins(24, 14))
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	panel.add_child(row)
	var names := VBoxContainer.new()
	names.add_theme_constant_override(&"separation", -4)
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(names)
	var name_label := RankedStyle.label(title, 38)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.clip_text = true
	names.add_child(name_label)
	names.add_child(RankedStyle.label(caption, 19, Color(Color.WHITE, 0.75), true))
	row.add_child(RankedStyle.glory_pill(glory))
	return panel


func _add_banner(column: VBoxContainer, banner: Control) -> void:
	_banners.append(banner)
	column.add_child(banner)


func _team_row(team: Array[Dictionary]) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 2)
	for entry: Dictionary in team:
		var slot := RankedSlot.make(int(entry["species_id"]), int(entry["level"]), 0, false, SLOT_ART)
		_slots.append(slot)
		row.add_child(slot)
	return row


func _middle() -> VBoxContainer:
	var middle := VBoxContainer.new()
	middle.add_theme_constant_override(&"separation", 18)
	_medal = _make_medal()
	_medal.size_flags_horizontal = SIZE_SHRINK_CENTER
	middle.add_child(_medal)
	_dots = RankedStyle.label("Iniciando batalha", 28, UiPalette.HUD_ICE)
	_dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(_dots)
	middle.add_child(_stake_row())
	_bar.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_bar.size_flags_horizontal = SIZE_SHRINK_CENTER
	_bar.draw.connect(func() -> void:
		var track := Rect2(Vector2.ZERO, _bar.size)
		TeamRow.draw_bar(_bar, track, UiPalette.HUD_TRACK, 1.0)
		TeamRow.draw_bar(_bar, track, UiPalette.HUD_GOLD, _ratio))
	middle.add_child(_bar)
	return middle


## "Vitória +34 · Derrota −26": o que a luta vale, pela conta do servidor (ranked-ladder/03).
func _stake_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 8)
	row.add_child(RankedStyle.label("Vitória", 24, UiPalette.HUD_ICE, true))
	row.add_child(RankedStyle.label(RankedStyle.delta_text(_stake_win), 28, UiPalette.HUD_UP))
	row.add_child(RankedStyle.label("·", 24, UiPalette.HUD_DIM, true))
	row.add_child(RankedStyle.label("Derrota", 24, UiPalette.HUD_ICE, true))
	row.add_child(RankedStyle.label(RankedStyle.delta_text(-_stake_loss), 28, UiPalette.HUD_DOWN))
	return row


## A medalha dourada com o VS e os riscos de lado, que separam as duas metades.
func _make_medal() -> Control:
	var medal := Control.new()
	medal.custom_minimum_size = Vector2(MEDAL * 3.6, MEDAL)
	medal.pivot_offset = medal.custom_minimum_size / 2.0
	medal.draw.connect(func() -> void:
		var center := medal.size / 2.0
		var radius := MEDAL / 2.0
		for side: float in [-1.0, 1.0]:
			var start := center + Vector2(side * (radius + 14.0), 0.0)
			var end := center + Vector2(side * medal.size.x / 2.0, 0.0)
			medal.draw_line(start, end, Color(UiPalette.HUD_GOLD, 0.55), 4.0, true)
			medal.draw_line(start + Vector2(0, -12), end + Vector2(-side * 60.0, -12), Color(UiPalette.HUD_GOLD, 0.2), 2.0, true)
			medal.draw_line(start + Vector2(0, 12), end + Vector2(-side * 60.0, 12), Color(UiPalette.HUD_GOLD, 0.2), 2.0, true)
		medal.draw_circle(center, radius + 12.0, Color(UiPalette.HUD_GOLD, 0.22), true, -1.0, true)
		medal.draw_circle(center, radius, UiPalette.HUD_COIN_EDGE, true, -1.0, true)
		medal.draw_circle(center, radius - 5.0, UiPalette.HUD_COIN[2], true, -1.0, true)
		medal.draw_circle(center + Vector2(0, -4), radius - 11.0, UiPalette.HUD_COIN[1], true, -1.0, true)
		medal.draw_circle(center + Vector2(-14, -18), radius * 0.38, Color(UiPalette.HUD_COIN[0], 0.55), true, -1.0, true))
	var label := RankedStyle.label("VS", 64, UiPalette.HUD_BROWN)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	medal.add_child(label)
	return medal


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	return spacer


## As faixas deslizam dos lados, os Ecobeasts crescem um depois do outro e a medalha pula.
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


func _process(delta: float) -> void:
	if _dots == null:
		return
	_dot_time += delta
	_ratio = minf(_dot_time / MATCH_CARD_SECONDS, 1.0)
	_dots.text = "Iniciando batalha" + ".".repeat(int(_dot_time / DOTS_SECONDS) % 4)
	_bar.queue_redraw()


func _on_timeout() -> void:
	if is_inside_tree():
		finished.emit()


func _exit_tree() -> void:
	if _timer != null and _timer.timeout.is_connected(_on_timeout):
		_timer.timeout.disconnect(_on_timeout)
