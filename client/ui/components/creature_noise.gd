class_name CreatureNoise
extends Node
## O barulho dos Ecobeasts selvagens perto do Domador (.specs/creature-sounds/04-nearby-sounds.md).
## A tela de Explorar o alimenta a cada quadro com quem está no mapa.

const BUS := &"Ambience"
const SOUND_PATH := "res://assets/sounds/creature_near/%s_%d.ogg"
const VARIATIONS := 3
const HEAR_RADIUS := 8
const GROUND_BY_BIOME := {
	"temperate": "grass",
	"hill": "grass",
	"boreal": "bush",
	"stone": "gravel",
	"mountain": "gravel",
	"desert": "sand",
	"beach": "sand",
	"snow": "snow",
	"wshallow": "splash",
	"wdeep": "bubbles",
}
const GROWL := "growl"
const GROWL_CHANCE := 0.25
const NEAR_WAIT := Vector2(4.0, 9.0)
const FAR_WAIT := Vector2(10.0, 20.0)
const MAX_AT_ONCE := 2
const MIN_GAP := 1.0
const RETRY_WAIT := Vector2(0.5, 1.5)
const VOLUME_CURVE := 1.5

var _waits: Dictionary[int, float] = {}
var _since_last := MIN_GAP
var _playing: Array[AudioStreamPlayer2D] = []
var _streams: Dictionary[String, AudioStream] = {}


## `sources`: [{id, node, distance, biome}], com a distância em hexágonos até o Domador.
func update(sources: Array[Dictionary], audible: bool, delta: float) -> void:
	_since_last += delta
	var present: Dictionary[int, bool] = {}
	for source: Dictionary in sources:
		var id: int = source["id"]
		var distance: int = source["distance"]
		present[id] = true
		if distance > HEAR_RADIUS:
			_waits.erase(id)
			continue
		if not _waits.has(id):
			_waits[id] = randf() * wait_at(distance, randf())
			continue
		_waits[id] -= delta
		if _waits[id] > 0.0:
			continue
		if audible and _can_start():
			_play(source["node"], kind_for(source["biome"], randf()), distance)
			_waits[id] = wait_at(distance, randf())
		else:
			_waits[id] = randf_range(RETRY_WAIT.x, RETRY_WAIT.y)
	for id: int in _waits.keys():
		if not present.has(id):
			_waits.erase(id)
	if not audible:
		stop_all()


func playing_count() -> int:
	return _playing.size()


func stop_all() -> void:
	for player: AudioStreamPlayer2D in _playing:
		player.stop()
		player.queue_free()
	_playing.clear()


static func kind_for(biome: String, roll: float) -> String:
	if roll < GROWL_CHANCE or not GROUND_BY_BIOME.has(biome):
		return GROWL
	return GROUND_BY_BIOME[biome]


static func volume_at(distance: int) -> float:
	return pow(maxf(0.0, 1.0 - float(distance) / (HEAR_RADIUS + 1)), VOLUME_CURVE)


static func wait_at(distance: int, roll: float) -> float:
	var far := clampf(float(distance) / HEAR_RADIUS, 0.0, 1.0)
	return lerpf(lerpf(NEAR_WAIT.x, FAR_WAIT.x, far), lerpf(NEAR_WAIT.y, FAR_WAIT.y, far), roll)


func _can_start() -> bool:
	return playing_count() < MAX_AT_ONCE and _since_last >= MIN_GAP


func _play(node: Node2D, kind: String, distance: int) -> void:
	var stream := _stream(kind, randi_range(1, VARIATIONS))
	if stream == null or not is_instance_valid(node):
		return
	var player := AudioStreamPlayer2D.new()
	player.bus = BUS
	player.stream = stream
	# O volume vem da distância em hexágonos: o Godot só cuida do lado.
	player.attenuation = 0.0
	player.max_distance = 1.0e6
	player.panning_strength = 2.0
	player.volume_db = linear_to_db(volume_at(distance))
	player.finished.connect(player.queue_free)
	# Sai da lista também quando o Ecobeast some do mapa no meio do som.
	player.tree_exiting.connect(_playing.erase.bind(player))
	node.add_child(player)
	player.play()
	_playing.append(player)
	_since_last = 0.0


func _stream(kind: String, variation: int) -> AudioStream:
	var path := SOUND_PATH % [kind, variation]
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream if ResourceLoader.exists(path) else null
		if _streams[path] == null:
			push_warning("Barulho de Ecobeast sem arquivo: %s" % path)
	return _streams[path]
