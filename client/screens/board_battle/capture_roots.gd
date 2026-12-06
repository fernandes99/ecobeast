class_name CaptureRoots
extends Node2D
## A captura no tabuleiro (.specs/capture/03-seed-roots.md e, os sons, 04-capture-sounds.md): a Semente cai aos pés do
## Ecobeast, as raízes o prendem, e ele tenta se soltar. Cada pixel do desenho é um pixel
## do tabuleiro, como os das folhas dos Ecobeasts. Uma instância fica atrás do corpo e outra
## na frente.

const SEED_ROWS: Array[String] = [
	"....gg..", "...gG...", "...oo...", "..oaao..", ".oahaao.",
	".oahaao.", ".oaaaao.", ".oaaado.", "..oddo..", "...oo...",
]
const SEED_PIXEL := 2.0
const SEED_LIFT := 6.0
const SEED_DROP := 26.0
## Os pontos de cada raiz: x em larguras do Ecobeast, y negativo em alturas (para cima) e
## positivo em larguras (para a frente, no chão); depois a grossura, o atraso e as folhas.
const FRONT_ROOTS: Array[Array] = [
	[[Vector2(-0.55, 0.05), Vector2(-0.6, -0.12), Vector2(-0.45, -0.24), Vector2(0.0, -0.18), Vector2(0.45, -0.24), Vector2(0.62, -0.32)], 2, 0.0, true],
	[[Vector2(0.5, 0.08), Vector2(0.58, -0.2), Vector2(0.42, -0.46), Vector2(0.0, -0.4), Vector2(-0.42, -0.46), Vector2(-0.6, -0.56), Vector2(-0.52, -0.62)], 2, 0.15, true],
	[[Vector2(-0.2, 0.1), Vector2(-0.45, 0.16), Vector2(-0.7, 0.12)], 2, 0.0, false],
	[[Vector2(0.25, 0.1), Vector2(0.55, 0.15), Vector2(0.78, 0.1)], 2, 0.05, false],
]
const BACK_ROOTS: Array[Array] = [
	[[Vector2(-0.3, -0.04), Vector2(-0.62, -0.3), Vector2(-0.7, -0.6), Vector2(-0.58, -0.78)], 3, 0.1, true],
	[[Vector2(0.3, -0.04), Vector2(0.65, -0.26), Vector2(0.72, -0.52), Vector2(0.62, -0.66)], 3, 0.2, false],
]
const BLOOM_ROOT := 1
## A altura de um Ecobeast das folhas; um maior, como o do front.png, tem raízes mais grossas.
const SHEET_HEIGHT := 45.0
const STEP := 0.01
const LEAVES: Array[float] = [0.55, 0.97]
const GROW_SPREAD := 0.8
const DIRT_WIDTH := 0.5
const DIRT_FLATTEN := 0.3
const DIRT_COLORS: Array[Color] = [UiPalette.CAPTURE_DIRT, UiPalette.CAPTURE_ROOT, UiPalette.CAPTURE_ROOT_LIGHT]

const START_WAIT := 0.2
const SEED_FADE := 0.2
const SEED_FALL := 0.45
const SEED_REST := 0.15
const SEED_SINK := 0.25
const GROW_TIME := 0.9
const GROW_REST := 0.4
const STRUGGLE_SHAKES := 5
const STRUGGLE_STEP := 0.05
const STRUGGLE_AMOUNT := 3.5
const BREAK_AMOUNT := 5.0
const STRUGGLE_REST := 0.45
const STRUGGLES := 3
const BREAK_TIME := 0.55
const HOP := 10.0
const HOP_UP := 0.15
const HOP_DOWN := 0.18
const GLOW_TIME := 0.3
const BLOOM_TIME := 0.5
const BLOOM_DELAY := 0.2
const RESULT_TIME := 1.4
const SOUND_PATH := "res://assets/sounds/capture/%s.wav"
const SUCCESS_TEXT := "Capturado!"
const FAILURE_TEXT := "Escapou!"

var grow := 0.0
var snap := 0.0
var bloom := 0.0
var glow := 0.0
var seed_drop := -1.0
var seed_alpha := 0.0
var seed_sink := 1.0

var _front := true
var _body: Node2D = null
var _width := 0.0
var _height := 0.0
var _thick := 1
var _roots: Array[Dictionary] = []


## Toca a captura em volta de `body`, o corpo do Ecobeast dentro de `token`, e espera até o
## fim. `say` sobe o texto do resultado. Capturado, as raízes ficam no Ecobeast.
static func play(token: Node2D, body: Node2D, width: float, height: float, success: bool, say: Callable) -> void:
	var back := CaptureRoots.new()
	var front := CaptureRoots.new()
	back._setup(body, width, height, false)
	front._setup(body, width, height, true)
	back.show_behind_parent = true
	token.add_child(back)
	token.add_child(front)
	var tree := token.get_tree()
	var tries := STRUGGLES if success else randi_range(1, STRUGGLES)

	await tree.create_timer(START_WAIT).timeout
	front.seed_drop = SEED_DROP
	_sound(token, "seed")
	var fall := token.create_tween().set_parallel()
	fall.tween_property(front, ^"seed_alpha", 1.0, SEED_FADE)
	fall.tween_property(front, ^"seed_drop", 0.0, SEED_FALL).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tree.create_timer(SEED_FALL + SEED_REST).timeout
	token.create_tween().tween_property(front, ^"seed_sink", 0.0, SEED_SINK)
	await tree.create_timer(SEED_SINK).timeout
	front.seed_drop = -1.0
	front._dirt(10)

	var roots := token.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	roots.tween_property(back, ^"grow", 1.0, GROW_TIME)
	_sound(token, "roots")
	roots.tween_property(front, ^"grow", 1.0, GROW_TIME)
	await tree.create_timer(GROW_TIME + GROW_REST).timeout

	for index: int in tries:
		var breaks := not success and index == tries - 1
		_sound(token, "struggle")
		await _struggle(token, body, breaks)
		if breaks:
			break
		front._dirt(4)
		await tree.create_timer(STRUGGLE_REST).timeout

	if success:
		_sound(token, "bloom")
		var hold := token.create_tween().set_parallel()
		hold.tween_property(back, ^"glow", 1.0, GLOW_TIME)
		hold.tween_property(front, ^"glow", 1.0, GLOW_TIME)
		hold.tween_property(front, ^"bloom", 1.0, BLOOM_TIME).set_delay(BLOOM_DELAY).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		say.call(SUCCESS_TEXT, UiPalette.HP_HIGH)
	else:
		_sound(token, "snap")
		front._dirt(12)
		var crack := token.create_tween().set_parallel()
		crack.tween_property(back, ^"snap", 1.0, BREAK_TIME)
		crack.tween_property(front, ^"snap", 1.0, BREAK_TIME)
		var rest_y := body.position.y
		var hop := token.create_tween()
		hop.tween_property(body, ^"position:y", rest_y - HOP, HOP_UP).set_ease(Tween.EASE_OUT)
		hop.tween_property(body, ^"position:y", rest_y, HOP_DOWN).set_ease(Tween.EASE_IN)
		say.call(FAILURE_TEXT, UiPalette.DANGER)
		await tree.create_timer(BREAK_TIME).timeout
		back.queue_free()
		front.queue_free()
	await tree.create_timer(RESULT_TIME).timeout


## Um tocador por som, filho do Ecobeast: some com ele, e os sons podem se sobrepor.
static func _sound(token: Node2D, sound_name: String) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = load(SOUND_PATH % sound_name) as AudioStream
	player.bus = AudioSettings.SFX_BUS
	player.finished.connect(player.queue_free)
	token.add_child(player)
	player.play()


static func _struggle(token: Node2D, body: Node2D, breaks: bool) -> void:
	var amount := BREAK_AMOUNT if breaks else STRUGGLE_AMOUNT
	var shake := token.create_tween()
	for _index: int in STRUGGLE_SHAKES:
		shake.tween_property(body, ^"position:x", amount, STRUGGLE_STEP)
		shake.tween_property(body, ^"position:x", -amount, STRUGGLE_STEP)
	shake.tween_property(body, ^"position:x", 0.0, STRUGGLE_STEP)
	await token.get_tree().create_timer(STRUGGLE_STEP * (STRUGGLE_SHAKES * 2 + 1)).timeout


func _setup(body: Node2D, width: float, height: float, front: bool) -> void:
	_body = body
	_width = width
	_height = height
	_front = front
	_thick = maxi(1, roundi(height / SHEET_HEIGHT))
	position = Vector2(0.0, body.position.y)
	for root: Array in FRONT_ROOTS if front else BACK_ROOTS:
		var points: Array[Vector2] = []
		for point: Vector2 in root[0]:
			points.append(Vector2(point.x * width, point.y * height if point.y < 0.0 else point.y * width))
		_roots.append({
			"points": points, "thick": root[1], "delay": root[2], "leaf": root[3],
			"dir": signf(points[-1].x - points[0].x),
		})


func _process(_delta: float) -> void:
	queue_redraw()


func _point(root: Dictionary, t: float) -> Vector2:
	var points: Array[Vector2] = root.points
	var last := points.size() - 1
	var at := clampf(t, 0.0, 1.0) * last
	var index := mini(int(at), last - 1)
	var u := at - index
	var p0 := points[maxi(index - 1, 0)]
	var p1 := points[index]
	var p2 := points[index + 1]
	var p3 := points[mini(index + 2, last)]
	var curve := 0.5 * (2.0 * p1 + (p2 - p0) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u * u + (3.0 * p1 - p0 - 3.0 * p2 + p3) * u * u * u)
	# O alto da raiz acompanha o corpo quando ele balança.
	var lift := clampf(-curve.y / maxf(_height, 1.0), 0.0, 1.0)
	return curve + Vector2(_body.position.x * lift, 0.0) + _break_offset(root, t)


func _break_offset(root: Dictionary, t: float) -> Vector2:
	if snap <= 0.0:
		return Vector2.ZERO
	var piece := floorf(t * 3.0)
	if piece == 0.0:
		return Vector2(0.0, snap * 2.0)
	return Vector2(float(root.dir) * snap * 8.0 * piece, snap * snap * 24.0 - snap * 8.0 * piece)


func _shown(root: Dictionary) -> float:
	return clampf((grow - float(root.delay)) / GROW_SPREAD, 0.0, 1.0)


func _stamp(at: Vector2, side: int, color: Color) -> void:
	side *= _thick
	draw_rect(Rect2((at - Vector2(side, side) / 2.0).round(), Vector2(side, side)), color)


func _draw() -> void:
	var alpha := 1.0 - snap
	if not _front and grow > 0.0:
		_draw_dirt(alpha)
	var tint := Color.WHITE.lerp(UiPalette.CAPTURE_GLOW, glow)
	for pass_index: int in 3:
		for root: Dictionary in _roots:
			_draw_root(root, pass_index, tint, alpha)
	if _front and bloom > 0.0:
		_draw_flower()
	if _front and seed_drop >= 0.0:
		_draw_seed()


func _draw_dirt(alpha: float) -> void:
	var rx := _width * DIRT_WIDTH * minf(1.0, grow * 2.0)
	var ry := maxf(1.0, rx * DIRT_FLATTEN)
	for row: int in range(-ceili(ry), ceili(ry) + 1):
		var half := roundf(rx * sqrt(maxf(0.0, 1.0 - pow(row / ry, 2.0))))
		draw_rect(Rect2(Vector2(-half, row), Vector2(half * 2.0, 1.0)), Color(UiPalette.CAPTURE_DIRT, UiPalette.CAPTURE_DIRT.a * alpha))


func _draw_root(root: Dictionary, pass_index: int, tint: Color, alpha: float) -> void:
	var shown := _shown(root)
	var t := 0.0
	while t <= shown:
		var at := _point(root, t)
		var side := maxi(1, roundi(lerpf(float(root.thick), 1.0, t * t)))
		match pass_index:
			0:
				_stamp(at, side + 2, Color(UiPalette.CAPTURE_OUTLINE, alpha))
			1:
				_stamp(at, side, Color(UiPalette.CAPTURE_ROOT * tint, alpha))
			2:
				if side >= 3:
					_stamp(at + Vector2(-0.5, -0.5), 1, Color(UiPalette.CAPTURE_ROOT_LIGHT * tint, alpha))
		t += STEP
	if pass_index != 2 or not root.leaf:
		return
	for leaf_t: float in LEAVES:
		if shown >= leaf_t:
			var at := _point(root, leaf_t) + Vector2(float(root.dir) * 2.0, -2.0)
			_stamp(at, 4, Color(UiPalette.CAPTURE_OUTLINE, alpha))
			_stamp(at, 2, Color(UiPalette.CAPTURE_LEAF, alpha))
			_stamp(at + Vector2(-0.5, -0.5), 1, Color(UiPalette.CAPTURE_LEAF_LIGHT, alpha))


func _draw_flower() -> void:
	var tip := _point(_roots[BLOOM_ROOT], 1.0).round() + Vector2(0, -3)
	var reach := roundf(lerpf(1.0, 2.0, bloom))
	var petals: Array[Vector2] = [Vector2(reach, 0), Vector2(-reach, 0), Vector2(0, reach), Vector2(0, -reach)]
	for offset: Vector2 in petals:
		_stamp(tip + offset, 4, UiPalette.CAPTURE_OUTLINE)
	for offset: Vector2 in petals:
		_stamp(tip + offset, 2, UiPalette.CAPTURE_PETAL)
	_stamp(tip + Vector2(-1, -1), 1, UiPalette.CAPTURE_PETAL_LIGHT)
	_stamp(tip, 2, UiPalette.CAPTURE_FLOWER_CORE)


func _draw_seed() -> void:
	var rows := SEED_ROWS.size()
	var top_left := Vector2(-SEED_ROWS[0].length() * SEED_PIXEL / 2.0, -rows * SEED_PIXEL + SEED_LIFT - seed_drop)
	for y: int in rows:
		if y < rows * (1.0 - seed_sink):
			continue
		var line := SEED_ROWS[y]
		for x: int in line.length():
			var key := line[x]
			if key != ".":
				var color: Color = UiPalette.CAPTURE_SEED[key]
				draw_rect(Rect2(top_left + Vector2(x, y) * SEED_PIXEL, Vector2.ONE * SEED_PIXEL), Color(color, seed_alpha))


func _dirt(count: int) -> void:
	for index: int in count:
		var crumb := ColorRect.new()
		crumb.color = DIRT_COLORS[index % DIRT_COLORS.size()]
		crumb.size = Vector2.ONE * float(1 + index % 2)
		crumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crumb.position = Vector2(randf_range(-10, 10), randf_range(-3, 1)).round()
		add_child(crumb)
		var fly := create_tween().set_parallel()
		fly.tween_property(crumb, ^"position", crumb.position + Vector2(randf_range(-14, 14), randf_range(-16, -6)), 0.35).set_ease(Tween.EASE_OUT)
		fly.tween_property(crumb, ^"modulate:a", 0.0, 0.45).set_delay(0.15)
		fly.finished.connect(crumb.queue_free)
