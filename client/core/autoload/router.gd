extends Node

signal screen_changed(id: StringName)

const SCREEN_ID_META := &"screen_id"

const SCREENS: Dictionary[StringName, String] = {
	&"appearance": "res://screens/appearance/appearance_screen.tscn",
	&"archipelago": "res://screens/archipelago/archipelago_screen.tscn",
	&"bag": "res://screens/bag/bag_screen.tscn",
	&"board_battle": "res://screens/board_battle/board_battle_screen.tscn",
	&"codex": "res://screens/codex/codex_screen.tscn",
	&"creature_details": "res://screens/creature_details/creature_details_screen.tscn",
	&"exploration": "res://screens/exploration/exploration_screen.tscn",
	&"explore_intro": "res://screens/explore_intro/explore_intro_screen.tscn",
	&"explore_menu": "res://screens/explore_menu/explore_menu_screen.tscn",
	&"league": "res://screens/league/league_screen.tscn",
	&"ranked": "res://screens/ranked/ranked_screen.tscn",
	&"heal_station": "res://screens/heal_station/heal_station_screen.tscn",
	&"hub": "res://screens/hub/hub_screen.tscn",
	&"interior": "res://screens/interior/interior_screen.tscn",
	&"login": "res://screens/login/login_screen.tscn",
	&"placeholder": "res://screens/placeholder/placeholder_screen.tscn",
	&"profile": "res://screens/profile/profile_screen.tscn",
	&"quests": "res://screens/quests/quest_screen.tscn",
	&"settings": "res://screens/settings/settings_screen.tscn",
	&"shop": "res://screens/shop/shop_screen.tscn",
	&"starter_select": "res://screens/starter_select/starter_select_screen.tscn",
	&"storage": "res://screens/storage/storage_screen.tscn",
	&"team": "res://screens/team/team_screen.tscn",
	&"travel": "res://screens/travel/travel_screen.tscn",
}

var _host: Control
var _stack: Array[Control] = []


func set_host(host: Control) -> void:
	_host = host


func go_to(id: StringName, params: Dictionary = {}) -> void:
	var screen := _instantiate(id, params)
	if screen == null:
		return
	for old: Control in _stack:
		old.queue_free()
	_stack.clear()
	_open(screen)


func push(id: StringName, params: Dictionary = {}) -> void:
	var screen := _instantiate(id, params)
	if screen == null:
		return
	if not _stack.is_empty():
		_stack.back().hide()
	_open(screen)


func back() -> void:
	# Com a transição da luta cobrindo a tela, o voltar espera (battle-intro/01).
	if BattleIntro.is_covering():
		return
	if not _stack.is_empty():
		var current := _stack.back() as Control
		if current.has_method(&"handle_back") and current.call(&"handle_back"):
			return
	if not can_go_back():
		return
	var top: Control = _stack.pop_back()
	top.queue_free()
	_stack.back().show()
	screen_changed.emit(_stack.back().get_meta(SCREEN_ID_META, &""))


func can_go_back() -> bool:
	return _stack.size() > 1


## Troca a tela do topo por uma nova, sem mostrar a de baixo no meio.
func replace(id: StringName, params: Dictionary = {}) -> void:
	var screen := _instantiate(id, params)
	if screen == null:
		return
	if not _stack.is_empty():
		_stack.pop_back().queue_free()
	_open(screen)


func current_id() -> StringName:
	if _stack.is_empty():
		return &""
	return _stack.back().get_meta(SCREEN_ID_META, &"")


## A tela logo embaixo da do topo, para não empilhar de novo a que já está lá.
func previous_id() -> StringName:
	if _stack.size() < 2:
		return &""
	return _stack[-2].get_meta(SCREEN_ID_META, &"")


func current_screen() -> Control:
	return null if _stack.is_empty() else _stack.back()


func _instantiate(id: StringName, params: Dictionary) -> Control:
	if _host == null:
		push_error("Router: set_host() não foi chamado antes de abrir '%s'" % id)
		return null
	if not SCREENS.has(id):
		push_error("Router: tela '%s' não está registrada em Router.SCREENS" % id)
		return null
	var scene: PackedScene = load(SCREENS[id])
	var screen: Control = scene.instantiate()
	screen.set_meta(SCREEN_ID_META, id)
	if screen.has_method(&"setup"):
		screen.call(&"setup", params)
	return screen


func _open(screen: Control) -> void:
	# Entra na pilha antes da árvore, para can_go_back() já valer no _ready da tela.
	_stack.append(screen)
	_host.add_child(screen)
	screen_changed.emit(screen.get_meta(SCREEN_ID_META))
