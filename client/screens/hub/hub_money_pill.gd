class_name HubMoneyPill
extends HubCapsule
## As moedas e as Pérolas numa cápsula só, na faixa do topo da Home (hub-start/32, RF-03).
## Tocar nas moedas abre a Loja; nas Pérolas, a Loja no filtro Pérolas; e no "+", os pacotes
## de Pérolas.

signal coins_pressed
signal pearls_pressed
signal plus_pressed

const COIN := preload("res://assets/ui/hud_icons/coin_pixel.png")
const PEARL := preload("res://assets/ui/hud_icons/pearl.png")
const PEARL_SIDE := 34.0
const PEARL_GAP := 22.0
const PEARL_TEXT := 8.0

var _coins: Label
var _pearls: Label
var _pearl_icon: TextureRect


func _init() -> void:
	_build_capsule()
	_add_icon(COIN)
	_pearl_icon = _add_icon(PEARL, Rect2(0, (HEIGHT - PEARL_SIDE) / 2.0, PEARL_SIDE, PEARL_SIDE))
	_coins = _add_value()
	_pearls = _add_value()
	_plus.pressed.connect(plus_pressed.emit)
	set_values(0, 0)


func set_values(coins: int, pearls: int) -> void:
	var end := TEXT_X + _write(_coins, NumberFormat.thousands(coins))
	_put(_coins, TEXT_X)
	_pearl_icon.position.x = end + PEARL_GAP
	var pearl_text := _pearl_icon.position.x + PEARL_SIDE + PEARL_TEXT
	end = pearl_text + _write(_pearls, NumberFormat.thousands(pearls))
	_put(_pearls, pearl_text)
	_fit(end)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT or button.pressed:
		return
	if button.position.x < _pearl_icon.position.x - PEARL_GAP / 2.0:
		coins_pressed.emit()
	else:
		pearls_pressed.emit()
