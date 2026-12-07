class_name CreatureSprite
extends WanderingSprite

const SHEET_PATH := "res://assets/creatures/%s/explore/%s.png"
const IDLE := "idle"
const WALK := "walk"
const IDLE_SECONDS := 0.8
const WALK_SECONDS := 0.6

static var _frames_by_slug: Dictionary[String, SpriteFrames] = {}


static func has_sheets(slug: String) -> bool:
	return ResourceLoader.exists(SHEET_PATH % [slug, IDLE]) and ResourceLoader.exists(SHEET_PATH % [slug, WALK])


## Sem slug, fica sem folhas: o NPC pessoa desenha um TamerSprite por dentro (liora-intro/02).
func _init(slug: String) -> void:
	super()
	if slug.is_empty():
		return
	if not _frames_by_slug.has(slug):
		_add_sheet(IDLE, SHEET_PATH % [slug, IDLE], IDLE_SECONDS)
		_add_sheet(WALK, SHEET_PATH % [slug, WALK], WALK_SECONDS)
		_frames_by_slug[slug] = sprite_frames
	sprite_frames = _frames_by_slug[slug]
	play_idle()


func play_idle() -> void:
	play_sheet(IDLE)


func play_walk() -> void:
	play_sheet(WALK)


func _play_still() -> void:
	play_idle()


func _play_moving() -> void:
	play_walk()


# A perseguição do Ecobeast hostil (hostile-creatures/03): anda de centro em centro pelos
# hexágonos, fora do passeio, até `wander_from` devolver o passeio.

var _chase_path: Array[Vector2i] = []
var _chase_speed := 0.0


func follow(path: Array[Vector2i], speed: float) -> void:
	_wandering = false
	_chase_path = path.duplicate()
	_chase_speed = speed
	if _chase_path.is_empty():
		play_idle()
		return
	face_toward(_surface(_chase_path[0]) - _exact)
	play_walk()


## Para no lugar, fora do passeio, virado para `direction`, se houver.
func halt(direction: Vector2 = Vector2.ZERO) -> void:
	_wandering = false
	_chase_path.clear()
	if direction != Vector2.ZERO:
		face_toward(direction)
	play_idle()


func is_following() -> bool:
	return not _chase_path.is_empty()


## Recomeça o passeio no hexágono, de onde os pés estão.
func wander_from(coord: Vector2i) -> void:
	_chase_path.clear()
	_set_coord(coord)
	_center = _surface(coord)
	_rest()
	_wandering = true


## Volta na hora ao hexágono de casa e passeia nele.
func return_home(coord: Vector2i) -> void:
	_chase_path.clear()
	wander_in(coord, _surface(coord), _walls_map)


func foot_coord() -> Vector2i:
	return _coord


## Os pés no chão plano, como o `_player_point` de Explorar.
func flat_point() -> Vector2:
	return _exact + _flat_shift


func _process(delta: float) -> void:
	if _chase_path.is_empty():
		super(delta)
		return
	var target := _surface(_chase_path[0])
	var direction := (target - _exact).normalized()
	# A velocidade é medida com a altura esticada, como a do Domador no `WalkRoute`.
	var stretch := WalkRoute.world(direction).length() if direction != Vector2.ZERO else 1.0
	_exact = _exact.move_toward(target, _chase_speed * delta / stretch)
	position = _exact.round()
	if _coord != _chase_path[0] and _exact.distance_to(target) < _exact.distance_to(_surface(_coord)):
		_set_coord(_chase_path[0])
	_follow_depth()
	if _exact == target:
		_chase_path.pop_front()
		if _chase_path.is_empty():
			play_idle()
		else:
			face_toward(_surface(_chase_path[0]) - _exact)


func _set_coord(coord: Vector2i) -> void:
	_coord = coord
	_flat_shift = HexMapView.flat_center(coord) - _surface(coord)


func _surface(coord: Vector2i) -> Vector2:
	return depth_view.surface_center(coord) if depth_view != null else HexMapView.flat_center(coord)
