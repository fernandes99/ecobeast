class_name HubEnergy
extends VBoxContainer
## A energia na Home (.specs/energy/02-energy-hud.md): a pílula com o raio e "7/10", e
## embaixo dela o relógio do próximo ponto ("+1 em 06:12"). Fica logo abaixo da pílula das
## moedas. Tocar abre o painel da energia, com a recarga.

signal pressed

const NEXT_FONT := 18
const NEXT_OUTLINE := 6
const NEXT_TEXT := "+1 em %s"

var _pill := HubCoinPill.new(HubCoinPill.ENERGY)
var _next := Label.new()
var _clock := Timer.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 2)
	_pill.pressed.connect(pressed.emit)
	add_child(_pill)
	_next.add_theme_font_override(&"font", HubCoinPill.EXTRA_BOLD)
	_next.add_theme_font_size_override(&"font_size", NEXT_FONT)
	_next.add_theme_color_override(&"font_color", Color.WHITE)
	_next.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
	_next.add_theme_constant_override(&"outline_size", NEXT_OUTLINE)
	_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_next.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_next)
	_clock.wait_time = 1.0
	_clock.timeout.connect(_tick)
	add_child(_clock)


func _ready() -> void:
	_clock.start()


func set_player(player: Player) -> void:
	var max_energy := int(GameData.energy_rules().get("max_energy", 10))
	_pill.set_text("%d/%d" % [player.energy, max_energy] if player.energy <= max_energy else str(player.energy))
	_show_next()


func _show_next() -> void:
	var left := Session.player.energy_seconds_left() if Session.player != null else -1
	_next.visible = left >= 0
	if left >= 0:
		_next.text = NEXT_TEXT % EnergyPanel._clock_text(left)


func _tick() -> void:
	_show_next()
	Session.refresh_energy_if_due()
