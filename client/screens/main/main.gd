extends Control

const OFFLINE_MESSAGE := "Não foi possível conectar ao servidor. Confira sua internet e tente de novo."
const OLD_SAVE_FILES: Array[String] = ["user://save.json", "user://save.tmp.json", "user://save.corrupted.json"]

const CONNECTING_TEXT := "Conectando ao servidor…"

var _catalog_loaded := false
var _splash := SplashView.new()
var _content_viewer: ContentViewer = null
var _map_editor: MapEditor = null
var _wardrobe_editor: WardrobeEditor = null


func _ready() -> void:
	AudioSettings.apply()
	TouchScroll.watch(get_tree())
	%Background.texture = _background_gradient()
	Router.set_host(%ScreenHost)
	add_child(_splash)
	move_child(_splash, %ScreenHost.get_index() + 1)
	%RetryButton.pressed.connect(_boot)
	Session.logged_in.connect(_load_player)
	Api.session_lost.connect(_open_login)
	_delete_old_saves()
	_boot()


func _delete_old_saves() -> void:
	for path: String in OLD_SAVE_FILES:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _background_gradient() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, UiPalette.BACKGROUND)
	gradient.set_color(1, UiPalette.BACKGROUND_DEEP)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	return texture


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Router.back()


func _unhandled_input(event: InputEvent) -> void:
	if _is_content_viewer_key(event):
		get_viewport().set_input_as_handled()
		_toggle_content_viewer()
		return
	if _is_dev_key(event, KEY_F2):
		get_viewport().set_input_as_handled()
		_toggle_map_editor()
		return
	if _is_dev_key(event, KEY_F6):
		get_viewport().set_input_as_handled()
		_toggle_wardrobe_editor()
		return
	# Esc no editor faz o papel do voltar do Android.
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Router.back()


## F1, só com o jogo rodando pelo editor: a tag "editor" não existe em nenhum jogo
## exportado, nem no de depuração. A tecla fica fora do Input Map para não aparecer
## nas configurações do jogo.
func _is_content_viewer_key(event: InputEvent) -> bool:
	return _is_dev_key(event, KEY_F1)


func _is_dev_key(event: InputEvent, keycode: Key) -> bool:
	var key := event as InputEventKey
	return key != null and key.pressed and not key.echo and key.keycode == keycode and OS.has_feature("editor")


func _toggle_content_viewer() -> void:
	if _content_viewer == null:
		_content_viewer = ContentViewer.new()
		add_child(_content_viewer)
		_content_viewer.show()
	else:
		_content_viewer.visible = not _content_viewer.visible


func _toggle_map_editor() -> void:
	if _map_editor == null:
		_map_editor = MapEditor.new()
		add_child(_map_editor)
		_map_editor.show()
	elif _map_editor.visible:
		_map_editor.close()
	else:
		_map_editor.show()


func _toggle_wardrobe_editor() -> void:
	if _wardrobe_editor == null:
		_wardrobe_editor = WardrobeEditor.new()
		add_child(_wardrobe_editor)
		_wardrobe_editor.show()
	elif _wardrobe_editor.visible:
		_wardrobe_editor.close()
	else:
		_wardrobe_editor.show()


func _boot() -> void:
	_hide_load_error()
	if not _catalog_loaded:
		_splash.show_step(CONNECTING_TEXT, 0.15)
		var status: int = await GameData.load_catalog()
		if status == GameData.LOAD_INVALID:
			_show_data_errors(GameData.errors)
			return
		if status == GameData.LOAD_OFFLINE:
			_show_load_error(OFFLINE_MESSAGE)
			return
		var story_errors := Story.load_scenes()
		story_errors.append_array(TutorialSteps.errors())
		story_errors.append_array(TourScript.errors())
		if not story_errors.is_empty():
			_show_data_errors(story_errors)
			return
		_catalog_loaded = true
		WorldClock.sync()
		WorldWeather.sync()
		_splash.show_step(CONNECTING_TEXT, 0.45)

	if Session.has_auth_session():
		_load_player()
	else:
		_open_login()


func _load_player() -> void:
	_splash.show_step("Carregando seu Domador…", 0.6)
	var result: Result = await Session.load_player()
	if result.ok:
		_splash.show_step("Preparando a ilha…", 0.8)
		result = await Session.load_home()
	if result.ok:
		result = await Home.start()
	if result.ok:
		_hide_load_error()
		_splash.finish()
	elif Session.has_auth_session():
		_show_load_error(result.error)
	# Sem sessão, o Api.session_lost já levou à tela de login.


func _open_login() -> void:
	_hide_load_error()
	Router.go_to(&"login")
	_splash.finish()


func _show_load_error(message: String) -> void:
	_splash.hide_now()
	%LoadErrorMessage.text = message
	%LoadErrorView.visible = true
	%ScreenHost.visible = false


func _hide_load_error() -> void:
	%LoadErrorView.visible = false
	%ScreenHost.visible = true


func _show_data_errors(errors: Array[String]) -> void:
	_splash.hide_now()
	for error: String in errors:
		push_error(error)
	%ErrorList.text = "\n".join(errors)
	%ErrorView.visible = true
