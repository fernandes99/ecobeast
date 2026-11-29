class_name RankedTeamPicker
extends Control

## A troca do time de batalha (competitive/03, RF-06 e RF-07): todos os Ecobeasts do
## Domador numa grade; tocar marca o próximo lugar, tocar de novo tira.

signal saved(profile: RankedProfile)
signal closed

const FACE := 76
const COLUMNS := 4

var _chosen: Array[String] = []
var _cells: Dictionary[String, Label] = {}
var _save: Button
var _message: Label


func open(current: Array[String]) -> void:
	_chosen = current.duplicate()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var card := RankedUi.overlay(self)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	column.custom_minimum_size = Vector2(560, 0)
	card.add_child(column)
	column.add_child(RankedUi.outlined("Time de batalha", 36))
	column.add_child(RankedUi.outlined("Escolha 3, na ordem. Eles atacam e defendem.", 22, UiPalette.TEXT_SECONDARY))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 560)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_theme_constant_override(&"h_separation", 18)
	grid.add_theme_constant_override(&"v_separation", 14)
	scroll.add_child(grid)
	_message = RankedUi.outlined("Carregando...", 22, UiPalette.TEXT_SECONDARY)
	column.add_child(_message)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	column.add_child(buttons)
	var cancel := RankedUi.game_button("Cancelar", UiPalette.SURFACE_RAISED, 76, 28)
	cancel.size_flags_horizontal = SIZE_EXPAND_FILL
	cancel.pressed.connect(_close)
	buttons.add_child(cancel)
	_save = RankedUi.game_button("Salvar", UiPalette.ACTION_COLORS[&"explore"][0], 76, 28)
	_save.size_flags_horizontal = SIZE_EXPAND_FILL
	_save.pressed.connect(_on_save)
	buttons.add_child(_save)
	_refresh()
	var result: Result = await Session.load_storage()
	if not is_inside_tree():
		return
	_message.text = "" if result.ok else result.error
	var creatures: Array[CreatureInstance] = Session.player.party.duplicate()
	creatures.append_array(Session.storage)
	for creature: CreatureInstance in creatures:
		grid.add_child(_cell(creature))
	_refresh()


func _cell(creature: CreatureInstance) -> Control:
	var button := Button.new()
	button.flat = true
	button.custom_minimum_size = Vector2(FACE + 24, FACE + 40)
	var face := RankedUi.face(creature.species_id, FACE)
	face.position = Vector2(12, 0)
	button.add_child(face)
	var level := RankedUi.outlined("Nv. %d" % creature.level, 20)
	level.position = Vector2(0, FACE + 4)
	level.size = Vector2(FACE + 24, 28)
	button.add_child(level)
	var mark := RankedUi.outlined("", 30, UiPalette.WARNING)
	mark.position = Vector2(FACE - 8, -6)
	button.add_child(mark)
	_cells[creature.uid] = mark
	button.pressed.connect(_toggle.bind(creature.uid))
	return button


func _toggle(uid: String) -> void:
	if _chosen.has(uid):
		_chosen.erase(uid)
	elif _chosen.size() < 3:
		_chosen.append(uid)
	_refresh()


func _refresh() -> void:
	for uid: String in _cells:
		var index := _chosen.find(uid)
		_cells[uid].text = str(index + 1) if index >= 0 else ""
	_save.disabled = _chosen.size() != 3


func _on_save() -> void:
	_save.disabled = true
	_message.text = "Salvando..."
	var result: Result = await Session.save_ranked_team(_chosen)
	if not is_inside_tree():
		return
	if not result.ok:
		_message.text = result.error
		_refresh()
		return
	saved.emit(result.data as RankedProfile)
	_close()


func _close() -> void:
	closed.emit()
	queue_free()
