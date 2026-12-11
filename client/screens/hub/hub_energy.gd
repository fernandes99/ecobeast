class_name HubEnergy
extends HubCapsule
## A energia na faixa do topo da Home (energy/02 e hub-start/32, RF-02): o raio, o "7/10" e,
## abaixo do máximo, o tempo até o próximo ponto ("06:12") na mesma linha. Tocar nela, ou no
## "+", abre o painel da energia, com a recarga.

signal pressed

const ENERGY := preload("res://assets/ui/hud_icons/energy.png")
const CLOCK_FONT := 15
const CLOCK_GAP := 10.0
## O relógio ocupa sempre a largura do mais largo, para a cápsula não tremer a cada segundo.
const CLOCK_SAMPLE := "00:00"

var _value: Label
var _next: Label
var _clock := Timer.new()


func _init() -> void:
	_build_capsule()
	_add_icon(ENERGY)
	_value = _add_value()
	_next = _add_label(CLOCK_FONT, UiPalette.HUD_GEAR, 0)
	_plus.pressed.connect(pressed.emit)
	_clock.wait_time = 1.0
	_clock.timeout.connect(_tick)
	add_child(_clock)
	_layout()


func _ready() -> void:
	_clock.start()


func set_player(player: Player) -> void:
	var max_energy := int(GameData.energy_rules().get("max_energy", 10))
	_value.text = "%d/%d" % [player.energy, max_energy] if player.energy <= max_energy else str(player.energy)
	_show_next()


func _show_next() -> void:
	var left := Session.player.energy_seconds_left() if Session.player != null else -1
	_next.visible = left >= 0
	if left >= 0:
		_next.text = EnergyPanel._clock_text(left)
	_layout()


func _layout() -> void:
	var end := TEXT_X + _write(_value, _value.text)
	_put(_value, TEXT_X)
	if _next.visible:
		var slot := maxf(EXTRA_BOLD.get_string_size(CLOCK_SAMPLE, HORIZONTAL_ALIGNMENT_LEFT, -1, CLOCK_FONT).x, _write(_next, _next.text))
		_put(_next, end + CLOCK_GAP)
		_next.position.y += 1.0
		end += CLOCK_GAP + slot
	_fit(end)


func _tick() -> void:
	_show_next()
	Session.refresh_energy_if_due()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()
