extends Node

const BUS := &"Music"
const BATTLE_TRACKS: Dictionary[StringName, AudioStream] = {
	&"wild": preload("res://assets/music/battle_wild.ogg"),
	&"tamer": preload("res://assets/music/battle_tamer.ogg"),
	&"arena": preload("res://assets/music/battle_arena.ogg"),
}
const VICTORY := preload("res://assets/music/victory.ogg")
const EXPLORE := preload("res://assets/music/explore.ogg")
const SILENT_DB := -60.0
const CROSSFADE := 1.5
const TRACK_PATH := "res://assets/music/%s.ogg"
const OPENING := preload("res://assets/music/opening.ogg")
## A música de abertura toca baixinha (hub-start/07).
const OPENING_DB := -10.0
const OPENING_FADE_IN := 2.0
const MENU_TRACKS: PackedStringArray = ["hub_1", "hub_2"]
const MENU_SCREENS: Array[StringName] = [
	&"hub", &"shop", &"team", &"storage", &"bag", &"codex", &"creature_details", &"profile",
	&"settings", &"appearance", &"starter_select", &"ranked", &"heal_station",
	&"archipelago", &"travel", &"explore_menu", &"placeholder",
]

var _player := AudioStreamPlayer.new()
var _spare := AudioStreamPlayer.new()
var _fade: Tween = null
var _fading_out: bool = false
var _old_fade: Tween = null
var _list: PackedStringArray = []
var _current_slug := ""
var _spare_slug := ""
var _tracks: Dictionary[String, AudioStream] = {}
var _opening: AudioStreamOggVorbis = null
var _held := false
var _held_mutes: Dictionary[StringName, bool] = {}


func _ready() -> void:
	for player: AudioStreamPlayer in [_player, _spare]:
		player.bus = BUS
		add_child(player)
		player.finished.connect(_on_finished.bind(player))
	Router.screen_changed.connect(_on_screen_changed)


## A música do Hub e das telas de menu (hub-start/24).
func play_menu() -> void:
	play_list(MENU_TRACKS)


func play_battle(opponent: StringName) -> void:
	var stream: AudioStream = BATTLE_TRACKS.get(opponent)
	if stream == null or _is_playing(stream):
		return
	_start(stream)


func play_victory() -> void:
	_start(VICTORY)


func play_explore(fade_in: float = 0.0) -> void:
	if _is_playing(EXPLORE):
		return
	if _fading_back(EXPLORE):
		_list = []
		_reverse()
		return
	if not _list.is_empty() and _player.playing and not _fading_out:
		_list = []
		_crossfade_to(EXPLORE, "")
		return
	_start(EXPLORE)
	if fade_in > 0.0:
		_player.volume_db = SILENT_DB
		_fade = create_tween()
		_fade.tween_property(_player, "volume_db", 0.0, fade_in)


## A música da abertura do Hub, em loop e baixinha, entrando aos poucos.
func play_opening() -> void:
	if _opening == null:
		_opening = OPENING.duplicate() as AudioStreamOggVorbis
		_opening.loop = true
	if _is_playing(_opening):
		return
	_start(_opening)
	_player.volume_db = SILENT_DB
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", OPENING_DB, OPENING_FADE_IN)


## Toca uma música sorteada da lista e, quando ela acaba, outra (area-music/03).
## Sem nenhum arquivo da lista, toca a música de Explorar.
func play_list(slugs: PackedStringArray) -> void:
	var available: PackedStringArray = []
	for slug: String in slugs:
		if _track(slug) != null:
			available.append(slug)
	if available.is_empty():
		play_explore(CROSSFADE)
		return
	_list = available
	if not _current_slug.is_empty() and _current_slug in _list and _player.playing and not _fading_out:
		return
	if not _spare_slug.is_empty() and _spare_slug in _list and _fading_back(_track(_spare_slug)):
		_reverse()
		return
	var slug := _pick()
	_crossfade_to(_track(slug), slug)


## Cala o jogo enquanto o F2 toca uma música para ouvir: pausa a música e silencia
## os outros sons, devolvendo cada barramento como estava (area-music/06).
func hold(on: bool) -> void:
	if on == _held:
		return
	_held = on
	_apply_hold()
	for bus: StringName in [AudioSettings.VOICES_BUS, AudioSettings.SFX_BUS, AudioSettings.AMBIENCE_BUS]:
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			continue
		if on:
			_held_mutes[bus] = AudioServer.is_bus_mute(index)
			AudioServer.set_bus_mute(index, true)
		else:
			AudioServer.set_bus_mute(index, bool(_held_mutes.get(bus, false)))


func fade_out(seconds: float = 1.0) -> void:
	_list = []
	_current_slug = ""
	if not _player.playing or _fading_out:
		return
	_stop_fade()
	_fading_out = true
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", SILENT_DB, seconds)
	_fade.tween_callback(stop)


func stop() -> void:
	_list = []
	_current_slug = ""
	_stop_fade()
	_stop_old()
	_player.stop()
	_player.volume_db = 0.0


func _is_playing(stream: AudioStream) -> bool:
	return _player.playing and _player.stream == stream and not _fading_out


func _start(stream: AudioStream) -> void:
	_list = []
	_current_slug = ""
	_stop_fade()
	_stop_old()
	_player.volume_db = 0.0
	_player.stream = stream
	_player.play()
	_apply_hold()


func _crossfade_to(stream: AudioStream, slug: String) -> void:
	_stop_fade()
	_stop_old()
	var old := _player
	_player = _spare
	_spare = old
	_spare_slug = _current_slug
	_current_slug = slug
	_player.stream = stream
	_player.volume_db = SILENT_DB
	_player.play()
	_apply_hold()
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", 0.0, CROSSFADE)
	if old.playing:
		_old_fade = create_tween()
		_old_fade.tween_property(old, "volume_db", SILENT_DB, CROSSFADE)
		_old_fade.tween_callback(old.stop)


## A música que está sumindo é a pedida: voltar no meio da troca (area-music/03).
func _fading_back(stream: AudioStream) -> bool:
	return _old_fade != null and _old_fade.is_running() and _spare.playing and _spare.stream == stream


## Inverte a troca em andamento, sem recomeçar nenhuma das duas músicas.
func _reverse() -> void:
	_stop_fade()
	_old_fade.kill()
	var back := _spare
	_spare = _player
	_player = back
	var slug := _spare_slug
	_spare_slug = _current_slug
	_current_slug = slug
	_fade = create_tween()
	_fade.tween_property(_player, "volume_db", 0.0, CROSSFADE)
	_old_fade = create_tween()
	_old_fade.tween_property(_spare, "volume_db", SILENT_DB, CROSSFADE)
	_old_fade.tween_callback(_spare.stop)


## Explorar, a luta e os Interiores cuidam da sua; a abertura do Hub chama o play_menu no fim.
func _on_screen_changed(id: StringName) -> void:
	if id == &"login":
		fade_out()
	elif id in MENU_SCREENS and not _is_playing(_opening):
		play_menu()


func _on_finished(player: AudioStreamPlayer) -> void:
	if player != _player or _list.is_empty() or _current_slug.is_empty():
		return
	_current_slug = _pick()
	_player.stream = _track(_current_slug)
	_player.volume_db = 0.0
	_player.play()
	_apply_hold()


func _pick() -> String:
	var choices := _list.duplicate()
	if choices.size() > 1:
		var index := choices.find(_current_slug)
		if index >= 0:
			choices.remove_at(index)
	return choices[randi() % choices.size()]


## A cópia sem repetir sozinha, para o fim puxar a próxima da lista.
func _track(slug: String) -> AudioStream:
	if _tracks.has(slug):
		return _tracks[slug]
	var path := TRACK_PATH % slug
	if not ResourceLoader.exists(path):
		push_warning("Música sem arquivo: %s" % path)
		_tracks[slug] = null
		return null
	var stream: AudioStream = (load(path) as AudioStream).duplicate()
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_tracks[slug] = stream
	return stream


func _apply_hold() -> void:
	for player: AudioStreamPlayer in [_player, _spare]:
		player.stream_paused = _held


func _stop_fade() -> void:
	_fading_out = false
	if _fade != null:
		_fade.kill()
		_fade = null


func _stop_old() -> void:
	if _old_fade != null:
		_old_fade.kill()
		_old_fade = null
	_spare_slug = ""
	_spare.stop()
	_spare.volume_db = 0.0
