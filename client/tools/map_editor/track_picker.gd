class_name TrackPicker
extends VBoxContainer

## As músicas do catálogo para marcar, com o ▶ para ouvir (area-music/02).

signal changed(tracks: Array[int])

## Tocar uma música faz parar a que toca em outra lista do F2.
const PREVIEWS := &"track_previews"

var _boxes: Dictionary[int, CheckBox] = {}
var _plays: Dictionary[int, Button] = {}
var _preview := AudioStreamPlayer.new()
var _playing_id := 0


func _init() -> void:
	add_to_group(PREVIEWS)
	add_theme_constant_override(&"separation", 2)
	var title := Label.new()
	title.text = "Músicas"
	title.theme_type_variation = &"BoldLabel"
	add_child(title)
	var hint := Label.new()
	hint.text = "Uma é sorteada por vez, sem repetir a anterior."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	add_child(hint)
	for row: Dictionary in GameData.music_tracks():
		var id := int(row["id"])
		var line := HBoxContainer.new()
		add_child(line)
		var box := CheckBox.new()
		box.text = str(row["name"])
		box.focus_mode = Control.FOCUS_NONE
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.toggled.connect(func(_on: bool) -> void: changed.emit(selected()))
		line.add_child(box)
		_boxes[id] = box
		var play := Button.new()
		play.text = "▶"
		play.flat = true
		play.focus_mode = Control.FOCUS_NONE
		var path := Music.TRACK_PATH % str(row["slug"])
		play.disabled = not ResourceLoader.exists(path)
		play.tooltip_text = "Sem o arquivo ainda" if play.disabled else "Ouvir"
		play.pressed.connect(_toggle_preview.bind(id, path))
		line.add_child(play)
		_plays[id] = play
	_preview.bus = Music.BUS
	_preview.finished.connect(stop_preview)
	add_child(_preview)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			stop_preview())


func set_tracks(tracks: Array) -> void:
	for id: int in _boxes:
		_boxes[id].set_pressed_no_signal(tracks.has(id) or tracks.has(float(id)))


## Os ids marcados, na ordem do catálogo.
func selected() -> Array[int]:
	var ids: Array[int] = []
	for id: int in _boxes:
		if _boxes[id].button_pressed:
			ids.append(id)
	return ids


func stop_preview() -> void:
	_preview.stop()
	if _plays.has(_playing_id):
		_plays[_playing_id].text = "▶"
	if _playing_id != 0:
		Music.hold(false)
	_playing_id = 0


func _toggle_preview(id: int, path: String) -> void:
	var again := _playing_id == id
	get_tree().call_group(PREVIEWS, &"stop_preview")
	if again:
		return
	Music.hold(true)
	_preview.stream = load(path) as AudioStream
	_preview.play()
	_playing_id = id
	_plays[id].text = "■"


func _exit_tree() -> void:
	stop_preview()
