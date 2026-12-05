extends Node
## O tempo do mundo (.specs/weather/): os próximos tempos vêm do servidor e daí em
## diante o jogo conta sozinho, como o WorldClock, sem o relógio do celular.

signal synced

const PATH := "/v1/world-weather"
## A troca de um tempo para o outro, centrada na fronteira.
const FADE_MS := 120000.0
const RETRY_MS := 10000
const NIGHT_SLUG := "night"
## Os biomas do mapa que não estão em `biomes`, levados a um que está (o MAP_BIOME_ALIASES
## do servidor).
const MAP_BIOME_ALIASES := {"glacier": "snow", "lshallow": "wshallow", "ldeep": "wdeep"}

## Só para testar: o tempo forçado neste aparelho (0 desliga) e a força dele.
var debug_weather_id := 0
var debug_strength := 1.0

var _synced := false
var _syncing := false
var _last_try := -RETRY_MS
var _previous_id := Weather.CLEAR
## Cada um: {"id": int, "start": ticks em ms, "duration": ms}.
var _segments: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and _synced:
		sync()


func _process(_delta: float) -> void:
	if _synced and _segment_index() >= _segments.size() - 1 and Time.get_ticks_msec() - _last_try >= RETRY_MS:
		sync()


## Pede o tempo ao servidor. Falhou, fica como estava e tenta de novo depois.
func sync() -> bool:
	if _syncing:
		return false
	_syncing = true
	_last_try = Time.get_ticks_msec()
	var sent := Time.get_ticks_msec()
	var response: ApiResponse = await Api.request(HTTPClient.METHOD_GET, PATH)
	_syncing = false
	var data: Dictionary = response.data if response.ok and response.data is Dictionary else {}
	var current: Variant = data.get("current")
	var following: Variant = data.get("next")
	if not (current is Dictionary and following is Array):
		return false
	var now := Time.get_ticks_msec()
	var start := now - (now - sent) * 0.5 - float(current.get("elapsed_s", 0.0)) * 1000.0
	var segments: Array[Dictionary] = [_segment(current, start)]
	for row: Variant in following:
		if row is Dictionary:
			var last := segments.back() as Dictionary
			segments.append(_segment(row, last["start"] + last["duration"]))
	_segments = segments
	_previous_id = int(data.get("previous_weather_id", Weather.CLEAR))
	var first := not _synced
	_synced = true
	if first:
		synced.emit()
	return true


func is_synced() -> bool:
	return _synced


## Os um ou dois tempos do mundo que aparecem agora, somando 1:
## [{"id": int, "strength": float}].
func world_blend() -> Array[Dictionary]:
	if debug_weather_id > 0:
		return _pair(Weather.CLEAR, debug_weather_id, debug_strength)
	if not _synced or _segments.is_empty():
		return [{"id": Weather.CLEAR, "strength": 1.0}]
	var index := _segment_index()
	var segment := _segments[index]
	var now := float(Time.get_ticks_msec())
	var since: float = now - segment["start"]
	var left: float = segment["start"] + segment["duration"] - now
	var half := FADE_MS * 0.5
	var previous_id: int = _segments[index - 1]["id"] if index > 0 else _previous_id
	if since < half and previous_id != segment["id"]:
		return _pair(previous_id, segment["id"], 0.5 + since / FADE_MS)
	if left < half and index + 1 < _segments.size() and _segments[index + 1]["id"] != segment["id"]:
		return _pair(_segments[index + 1]["id"], segment["id"], 0.5 + maxf(left, 0.0) / FADE_MS)
	return [{"id": segment["id"], "strength": 1.0}]


## A mistura traduzida pelo bioma do mapa e pela parte do dia de agora.
func shown_blend(map_biome: String) -> Array[Dictionary]:
	var phase := WorldClock.phase()
	var phase_slug := phase.slug if phase != null else ""
	var merged: Array[Dictionary] = []
	for part: Dictionary in world_blend():
		var id := shown_weather(part["id"], map_biome, phase_slug)
		var found := false
		for other: Dictionary in merged:
			if other["id"] == id:
				other["strength"] += part["strength"]
				found = true
		if not found:
			merged.append({"id": id, "strength": part["strength"]})
	return merged


## O tempo que aparece no lugar do tempo do mundo: primeiro a variante do bioma, depois
## a da noite (o shownWeatherId do servidor).
func shown_weather(world_id: int, map_biome: String, phase_slug: String) -> int:
	var by_biome := GameData.weather_variant(world_id, MAP_BIOME_ALIASES.get(map_biome, map_biome))
	if phase_slug != NIGHT_SLUG:
		return by_biome
	var weather := GameData.get_weather(by_biome)
	if weather == null or weather.night_weather_id == 0:
		return by_biome
	return weather.night_weather_id


## O tempo mais forte da mistura traduzida.
func shown_id(map_biome: String) -> int:
	var best := {"id": Weather.CLEAR, "strength": -1.0}
	for part: Dictionary in shown_blend(map_biome):
		if part["strength"] > best["strength"]:
			best = part
	return best["id"]


## "Chuva 72% · troca em 5min10s": o tempo do mundo, para o debug.
func status_text() -> String:
	var parts: Array[String] = []
	for part: Dictionary in world_blend():
		var weather := GameData.get_weather(part["id"])
		parts.append("%s %d%%" % [weather.name if weather else "?", roundi(part["strength"] * 100.0)])
	var text := " + ".join(parts)
	if debug_weather_id > 0:
		return text + " · forçado"
	if not _synced or _segments.is_empty():
		return text + " · sem servidor"
	var segment := _segments[_segment_index()]
	var left := maxi(0, roundi((segment["start"] + segment["duration"] - Time.get_ticks_msec()) / 1000.0))
	return "%s · troca em %dmin%02ds" % [text, floori(left / 60.0), left % 60]


func _segment_index() -> int:
	var now := float(Time.get_ticks_msec())
	for index in _segments.size():
		var segment := _segments[index]
		if now < segment["start"] + segment["duration"]:
			return index
	return _segments.size() - 1


## `to` com a força `strength` e `from` com o resto.
func _pair(from: int, to: int, strength: float) -> Array[Dictionary]:
	var clamped := clampf(strength, 0.0, 1.0)
	if from == to or clamped >= 1.0:
		return [{"id": to, "strength": 1.0}]
	return [{"id": from, "strength": 1.0 - clamped}, {"id": to, "strength": clamped}]


func _segment(row: Dictionary, start: float) -> Dictionary:
	return {
		"id": int(row.get("weather_id", Weather.CLEAR)),
		"start": start,
		"duration": float(row.get("duration_s", 0.0)) * 1000.0,
	}
