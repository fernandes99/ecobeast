class_name PartyStack
extends Control
## A equipe da Home numa pilha (.specs/hub-start/19-party-stack.md): fechada, o Ecobeast da ilha
## na frente e os outros encavalados atrás, apagados; aberta, todos em coluna, com o nível.

signal featured(index: int)
signal opened

const CLOSED_PEEK := 30.0
const OPEN_STEP := 118.0
const BEHIND_SCALE := 0.78
const BEHIND_SHOWN := 3
const OPEN_SECONDS := 0.34
const CLOSE_SECONDS := 0.2
const OPEN_STAGGER := 0.035
const CLOSE_STAGGER := 0.02
const BADGE_DELAY := 0.12
const BADGE_STAGGER := 0.045
const AUTO_CLOSE_SECONDS := 4.0
const BACKDROP_PAD := 22.0
const BACKDROP_ALPHA := 0.62
const BACKDROP_EDGE_ALPHA := 0.35
const BACKDROP_EDGE := 2
const CLOSED_TINT := Color(0.5, 0.52, 0.6)
const OPEN_TINT := Color(0.8, 0.82, 0.88)

var is_open: bool = false
var left_margin: float = 0.0:
	set(value):
		left_margin = value
		_update_size()

var _bubbles: Array[PartyBubble] = []
var _count := 0
var _featured := 0
var _backdrop := Panel.new()
var _backdrop_tween: Tween = null
var _timer := Timer.new()
var _moves: Array[Tween] = []


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, BACKDROP_ALPHA)
	style.border_color = Color(UiPalette.HUD_BLUE_BRIGHT, BACKDROP_EDGE_ALPHA)
	style.set_border_width_all(BACKDROP_EDGE)
	style.set_corner_radius_all(int(PartyBubble.SIZE / 2.0 + BACKDROP_PAD))
	style.anti_aliasing = true
	_backdrop.add_theme_stylebox_override(&"panel", style)
	_backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	_backdrop.modulate.a = 0.0
	add_child(_backdrop)
	for index: int in Player.PARTY_SIZE:
		var bubble := PartyBubble.new()
		bubble.pressed.connect(_on_pressed.bind(index))
		add_child(bubble)
		_bubbles.append(bubble)
		_moves.append(null)
	_timer.one_shot = true
	_timer.wait_time = AUTO_CLOSE_SECONDS
	_timer.timeout.connect(close)
	add_child(_timer)
	resized.connect(_layout.bind(false))
	_update_size()


func set_party(party: Array[CreatureInstance], featured_index: int) -> void:
	_count = party.size()
	_featured = clampi(featured_index, 0, maxi(_count - 1, 0))
	for index: int in Player.PARTY_SIZE:
		var bubble := _bubbles[index]
		bubble.visible = index < _count
		bubble.set_creature(party[index] if index < _count else null)
	if _count == 0:
		is_open = false
	_layout(false)


func set_featured(index: int) -> void:
	_featured = index
	_layout(true)


func open() -> void:
	if is_open or _count == 0:
		return
	is_open = true
	opened.emit()
	_layout(true)
	_timer.start()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_timer.stop()
	_layout(true)


func _on_pressed(index: int) -> void:
	if not is_open:
		open()
		return
	if index == _featured:
		close()
		return
	_timer.start()
	featured.emit(index)


func _update_size() -> void:
	custom_minimum_size = Vector2(left_margin + PartyBubble.SIZE, PartyBubble.SIZE + CLOSED_PEEK * BEHIND_SHOWN)


## Fechada: o da ilha na frente, embaixo, e os outros atrás na ordem da equipe, subindo.
## Aberta: a ordem da equipe, o 1º embaixo.
func _layout(animate: bool) -> void:
	var order: Array[int] = []
	if is_open:
		for index: int in _count:
			order.append(index)
	elif _count > 0:
		order.append(_featured)
		for index: int in _count:
			if index != _featured:
				order.append(index)
	var base := size.y - PartyBubble.SIZE
	for slot: int in order.size():
		var bubble := _bubbles[order[slot]]
		var on_island := order[slot] == _featured
		var scale_to := 1.0
		var y := base - OPEN_STEP * slot
		var shown := true
		if not is_open and slot > 0:
			scale_to = BEHIND_SCALE
			y = base - CLOSED_PEEK * mini(slot, BEHIND_SHOWN) - PartyBubble.SIZE * (1.0 - BEHIND_SCALE)
			shown = slot <= BEHIND_SHOWN
		elif not is_open:
			y = base
		bubble.z_index = order.size() - slot + 1 if not is_open else 1
		var tint := Color.WHITE
		if not on_island:
			tint = OPEN_TINT if is_open else CLOSED_TINT
		var seconds := OPEN_SECONDS if is_open else CLOSE_SECONDS
		var delay := OPEN_STAGGER * slot if is_open else CLOSE_STAGGER * (order.size() - 1 - slot)
		bubble.set_look(tint, is_open and on_island, seconds if animate else 0.0)
		bubble.show_badge(is_open, BADGE_DELAY + BADGE_STAGGER * slot if is_open else 0.0, animate)
		var target := Vector2(left_margin, y)
		var index := order[slot]
		if _moves[index] != null:
			_moves[index].kill()
		if not animate:
			bubble.position = target
			bubble.scale = Vector2.ONE * scale_to
			bubble.modulate.a = 1.0 if shown else 0.0
			continue
		var tween := bubble.create_tween().set_parallel()
		_moves[index] = tween
		var ease_out := Tween.TRANS_BACK if is_open else Tween.TRANS_CUBIC
		tween.tween_property(bubble, "position", target, seconds).set_delay(delay).set_trans(ease_out).set_ease(Tween.EASE_OUT)
		tween.tween_property(bubble, "scale", Vector2.ONE * scale_to, seconds).set_delay(delay).set_trans(ease_out).set_ease(Tween.EASE_OUT)
		tween.tween_property(bubble, "modulate:a", 1.0 if shown else 0.0, seconds / 2.0).set_delay(delay)
	_place_backdrop(animate)


func _place_backdrop(animate: bool) -> void:
	var column := PartyBubble.SIZE + OPEN_STEP * maxi(_count - 1, 0)
	_backdrop.size = Vector2(PartyBubble.SIZE + BACKDROP_PAD * 2.0, column + BACKDROP_PAD * 2.0)
	_backdrop.position = Vector2(left_margin - BACKDROP_PAD, size.y + BACKDROP_PAD - _backdrop.size.y)
	_backdrop.pivot_offset = Vector2(_backdrop.size.x / 2.0, _backdrop.size.y)
	var wanted_scale := Vector2.ONE if is_open else Vector2(1.0, 0.3)
	var wanted_alpha := 1.0 if is_open else 0.0
	if _backdrop_tween != null:
		_backdrop_tween.kill()
	if not animate:
		_backdrop.scale = wanted_scale
		_backdrop.modulate.a = wanted_alpha
		return
	_backdrop_tween = create_tween().set_parallel()
	var seconds := OPEN_SECONDS if is_open else CLOSE_SECONDS
	_backdrop_tween.tween_property(_backdrop, "scale", wanted_scale, seconds).set_trans(Tween.TRANS_BACK if is_open else Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_backdrop_tween.tween_property(_backdrop, "modulate:a", wanted_alpha, seconds * 0.6)
