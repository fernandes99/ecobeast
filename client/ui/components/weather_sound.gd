class_name WeatherSound
extends Node
## O som de fundo do tempo e o trovão (.specs/weather/05-weather-sounds.md). Filho do
## WeatherLayer, que o alimenta a cada quadro com a mesma mistura do desenho.

const BUS := &"Ambience"
const SOUND_PATH := "res://assets/sounds/weather/%s.ogg"
## O volume de cada tempo na força 1, de 0 a 1. O Limpo não tem som. A revisar no aparelho.
const LEVELS := {
	"cloudy": 0.45,
	"sunny": 0.3,
	"rain": 0.9,
	"storm": 1.0,
	"snow": 0.5,
	"fog": 0.55,
	"gale": 0.8,
	"sandstorm": 0.85,
}
## Quanto o volume anda por segundo atrás da meta: a troca leva uns 2 s.
const FOLLOW_PER_SECOND := 0.5
const THUNDER_CLOSE := preload("res://assets/sounds/weather/thunder_close.ogg")
const THUNDER_FAR := preload("res://assets/sounds/weather/thunder_far.ogg")
const THUNDER_MIN_DELAY := 0.3
const THUNDER_MAX_DELAY := 2.0
## Até este atraso, o trovão é o de perto.
const THUNDER_CLOSE_UNTIL := 1.0

var _players: Dictionary[String, AudioStreamPlayer] = {}
var _levels: Dictionary[String, float] = {}
var _audible := false


## `blend` é a mistura do WeatherLayer ([{id, strength}]); `audible` diz se a tela aparece.
func update(blend: Array[Dictionary], scale: float, audible: bool, delta: float) -> void:
	_audible = audible
	var targets: Dictionary[String, float] = {}
	if audible:
		for part: Dictionary in blend:
			var weather := GameData.get_weather(part["id"])
			if weather != null and LEVELS.has(weather.slug):
				targets[weather.slug] = targets.get(weather.slug, 0.0) + float(part["strength"]) * scale
	for slug: String in LEVELS:
		var goal: float = clampf(targets.get(slug, 0.0), 0.0, 1.0)
		var now := move_toward(_levels.get(slug, 0.0), goal, FOLLOW_PER_SECOND * delta)
		_levels[slug] = now
		_apply(slug, now)


func level_of(slug: String) -> float:
	return _levels.get(slug, 0.0)


func is_playing(slug: String) -> bool:
	return _players.get(slug) != null and _players[slug].playing


## Um clarão de força `power` (0 a 1): o trovão vem depois, como o som vem atrás da luz.
func thunder(power: float) -> void:
	if not _audible or power <= 0.0:
		return
	var delay := randf_range(THUNDER_MIN_DELAY, THUNDER_MAX_DELAY)
	await get_tree().create_timer(delay).timeout
	if not _audible or not is_inside_tree():
		return
	var player := AudioStreamPlayer.new()
	player.bus = BUS
	player.stream = THUNDER_CLOSE if delay <= THUNDER_CLOSE_UNTIL else THUNDER_FAR
	player.volume_db = linear_to_db(clampf(power, 0.05, 1.0))
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


func _apply(slug: String, volume: float) -> void:
	if volume <= 0.0:
		if _players.get(slug) != null:
			_players[slug].stop()
		return
	var player := _player(slug)
	if player == null:
		return
	player.volume_db = linear_to_db(volume * float(LEVELS[slug]))
	if not player.playing:
		player.play(randf() * player.stream.get_length())


func _player(slug: String) -> AudioStreamPlayer:
	if _players.has(slug):
		return _players[slug]
	var path := SOUND_PATH % slug
	if not ResourceLoader.exists(path):
		push_warning("Som do tempo sem arquivo: %s" % path)
		_players[slug] = null
		return null
	var player := AudioStreamPlayer.new()
	player.bus = BUS
	player.stream = load(path) as AudioStream
	add_child(player)
	_players[slug] = player
	return player


func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED:
		for slug: String in _players:
			if _players[slug] != null:
				_players[slug].stop()
			_levels[slug] = 0.0
		_audible = false
