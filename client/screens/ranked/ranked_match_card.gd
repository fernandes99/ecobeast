class_name RankedMatchCard
extends Control

## O cartão do adversário (competitive/04, RF-02 e RF-03): o nome, a Glória e o time, com
## "Iniciando batalha..." e, 5 s depois, a luta, sem botões.

signal finished

const MATCH_CARD_SECONDS := 5.0
const DOTS_SECONDS := 0.4

var _timer: SceneTreeTimer = null
var _dots: Label
var _dot_time := 0.0


func open(opponent: RankedOpponent) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var card := RankedUi.overlay(self)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	column.custom_minimum_size = Vector2(520, 0)
	card.add_child(column)
	column.add_child(RankedUi.outlined("Adversário encontrado", 30, UiPalette.TEXT_SECONDARY))
	column.add_child(RankedUi.outlined(opponent.name, 44))
	if opponent.is_shadow:
		column.add_child(RankedUi.outlined("Domador sombra", 22, UiPalette.TEXT_SECONDARY))
	column.add_child(RankedUi.outlined("%s Glória" % NumberFormat.thousands(opponent.glory), 28, UiPalette.WARNING))
	column.add_child(RankedUi.team_row(opponent.team, 104, 24))
	_dots = RankedUi.outlined("Iniciando batalha...", 28)
	column.add_child(_dots)
	_timer = get_tree().create_timer(MATCH_CARD_SECONDS)
	_timer.timeout.connect(_on_timeout)


func _process(delta: float) -> void:
	if _dots == null:
		return
	_dot_time += delta
	var count := int(_dot_time / DOTS_SECONDS) % 4
	_dots.text = "Iniciando batalha" + ".".repeat(count)


func _on_timeout() -> void:
	if is_inside_tree():
		finished.emit()


func _exit_tree() -> void:
	if _timer != null and _timer.timeout.is_connected(_on_timeout):
		_timer.timeout.disconnect(_on_timeout)
