class_name HostileWatch
extends Node

## Os Ecobeasts hostis de Explorar (hostile-creatures/03): percebem o Domador, avisam,
## perseguem e encostam, ou desistem e voltam para casa. A tela chama `update` a cada
## quadro; a corrida é só do jogo, e o servidor confere a luta pelo `spawn_id`.

signal caught(creature_id: int)

enum State { IDLE, WARN, CHASE, CAUGHT, LOST, RETURN, REST }

## A revisar: hostile-creatures/README.
const SIGHT := 3
const WARN_SECONDS := 3.0
const CHASE_SPEED_SHARE := 0.8
const LOSE_DISTANCE := 5
const LEASH := 6
const LOST_SECONDS := 1.5
const REST_SECONDS := 8.0
const ALERT_SOUND := "res://assets/sounds/ui/alert.wav"
const CALL_PATH := "res://assets/creatures/%s/call.wav"
const CALL_DELAY := 0.3
const SOUND_GAP := 10.0
const SOUND_BUS := &"Sfx"


class Watch:
	var id := 0
	var home := Vector2i.ZERO
	var water := false
	var slug := ""
	var sprite: CreatureSprite = null
	var state := State.IDLE
	var time_left := 0.0
	var marker: AlertMarker = null
	## O hexágono do Domador do último caminho; muda e o caminho é refeito.
	var aimed := Vector2i(1 << 30, 1 << 30)
	var alerted_at := -INF


var enabled := true
var _sprites: Dictionary[int, CreatureSprite] = {}
var _watches: Dictionary[int, Watch] = {}
var _map: ExplorationMap = null
var _paused := false
## Só anda com a tela ativa, como os estados.
var _clock := 0.0
var _streams: Dictionary[String, AudioStream] = {}


## A tela passa o próprio dicionário dos sprites dos selvagens, que muda junto.
func track(sprites: Dictionary[int, CreatureSprite]) -> void:
	_sprites = sprites


func set_enabled(on: bool) -> void:
	enabled = on
	if not on:
		reset_all()


func update(delta: float, map: ExplorationMap, player_coord: Vector2i, player_point: Vector2, active: bool, can_notice: bool) -> void:
	_map = map
	if map == null:
		return
	_sync()
	_set_paused(not active)
	if not active:
		return
	_clock += delta
	for watch: Watch in _watches.values():
		_step(watch, delta, player_coord, player_point, can_notice and enabled)


## Quem saiu de casa volta a passear nela, sem "?"; `except_id` fica como está.
func reset_all(except_id: int = 0) -> void:
	_sync()
	for watch: Watch in _watches.values():
		if watch.id != except_id and watch.state != State.IDLE and watch.state != State.REST:
			_send_home(watch)


## A luta não abriu (o servidor ou o jogador recusou): ele desiste com o "?".
func give_up(creature_id: int) -> void:
	_sync()
	var watch: Watch = _watches.get(creature_id)
	if watch != null:
		watch.sprite.set_process(true)
		_lose(watch)


## Na volta da luta: quem foi alcançado e ainda está no mapa não lutou, e desiste; os
## outros que tinham saído de casa voltam para ela.
func return_from_battle() -> void:
	_sync()
	for watch: Watch in _watches.values():
		if watch.state == State.CAUGHT:
			watch.sprite.set_process(true)
			_lose(watch)
		elif watch.state != State.IDLE and watch.state != State.REST:
			_send_home(watch)


func _sync() -> void:
	for id: int in _watches.keys():
		var watch := _watches[id]
		if not is_instance_valid(watch.sprite) or _sprites.get(id) != watch.sprite or _map == null or not _map.creatures.has(id):
			_watches.erase(id)
	if _map == null:
		return
	for id: int in _sprites:
		if _watches.has(id) or not is_instance_valid(_sprites[id]):
			continue
		var creature: MapCreature = _map.creatures.get(id)
		if creature == null or not creature.hostile:
			continue
		var watch := Watch.new()
		watch.id = id
		watch.home = creature.coord
		watch.water = _map.is_blocked_hex(creature.coord)
		var species := GameData.get_species(creature.species_id)
		watch.slug = species.slug if species != null else ""
		watch.sprite = _sprites[id]
		_watches[id] = watch


## Parado, ninguém anda nem conta tempo; o passeio de quem está em casa segue.
func _set_paused(paused: bool) -> void:
	if paused == _paused:
		return
	_paused = paused
	for watch: Watch in _watches.values():
		if watch.state != State.IDLE and watch.state != State.REST:
			watch.sprite.set_process(not paused)


func _step(watch: Watch, delta: float, player_coord: Vector2i, player_point: Vector2, can_notice: bool) -> void:
	var foot := watch.sprite.foot_coord()
	match watch.state:
		State.IDLE:
			if can_notice and ExplorationMap.distance(watch.home, player_coord) <= SIGHT:
				watch.state = State.WARN
				watch.time_left = WARN_SECONDS
				watch.sprite.halt(player_point - watch.sprite.flat_point())
				_set_marker(watch, AlertMarker.Kind.WARN)
				_play_alert(watch)
		State.WARN:
			watch.time_left -= delta
			if not can_notice or ExplorationMap.distance(foot, player_coord) > SIGHT:
				_set_marker(watch, -1)
				watch.state = State.IDLE
				watch.sprite.wander_from(foot)
			elif watch.time_left <= 0.0:
				watch.state = State.CHASE
				watch.aimed = Watch.new().aimed
				_set_marker(watch, AlertMarker.Kind.CHASE)
			else:
				watch.sprite.face_toward(player_point - watch.sprite.flat_point())
		State.CHASE:
			_chase(watch, foot, player_coord, player_point)
		State.LOST:
			watch.time_left -= delta
			if watch.time_left <= 0.0:
				_set_marker(watch, -1)
				watch.state = State.RETURN
				var path := _path_to(watch, foot, {watch.home: true})
				if path.is_empty() and foot != watch.home:
					_send_home(watch)
				else:
					watch.sprite.follow(path, WanderingSprite.WALK_SPEED)
		State.RETURN:
			if not watch.sprite.is_following():
				watch.sprite.wander_from(foot)
				watch.state = State.REST
				watch.time_left = REST_SECONDS
		State.REST:
			watch.time_left -= delta
			if watch.time_left <= 0.0:
				watch.state = State.IDLE


func _chase(watch: Watch, foot: Vector2i, player_coord: Vector2i, player_point: Vector2) -> void:
	if ExplorationMap.distance(foot, player_coord) > LOSE_DISTANCE or ExplorationMap.distance(foot, watch.home) >= LEASH:
		_lose(watch)
		return
	if _touches(watch, foot, player_coord, player_point):
		if _has_caught():
			watch.sprite.halt(player_point - watch.sprite.flat_point())
			return
		watch.state = State.CAUGHT
		watch.sprite.halt(player_point - watch.sprite.flat_point())
		caught.emit(watch.id)
		return
	if player_coord == watch.aimed:
		return
	watch.aimed = player_coord
	var path: Array[Vector2i] = []
	if watch.water:
		path = _water_chase_path(watch, foot, player_coord)
	else:
		path = _path_to(watch, foot, {player_coord: true})
	if not path.is_empty():
		watch.sprite.follow(path, CHASE_SPEED_SHARE * WalkRoute.WALK_SPEED)
	elif watch.water:
		watch.sprite.halt(player_point - watch.sprite.flat_point())
	else:
		_lose(watch)


## A água vizinha ao Domador; sem chegar a ela, a água mais perto dele, onde espera.
func _water_chase_path(watch: Watch, foot: Vector2i, player_coord: Vector2i) -> Array[Vector2i]:
	var shore: Dictionary[Vector2i, bool] = {}
	for next: Vector2i in _map.neighbors(player_coord):
		if _map.is_blocked_hex(next):
			shore[next] = true
	var path := _map.water_path(foot, shore, watch.home, LEASH - 1)
	if not path.is_empty() or shore.has(foot):
		return path
	var best := foot
	for coord: Vector2i in _map.water_region(foot, watch.home, LEASH - 1):
		if ExplorationMap.distance(coord, player_coord) < ExplorationMap.distance(best, player_coord):
			best = coord
	return _map.water_path(foot, {best: true}, watch.home, LEASH - 1)


func _path_to(watch: Watch, foot: Vector2i, goals: Dictionary[Vector2i, bool]) -> Array[Vector2i]:
	if watch.water:
		return _map.water_path(foot, goals, watch.home, LEASH)
	return _map.path_to_any(foot, goals, Vector2.INF, false)


func _touches(watch: Watch, foot: Vector2i, player_coord: Vector2i, player_point: Vector2) -> bool:
	if watch.water:
		return ExplorationMap.distance(foot, player_coord) == 1 and not watch.sprite.is_following()
	if foot == player_coord:
		return true
	if ExplorationMap.distance(foot, player_coord) != 1 or not _map.can_step(foot, player_coord):
		return false
	if _map.crosses_wall(watch.sprite.flat_point(), player_point):
		return false
	var half_hex := HexMapView.flat_center(Vector2i(1, 0)).distance_to(HexMapView.flat_center(Vector2i.ZERO)) / 2.0
	return watch.sprite.flat_point().distance_to(player_point) < half_hex


func _has_caught() -> bool:
	for watch: Watch in _watches.values():
		if watch.state == State.CAUGHT:
			return true
	return false


## O "fuiip!" e, logo depois, o grito da espécie (hostile-creatures/04).
func _play_alert(watch: Watch) -> void:
	if _clock - watch.alerted_at < SOUND_GAP:
		return
	watch.alerted_at = _clock
	_play(watch.sprite, _stream(ALERT_SOUND))
	if watch.slug.is_empty():
		return
	var cry := _stream(CALL_PATH % watch.slug)
	if cry != null:
		get_tree().create_timer(CALL_DELAY).timeout.connect(_play.bind(watch.sprite, cry))


func _play(sprite: CreatureSprite, stream: AudioStream) -> void:
	if stream == null or not is_instance_valid(sprite) or not sprite.is_inside_tree():
		return
	var player := AudioStreamPlayer2D.new()
	player.bus = SOUND_BUS
	player.stream = stream
	# O lado vem da tela; o volume não cai com a distância, como no `CreatureNoise`.
	player.attenuation = 0.0
	player.max_distance = 1.0e6
	player.panning_strength = 2.0
	player.finished.connect(player.queue_free)
	sprite.add_child(player)
	player.play()


func _stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _streams[path]


func _send_home(watch: Watch) -> void:
	_set_marker(watch, -1)
	watch.state = State.IDLE
	watch.aimed = Watch.new().aimed
	watch.sprite.set_process(true)
	watch.sprite.return_home(watch.home)


func _lose(watch: Watch) -> void:
	watch.state = State.LOST
	watch.time_left = LOST_SECONDS
	watch.sprite.halt()
	_set_marker(watch, AlertMarker.Kind.LOST)


## `kind` -1 tira o ícone.
func _set_marker(watch: Watch, kind: int) -> void:
	if kind < 0:
		if watch.marker != null and is_instance_valid(watch.marker):
			watch.marker.queue_free()
		watch.marker = null
		return
	if watch.marker == null or not is_instance_valid(watch.marker):
		watch.marker = AlertMarker.new()
		watch.marker.set_kind(kind as AlertMarker.Kind)
		watch.marker.set_top(NpcSprite._drawn_height(watch.sprite))
		watch.sprite.add_child(watch.marker)
		return
	watch.marker.set_kind(kind as AlertMarker.Kind)
