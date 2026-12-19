class_name BoardView
extends Control

signal cell_tapped(cell: Vector2i)

const HEX_WIDTH := 96.0
const HEX_HEIGHT := 87.0
const STEP_X := 96.0
const STEP_Y := 63.0
const ROW_SHIFT := 48.0
const NO_FACING := -1
const CORNERS: Array[Vector2] = [
	Vector2(48, 0), Vector2(96, 24), Vector2(96, 63),
	Vector2(48, 87), Vector2(0, 63), Vector2(0, 24),
]
const GROUND_SCALE := HEX_WIDTH / HexMapView.TILE_SIZE.x
const DEFAULT_BIOME := "temperate"
const DEFAULT_HEIGHT := 1
## A sala na luta (arena-field/01): a laje de 32×29 vira o hexágono de 96×87.
const ROOM_SCALE := HEX_WIDTH / 32.0
const SLAB_PATH := "res://assets/interiors/slabs/%s.png"
## Cada quadro da folha da laje tem 36×33: a junta no primeiro, 2 px maior, e as lajes depois.
const SLAB_CELL := Vector2(36, 33)
const SLAB_GROW := 2.0
const SLAB_VARIANTS := 4
const LOW_DECORATIONS: Array[String] = [
	"tuft", "flowers", "pebbles", "fern", "moss", "dry_tuft", "fallen_branch", "dry_branch", "bleached_branch",
	"frozen_branch", "mushrooms", "clover", "wildflowers", "yellow_flowers", "desert_flower", "dune_grass", "shells", "starfish",
	"fallen_fruit", "mud_puddle", "moss_carpet", "dirt_mound", "ground_crack", "fallen_feathers", "bones", "lily_pad", "wreck_plank",
]
const LOW_DECORATION_DISTANCE := 1
const COVER_MARGIN := 2
const MAX_COVER_CELLS := 64
const OUTLINE_WIDTH := 3.0
const HEX_GAP := 3.0
const LIT_BORDER_WIDTH := 3.0
const ACTIVE_WIDTH := 4.0
const GLOW_WIDTH := 12.0
const GLOW_ALPHA := 0.35

const BATTLE_SPRITE_SCALE := 1.0
const FRONT_PATH := "res://assets/creatures/%s/front.png"
const FALLBACK_HEIGHT := 80.0
const FEET_Y := HEX_HEIGHT * 0.2
const SHADOW_COLOR := Color(0, 0, 0, 0.35)
const SHADOW_FLATTEN := 0.32
const BREATH_SECONDS := 1.6
const BREATH_STRETCH := 0.035
const STEP_SECONDS := 0.34
## Pedido do dono: o andar no tabuleiro mais rápido; o passo e as pernas aceleram juntos.
const WALK_SPEED_UP := 1.8
## O empurrão desliza mais depressa que o andar (creature-roles/05).
const SLIDE_SECONDS := 0.12
const HOP_HEIGHT := 12.0
const STATUS_GAP := 3.0
const CHIPS_GAP := 8.0
const NUMBER_FONT_SIZE := 22
const SUPER_FONT_SIZE := 26
const WEAK_FONT_SIZE := 18
const CRITICAL_FONT_SIZE := 28
const SUPER_CHEVRONS := 2
const WEAK_CHEVRONS := -1
const NUMBER_RISE := 22.0
## O dono já achou 1,2 s rápido demais.
const NUMBER_SECONDS := 1.5
const NUMBER_FADE_FROM := 0.5
const SIGN_HOLD := 0.5
const SIGN_TRAVEL_SECONDS := 0.35
const SIGN_STATUS_RISE := 18.0
const SIGN_END_SCALE := 0.8
const ATTACK_SHAKE_SECONDS := 0.25
## Protótipo do ritmo: o atacante avança em direção ao alvo e volta.
const LUNGE_DISTANCE := 22.0
## O avanço sem o efeito do fogo.
const DASH_SECONDS := 0.24
const LUNGE_OUT_SECONDS := 0.08
const LUNGE_BACK_SECONDS := 0.18
const NUMBER_POP := 1.8
const NUMBER_POP_SECONDS := 0.22
const ATTACK_SHAKE := 3.0
const HIT_SECONDS := 0.35
const HIT_SHAKE := 4.0
const HIT_BLINK_SECONDS := 0.07
const HIT_BLINK_ALPHA := 0.25
const SHAKES := 4
const VANISH_SECONDS := 0.3
## O pó do Teleporte (veilmoth-line/03), nas cores do Arcano.
const TELEPORT_DUST: Array[Color] = [Color("a99bff"), Color("7fe8ff"), Color("d4ccff")]
const DUST_COUNT := 12
const DUST_SIZE := 4.0
const DUST_RISE := 40.0
const DUST_SPREAD := 24.0
const COIN_PATH := "res://assets/ui/hud_icons/coin_pixel.png"
const COIN_SOUND := "res://assets/sounds/victory/coin_pop.wav"
const COIN_SIZE := 56.0
const COIN_RISE := 84.0
const COIN_SECONDS := 1.1
const COIN_SPINS := 2.0
const COIN_FADE_FROM := 0.55
const COIN_POP_UNTIL := 0.15
const COIN_POP_FROM := 0.6
const COIN_POP_PEAK := 1.15
const COIN_SPARKS: Array[Vector2] = [Vector2(-26.0, -18.0), Vector2(24.0, -6.0), Vector2(-14.0, 20.0)]
const COIN_SPARK_SIZE := 7.0
const COIN_SPARK_FROM := 0.35
const COIN_SPARK_UNTIL := 0.85
## O dono pediu o golpe mais lento, com tempo de ver: era 0,05.
const EFFECT_FRAME_SECONDS := 0.07
const EFFECT_SCALE := 1.5
const BERRY_SCALE := 1.0
const BERRY_ARC := 60.0
const BERRY_SECONDS := 0.5
const BERRY_HOP := 10.0
const BERRY_HOP_SECONDS := 0.12
const BERRY_SOUND := "res://assets/sounds/capture/berry_throw.wav"
const PROJECTILE_SECONDS_PER_CELL := 0.09
const PROJECTILE_TIP := 27.0 / 64.0


class Token:
	extends Node2D
	var side: String = ""
	var cell := Vector2i.ZERO
	var height := 0.0
	var shadow_radius := 0.0
	var body := Node2D.new()
	var sprite := Sprite2D.new()
	var bar: BoardHpBar = null
	var statuses: StatusIcons = null
	var aura: CreatureAura = null
	var chips: StageChips = null
	## A barra, os chips e os estados, fora do filtro da hora (day-night/02).
	var hud := Node2D.new()
	var speed := 1.0
	var breath: Tween = null
	var sheets: BattleSheets = null
	var facing := BoardView.NO_FACING
	var _sheet := ""
	var _row := 0
	var _elapsed := 0.0

	func play(sheet: String, row: int) -> void:
		if sheet == _sheet and row == _row:
			return
		_sheet = sheet
		_row = row
		_elapsed = 0.0
		sprite.texture = sheets.textures[sheet]
		sprite.hframes = sheets.columns(sheet)
		sprite.vframes = sheets.rows[sheet]
		sprite.frame_coords = Vector2i(0, row)

	func _process(delta: float) -> void:
		if sheets == null or _sheet == "":
			return
		_elapsed += delta * speed
		var count := sheets.frame_count(_sheet, _row)
		var frame := int(_elapsed / BattleSheets.FRAME_SECONDS[_sheet]) % count
		sprite.frame_coords = Vector2i(frame, _row)

	func set_speed(value: float) -> void:
		speed = value
		if breath != null:
			breath.set_speed_scale(value)

	func _draw() -> void:
		draw_set_transform(Vector2(0, BoardView.FEET_Y), 0.0, Vector2(1.0, BoardView.SHADOW_FLATTEN))
		draw_circle(Vector2.ZERO, shadow_radius, BoardView.SHADOW_COLOR)


## Quem usa diz quando o toque não vale, como depois de uma pinça ou de um arrasto.
var taps_blocked := Callable()
var _cells: Array[Vector2i] = []
var _ground := HexMapView.new()
var _ground_seed := 0
var _biome := DEFAULT_BIOME
var _zone := ""
var _height := DEFAULT_HEIGHT
var _outside: Array[Vector2i] = []
var _covered := Rect2()
var _overlay := Node2D.new()
var _ground_effects := GroundEffects.new()
## O chão do tabuleiro passa do retângulo dele até a borda da tela, em qualquer zoom.
const DAY_LIGHT_MARGIN := 4096.0

var _day_light := DayLightLayer.new()
var _weather := WeatherLayer.new()
var _marks: Dictionary[Vector2i, Color] = {}
var _lit: Dictionary[Vector2i, Color] = {}
var _tokens: Dictionary[String, Token] = {}
var _active_key: String = ""
var _origin := Vector2.ZERO
var _board_size := Vector2.ZERO
var _room: Interior = null
var _room_view: InteriorView = null
var _slabs := Node2D.new()
var _slab_texture: Texture2D = null


# Os três nascem antes de qualquer Ecobeast: quem é filho antes é desenhado antes.
func _init() -> void:
	_ground.fixed_scale = GROUND_SCALE
	_ground.allows_decoration = _allows_decoration
	add_child(_ground)
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	_ground_effects.board = self
	add_child(_ground_effects)
	_weather.margin = DAY_LIGHT_MARGIN
	_weather.strength_scale = 0.5
	_weather.fog_cap = 0.3
	_weather.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_weather)
	_day_light.margin = DAY_LIGHT_MARGIN
	add_child(_day_light)
	add_child(_weather.flash)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)


## A luta numa sala com campo: a sala parada, sem os NPCs, no lugar do chão de Explorar, e as
## lajes no tabuleiro, sem a luz da hora (arena-field/01). Chamado antes do `set_board`.
func set_room(interior: Interior) -> void:
	_room = interior
	_ground.visible = false
	_day_light.visible = false
	_day_light.process_mode = Node.PROCESS_MODE_DISABLED
	set_weather(0)
	_room_view = InteriorView.new()
	_room_view.scale = Vector2.ONE * ROOM_SCALE
	_room_view.show_interior(interior)
	add_child(_room_view)
	move_child(_room_view, 0)
	_slab_texture = load(SLAB_PATH % interior.field_slab) if ResourceLoader.exists(SLAB_PATH % interior.field_slab) else null
	if _slab_texture == null:
		push_warning("BoardView: sem a laje %s" % interior.field_slab)
	_slabs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_slabs.draw.connect(_draw_slabs)
	add_child(_slabs)
	move_child(_slabs, 1)


## O tempo preso no começo da luta (weather/04), na metade da força; 0 tira o tempo. Na sala
## com campo não há tempo.
func set_weather(weather_id: int) -> void:
	var on := weather_id > 0 and _room == null
	_weather.fixed_weather_id = weather_id if on else 0
	_weather.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	_weather.visible = false
	_weather.flash.visible = false
	if on:
		_weather.snap()


func set_board(cells: Array[Vector2i], biome: String = DEFAULT_BIOME, height: int = DEFAULT_HEIGHT, zone: String = "") -> void:
	_cells = cells
	_biome = biome
	_zone = zone
	_height = height
	_ground_seed = randi()
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for cell: Vector2i in cells:
		var corner := _raw_corner(cell)
		low = low.min(corner)
		high = high.max(corner + Vector2(HEX_WIDTH, HEX_HEIGHT))
	_origin = -low
	_board_size = high - low
	custom_minimum_size = _board_size
	if _room != null:
		_room_view.position = _origin - Vector2(_room.field_origin) * ROOM_SCALE
		_slabs.queue_redraw()
	for token: Token in _tokens.values():
		token.position = cell_center(token.cell)
	cover(Rect2(Vector2.ZERO, _board_size))


## Remonta o chão só quando a tela sai da área já montada; `ahead`, a área vista sem zoom,
## entra junto para o arrasto e a pinça seguintes não remontarem.
func cover_screen(ahead: Rect2 = Rect2()) -> void:
	var to_local := get_global_transform_with_canvas().affine_inverse()
	var screen := to_local * get_viewport_rect()
	if _covered.encloses(screen):
		return
	cover(screen.merge(ahead) if ahead.has_area() and ahead.is_finite() else screen)


func cover(area: Rect2) -> void:
	_covered = Rect2()
	if _cells.is_empty() or not area.is_finite():
		return
	if _room != null:
		_outside.clear()
		_covered = area
		_redraw()
		return
	if area.size.x > MAX_COVER_CELLS * STEP_X or area.size.y > MAX_COVER_CELLS * STEP_Y:
		push_error("BoardView: área de chão grande demais: %s" % area)
		return
	var map := ExplorationMap.new()
	map.map_seed = _ground_seed
	var first_row := floori((area.position.y - _origin.y) / STEP_Y) - COVER_MARGIN
	var last_row := ceili((area.end.y - _origin.y) / STEP_Y) + COVER_MARGIN
	_outside.clear()
	for row: int in range(first_row, last_row + 1):
		var shift := _origin.x + ROW_SHIFT * row
		for column: int in range(floori((area.position.x - shift) / STEP_X) - COVER_MARGIN, ceili((area.end.x - shift) / STEP_X) + COVER_MARGIN + 1):
			var tile := HexTile.new()
			tile.coord = Vector2i(column, row)
			tile.biome = _biome
			tile.zone = _zone
			tile.height = _height
			tile.variant = 1
			map.tiles[tile.coord] = tile
			if not _cells.has(tile.coord):
				_outside.append(tile.coord)
	# O mapa sobe cada hexágono pela altura do nível: aqui ele desce o mesmo tanto,
	# para a superfície cair na grade do tabuleiro.
	_ground.position = _origin + Vector2(0.0, HexMapView.LEVEL_HEIGHTS[_height] * GROUND_SCALE)
	_weather.set_view(_ground.position, GROUND_SCALE)
	_ground.set_map(map)
	_ground.build_all_rows()
	# O chão passa COVER_MARGIN hexágonos da área: a folga evita remontar por um arredondamento.
	_covered = area.grow(STEP_Y / 2.0)
	_redraw()


## O tamanho, sem escala, de um tabuleiro retangular de `columns × rows` (board-size/02).
static func rect_size(columns: int, rows: int) -> Vector2:
	return Vector2(columns * STEP_X + (ROW_SHIFT if rows > 1 else 0.0), (rows - 1) * STEP_Y + HEX_HEIGHT)


func board_size() -> Vector2:
	return _board_size


func set_marks(marks: Dictionary[Vector2i, Color], kinds: Dictionary[Vector2i, String] = {}, blocks: Dictionary[Vector2i, Color] = {}) -> void:
	_marks = marks
	_ground_effects.kinds = kinds
	_ground_effects.blocks = blocks
	_redraw()


func light(cells: Array[Vector2i], color: Color) -> void:
	_lit.clear()
	add_light(cells, color)


## Acende por cima do que já está aceso, como o triângulo sobre os vértices (board-battle/33).
func add_light(cells: Array[Vector2i], color: Color) -> void:
	for cell: Vector2i in cells:
		_lit[cell] = color
	_redraw()


func set_active(key: String) -> void:
	_active_key = key
	_redraw()


func cell_center(cell: Vector2i) -> Vector2:
	return _raw_corner(cell) + _origin + Vector2(HEX_WIDTH, HEX_HEIGHT) / 2.0


func cell_at(point: Vector2) -> Variant:
	var best: Variant = null
	var best_distance := INF
	for cell: Vector2i in _cells:
		var gap := point.distance_to(cell_center(cell))
		if gap < best_distance:
			best_distance = gap
			best = cell
	if best_distance > HEX_WIDTH / 2.0:
		return null
	return best


func has_token(key: String) -> bool:
	return _tokens.has(key)


func token_cell(key: String) -> Vector2i:
	return _tokens[key].cell


func place(key: String, side: String, species_id: int, hp: int, max_hp: int, cell: Vector2i) -> void:
	remove(key)
	var token := Token.new()
	token.side = side
	token.cell = cell
	token.position = cell_center(cell)
	var species := GameData.get_species(species_id)
	_dress(token, species.slug)
	token.body.position = Vector2(0, FEET_Y)
	token.body.add_child(token.sprite)
	token.add_child(token.body)
	token.aura = CreatureAura.new()
	token.aura.attach(token)
	_rest(token)

	token.bar = BoardHpBar.new()
	token.bar.size = BoardHpBar.SIZE
	token.bar.position = Vector2(-BoardHpBar.SIZE.x / 2.0, FEET_Y - token.height - BoardHpBar.SIZE.y - 6.0)
	token.bar.set_hp(hp, max_hp)
	token.hud.add_child(token.bar)
	token.chips = StageChips.new()
	token.chips.position = Vector2(0.0, FEET_Y + CHIPS_GAP)
	token.hud.add_child(token.chips)

	_tokens[key] = token
	add_child(token)
	move_child(token, _weather.get_index())
	add_child(token.hud)
	var follow := RemoteTransform2D.new()
	follow.update_rotation = false
	follow.update_scale = false
	token.add_child(follow)
	follow.remote_path = follow.get_path_to(token.hud)
	# Com as folhas, o idle já respira; só a pose de uma imagem parada precisa da escala.
	if token.sheets == null or token.sheets.frame_count(BattleSheets.IDLE, _rest_row(side)) <= 1:
		_breathe(token)
	_redraw()


func remove(key: String) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	_tokens.erase(key)
	token.hud.queue_free()
	token.queue_free()
	_redraw()


func set_hp(key: String, hp: int, max_hp: int) -> void:
	if _tokens.has(key):
		_tokens[key].bar.set_hp(hp, max_hp, true)


func set_shield(key: String, shield: int, max_hp: int) -> void:
	if _tokens.has(key):
		_tokens[key].bar.set_shield(shield, max_hp)


func snap(key: String, cell: Vector2i) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	token.cell = cell
	token.position = cell_center(cell)
	token.body.position = Vector2(0, FEET_Y)
	_rest(token)
	_redraw()


func walk(key: String, path: Array[Vector2i]) -> void:
	if not _tokens.has(key) or path.is_empty():
		return
	var token: Token = _tokens[key]
	var resting_speed := token.speed
	token.speed = resting_speed * WALK_SPEED_UP
	for cell: Vector2i in path:
		var target := cell_center(cell)
		_face(token, target - token.position)
		var step := create_tween().set_parallel()
		if token.sheets != null:
			step.tween_property(token, ^"position", target, token.sheets.step_seconds() / WALK_SPEED_UP)
		else:
			var seconds := STEP_SECONDS / WALK_SPEED_UP
			step.tween_property(token, ^"position", target, seconds)
			step.tween_method(func(t: float) -> void:
				token.body.position.y = FEET_Y - sin(t * PI) * HOP_HEIGHT, 0.0, 1.0, seconds)
		await step.finished
		token.cell = cell
		_redraw()
	token.speed = resting_speed
	token.body.position = Vector2(0, FEET_Y)
	_rest(token)


## Empurrado ou puxado (creature-roles/05): desliza sem virar nem pular.
func slide_along(key: String, path: Array[Vector2i]) -> void:
	if not _tokens.has(key) or path.is_empty():
		return
	var token: Token = _tokens[key]
	for cell: Vector2i in path:
		var step := create_tween()
		step.tween_property(token, ^"position", cell_center(cell), SLIDE_SECONDS).set_ease(Tween.EASE_OUT)
		await step.finished
		token.cell = cell
		_redraw()


func float_number(key: String, text: String, color: Color) -> void:
	if _tokens.has(key):
		_float(BattlePopup.number(text, NUMBER_FONT_SIZE, color), _tokens[key])


## O número sem palavras (board-battle/50): `efficacy` é "super", "weak" ou vazio.
func float_damage(key: String, amount: int, efficacy: String, critical: bool) -> void:
	if not _tokens.has(key):
		return
	var text := "-%d" % amount
	var popup: BattlePopup
	match efficacy:
		"super":
			popup = BattlePopup.number(text, CRITICAL_FONT_SIZE if critical else SUPER_FONT_SIZE, UiPalette.TEXT if critical else UiPalette.HUD_GOLD, SUPER_CHEVRONS, UiPalette.HUD_GOLD, critical)
		"weak":
			popup = BattlePopup.number(text, CRITICAL_FONT_SIZE if critical else WEAK_FONT_SIZE, UiPalette.TEXT if critical else UiPalette.HUD_DIM, WEAK_CHEVRONS, UiPalette.HUD_DIM, critical)
		_:
			popup = BattlePopup.number(text, CRITICAL_FONT_SIZE if critical else NUMBER_FONT_SIZE, UiPalette.TEXT, 0, UiPalette.TEXT, critical)
	_float(popup, _tokens[key])


func float_heal(key: String, amount: int) -> void:
	float_number(key, "+%d" % amount, UiPalette.HP_HIGH)


func _float(popup: BattlePopup, token: Token) -> void:
	add_child(popup)
	var start := _above_bar(token, popup.size)
	popup.position = start
	_pop(popup, NUMBER_POP)
	var rise := create_tween()
	rise.tween_method(func(t: float) -> void:
		popup.position = start + Vector2(0.0, -t * NUMBER_RISE)
		popup.modulate.a = 1.0 - clampf((t - NUMBER_FADE_FROM) / (1.0 - NUMBER_FADE_FROM), 0.0, 1.0), 0.0, 1.0, NUMBER_SECONDS)
	rise.finished.connect(popup.queue_free)


func _above_bar(token: Token, popup_size: Vector2) -> Vector2:
	return token.position + Vector2(-popup_size.x / 2.0, token.bar.position.y - popup_size.y)


func _pop(node: Control, from: float) -> void:
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2.ONE * from
	var pop := create_tween().bind_node(node)
	pop.tween_property(node, ^"scale", Vector2.ONE, NUMBER_POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A pílula do atributo desce até os chips; a do estado sobe até os ícones de estado.
func float_sign(key: String, battle_sign: BattleSign) -> void:
	if not _tokens.has(key) or battle_sign == null:
		return
	var token: Token = _tokens[key]
	var popup := BattlePopup.chip(battle_sign.stat, battle_sign.text, battle_sign.arrows, battle_sign.color)
	add_child(popup)
	var start := _above_bar(token, popup.size)
	popup.position = start
	_pop(popup, NUMBER_POP)
	var target := start + Vector2(0.0, -SIGN_STATUS_RISE)
	if not battle_sign.stat.is_empty():
		target = token.position + token.chips.position + Vector2(-popup.size.x / 2.0, 0.0)
	var travel := create_tween().bind_node(popup)
	travel.tween_interval(SIGN_HOLD)
	travel.tween_property(popup, ^"position", target, SIGN_TRAVEL_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	travel.parallel().tween_property(popup, ^"modulate:a", 0.0, SIGN_TRAVEL_SECONDS).set_ease(Tween.EASE_IN)
	travel.parallel().tween_property(popup, ^"scale", Vector2.ONE * SIGN_END_SCALE, SIGN_TRAVEL_SECONDS)
	travel.finished.connect(popup.queue_free)


func attack_shake(key: String) -> void:
	if _tokens.has(key):
		await _shake(_tokens[key], ATTACK_SHAKE, ATTACK_SHAKE_SECONDS)


## Avança na direção do alvo e volta; espera só a ida, para o golpe sair no fim do avanço.
func lunge(key: String, toward: Vector2) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	var direction := toward - token.position
	if direction.length() < 1.0:
		await attack_shake(key)
		return
	_face(token, direction)
	var rest := Vector2(0, FEET_Y)
	var lunge_tween := create_tween().bind_node(token)
	lunge_tween.tween_property(token.body, ^"position", rest + direction.normalized() * LUNGE_DISTANCE, LUNGE_OUT_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lunge_tween.tween_property(token.body, ^"position", rest, LUNGE_BACK_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lunge_tween.finished.connect(_rest.bind(token))
	await get_tree().create_timer(LUNGE_OUT_SECONDS).timeout


func hit(key: String) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	var blink := create_tween().set_loops(roundi(HIT_SECONDS / (HIT_BLINK_SECONDS * 2.0)))
	blink.bind_node(token)
	blink.tween_property(token.sprite, ^"self_modulate:a", HIT_BLINK_ALPHA, 0.0)
	blink.tween_interval(HIT_BLINK_SECONDS)
	blink.tween_property(token.sprite, ^"self_modulate:a", 1.0, 0.0)
	blink.tween_interval(HIT_BLINK_SECONDS)
	await _shake(token, HIT_SHAKE, HIT_SECONDS)
	if is_instance_valid(token):
		token.sprite.self_modulate.a = 1.0


## `fx` vem do `SkillFx.of`: vazio, o efeito do kit antigo; com dados, o do PVFX Foundry,
## que cresce com o Ecobeast como os estados e espelha em volta do pivô (board-battle/55).
func play_effect(key: String, texture: Texture2D, mirrored: bool, flipped: bool = false, fx: Dictionary = {}) -> void:
	if not _tokens.has(key) or texture == null:
		return
	var token: Token = _tokens[key]
	var effect := Sprite2D.new()
	effect.texture = texture
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var seconds := EFFECT_FRAME_SECONDS
	if fx.is_empty():
		effect.hframes = maxi(1, roundi(texture.get_width() / float(texture.get_height())))
		effect.flip_h = mirrored
		effect.flip_v = flipped
		effect.scale = Vector2.ONE * EFFECT_SCALE
		effect.position = _body_middle(token)
	else:
		var fx_scale := CreatureAura.scale_for(token.height)
		effect.hframes = maxi(1, roundi(texture.get_width() / float((fx["size"] as Vector2i).x)))
		effect.centered = false
		effect.offset = -(fx["pivot"] as Vector2)
		effect.scale = Vector2(-fx_scale if mirrored else fx_scale, -fx_scale if flipped else fx_scale)
		effect.position = _fx_anchor(token, fx["anchor"], mirrored).round()
		seconds = (fx["ms"] as int) / 1000.0
	add_child(effect)
	for frame: int in effect.hframes:
		effect.frame = frame
		await get_tree().create_timer(seconds).timeout
	effect.queue_free()


## O olho fica na frente do corpo, do lado para onde o Ecobeast olha.
func _fx_anchor(token: Token, anchor: SkillFx.Anchor, mirrored: bool) -> Vector2:
	match anchor:
		SkillFx.Anchor.HEAD:
			return token.position + Vector2(0.0, FEET_Y - token.height - 2.0)
		SkillFx.Anchor.FEET:
			return token.position + Vector2(0.0, FEET_Y)
		SkillFx.Anchor.EYE:
			var side := -1.0 if mirrored else 1.0
			return token.position + Vector2(side * token.shadow_radius * 0.6, FEET_Y - token.height * 0.8)
	return _body_middle(token)


func fly_projectile(from_key: String, cells: Array[Vector2i], texture: Texture2D) -> void:
	if not _tokens.has(from_key) or cells.is_empty() or texture == null:
		return
	var shooter: Token = _tokens[from_key]
	var start := _body_middle(shooter)
	var end := cell_center(cells[-1]) + Vector2(0.0, FEET_Y - shooter.height / 2.0)
	for token: Token in _tokens.values():
		if token.cell == cells[-1]:
			end = _body_middle(token)
	var spark := Sprite2D.new()
	spark.texture = texture
	spark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spark.hframes = maxi(1, roundi(texture.get_width() / float(texture.get_height())))
	spark.offset = Vector2(-texture.get_height() * PROJECTILE_TIP, 0.0)
	spark.scale = Vector2.ONE * EFFECT_SCALE
	spark.rotation = (end - start).angle()
	spark.position = start
	add_child(spark)
	var seconds := PROJECTILE_SECONDS_PER_CELL * cells.size()
	create_tween().tween_property(spark, ^"position", end, seconds)
	# Os quadros contam o tempo com um timer, como o efeito: o voo nunca fica preso.
	var elapsed := 0.0
	var frame := 0
	while elapsed < seconds:
		spark.frame = frame % spark.hframes
		frame += 1
		var step := minf(EFFECT_FRAME_SECONDS, seconds - elapsed)
		await get_tree().create_timer(step).timeout
		elapsed += step
	spark.queue_free()


func _body_middle(token: Token) -> Vector2:
	return token.position + Vector2(0.0, FEET_Y - token.height / 2.0)


func set_statuses(key: String, slugs: Array[String]) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	if token.statuses == null:
		token.statuses = StatusIcons.new()
		token.hud.add_child(token.statuses)
	token.statuses.position = Vector2(
		token.bar.position.x + token.bar.size.x / 2.0,
		token.bar.position.y - BoardHpBar.SHIELD_HEIGHT - StatusIcons.RADIUS - StatusIcons.OUTLINE - STATUS_GAP,
	)
	token.statuses.slugs = slugs.duplicate()
	token.aura.effects = slugs.duplicate()


func set_stages(key: String, stages: Dictionary) -> void:
	if _tokens.has(key):
		_tokens[key].chips.stages = stages.duplicate()


func token_position(key: String) -> Variant:
	if not _tokens.has(key):
		return null
	return _tokens[key].position


func _shake(token: Token, amount: float, seconds: float) -> void:
	var shake := create_tween()
	shake.bind_node(token)
	var step := seconds / (SHAKES * 2.0)
	for _index: int in SHAKES:
		shake.tween_property(token.body, ^"position:x", amount, step)
		shake.tween_property(token.body, ^"position:x", -amount, step)
	shake.tween_property(token.body, ^"position:x", 0.0, step / 2.0)
	# Um timer, e não o fim do Tween: se o Ecobeast sair do tabuleiro, o Tween morre sem
	# avisar, e a luta ficaria esperando para sempre.
	await get_tree().create_timer(seconds + step / 2.0).timeout


## A Fruta voa num arco até o selvagem, que dá um pulinho ao comer (berries/02).
func throw_berry(from_key: String, to_key: String, texture: Texture2D) -> void:
	if not _tokens.has(from_key) or not _tokens.has(to_key) or texture == null:
		return
	var target: Token = _tokens[to_key]
	var start := _body_middle(_tokens[from_key])
	var end := _body_middle(target)
	var fruit := Sprite2D.new()
	fruit.texture = texture
	fruit.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fruit.scale = Vector2.ONE * BERRY_SCALE
	fruit.position = start
	add_child(fruit)
	_play_sound(BERRY_SOUND)
	var lift := maxf(BERRY_ARC, absf(end.x - start.x) * 0.35)
	var flight := create_tween()
	flight.tween_method(func(t: float) -> void:
		fruit.position = start.lerp(end, t) - Vector2(0.0, lift * 4.0 * t * (1.0 - t))
		fruit.rotation = t * TAU, 0.0, 1.0, BERRY_SECONDS)
	await get_tree().create_timer(BERRY_SECONDS).timeout
	fruit.queue_free()
	var hop := create_tween()
	hop.bind_node(target)
	hop.tween_property(target.body, ^"position:y", -BERRY_HOP, BERRY_HOP_SECONDS)
	hop.tween_property(target.body, ^"position:y", 0.0, BERRY_HOP_SECONDS)
	await get_tree().create_timer(BERRY_HOP_SECONDS * 2.0).timeout


## A Semente e as raízes no hexágono do Ecobeast (capture/03); espera até o resultado.
func capture(key: String, success: bool) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	await CaptureRoots.play(token, token.body, token.shadow_radius * 2.0, token.height, success,
		func(text: String, color: Color) -> void: float_number(key, text, color))


func vanish(key: String, coin: bool) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	create_tween().tween_property(token, ^"modulate:a", 0.0, VANISH_SECONDS)
	create_tween().tween_property(token.hud, ^"modulate:a", 0.0, VANISH_SECONDS)
	await get_tree().create_timer(VANISH_SECONDS).timeout
	var middle := _body_middle(token)
	remove(key)
	if coin:
		_pop_coin(middle)


## Some no hexágono de origem e aparece no destino, com o pó subindo nos dois.
func teleport(key: String, cell: Vector2i) -> void:
	if not _tokens.has(key):
		return
	var token: Token = _tokens[key]
	_puff(_body_middle(token))
	await _fade_token(token, 0.0)
	snap(key, cell)
	_puff(_body_middle(token))
	await _fade_token(token, 1.0)


## O avanço (starter-skills/07): o Ecobeast desliza até o fim do caminho junto com a cabeça do
## fogo. A base das chamas segue a reta da saída até a chegada, e elas ficam em pé: o eixo x
## do efeito vira a reta, e o y continua para baixo. Volta na chegada, com o fogo ainda sumindo.
func dash(key: String, path: Array[Vector2i], texture: Texture2D, fx: Dictionary) -> void:
	if not _tokens.has(key) or path.is_empty():
		return
	var token: Token = _tokens[key]
	var start := token.position
	var end := cell_center(path[-1])
	var seconds := DASH_SECONDS
	if texture != null and not fx.is_empty():
		seconds = (fx["ms"] as int) / 1000.0 * (fx["head_frames"] as int)
		_burn_trail(token, start, end, texture, fx)
	_face(token, end - start)
	var slide := create_tween().bind_node(token)
	slide.tween_property(token, ^"position", end, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await slide.finished
	token.cell = path[-1]
	token.body.position = Vector2(0, FEET_Y)
	_rest(token)
	_redraw()


func _burn_trail(token: Token, start: Vector2, end: Vector2, texture: Texture2D, fx: Dictionary) -> void:
	var frame_size: Vector2i = fx["size"]
	var pivot: Vector2 = fx["pivot"]
	var span: Vector2 = fx["span"]
	var line := end - start
	var height := CreatureAura.scale_for(token.height)
	var effect := Sprite2D.new()
	effect.texture = texture
	effect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.hframes = maxi(1, roundi(texture.get_width() / float(frame_size.x)))
	effect.centered = false
	effect.offset = -pivot
	var x_axis := line / (span.y - span.x)
	var feet := Vector2(0.0, FEET_Y)
	effect.transform = Transform2D(x_axis, Vector2(0.0, height), start + feet + x_axis * (pivot.x - span.x))
	add_child(effect)
	var frames := create_tween().bind_node(effect)
	for frame: int in effect.hframes:
		frames.tween_callback(effect.set_frame.bind(frame))
		frames.tween_interval((fx["ms"] as int) / 1000.0)
	frames.tween_callback(effect.queue_free)


func _fade_token(token: Token, alpha: float) -> void:
	create_tween().tween_property(token, ^"modulate:a", alpha, VANISH_SECONDS)
	create_tween().tween_property(token.hud, ^"modulate:a", alpha, VANISH_SECONDS)
	await get_tree().create_timer(VANISH_SECONDS).timeout


func _puff(at: Vector2) -> void:
	for index: int in DUST_COUNT:
		var dust := ColorRect.new()
		dust.color = TELEPORT_DUST[index % TELEPORT_DUST.size()]
		dust.size = Vector2.ONE * DUST_SIZE
		dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var start := at + Vector2(randf_range(-DUST_SPREAD, DUST_SPREAD), randf_range(-DUST_SPREAD, DUST_SPREAD) * 0.6).round()
		dust.position = start
		add_child(dust)
		var rise := create_tween().set_parallel()
		rise.tween_property(dust, ^"position:y", start.y - DUST_RISE, VANISH_SECONDS * 2.0)
		rise.tween_property(dust, ^"modulate:a", 0.0, VANISH_SECONDS * 2.0)
		rise.finished.connect(dust.queue_free)


func _pop_coin(at: Vector2) -> void:
	var coin := Sprite2D.new()
	coin.texture = load(COIN_PATH) as Texture2D
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var coin_scale := COIN_SIZE / coin.texture.get_height()
	coin.position = at
	add_child(coin)
	var sparks: Array[Polygon2D] = []
	for offset: Vector2 in COIN_SPARKS:
		var spark := Polygon2D.new()
		spark.polygon = _star(COIN_SPARK_SIZE)
		spark.color = UiPalette.HUD_COIN[0]
		spark.visible = false
		add_child(spark)
		sparks.append(spark)
	_play_sound(COIN_SOUND)
	var rise := create_tween()
	rise.tween_method(func(t: float) -> void:
		coin.position = at - Vector2(0.0, COIN_RISE * (1.0 - pow(1.0 - minf(t * 1.25, 1.0), 3.0)))
		coin.scale = Vector2(cos(t * TAU * COIN_SPINS), 1.0) * coin_scale * _coin_pop(t)
		coin.modulate.a = 1.0 - clampf((t - COIN_FADE_FROM) / (1.0 - COIN_FADE_FROM), 0.0, 1.0)
		var middle := (COIN_SPARK_FROM + COIN_SPARK_UNTIL) / 2.0
		var glow := clampf(1.0 - absf(t - middle) / (middle - COIN_SPARK_FROM), 0.0, 1.0)
		for index: int in sparks.size():
			sparks[index].visible = glow > 0.0
			sparks[index].position = coin.position + COIN_SPARKS[index]
			sparks[index].scale = Vector2.ONE * glow
			sparks[index].modulate.a = glow, 0.0, 1.0, COIN_SECONDS)
	rise.finished.connect(func() -> void:
		coin.queue_free()
		for spark: Polygon2D in sparks:
			spark.queue_free())


## Nasce pequena, passa do tamanho e volta a ele, no dobro do tempo de crescer.
func _coin_pop(t: float) -> float:
	if t < COIN_POP_UNTIL:
		return lerpf(COIN_POP_FROM, COIN_POP_PEAK, t / COIN_POP_UNTIL)
	return lerpf(COIN_POP_PEAK, 1.0, minf((t - COIN_POP_UNTIL) / COIN_POP_UNTIL, 1.0))


func _star(radius: float) -> PackedVector2Array:
	var waist := radius * 0.25
	return PackedVector2Array([
		Vector2(0.0, -radius), Vector2(waist, -waist), Vector2(radius, 0.0), Vector2(waist, waist),
		Vector2(0.0, radius), Vector2(-waist, waist), Vector2(-radius, 0.0), Vector2(-waist, -waist),
	])


func _play_sound(path: String) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = load(path) as AudioStream
	sound.bus = AudioSettings.SFX_BUS
	sound.finished.connect(sound.queue_free)
	add_child(sound)
	sound.play()

func fade(key: String) -> void:
	if _tokens.has(key):
		create_tween().tween_property(_tokens[key], ^"modulate:a", 0.3, 0.3)
		create_tween().tween_property(_tokens[key].hud, ^"modulate:a", 0.3, 0.3)


func _redraw() -> void:
	_overlay.queue_redraw()


func _draw_overlay() -> void:
	var active: Variant = null
	if _tokens.has(_active_key):
		active = _tokens[_active_key].cell
	var enemy_active := _tokens.has(_active_key) and _tokens[_active_key].side == "enemy"
	for cell: Vector2i in _outside:
		_overlay.draw_colored_polygon(_polygon(cell), UiPalette.BOARD_OUTSIDE)
	# Na sala, a junta das lajes já é a borda do campo.
	if _room == null:
		for cell: Vector2i in _cells:
			var corners := _polygon(cell)
			for edge: int in HexTransitions.NEIGHBORS.size():
				if not _cells.has(cell + HexTransitions.NEIGHBORS[edge]):
					_overlay.draw_line(corners[edge], corners[(edge + 1) % corners.size()], UiPalette.BOARD_EDGE, OUTLINE_WIDTH, true)
	for cell: Vector2i in _cells:
		var points := _polygon(cell, HEX_GAP)
		if _marks.has(cell):
			_overlay.draw_colored_polygon(points, _marks[cell])
		if _lit.has(cell):
			_overlay.draw_colored_polygon(points, _lit[cell])
			_overlay.draw_polyline(_closed(points), Color(_lit[cell], 1.0).lightened(0.25), LIT_BORDER_WIDTH, true)
	if active != null:
		var points := _polygon(active, HEX_GAP)
		var glow := UiPalette.BOARD_ACTIVE_ENEMY_GLOW if enemy_active else UiPalette.BOARD_ACTIVE_GLOW
		_overlay.draw_colored_polygon(points, UiPalette.BOARD_ACTIVE_ENEMY_CELL if enemy_active else UiPalette.BOARD_ACTIVE_CELL)
		_overlay.draw_polyline(_closed(points), Color(glow, GLOW_ALPHA), GLOW_WIDTH, true)
		_overlay.draw_polyline(_closed(points), glow, ACTIVE_WIDTH, true)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var outline := points.duplicate()
	outline.append(points[0])
	return outline


func _on_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse == null or mouse.button_index != MOUSE_BUTTON_LEFT or mouse.pressed or (taps_blocked.is_valid() and taps_blocked.call()):
		return
	var cell: Variant = cell_at(mouse.position)
	if cell != null:
		cell_tapped.emit(cell)


func _draw_slabs() -> void:
	if _slab_texture == null:
		return
	var slab_size := SLAB_CELL * ROOM_SCALE
	var lift := Vector2.ONE * SLAB_GROW * ROOM_SCALE
	for cell: Vector2i in _cells:
		_slabs.draw_texture_rect_region(_slab_texture, Rect2(_raw_corner(cell) + _origin - lift, slab_size), Rect2(Vector2.ZERO, SLAB_CELL))
	for cell: Vector2i in _cells:
		var column := cell.x + floori(cell.y / 2.0)
		var variant := (column * 7 + cell.y * 13) % SLAB_VARIANTS + 1
		_slabs.draw_texture_rect_region(_slab_texture, Rect2(_raw_corner(cell) + _origin - lift, slab_size), Rect2(Vector2(SLAB_CELL.x * variant, 0.0), SLAB_CELL))


func _raw_corner(cell: Vector2i) -> Vector2:
	return Vector2(STEP_X * cell.x + ROW_SHIFT * cell.y, STEP_Y * cell.y)


func _polygon(cell: Vector2i, inset: float = 0.0) -> PackedVector2Array:
	var corner := _raw_corner(cell) + _origin
	var center := Vector2(HEX_WIDTH, HEX_HEIGHT) / 2.0
	var shrink := 1.0 - inset / (HEX_WIDTH / 2.0)
	var points := PackedVector2Array()
	for offset: Vector2 in CORNERS:
		points.append(corner + center + (offset - center) * shrink)
	return points


func _dress(token: Token, slug: String) -> void:
	var sprite := token.sprite
	token.sheets = BattleSheets.for_slug(slug)
	if token.sheets != null:
		var sheets := token.sheets
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2.ONE * BATTLE_SPRITE_SCALE
		sprite.centered = false
		# O meio da célula e a linha dos pés ficam na origem do corpo.
		sprite.offset = -Vector2(sheets.cell / 2.0, sheets.feet + 1)
		token.height = sheets.height() * BATTLE_SPRITE_SCALE
		token.shadow_radius = sheets.rest_width * BATTLE_SPRITE_SCALE * 0.5
		return
	sprite.centered = true
	if ResourceLoader.exists(FRONT_PATH % slug):
		sprite.texture = load(FRONT_PATH % slug)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sprite.scale = Vector2.ONE * (FALLBACK_HEIGHT / sprite.texture.get_size().y)
	if sprite.texture == null:
		return
	var art_size := sprite.texture.get_size()
	sprite.offset = Vector2(0, -art_size.y / 2.0)
	token.height = art_size.y * sprite.scale.y
	token.shadow_radius = art_size.x * sprite.scale.x * 0.42


func _allows_decoration(coord: Vector2i, kind: String) -> bool:
	if LOW_DECORATIONS.has(kind):
		return true
	for cell: Vector2i in _cells:
		if ExplorationMap.distance(coord, cell) <= LOW_DECORATION_DISTANCE:
			return false
	return true


func _breathe(token: Token) -> void:
	token.breath = create_tween().set_loops()
	token.breath.bind_node(token)
	token.breath.set_trans(Tween.TRANS_SINE)
	token.breath.tween_property(token.body, ^"scale", Vector2(1.0 - BREATH_STRETCH / 2.0, 1.0 + BREATH_STRETCH), BREATH_SECONDS / 2.0)
	token.breath.tween_property(token.body, ^"scale", Vector2.ONE, BREATH_SECONDS / 2.0)


func _rest(token: Token) -> void:
	if token.sheets != null:
		if token.sheets.has_row(BattleSheets.IDLE, token.facing):
			token.play(BattleSheets.IDLE, token.facing)
			return
		token.sprite.flip_h = false
		token.play(BattleSheets.IDLE, _rest_row(token.side))
		return
	token.sprite.flip_h = token.side != "player"


func _rest_row(side: String) -> int:
	return BattleSheets.IDLE_NORTH if side == "player" else BattleSheets.IDLE_SOUTH


func _face(token: Token, direction: Vector2) -> void:
	if absf(direction.x) > 0.01:
		token.sprite.flip_h = direction.x < 0.0
	if token.sheets == null:
		return
	var row := BattleSheets.WALK_SIDE
	token.facing = BattleSheets.IDLE_SIDE
	if direction.y > STEP_Y / 2.0:
		row = BattleSheets.WALK_DOWN
		token.facing = BattleSheets.IDLE_DOWN
	elif direction.y < -STEP_Y / 2.0:
		row = BattleSheets.WALK_UP
		token.facing = BattleSheets.IDLE_UP
	token.play(BattleSheets.WALK, row)
