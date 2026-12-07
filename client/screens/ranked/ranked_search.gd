class_name RankedSearch
extends Control
## A busca do adversário (competitive/06): o radar girando com as espadas no meio, "Procurando
## adversário" com os pontinhos, a Glória de quem busca e o Cancelar.

signal canceled

const RADAR := 420.0
const RINGS := 3
const SWEEP_SECONDS := 1.6
const SWEEP_ARC := 1.1
const SWEEP_STEPS := 14
const BLIP_SECONDS := 0.55
const BLIP_COUNT := 4
const CORE := 132.0
const DOTS_SECONDS := 0.4
const TEXT := "Procurando adversário"
const CANCEL_WIDTH := 260.0

var _radar := Control.new()
var _time := 0.0
var _text: Label
var _sub: Label
var _blips: Array[Vector2] = []


func open(glory: int) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	RankedStyle.backdrop(self)
	var glow := TextureRect.new()
	glow.texture = TeamShowcase._radial(UiPalette.HUD_BLUE_BRIGHT)
	TeamShowcase._stretch(glow)
	add_child(glow)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 26)
	center.add_child(column)
	_radar.custom_minimum_size = Vector2(RADAR, RADAR)
	_radar.size_flags_horizontal = SIZE_SHRINK_CENTER
	_radar.mouse_filter = MOUSE_FILTER_IGNORE
	_radar.draw.connect(_draw_radar)
	var core := RankedStyle.icon_disc(RankedStyle.SWORDS, CORE, UiPalette.HUD_BLUE)
	core.position = Vector2(RADAR - CORE, RADAR - CORE) / 2.0
	core.size = Vector2(CORE, CORE)
	_radar.add_child(core)
	column.add_child(_radar)
	_text = RankedStyle.label(TEXT, 36)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.custom_minimum_size.x = 520
	column.add_child(_text)
	_sub = RankedStyle.label("Glória %s · times de nível parecido" % NumberFormat.thousands(glory), 21, UiPalette.HUD_DIM, true)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_sub)
	var gap := Control.new()
	gap.custom_minimum_size.y = 30
	column.add_child(gap)
	var button := RankedStyle.blue_button("Cancelar")
	button.custom_minimum_size.x = CANCEL_WIDTH
	button.size_flags_horizontal = SIZE_SHRINK_CENTER
	button.pressed.connect(cancel)
	column.add_child(button)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for index: int in BLIP_COUNT:
		_blips.append(Vector2(random.randf() * TAU, random.randf_range(0.42, 0.9)))


## Para a prévia: põe o radar num instante parado.
func freeze_at(seconds: float) -> void:
	_time = seconds
	set_process(false)
	_tick()


func _process(delta: float) -> void:
	_time += delta
	_tick()


func _tick() -> void:
	_text.text = TEXT + ".".repeat(int(_time / DOTS_SECONDS) % 4)
	_radar.queue_redraw()


func _draw_radar() -> void:
	var center := _radar.size / 2.0
	var radius := RADAR / 2.0
	_radar.draw_circle(center, radius, Color(UiPalette.HUD_BLUE_DISC, 0.85), true, -1.0, true)
	for ring: int in RINGS:
		var r := radius * (ring + 1) / RINGS
		_radar.draw_arc(center, r - 1.5, 0.0, TAU, 96, Color(UiPalette.HUD_BLUE_BRIGHT, 0.35 + 0.15 * ring), 3.0, true)
	_radar.draw_line(center - Vector2(radius, 0), center + Vector2(radius, 0), Color(UiPalette.HUD_BLUE_BRIGHT, 0.18), 2.0, true)
	_radar.draw_line(center - Vector2(0, radius), center + Vector2(0, radius), Color(UiPalette.HUD_BLUE_BRIGHT, 0.18), 2.0, true)
	var angle := fmod(_time / SWEEP_SECONDS, 1.0) * TAU - PI / 2.0
	for step: int in SWEEP_STEPS:
		var from := angle - SWEEP_ARC * (step + 1) / SWEEP_STEPS
		var to := angle - SWEEP_ARC * step / SWEEP_STEPS
		var alpha := 0.42 * (1.0 - float(step) / SWEEP_STEPS)
		var points := PackedVector2Array([center])
		for k: int in 5:
			var a := lerpf(from, to, k / 4.0)
			points.append(center + Vector2(cos(a), sin(a)) * (radius - 3.0))
		_radar.draw_colored_polygon(points, Color(UiPalette.HUD_BLUE_BRIGHT, alpha))
	_radar.draw_line(center, center + Vector2(cos(angle), sin(angle)) * (radius - 3.0), UiPalette.HUD_ICE, 3.0, true)
	for blip: Vector2 in _blips:
		var behind := fposmod(angle - blip.x, TAU)
		var seconds_since := behind / TAU * SWEEP_SECONDS
		if seconds_since > BLIP_SECONDS * 2.0:
			continue
		var fade := 1.0 - seconds_since / (BLIP_SECONDS * 2.0)
		var spot := center + Vector2(cos(blip.x), sin(blip.x)) * radius * blip.y
		_radar.draw_circle(spot, 14.0, Color(UiPalette.HUD_GOLD, 0.3 * fade), true, -1.0, true)
		_radar.draw_circle(spot, 7.0, Color(UiPalette.HUD_GOLD, fade), true, -1.0, true)
	_radar.draw_arc(center, radius - 1.5, 0.0, TAU, 96, UiPalette.HUD_BLUE_BRIGHT, 3.0, true)


func cancel() -> void:
	canceled.emit()
	queue_free()
