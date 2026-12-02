extends Control
## As Configurações (hub-start/02): o jeito de andar (joystick-movement/01), os volumes,
## o Sair da conta e, só em depuração, o Apagar progresso.

const RESET_TEXT := "Apagar progresso"
const CONFIRM_TEXT := "Toque de novo para apagar"
const LABEL_FONT := 24
const SLIDER_HEIGHT := 48
const TRACK_HEIGHT := 8
const GRABBER_SIZE := 36
const MOVEMENT_MODES: Array[StringName] = [&"joystick", &"touch"]
const MOVEMENT_NAMES: Array[String] = ["Joystick", "Toque"]
const MOVEMENT_BUTTON_HEIGHT := 64

var _busy: bool = false
var _movement_buttons: Array[Button] = []

@onready var _volumes: VBoxContainer = %Volumes
@onready var _logout_button: Button = %LogoutButton
@onready var _reset_button: Button = %ResetButton
@onready var _error_label: Label = %ErrorLabel
@onready var _back_button: Button = %BackButton
@onready var _confirm_timer: Timer = %ConfirmTimer


func _ready() -> void:
	_build_movement()
	_add_volume("Música", AudioSettings.music_volume(), AudioSettings.set_music_volume)
	_add_volume("Sons", AudioSettings.sounds_volume(), AudioSettings.set_sounds_volume)
	_reset_button.visible = OS.is_debug_build()
	_logout_button.pressed.connect(_logout)
	_reset_button.pressed.connect(_reset)
	_back_button.pressed.connect(Router.back)
	_confirm_timer.timeout.connect(_disarm)


func handle_back() -> bool:
	return _busy


func _add_volume(title: String, volume: float, store: Callable) -> void:
	var header := HBoxContainer.new()
	var label := Label.new()
	label.text = title
	label.theme_type_variation = &"BoldLabel"
	label.add_theme_font_size_override(&"font_size", LABEL_FONT)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(label)
	var percent := Label.new()
	percent.theme_type_variation = &"SecondaryLabel"
	percent.add_theme_font_size_override(&"font_size", LABEL_FONT)
	header.add_child(percent)
	_volumes.add_child(header)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = roundf(volume * 100.0)
	slider.custom_minimum_size.y = SLIDER_HEIGHT
	_paint_slider(slider)
	_volumes.add_child(slider)
	percent.text = "%d%%" % int(slider.value)
	slider.value_changed.connect(func(value: float) -> void:
		percent.text = "%d%%" % int(value)
		store.call(value / 100.0))


func _build_movement() -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"SectionPanel"
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", _volumes.get_theme_constant(&"separation"))
	panel.add_child(column)
	var label := Label.new()
	label.text = "Movimento"
	label.theme_type_variation = &"BoldLabel"
	label.add_theme_font_size_override(&"font_size", LABEL_FONT)
	column.add_child(label)
	var row := HBoxContainer.new()
	column.add_child(row)
	for index: int in MOVEMENT_MODES.size():
		var button := Button.new()
		button.text = MOVEMENT_NAMES[index]
		button.custom_minimum_size.y = MOVEMENT_BUTTON_HEIGHT
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.pressed.connect(_choose_movement.bind(MOVEMENT_MODES[index]))
		row.add_child(button)
		_movement_buttons.append(button)
	var sound_panel := _volumes.get_parent()
	sound_panel.get_parent().add_child(panel)
	sound_panel.get_parent().move_child(panel, sound_panel.get_index())
	_show_movement()


func _choose_movement(mode: StringName) -> void:
	ViewSettings.set_movement(mode)
	_show_movement()


func _show_movement() -> void:
	var current := ViewSettings.movement()
	for index: int in _movement_buttons.size():
		var chosen := MOVEMENT_MODES[index] == current
		_movement_buttons[index].theme_type_variation = &"" if chosen else &"OutlineButton"


func _paint_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = UiPalette.TRACK
	track.set_corner_radius_all(TRACK_HEIGHT)
	track.content_margin_top = TRACK_HEIGHT / 2.0
	track.content_margin_bottom = TRACK_HEIGHT / 2.0
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = UiPalette.ACCENT
	slider.add_theme_stylebox_override(&"slider", track)
	slider.add_theme_stylebox_override(&"grabber_area", fill)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", fill)
	var grabber := _circle(UiPalette.TEXT)
	slider.add_theme_icon_override(&"grabber", grabber)
	slider.add_theme_icon_override(&"grabber_highlight", grabber)
	slider.add_theme_icon_override(&"grabber_disabled", grabber)


static func _circle(color: Color) -> ImageTexture:
	var image := Image.create_empty(GRABBER_SIZE, GRABBER_SIZE, false, Image.FORMAT_RGBA8)
	var radius := GRABBER_SIZE / 2.0
	for y: int in GRABBER_SIZE:
		for x: int in GRABBER_SIZE:
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(radius, radius))
			var dot := color
			dot.a = clampf(radius - distance, 0.0, 1.0)
			image.set_pixel(x, y, dot)
	return ImageTexture.create_from_image(image)


func _logout() -> void:
	_busy = true
	_logout_button.disabled = true
	await Session.logout()
	Router.go_to(&"login")


func _reset() -> void:
	if _confirm_timer.is_stopped():
		_reset_button.text = CONFIRM_TEXT
		_error_label.hide()
		_confirm_timer.start()
		return
	_confirm_timer.stop()
	_busy = true
	_reset_button.disabled = true
	var result: Result = await Session.reset_progress()
	if result.ok:
		result = await Home.start()
	if result.ok:
		return
	_busy = false
	_reset_button.disabled = false
	_disarm()
	_error_label.text = result.error
	_error_label.show()


func _disarm() -> void:
	_reset_button.text = RESET_TEXT
