class_name VictoryResult
extends Control
## O fim de uma luta vencida ou de uma captura (board-battle/48), por cima do tabuleiro: a faixa,
## os raios e o confete, o XP de cada Ecobeast enchendo a barra, as moedas e o XP do Domador
## contando, e o Continuar. Tocar na tela adianta a animação; um nível subido a pausa até `resume()`.

signal continue_pressed
## A barra do Ecobeast `index` passou do fim pela última vez: a animação espera o `resume()`.
signal level_reached(index: int)
signal tamer_leveled

const COIN_TICK := preload("res://assets/sounds/victory/coin_tick.wav")
const COIN_TOTAL := preload("res://assets/sounds/victory/coin_total.wav")
const XP_TICK := preload("res://assets/sounds/victory/xp_tick.wav")
const LEVEL_UP := preload("res://assets/sounds/victory/level_up.wav")

const DIM_ALPHA := 0.86
const WIDTH := 656.0
const RIBBON := Vector2(560.0, 116.0)
const RIBBON_FONT := 64
const FACE := 88
const BUTTON_HEIGHT := 84.0
const VICTORY_TEXT := "VITÓRIA!"
const CAPTURE_TEXT := "CAPTURA!"
const CHAMPION_TEXT := "CAMPEÃO!"
const HERO_FACE := 150
const LEVEL_UP_TEXT := "SUBIU DE NÍVEL!"
const COINS_TEXT := "MOEDAS"
const TAMER_TEXT := "DOMADOR · NV %d"
const TAMER_UP_TEXT := "DOMADOR · NV %d → %d"
const ENERGY_UP_TEXT := " · +%d DE ENERGIA"
const CONTINUE_TEXT := "Continuar"

const POP := 0.25
const START_DELAY := 0.35
const FILL_SECONDS := 1.0
const MIN_FILL_SECONDS := 0.25
const LEVEL_PAUSE := 0.4
const COUNT_SECONDS := 0.9
const STEP_GAP := 0.2
const PULSE := 1.15
const SKIP_SPEED := 12.0
const TICK_MSEC := 55
const TICK_TOP_PITCH := 1.6

const RAY_COUNT := 14
const RAY_HALF_ANGLE := 0.09
const RAY_LENGTH := 1400.0
const RAY_ALPHA := 0.07
const RAY_SPIN := 0.06
const CONFETTI_COUNT := 46
const CONFETTI_SIZE := Vector2(12, 6)
const CONFETTI_FALL: Array[float] = [60.0, 140.0]
const CONFETTI_SWAY := 24.0
const CONFETTI_SPIN := 3.0

## Definidos antes do `open`: a palavra da faixa e o rosto grande embaixo dela (a captura).
var ribbon_text := VICTORY_TEXT
var hero_species_id := -1

var _ribbon := Control.new()
var _rays := Control.new()
var _confetti := Control.new()
var _pieces: Array[Dictionary] = []
var _ray_angle := 0.0
var _clock := 0.0
var _members: Array[Dictionary] = []
var _rows: Array[Dictionary] = []
var _coins := 0
var _coins_card: PanelContainer = null
var _coins_label: Label = null
var _tamer: TamerProgress = null
var _tamer_card: PanelContainer = null
var _tamer_label: Label = null
var _tamer_level: Label = null
var _ending: Array[Control] = []
var _continue: Button = null
var _tween: Tween = null
var _coin_tick := AudioStreamPlayer.new()
var _xp_tick := AudioStreamPlayer.new()
var _jingle := AudioStreamPlayer.new()
var _last_tick: Dictionary[AudioStreamPlayer, int] = {}


func open(headline: String, members: Array[Dictionary], coins: int, tamer: TamerProgress, highlights: Array[String], extra: Array[String]) -> void:
	_members = members
	_coins = coins
	_tamer = tamer if tamer != null and tamer.xp_gained > 0 else null
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	_rays.mouse_filter = MOUSE_FILTER_IGNORE
	_rays.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_rays.draw.connect(_draw_rays)
	add_child(_rays)
	var glow := TextureRect.new()
	glow.texture = TeamShowcase._radial(UiPalette.HUD_GOLD)
	TeamShowcase._stretch(glow)
	glow.mouse_filter = MOUSE_FILTER_IGNORE
	glow.anchor_bottom = 0.5
	add_child(glow)
	_confetti.mouse_filter = MOUSE_FILTER_IGNORE
	_confetti.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_confetti.draw.connect(_draw_confetti)
	add_child(_confetti)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 18)
	column.custom_minimum_size.x = WIDTH
	column.mouse_filter = MOUSE_FILTER_IGNORE
	center.add_child(column)

	_ribbon.custom_minimum_size = RIBBON
	_ribbon.size_flags_horizontal = SIZE_SHRINK_CENTER
	_ribbon.pivot_offset = RIBBON / 2.0
	_ribbon.draw.connect(func() -> void: RankedResult.draw_ribbon(_ribbon, true))
	var word := RankedStyle.label(ribbon_text, RIBBON_FONT, UiPalette.HUD_BROWN)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	word.offset_bottom = -10
	_ribbon.add_child(word)
	column.add_child(_ribbon)
	if hero_species_id >= 0:
		var hero := RankedStyle.face(hero_species_id, HERO_FACE)
		hero.size_flags_horizontal = SIZE_SHRINK_CENTER
		column.add_child(hero)
	var head := RankedStyle.label(headline, 26, UiPalette.HUD_ICE)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(head)

	if not members.is_empty():
		var team := RankedStyle.card(UiPalette.HUD_BLUE, 18)
		team.mouse_filter = MOUSE_FILTER_IGNORE
		column.add_child(team)
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override(&"separation", 14)
		team.add_child(rows)
		for member: Dictionary in members:
			rows.add_child(_member_row(member))

	var rewards := HBoxContainer.new()
	rewards.add_theme_constant_override(&"separation", 14)
	if _coins > 0:
		_coins_card = _coins_box()
		rewards.add_child(_coins_card)
	if _tamer != null:
		_tamer_card = _tamer_box()
		rewards.add_child(_tamer_card)
	if rewards.get_child_count() > 0:
		column.add_child(rewards)

	for line: String in highlights:
		var label := RankedStyle.label(line, 26, UiPalette.HUD_GOLD)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
		_ending.append(label)
	for line: String in extra:
		var label := RankedStyle.label(line, 21, UiPalette.HUD_DIM, true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
		_ending.append(label)
	var gap := Control.new()
	gap.custom_minimum_size.y = 4
	column.add_child(gap)
	_continue = RankedStyle.gold_button(CONTINUE_TEXT, BUTTON_HEIGHT, 30, false)
	_continue.pressed.connect(continue_pressed.emit)
	column.add_child(_continue)
	_ending.append(_continue)
	_coin_tick.stream = COIN_TICK
	_xp_tick.stream = XP_TICK
	for player: AudioStreamPlayer in [_coin_tick, _xp_tick, _jingle]:
		player.bus = AudioSettings.SFX_BUS
		player.max_polyphony = 2
		add_child(player)
	_scatter_confetti()
	_play.call_deferred()


func _process(delta: float) -> void:
	_clock += delta
	_ray_angle = wrapf(_ray_angle + RAY_SPIN * delta, 0.0, TAU)
	_rays.queue_redraw()
	for piece: Dictionary in _pieces:
		var at: Vector2 = piece["at"]
		at.y += float(piece["fall"]) * delta
		if at.y > size.y + CONFETTI_SIZE.x:
			at.y = -CONFETTI_SIZE.x
		piece["at"] = at
		piece["turn"] = float(piece["turn"]) + float(piece["spin"]) * delta
	_confetti.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var press := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	press = press or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	if press and _tween != null and _tween.is_running():
		_tween.set_speed_scale(SKIP_SPEED)
		accept_event()


## Continua a animação depois das telas de nível.
func resume() -> void:
	if _tween != null and _tween.is_valid():
		_tween.play()


## A linha de um Ecobeast que evoluiu ganha o rosto e o nome novos.
func set_member(index: int, species_id: int, display_name: String) -> void:
	var row := _rows[index]
	(row["face"] as CreatureFace).set_species(species_id)
	(row["name"] as Label).text = display_name


## O voltar do aparelho: adianta a animação e, no fim, vale o Continuar.
func go_back() -> void:
	if _tween != null and _tween.is_running():
		_tween.set_speed_scale(SKIP_SPEED)
	elif not _continue.disabled:
		continue_pressed.emit()


func _member_row(member: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	var face := RankedStyle.face(int(member["species_id"]), FACE)
	row.add_child(face)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override(&"separation", 6)
	row.add_child(info)
	var title := HBoxContainer.new()
	title.add_theme_constant_override(&"separation", 10)
	info.add_child(title)
	var name_label := RankedStyle.label(String(member["name"]), 28)
	title.add_child(name_label)
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override(&"panel", BattleHudStyle.pill())
	var level := RankedStyle.label("Nv. %d" % int(member["level_before"]), 20)
	pill.add_child(level)
	title.add_child(pill)
	var up := PanelContainer.new()
	var body: Array[Color] = [UiPalette.HUD_GOLD]
	up.add_theme_stylebox_override(&"panel", HudStyleBox.make(body, 14.0, 2.0).with_margins(10, 2))
	up.add_child(RankedStyle.label(LEVEL_UP_TEXT, 18, UiPalette.HUD_BROWN))
	up.modulate.a = 0.0
	title.add_child(up)
	var spacer := Control.new()
	spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	title.add_child(spacer)
	var xp := RankedStyle.label("+0 XP", 26, UiPalette.XP_LINE)
	title.add_child(xp)
	var line := XpLine.new(12)
	line.set_ratio(float(member["ratio_before"]))
	info.add_child(line)
	_rows.append({"line": line, "level": level, "up": up, "xp": xp, "face": face, "name": name_label})
	return row


func _coins_box() -> PanelContainer:
	var card := RankedStyle.card(UiPalette.HUD_GOLD, 16)
	card.mouse_filter = MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)
	row.add_child(ShopStyle.coin(64))
	var text := VBoxContainer.new()
	text.add_theme_constant_override(&"separation", -6)
	row.add_child(text)
	_coins_label = RankedStyle.label("+0", 46, UiPalette.HUD_COIN[0])
	text.add_child(_coins_label)
	text.add_child(RankedStyle.label(COINS_TEXT, 17, UiPalette.HUD_DIM, true))
	card.modulate.a = 0.0
	return card


func _tamer_box() -> PanelContainer:
	var card := RankedStyle.card(UiPalette.XP_LINE, 16)
	card.mouse_filter = MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", -6)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(column)
	_tamer_label = RankedStyle.label("+0 XP", 46, UiPalette.XP_LINE)
	column.add_child(_tamer_label)
	_tamer_level = RankedStyle.label(TAMER_TEXT % _tamer.level_before, 17, UiPalette.HUD_DIM, true)
	column.add_child(_tamer_level)
	for label: Label in [_tamer_label, _tamer_level]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.modulate.a = 0.0
	return card


## A sequência inteira numa animação só, para o toque poder adiantá-la (RF-07 e RF-08).
func _play() -> void:
	for node: Control in _ending:
		node.modulate.a = 0.0
	_continue.disabled = true
	_ribbon.scale = Vector2(0.4, 0.4)
	_tween = create_tween()
	_tween.tween_property(_ribbon, ^"scale", Vector2.ONE, POP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(START_DELAY)
	for index: int in _rows.size():
		_queue_member(index)
		_tween.tween_interval(STEP_GAP)
	if _coins_card != null:
		_queue_count(_coins_card, _coins_label, _coins, "+%d", _coin_tick)
		_tween.tween_callback(_play_jingle.bind(COIN_TOTAL))
	if _tamer_card != null:
		_queue_count(_tamer_card, _tamer_label, _tamer.xp_gained, "+%d XP", _xp_tick)
		if _tamer.level_after > _tamer.level_before:
			_tween.tween_callback(func() -> void:
				_tamer_level.text = TAMER_UP_TEXT % [_tamer.level_before, _tamer.level_after]
				if _tamer.energy_gained > 0:
					_tamer_level.text += ENERGY_UP_TEXT % _tamer.energy_gained
				_play_jingle(LEVEL_UP))
			_tween.tween_interval(LEVEL_PAUSE)
			_tween.tween_callback(_hold.bind(tamer_leveled.emit))
	for node: Control in _ending:
		_tween.parallel().tween_property(node, ^"modulate:a", 1.0, POP)
	_tween.tween_callback(func() -> void: _continue.disabled = false)


## A barra enche até o fim a cada nível subido, brilha, e recomeça do zero; o "+48 XP" conta junto.
func _queue_member(member_index: int) -> void:
	var member := _members[member_index]
	var row := _rows[member_index]
	var line: XpLine = row["line"]
	var xp_label: Label = row["xp"]
	var level_label: Label = row["level"]
	var up: Control = row["up"]
	var xp := int(member["xp"])
	var level_before := int(member["level_before"])
	var levels := int(member["level_after"]) - level_before
	var segments: Array[Vector2] = []
	var start := float(member["ratio_before"])
	for _level: int in levels:
		segments.append(Vector2(start, 1.0))
		start = 0.0
	segments.append(Vector2(start, float(member["ratio_after"])))
	var span := 0.0
	for segment: Vector2 in segments:
		span += segment.y - segment.x
	var done := 0.0
	for index: int in segments.size():
		var segment := segments[index]
		var length := segment.y - segment.x
		var from := done
		var share := length / span if span > 0.0 else 1.0
		_tween.tween_method(func(t: float) -> void:
			line.set_ratio(lerpf(segment.x, segment.y, t))
			xp_label.text = "+%d XP" % roundi(xp * (from + share * t))
			_tick(_xp_tick, from + share * t), 0.0, 1.0, maxf(FILL_SECONDS * length, MIN_FILL_SECONDS))
		done += share
		if index < segments.size() - 1:
			var reached := level_before + index + 1
			_tween.tween_callback(func() -> void:
				line.flash()
				level_label.text = "Nv. %d" % reached
				up.modulate.a = 1.0
				_play_jingle(LEVEL_UP)
				_pop(up))
			_tween.tween_interval(LEVEL_PAUSE)
			if index == segments.size() - 2:
				_tween.tween_callback(_hold.bind(level_reached.emit.bind(member_index)))
	_tween.tween_callback(func() -> void: xp_label.text = "+%d XP" % xp)


## Pausa a animação e avisa a tela da luta, que toca as telas de nível e chama `resume()`.
func _hold(notify: Callable) -> void:
	_tween.pause()
	notify.call()


func _queue_count(card: Control, label: Label, total: int, format: String, tick: AudioStreamPlayer) -> void:
	_tween.tween_property(card, ^"modulate:a", 1.0, POP)
	_tween.tween_method(func(value: float) -> void:
		label.text = format % roundi(value)
		_tick(tick, value / total), 0.0, float(total), COUNT_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_pop.bind(label))
	_tween.tween_interval(STEP_GAP)


## Um passo da contagem: no máximo um som a cada TICK_MSEC, mais agudo conforme ela avança.
func _tick(player: AudioStreamPlayer, progress: float) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tick.get(player, -TICK_MSEC) < TICK_MSEC:
		return
	_last_tick[player] = now
	player.pitch_scale = lerpf(1.0, TICK_TOP_PITCH, clampf(progress, 0.0, 1.0))
	player.play()


func _play_jingle(stream: AudioStream) -> void:
	_jingle.stream = stream
	_jingle.play()


func _pop(node: Control) -> void:
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2(PULSE, PULSE)
	create_tween().tween_property(node, ^"scale", Vector2.ONE, POP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _scatter_confetti() -> void:
	var colors: Array[Color] = [UiPalette.HUD_GOLD, UiPalette.HUD_COIN[0], UiPalette.XP_LINE, UiPalette.BATTLE_LOG_ENEMY, Color.WHITE]
	var screen := get_viewport_rect().size
	for index: int in CONFETTI_COUNT:
		_pieces.append({
			"at": Vector2(randf_range(0.0, screen.x), randf_range(-screen.y * 0.5, screen.y)),
			"fall": randf_range(CONFETTI_FALL[0], CONFETTI_FALL[1]),
			"phase": randf_range(0.0, TAU),
			"turn": randf_range(0.0, TAU),
			"spin": randf_range(-CONFETTI_SPIN, CONFETTI_SPIN),
			"color": colors[index % colors.size()],
		})


func _draw_confetti() -> void:
	for piece: Dictionary in _pieces:
		var at: Vector2 = piece["at"]
		at.x += sin(_clock * 2.0 + float(piece["phase"])) * CONFETTI_SWAY
		_confetti.draw_set_transform(at, float(piece["turn"]))
		_confetti.draw_rect(Rect2(-CONFETTI_SIZE / 2.0, CONFETTI_SIZE), piece["color"])
	_confetti.draw_set_transform(Vector2.ZERO)


func _draw_rays() -> void:
	var center := _ribbon.global_position + _ribbon.size / 2.0 - global_position
	var color := Color(UiPalette.HUD_GOLD, RAY_ALPHA)
	for index: int in RAY_COUNT:
		var angle := _ray_angle + TAU * index / RAY_COUNT
		var a := center + Vector2.from_angle(angle - RAY_HALF_ANGLE) * RAY_LENGTH
		var b := center + Vector2.from_angle(angle + RAY_HALF_ANGLE) * RAY_LENGTH
		_rays.draw_colored_polygon(PackedVector2Array([center, a, b]), color)
