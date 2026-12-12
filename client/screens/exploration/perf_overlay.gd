class_name PerfOverlay
extends PanelContainer
## A placa de desempenho de Explorar, só na build de depuração (performance/02): o custo
## de cada quadro e as chaves que escondem cada camada do mapa, para medir no celular.

signal layer_toggled(layer: StringName, on: bool)
signal art_changed(texels: int)

const LAYERS: Array[StringName] = [&"fog", &"light", &"night", &"weather", &"decorations", &"animations", &"minimap"]
const LAYER_TEXTS: Dictionary[StringName, String] = {
	&"fog": "Névoa", &"light": "Luz", &"night": "Noite", &"weather": "Tempo",
	&"decorations": "Decorações", &"animations": "Animações", &"minimap": "Minimapa",
}
## Começam desligadas; as outras, ligadas como no jogo.
const OFF_AT_START: Array[StringName] = [&"night"]
const ART_MODES: Array[int] = [ExplorationScreen.DEFAULT_ART_TEXELS, 2, 0]
const ART_TEXTS: Dictionary[int, String] = {0: "Arte: normal", 2: "Arte: 2 por pixel", 1: "Arte: 1 por pixel"}
const REFRESH_SECONDS := 0.5
const FONT_SIZE := 18
const BUTTON_HEIGHT := 44.0
const WIDTH := 330.0

var extra_viewport := RID()
var _stats := Label.new()
var _art: Button = null
var _art_index := 0
var _clock := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size.x = WIDTH
	var column := VBoxContainer.new()
	add_child(column)
	_stats.add_theme_font_size_override(&"font_size", FONT_SIZE)
	column.add_child(_stats)
	var grid := GridContainer.new()
	grid.columns = 2
	column.add_child(grid)
	for layer: StringName in LAYERS:
		var button := _button(LAYER_TEXTS[layer])
		button.toggle_mode = true
		button.button_pressed = not OFF_AT_START.has(layer)
		button.toggled.connect(func(on: bool) -> void: layer_toggled.emit(layer, on))
		grid.add_child(button)
	_art = _button(ART_TEXTS[ART_MODES[0]])
	_art.pressed.connect(_next_art)
	column.add_child(_art)


func _ready() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	visibility_changed.connect(func() -> void: _clock = REFRESH_SECONDS)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _clock < REFRESH_SECONDS:
		return
	_clock = 0.0
	var root := get_viewport().get_viewport_rid()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(root)
	var cpu_draw := RenderingServer.viewport_get_measured_render_time_cpu(root)
	if extra_viewport.is_valid():
		RenderingServer.viewport_set_measure_render_time(extra_viewport, true)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(extra_viewport)
		cpu_draw += RenderingServer.viewport_get_measured_render_time_cpu(extra_viewport)
	var lines: Array[String] = [
		"%d FPS" % Performance.get_monitor(Performance.TIME_FPS),
		"Quadro (CPU): %.1f ms" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0),
		"Desenho: CPU %.1f ms · GPU %.1f ms" % [cpu_draw, gpu],
		"Chamadas de desenho: %d" % RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"Nós: %d" % Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"%s · %d×%d" % [ProjectSettings.get_setting("rendering/renderer/rendering_method", ""), get_window().size.x, get_window().size.y],
	]
	_stats.text = "\n".join(lines)


func _next_art() -> void:
	_art_index = (_art_index + 1) % ART_MODES.size()
	_art.text = ART_TEXTS[ART_MODES[_art_index]]
	art_changed.emit(ART_MODES[_art_index])


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = &"OutlineButton"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = BUTTON_HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override(&"font_size", FONT_SIZE)
	return button
