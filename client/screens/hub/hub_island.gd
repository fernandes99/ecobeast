class_name HubIsland
extends Control
## A ilha da Home do Hub (hub-start/04 e 05): um ExplorationMap só do cliente, de enfeite,
## desenhado pelo mesmo HexMapView de Explorar. Tocar num hexágono anda o Domador até ele,
## e o Ecobeast em destaque segue um hexágono atrás; a câmera acompanha o Domador.

## Os atores andaram ou a câmera mexeu: quem segue um ator na tela se reposiciona.
signal moved
## O Domador chegou ao lado de um inicial da chegada (hub-start/06) e se virou para ele.
signal starter_reached(species_id: int)
## O bando do tutorial chegou perto do Domador (tutorial/04).
signal herd_arrived

const ZOOM := 3
const MAP_SEED := 4242
const TAMER_START := Vector2i(0, 0)
const CREATURE_START := Vector2i(1, 0)
## A meia largura da ilha em cada linha, em pixels da arte, de r = -3 a 11: embaixo ela
## passa do pé da tela (18-blue-hud.md, RF-01).
const HALF_WIDTHS: Array[int] = [96, 160, 192, 224, 224, 224, 224, 224, 224, 224, 224, 224, 224, 224, 192]
const FIRST_ROW := -3
## As 7 primeiras linhas são a ilha de antes, que a câmera centra; as outras são o pé.
const CORE_ROWS := 7
## A altura de cada linha, de trás para a frente; alguns hexágonos sobem um nível.
const ROW_HEIGHTS: Array[int] = [4, 3, 3, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
const POND: Array[Vector2i] = [Vector2i(3, 0), Vector2i(2, 1)]
const POND_BIOME := "wshallow"
const LAND_BIOME := "temperate"
const PINE_BIOME := "boreal"
## A folga em cima da ilha, em pixels da arte, para as árvores e os atores no alto.
const TOP_ROOM := 28.0
const CAMERA_SHARPNESS := 6.0
const TAP_SLOP := 24.0
const FALLBACK_HEIGHT := 28.0
## Os hexágonos dos iniciais da chegada, lado a lado na linha de trás: separados, não cabem
## na largura do celular.
const STARTER_HEXES: Array[Vector2i] = [Vector2i(0, -2), Vector2i(1, -2), Vector2i(2, -2)]
## A área do corpo de um inicial que aceita o toque, em pixels da arte, a partir do pé.
const STARTER_TAP := Rect2(-14.0, -30.0, 28.0, 32.0)
const VANISH_SECONDS := 0.45
const VANISH_RISE := 8.0
const VANISH_GLOW := Color(2.2, 2.2, 2.2, 0.0)

## O foco nos iniciais da chegada (hub-start/08): a ilha escurecida, menos os círculos de luz
## dos iniciais e do Domador, o anel no chão e a seta balançando em cima de cada inicial.
const ARROW_TEXTURE := preload("res://assets/ui/hub/starter_arrow.png")
## Quantos pixels da arte a seta fica acima da cabeça, e quanto balança.
const MARK_GAP := 3.0
const MARK_BOB := 2.0
const MARK_BOB_SECONDS := 0.5
const SPOT_SHADER := preload("res://screens/hub/starter_spot.gdshader")
## O raio do círculo de luz de um inicial e o do Domador, em pixels da arte.
const SPOT_RADIUS := 44.0
const TAMER_SPOT_RADIUS := 60.0
## O centro do círculo fica acima do pé, no meio do corpo.
const SPOT_LIFT := 10.0
const SPOT_FADE_SECONDS := 0.4
const HALO_PULSE_SECONDS := 0.7
const HALO_PULSE_LOW := 0.55

## O bando do tutorial (tutorial/04): entra pela beira direita, mais rápido que o Domador, e para
## a 2 hexágonos dele, pulando agitado.
const HERD_RING := 2
const HERD_SPEED := 1.4
const HERD_FADE_SECONDS := 0.3
const HOP_HEIGHT := 3.0
const HOP_SECONDS := 0.16
const HOP_PERIOD := 1.1
const HOP_STAGGER := 0.18


## O anel de luz no chão de um inicial, com alguns brilhos em volta.
class StarterHalo extends Node2D:
	const RADIUS := Vector2(13.0, 6.0)
	const RING := 0.62
	const SPARKS: Array[Vector2] = [Vector2(-9, -10), Vector2(8, -16), Vector2(-4, -22), Vector2(11, -6), Vector2(2, -27)]
	const FILL_ALPHA := 0.35
	const RING_ALPHA := 0.85

	func _draw() -> void:
		var fill := UiPalette.HUB_STARTER_HALO
		fill.a = FILL_ALPHA
		var ring := UiPalette.HUB_STARTER_HALO
		ring.a = RING_ALPHA
		for y: int in range(-int(RADIUS.y), int(RADIUS.y) + 1):
			for x: int in range(-int(RADIUS.x), int(RADIUS.x) + 1):
				var e := pow(x / RADIUS.x, 2.0) + pow(y / RADIUS.y, 2.0)
				if e <= 1.0:
					draw_rect(Rect2(x, y, 1, 1), ring if e > RING else fill)
		for spark: Vector2 in SPARKS:
			draw_rect(Rect2(spark, Vector2.ONE), UiPalette.HUB_STARTER_SPARK)


## O mapa da ilha, com os hexágonos dos iniciais bloqueados para o Domador; do pé da ilha,
## escondido pela equipe e pela barra, ele não passa.
class HubMap extends ExplorationMap:
	const LAST_WALK_ROW := 5

	var occupied: Dictionary[Vector2i, bool] = {}

	func is_blocked_hex(coord: Vector2i) -> bool:
		return coord.y > LAST_WALK_ROW or occupied.has(coord) or super.is_blocked_hex(coord)


## Quem anda pela ilha: o nó, o hexágono em que está ou para onde vai e os próximos.
class Walker:
	var node: Node2D
	var coord: Vector2i
	var from_flat: Vector2
	var to_flat: Vector2
	var from_surface: Vector2
	var to_surface: Vector2
	var progress := 1.0
	var speed := 1.0
	var queue: Array[Vector2i] = []

	func moving() -> bool:
		return progress < 1.0 or not queue.is_empty()


var _view := HexMapView.new()
## O tempo do mundo por cima da ilha, traduzido pela Planície (weather/02).
var _weather := WeatherLayer.new()
var _map := HubMap.new()
var _tamer := Walker.new()
var _creature := Walker.new()
var _starters: Dictionary[int, Walker] = {}
var _herd: Array[Walker] = []
var _herd_walking := false
## O ponto da arte que a câmera centra no lugar do Domador; sem valor, o Domador.
var _look := Vector2.INF
## O inicial para onde o Domador está indo; -1 sem nenhum.
var _pending_starter := -1
var _zoom_tween: Tween = null
var _spot := ColorRect.new()
var _camera := Vector2.INF
var _press := Vector2.INF
## Onde o Domador fica na tela, no espaço desta ilha; sem valor, o meio dela.
var _focus := Vector2.INF
## Na chegada, o toque não anda o Domador até os iniciais aparecerem.
var walk_locked := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_build_map()
	add_child(_view)
	_view.zoom_level = ZOOM
	_view.set_map(_map)
	_view.build_all_rows()
	_weather.biome = LAND_BIOME
	add_child(_weather)
	add_child(_weather.flash)
	_weather.snap()
	_tamer.coord = TAMER_START
	_creature.coord = CREATURE_START
	_build_spot()
	resized.connect(_follow_camera.bind(0.0, true))
	_follow_camera.call_deferred(0.0, true)


func _build_map() -> void:
	_map.map_seed = MAP_SEED
	for row: int in HALF_WIDTHS.size():
		var r := FIRST_ROW + row
		for q: int in range(-8, 9):
			var x := HexMapView.STEP_X * q + HexMapView.ROW_SHIFT * r
			if absi(x) > HALF_WIDTHS[row]:
				continue
			var coord := Vector2i(q, r)
			var tile := HexTile.new()
			tile.coord = coord
			tile.variant = 1
			var start := coord == TAMER_START or coord == CREATURE_START or STARTER_HEXES.has(coord)
			var before_starter := STARTER_HEXES.has(coord + Vector2i(0, -1)) or STARTER_HEXES.has(coord + Vector2i(1, -1))
			if POND.has(coord):
				tile.biome = POND_BIOME
				tile.height = 0
			else:
				tile.biome = PINE_BIOME if r <= -2 and posmod(q, 2) == 1 else LAND_BIOME
				var bump := 0 if start else int(posmod(q * 7 + r * 13, 4) == 0)
				tile.height = mini(ROW_HEIGHTS[row] + bump, 4)
			tile.bare = start or before_starter
			_map.tiles[coord] = tile


func set_tamer(node: Node2D) -> void:
	_put(_tamer, node)
	_face_each_other()


## Troca o Ecobeast em destaque no lugar do anterior.
func set_creature(node: Node2D) -> void:
	if _creature.node != null:
		_creature.node.queue_free()
	_put(_creature, node)
	_face_each_other()
	moved.emit()


func creature_node() -> Node2D:
	return _creature.node


## O Ecobeast da espécie na ilha: as folhas do mapa ou, sem elas, o `front.png` pequeno.
static func creature_for(species: CreatureSpecies) -> Node2D:
	if CreatureSprite.has_sheets(species.slug):
		return CreatureSprite.new(species.slug)
	var front := CreaturePortrait.SPRITE_PATH % species.slug
	if ResourceLoader.exists(front):
		return fallback_creature(load(front) as Texture2D)
	return null


## A altura do Ecobeast em pixels da arte, do pé até o topo do quadro parado.
static func body_height(node: Node2D) -> float:
	if node is CreatureSprite:
		var sprite := node as CreatureSprite
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
		if texture == null:
			return SheetSprite.CELL_SIZE.y
		return SheetSprite.CELL_SIZE.y - texture.get_image().get_used_rect().position.y
	return FALLBACK_HEIGHT


## Sem as folhas do mapa, o `front.png` pequeno faz o papel do Ecobeast, sem animação.
static func fallback_creature(texture: Texture2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	var height := float(texture.get_height())
	sprite.scale = Vector2.ONE * FALLBACK_HEIGHT / height
	sprite.offset = Vector2(-texture.get_width() / 2.0, -height)
	return sprite


## Um ponto da arte, no espaço desta ilha.
func to_local_point(art_point: Vector2) -> Vector2:
	return _view.position + art_point * _view.scale


func pixel_scale() -> float:
	return _view.scale.x


func _put(walker: Walker, node: Node2D) -> void:
	walker.node = node
	if node == null:
		return
	if node is WanderingSprite:
		node.scale = Vector2.ONE
	_view.add_child(node)
	var flat := HexMapView.flat_center(walker.coord)
	var surface := _view.surface_center(walker.coord)
	if walker.progress < 1.0:
		flat = walker.from_flat.lerp(walker.to_flat, walker.progress)
		surface = walker.from_surface.lerp(walker.to_surface, walker.progress)
		_run(walker)
	_place_walker(walker, flat, surface)


func _place_walker(walker: Walker, flat: Vector2, surface: Vector2) -> void:
	walker.node.position = surface
	_view.follow_depth(walker.node, flat, HexMapView.grid_coord(flat).y)


func _face_each_other() -> void:
	if _tamer.node == null or _creature.node == null or _tamer.moving() or _creature.moving():
		return
	var toward := _view.surface_center(_creature.coord) - _view.surface_center(_tamer.coord)
	_face(_tamer, toward)
	_face(_creature, -toward)
	_rest(_tamer)
	_rest(_creature)


func _face(walker: Walker, direction: Vector2) -> void:
	if direction != Vector2.ZERO and walker.node is WanderingSprite:
		(walker.node as WanderingSprite).face_toward(direction)


func _rest(walker: Walker) -> void:
	if walker.node is TamerSprite:
		(walker.node as TamerSprite).play_idle()
	elif walker.node is CreatureSprite:
		(walker.node as CreatureSprite).play_idle()


func _run(walker: Walker) -> void:
	if walker.node is TamerSprite:
		(walker.node as TamerSprite).play_run()
	elif walker.node is CreatureSprite:
		(walker.node as CreatureSprite).play_walk()


# --- Andar ---


## A interface fica por cima da ilha: quem recebe o toque, como o palco do Hub, passa
## o evento para cá. Um toque sem arrasto anda até o hexágono tocado.
func handle_touch(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if walk_locked:
		_press = Vector2.INF
		return
	var point := get_global_transform_with_canvas().affine_inverse() * button.global_position
	if button.pressed:
		_press = point
	elif _press.is_finite() and point.distance_to(_press) <= TAP_SLOP:
		_press = Vector2.INF
		var art := (point - _view.position) / _view.scale
		var starter := _starter_at(art)
		if starter >= 0:
			approach_starter(starter)
		else:
			_pending_starter = -1
			walk_to(_view.coord_at(art))


## O ponto da tela, no espaço desta ilha, onde a câmera põe o Domador; com `smooth`, a
## câmera desliza até ele.
func set_focus(point: Vector2, smooth := false) -> void:
	if point.is_equal_approx(_focus):
		return
	_focus = point
	if not smooth:
		_follow_camera(0.0, true)


## O zoom da câmera, fracionário no meio de uma aproximação (hub-start/07). A câmera fica no
## mesmo ponto da ilha e desliza depois até o Domador.
func set_zoom(value: float) -> void:
	if is_equal_approx(value, roundf(value)):
		_view.story_zoom = 0.0
		_view.zoom_level = roundi(value)
	else:
		_view.story_zoom = value
	_follow_camera(0.0, false)


## Céu limpo na chegada; ao soltar, o tempo do mundo volta aos poucos.
func set_clear_sky(on: bool) -> void:
	_weather.clear_sky = on
	if on:
		_weather.snap()


func zoom() -> float:
	return _view.story_zoom if _view.story_zoom > 0.0 else float(_view.zoom_level)


func zoom_to(value: float, seconds: float) -> void:
	if _zoom_tween != null:
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.tween_method(set_zoom, zoom(), value, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## O Domador anda até `goal` depois do passo que está dando; sem caminho, nada muda.
func walk_to(goal: Vector2i) -> void:
	if not _map.has(goal) or _map.is_blocked_hex(goal):
		return
	if _tamer.coord == goal:
		_tamer.queue.clear()
		return
	var goals: Dictionary[Vector2i, bool] = {goal: true}
	var path := _map.path_to_any(_tamer.coord, goals)
	if not path.is_empty():
		_tamer.queue = path


func _process(delta: float) -> void:
	var was_moving := _tamer.moving() or _creature.moving()
	if _tamer.node != null:
		_step(_tamer, delta, true)
	if _creature.node != null:
		_step(_creature, delta, false)
	for walker: Walker in _herd:
		_step(walker, delta, false)
	if _herd_walking and not _herd.any(func(walker: Walker) -> bool: return walker.moving()):
		_herd_walking = false
		_settle_herd()
	_follow_camera(delta, false)
	if was_moving and not (_tamer.moving() or _creature.moving()):
		_face_each_other()
	if _pending_starter >= 0 and not _tamer.moving():
		_reach_starter()


## Anda o ator na direção do próximo hexágono; o Domador, ao deixar um hexágono, o põe na
## fila do Ecobeast.
func _step(walker: Walker, delta: float, leads: bool) -> void:
	if walker.progress >= 1.0:
		if walker.queue.is_empty():
			return
		var next: Vector2i = walker.queue.pop_front()
		walker.from_flat = HexMapView.flat_center(walker.coord)
		walker.from_surface = _view.surface_center(walker.coord)
		walker.to_flat = HexMapView.flat_center(next)
		walker.to_surface = _view.surface_center(next)
		walker.progress = 0.0
		if leads:
			_follow(walker.coord)
		walker.coord = next
		_face(walker, walker.to_surface - walker.from_surface)
		_run(walker)
	var length := maxf(walker.from_flat.distance_to(walker.to_flat), 1.0)
	walker.progress = minf(1.0, walker.progress + WalkRoute.WALK_SPEED * walker.speed * delta / length)
	_place_walker(walker,
		walker.from_flat.lerp(walker.to_flat, walker.progress),
		walker.from_surface.lerp(walker.to_surface, walker.progress))
	moved.emit()
	if walker.progress >= 1.0 and walker.queue.is_empty():
		_rest(walker)


## O Ecobeast vai para o hexágono que o Domador deixou.
func _follow(left: Vector2i) -> void:
	if _creature.node == null:
		return
	var last: Vector2i = _creature.queue.back() if not _creature.queue.is_empty() else _creature.coord
	if last == left:
		return
	var goals: Dictionary[Vector2i, bool] = {left: true}
	if _map.path_to_any(last, goals).size() == 1:
		_creature.queue.append(left)
	else:
		_creature.queue = _map.path_to_any(_creature.coord, goals)


# --- Os iniciais da chegada ---


## Põe os iniciais nos hexágonos de `STARTER_HEXES`, parados, virados para a frente e com o foco.
func show_starters(species_list: Array[CreatureSpecies]) -> void:
	for index: int in mini(species_list.size(), STARTER_HEXES.size()):
		var node := creature_for(species_list[index])
		if node == null:
			continue
		var walker := Walker.new()
		walker.coord = STARTER_HEXES[index]
		_starters[species_list[index].id] = walker
		_map.occupied[walker.coord] = true
		_put(walker, node)
		_face(walker, Vector2.DOWN)
		_rest(walker)
		_add_halo(node)
		_add_arrow(node)
	_spot.visible = not _starters.is_empty()
	_spot.modulate.a = 1.0
	_update_spot()


## A arte do foco fica no nó do Ecobeast, na escala da arte mesmo com ele encolhido (o
## `front.png` sem as folhas do mapa).
func _attach(node: Node2D, child: Node2D, lift: float) -> void:
	child.scale = Vector2.ONE / node.scale
	child.position = Vector2(0.0, -lift) / node.scale
	node.add_child(child)


func _add_arrow(node: Node2D) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = ARROW_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_attach(node, sprite, roundf(body_height(node) + MARK_GAP + ARROW_TEXTURE.get_height() / 2.0))
	var base := sprite.position.y
	var step := func(value: float) -> void: sprite.position.y = base - roundf(value) / node.scale.y
	var bob := sprite.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_method(step, 0.0, MARK_BOB, MARK_BOB_SECONDS)
	bob.tween_method(step, MARK_BOB, 0.0, MARK_BOB_SECONDS)


func _add_halo(node: Node2D) -> void:
	var halo := StarterHalo.new()
	halo.show_behind_parent = true
	_attach(node, halo, 0.0)
	var pulse := halo.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, "modulate:a", HALO_PULSE_LOW, HALO_PULSE_SECONDS)
	pulse.tween_property(halo, "modulate:a", 1.0, HALO_PULSE_SECONDS)


func _build_spot() -> void:
	_spot.set_anchors_preset(PRESET_FULL_RECT)
	_spot.mouse_filter = MOUSE_FILTER_IGNORE
	var spot_material := ShaderMaterial.new()
	spot_material.shader = SPOT_SHADER
	spot_material.set_shader_parameter("shade", UiPalette.BACKGROUND_DEEP)
	_spot.material = spot_material
	_spot.hide()
	add_child(_spot)
	moved.connect(_update_spot)
	resized.connect(_update_spot)


## Os círculos de luz seguem os iniciais e o Domador na tela.
func _update_spot() -> void:
	if not _spot.visible:
		return
	var art_scale := _view.scale.x
	var spots := PackedVector3Array()
	for species_id: int in _starters:
		var center := to_local_point(_starters[species_id].node.position + Vector2(0.0, -SPOT_LIFT))
		spots.append(Vector3(center.x, center.y, SPOT_RADIUS * art_scale))
	if _tamer.node != null:
		var tamer := to_local_point(_tamer.node.position + Vector2(0.0, -SPOT_LIFT))
		spots.append(Vector3(tamer.x, tamer.y, TAMER_SPOT_RADIUS * art_scale))
	var spot_material := _spot.material as ShaderMaterial
	spot_material.set_shader_parameter("rect_size", _spot.size)
	spot_material.set_shader_parameter("spots", spots)
	spot_material.set_shader_parameter("count", spots.size())
	spot_material.set_shader_parameter("pixel", art_scale)


## Anda o Domador até um hexágono vizinho ao do inicial; na chegada, `starter_reached`.
func approach_starter(species_id: int) -> void:
	var walker: Walker = _starters.get(species_id)
	if walker == null:
		return
	var goals: Dictionary[Vector2i, bool] = {}
	for next: Vector2i in _map.neighbors(walker.coord):
		if not _map.is_blocked_hex(next):
			goals[next] = true
	if goals.has(_tamer.coord):
		_tamer.queue.clear()
	else:
		var path := _map.path_to_any(_tamer.coord, goals)
		if path.is_empty():
			return
		_tamer.queue = path
	_pending_starter = species_id


func _reach_starter() -> void:
	var walker: Walker = _starters.get(_pending_starter)
	var species_id := _pending_starter
	_pending_starter = -1
	if walker == null or ExplorationMap.distance(_tamer.coord, walker.coord) != 1:
		return
	_face(_tamer, _view.surface_center(walker.coord) - _view.surface_center(_tamer.coord))
	_rest(_tamer)
	starter_reached.emit(species_id)


func _starter_at(art: Vector2) -> int:
	var coord := _view.coord_at(art)
	for species_id: int in _starters:
		var walker := _starters[species_id]
		var body := Rect2(walker.node.position + STARTER_TAP.position, STARTER_TAP.size)
		if body.has_point(art) or coord == walker.coord:
			return species_id
	return -1


## O próximo Ecobeast em destaque nasce no hexágono do inicial escolhido.
func prepare_follower(species_id: int) -> void:
	var walker: Walker = _starters.get(species_id)
	if walker == null:
		return
	_creature.coord = walker.coord
	_creature.queue.clear()
	_creature.progress = 1.0


## O escolhido sai (o Ecobeast em destaque já está no lugar dele), e os outros somem num brilho.
func release_starters(chosen_id: int) -> void:
	for species_id: int in _starters:
		var node := _starters[species_id].node
		if species_id == chosen_id:
			node.queue_free()
			continue
		var tween := node.create_tween()
		tween.tween_property(node, "modulate", VANISH_GLOW, VANISH_SECONDS)
		tween.parallel().tween_property(node, "position:y", node.position.y - VANISH_RISE, VANISH_SECONDS)
		tween.tween_callback(node.queue_free)
	_starters.clear()
	_map.occupied.clear()
	_pending_starter = -1
	_face_each_other()
	if _spot.visible:
		var fade := _spot.create_tween()
		fade.tween_property(_spot, "modulate:a", 0.0, SPOT_FADE_SECONDS)
		fade.tween_callback(_spot.hide)


# --- O bando do tutorial ---


## `count` Ecobeasts da espécie entram pela beira direita da ilha e param perto do Domador, com a
## câmera entre ele e o bando; `herd_arrived` sai quando todos param.
func bring_herd(species: CreatureSpecies, count: int) -> void:
	var goals: Array[Vector2i] = []
	if species != null:
		goals = _herd_goals(count)
	var used: Dictionary[Vector2i, bool] = {}
	var center := Vector2.ZERO
	for goal: Vector2i in goals:
		var node := creature_for(species)
		if node == null:
			continue
		var walker := Walker.new()
		walker.speed = HERD_SPEED
		walker.coord = _herd_entry(goal, used)
		used[walker.coord] = true
		var targets: Dictionary[Vector2i, bool] = {goal: true}
		walker.queue = _map.path_to_any(walker.coord, targets)
		_put(walker, node)
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, HERD_FADE_SECONDS)
		_herd.append(walker)
		center += _view.surface_center(goal)
	if _herd.is_empty():
		herd_arrived.emit.call_deferred()
		return
	center /= _herd.size()
	var tamer := _view.surface_center(_tamer.coord)
	_look = (tamer + center) / 2.0
	_face(_tamer, center - tamer)
	_rest(_tamer)
	_herd_walking = true


## O meio do bando na tela, para a abertura da luta.
func herd_point() -> Vector2:
	if _herd.is_empty():
		return get_global_transform_with_canvas() * (size / 2.0)
	var center := Vector2.ZERO
	for walker: Walker in _herd:
		center += walker.node.position
	return get_global_transform_with_canvas() * to_local_point(center / _herd.size())


## Os hexágonos livres a `HERD_RING` do Domador, os mais à direita primeiro.
func _herd_goals(count: int) -> Array[Vector2i]:
	var taken: Array[Vector2i] = [_tamer.coord, _creature.coord]
	taken.append_array(_creature.queue)
	var ring: Array[Vector2i] = []
	for coord: Vector2i in _map.tiles:
		if ExplorationMap.distance(coord, _tamer.coord) == HERD_RING and not _map.is_blocked_hex(coord) and not taken.has(coord):
			var targets: Dictionary[Vector2i, bool] = {coord: true}
			if not _map.path_to_any(_tamer.coord, targets).is_empty():
				ring.append(coord)
	ring.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return HexMapView.flat_center(a).x > HexMapView.flat_center(b).x)
	return ring.slice(0, count)


## A beira direita da ilha mais perto da linha do destino, com caminho até ele.
func _herd_entry(goal: Vector2i, used: Dictionary[Vector2i, bool]) -> Vector2i:
	var edges: Array[Vector2i] = []
	var goal_x := HexMapView.flat_center(goal).x
	for coord: Vector2i in _map.tiles:
		if _map.neighbors(coord).size() < ExplorationMap.DIRECTIONS.size() and not _map.is_blocked_hex(coord) and not used.has(coord) and HexMapView.flat_center(coord).x > goal_x:
			edges.append(coord)
	edges.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var rows := absi(a.y - goal.y) - absi(b.y - goal.y)
		return rows < 0 if rows != 0 else HexMapView.flat_center(a).x > HexMapView.flat_center(b).x)
	var targets: Dictionary[Vector2i, bool] = {goal: true}
	for edge: Vector2i in edges:
		if not _map.path_to_any(edge, targets).is_empty():
			return edge
	return goal


## Parados, viram para o Domador e pulam um de cada vez.
func _settle_herd() -> void:
	var tamer := _view.surface_center(_tamer.coord)
	for index: int in _herd.size():
		var walker := _herd[index]
		_face(walker, tamer - walker.node.position)
		_rest(walker)
		_hop(walker.node, index * HOP_STAGGER)
	herd_arrived.emit()


func _hop(node: Node2D, delay: float) -> void:
	var base := node.position.y
	var lift := func(height: float) -> void: node.position.y = base - roundf(height)
	var tween := node.create_tween().set_loops()
	tween.tween_interval(delay)
	for _hop_index: int in 2:
		tween.tween_method(lift, 0.0, HOP_HEIGHT, HOP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_method(lift, HOP_HEIGHT, 0.0, HOP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(HOP_PERIOD - delay)


# --- A câmera ---


## A câmera põe o Domador no foco, sem mostrar além da borda da ilha onde ela é maior
## que a tela; onde é menor, a ilha fica centrada no foco. O pé da ilha não conta: a
## câmera só desce por ele seguindo o Domador, até a ponta chegar ao pé da tela.
func _follow_camera(delta: float, snap: bool) -> void:
	if size.y <= 0.0:
		return
	var focus := _focus if _focus.is_finite() else size / 2.0
	var art_scale := _view.scale.x
	var bounds := _view.map_bounds().grow_side(SIDE_TOP, TOP_ROOM)
	var wanted := _view.surface_center(_tamer.coord) if _tamer.node == null else _tamer.node.position
	if _look.is_finite():
		wanted = _look
	var before := focus.y / art_scale
	var after := (size.y - focus.y) / art_scale
	var core_end := bounds.end.y - (HALF_WIDTHS.size() - CORE_ROWS) * HexMapView.STEP_Y
	var target := Vector2(
		_clamp_axis(wanted.x, bounds.position.x, bounds.end.x, focus.x / art_scale, (size.x - focus.x) / art_scale),
		maxf(_clamp_axis(wanted.y, bounds.position.y, core_end, before, after), minf(wanted.y, bounds.end.y - after)))
	if snap or not _camera.is_finite():
		_camera = target
	else:
		_camera = _camera.lerp(target, 1.0 - exp(-CAMERA_SHARPNESS * delta))
	var placed := _view.snapped_to_pixels(focus - _camera * art_scale)
	if placed != _view.position:
		_view.position = placed
		moved.emit()
	_weather.set_view(_view.position, art_scale)


## `before` e `after` são quanto da tela fica antes e depois do foco, em pixels da arte.
static func _clamp_axis(value: float, low: float, high: float, before: float, after: float) -> float:
	if high - low <= before + after:
		return (low + high) / 2.0
	return clampf(value, low + before, high - after)
