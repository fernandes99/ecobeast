class_name NextCreaturePanel
extends Control

signal chosen(team_index: int)

const RowScene := preload("res://screens/board_battle/next_creature_row.tscn")
const SWITCH_TITLE := "Trocar Ecobeast"
const NEXT_TITLE := "Escolha o próximo Ecobeast"
const TITLE_FONT_SIZE := 32
const MESSAGE_FONT_SIZE := 20
const BACK_FONT_SIZE := 26

var _can_go_back: bool = false

@onready var _dim: ColorRect = %Dim
@onready var _panel: PanelContainer = %Panel
@onready var _title: Label = %Title
@onready var _message: Label = %Message
@onready var _list: VBoxContainer = %NextList
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	hide()
	_dim.color = Color(UiPalette.HUD_NAVY_DEEP, RankedStyle.DIM_ALPHA)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	_panel.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, RankedStyle.MODAL_RADIUS, RankedStyle.MODAL_STEP).with_margins(RankedStyle.MODAL_PADDING, RankedStyle.MODAL_PADDING))
	ShopStyle.text(_title, TITLE_FONT_SIZE, Color.WHITE)
	ShopStyle.text(_message, MESSAGE_FONT_SIZE, UiPalette.BATTLE_LOG_ENEMY, true)
	BattleHudStyle.blue_button(_back_button, BACK_FONT_SIZE)
	_back_button.pressed.connect(go_back)


func open(team: Array[BattleCreature], names: Array[String], active_index: int = -1, can_go_back: bool = false) -> void:
	for row: Node in _list.get_children():
		_list.remove_child(row)
		row.queue_free()
	for index: int in team.size():
		var row: NextCreatureRow = RowScene.instantiate()
		row.set_creature(team[index], names[index], index == active_index)
		row.pressed.connect(func() -> void: chosen.emit(index))
		_list.add_child(row)
	_can_go_back = can_go_back
	_title.text = SWITCH_TITLE if can_go_back else NEXT_TITLE
	_back_button.visible = can_go_back
	_message.hide()
	show()


func close() -> void:
	hide()


## Depois de um desmaio, não faz nada: o jogador precisa escolher.
func go_back() -> void:
	if _can_go_back:
		close()


func show_error(message: String) -> void:
	_message.text = message
	_message.show()
