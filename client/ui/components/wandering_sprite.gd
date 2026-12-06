class_name WanderingSprite
extends SheetSprite

const WALK_SPEED := 18.0
const MIN_PAUSE := 1.0
const MAX_PAUSE := 2.5
const MIN_TRIP := 12.0
const SPOT_TRIES := 8
const STRAIGHT_SINE := 0.92
const DIAGONAL_SINE := 0.38

var _coord := Vector2i.ZERO
var _center := Vector2.ZERO
## A posição antes de arredondar, para o passo não depender do pixel.
var _exact := Vector2.ZERO
var _target := Vector2.ZERO
var _pause_left := 0.0
## Só passeia no mapa, depois do `wander_in`. O Godot liga o `_process` sozinho
## quando o nó entra na árvore, e o `set_process(false)` do `_init` não basta.
var _wandering: bool = false
## Com o mapa, não cruza paredes (free-fences/02); `_flat_shift` leva um ponto da tela
## ao chão plano, onde as paredes ficam.
var _walls_map: ExplorationMap = null
var _flat_shift := Vector2.ZERO
## Com o mapa, entra na frente ou atrás das peças pela altura do pé a cada passo
## (prop-depth-blocks/01).
var depth_view: HexMapView = null


func _process(delta: float) -> void:
	if not _wandering:
		return
	if _pause_left > 0.0:
		_pause_left -= delta
		if _pause_left <= 0.0:
			var spot := _next_spot()
			if spot == _exact:
				_rest()
			else:
				_walk_to(spot)
		return
	_exact = _exact.move_toward(_target, WALK_SPEED * delta)
	position = _exact.round()
	_follow_depth()
	if _exact == _target:
		_rest()


func wander_in(coord: Vector2i, center: Vector2, map: ExplorationMap = null) -> void:
	_coord = coord
	_center = center
	_walls_map = map
	_flat_shift = HexMapView.flat_center(coord) - center
	_exact = center
	for _index: int in SPOT_TRIES:
		var spot := random_spot(center)
		if _is_free(spot, spot):
			_exact = spot
			break
	position = _exact.round()
	_follow_depth()
	_rest()
	_wandering = true


func random_spot(center: Vector2) -> Vector2:
	for _index: int in SPOT_TRIES:
		var spot := Vector2(randf_range(-HexDecorations.MAX_X, HexDecorations.MAX_X), randf_range(-HexDecorations.MAX_Y, HexDecorations.MAX_Y))
		if absf(spot.x) / 2.0 + absf(spot.y) <= HexDecorations.MAX_EDGE_DISTANCE:
			return center + spot
	return center


func face_toward(direction: Vector2) -> void:
	var sine := direction.normalized().y
	flip_h = direction.x < 0.0
	if sine > STRAIGHT_SINE:
		turn_to_row(FRONT_ROW)
	elif sine > DIAGONAL_SINE:
		turn_to_row(LOWER_ROW)
	elif sine > -DIAGONAL_SINE:
		turn_to_row(SIDE_ROW)
	elif sine > -STRAIGHT_SINE:
		turn_to_row(UPPER_ROW)
	else:
		turn_to_row(BACK_ROW)


func _play_still() -> void:
	pass


func _play_moving() -> void:
	pass


func _rest() -> void:
	_play_still()
	_pause_left = randf_range(MIN_PAUSE, MAX_PAUSE)


func _walk_to(spot: Vector2) -> void:
	_target = spot
	face_toward(_target - _exact)
	_play_moving()


func _next_spot() -> Vector2:
	for _index: int in SPOT_TRIES:
		var spot := random_spot(_center)
		if spot.distance_to(_exact) >= MIN_TRIP and _is_free(_exact, spot):
			return spot
	return _exact


func _is_free(from: Vector2, to: Vector2) -> bool:
	return _walls_map == null or not _walls_map.crosses_wall(from + _flat_shift, to + _flat_shift)


func _follow_depth() -> void:
	if depth_view != null:
		depth_view.follow_depth(self, _exact + _flat_shift, _coord.y)
