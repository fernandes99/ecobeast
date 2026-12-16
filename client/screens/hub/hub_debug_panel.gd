class_name HubDebugPanel
extends PanelContainer

## O Debug do Hub (debug-panels/02): moedas na conta e a luta de teste de 1×1 a 3×3.
signal battle_requested(params: Dictionary)
## O tutorial a partir do bando, sem mexer no Marco (tutorial/04).
signal tutorial_requested
## O tour do Hub em treino, sem gravar Marco (hub-tour/05).
signal tour_requested

const TITLE_TEXT := "Debug"
const CLOSE_TEXT := "×"
const BUTTON_HEIGHT := 56.0
const COIN_AMOUNTS: Array[int] = [1000, 10000]
const PEARL_AMOUNTS: Array[int] = [10, 100, 1000]
const MAX_SLOTS := 3
const RANDOM_TEXT := "Sorteado"
const DEFAULT_LEVEL := 5
const MAX_LEVEL := 100
const ITEM_AMOUNTS: Array[int] = [1, 5, 10]

static var _last_tab := 0

var _tabs := DebugTabs.new()
var _coins := Label.new()
var _pearls := Label.new()
var _energy := Label.new()
var _coin_buttons: Array[Button] = []
var _sizes := ButtonGroup.new()
var _own_team := CheckButton.new()
var _team_title := Label.new()
var _team_picks: Array[OptionButton] = []
var _enemy_picks: Array[OptionButton] = []
var _pick_rows: Array[HBoxContainer] = []
var _level := SpinBox.new()
var _message := Label.new()
var _item_pick := OptionButton.new()
var _item_buttons: Array[Button] = []


func _init() -> void:
	theme_type_variation = &"SectionPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	add_child(column)
	column.add_child(_header())
	column.add_child(_tabs)
	_build_coins(_tabs.add_page("Moedas"))
	_build_energy(_tabs.add_page("Energia"))
	_build_battle(_tabs.add_page("Luta"))
	_build_items(_tabs.add_page("Itens"))
	_tabs.show_page(_last_tab)
	_tabs.tab_changed.connect(func(index: int) -> void: _last_tab = index)
	_message.theme_type_variation = &"DangerLabel"
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	column.add_child(_message)
	_refresh_slots()


func _ready() -> void:
	Session.player_changed.connect(_show_coins)
	_show_coins()


func open() -> void:
	_message.hide()
	_level.value = _team_level()
	_show_coins()
	show()


func _header() -> Control:
	var row := HBoxContainer.new()
	var title := Label.new()
	title.text = TITLE_TEXT
	title.theme_type_variation = &"BoldLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(title)
	var close := _button(CLOSE_TEXT)
	close.custom_minimum_size.x = BUTTON_HEIGHT
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.pressed.connect(hide)
	row.add_child(close)
	return row


func _build_coins(page: VBoxContainer) -> void:
	page.add_child(_coins)
	var row := _row(page)
	for amount: int in COIN_AMOUNTS:
		var button := _button("+%s" % NumberFormat.thousands(amount))
		button.pressed.connect(_add_coins.bind(amount))
		row.add_child(button)
		_coin_buttons.append(button)
	page.add_child(_pearls)
	var pearl_row := _row(page)
	for amount: int in PEARL_AMOUNTS:
		var button := _button("+%s" % NumberFormat.thousands(amount))
		button.pressed.connect(_add_coins.bind(amount, true))
		pearl_row.add_child(button)
		_coin_buttons.append(button)


## Zerar, 1 e Encher gravam o saldo pela rota de teste (energy/02, RF-08).
func _build_energy(page: VBoxContainer) -> void:
	page.add_child(_energy)
	var row := _row(page)
	for pair: Array in [["Zerar", 0], ["1", 1], ["Encher", -1]]:
		var button := _button(pair[0])
		button.pressed.connect(_set_energy.bind(int(pair[1])))
		row.add_child(button)
		_coin_buttons.append(button)


func _set_energy(energy: int) -> void:
	if energy < 0:
		energy = int(GameData.energy_rules().get("max_energy", 10))
	for button: Button in _coin_buttons:
		button.disabled = true
	_message.hide()
	var result: Result = await Session.debug_set_energy(energy)
	for button: Button in _coin_buttons:
		button.disabled = false
	if not result.ok:
		_message.text = result.error
		_message.show()


func _build_battle(page: VBoxContainer) -> void:
	page.add_child(_section("Tamanho"))
	var sizes := _row(page)
	for slots: int in range(1, MAX_SLOTS + 1):
		var button := _button("%d×%d" % [slots, slots])
		button.toggle_mode = true
		button.button_group = _sizes
		button.button_pressed = slots == 1
		button.set_meta(&"slots", slots)
		sizes.add_child(button)
	_sizes.pressed.connect(_refresh_slots.unbind(1))
	_own_team.text = "Minha equipe"
	_own_team.flat = true
	_own_team.focus_mode = Control.FOCUS_NONE
	_own_team.custom_minimum_size.y = BUTTON_HEIGHT
	_own_team.button_pressed = true
	_own_team.toggled.connect(_refresh_slots.unbind(1))
	page.add_child(_own_team)
	var titles := _row(page)
	_team_title.text = "Seu lado"
	_team_title.theme_type_variation = &"SecondaryLabel"
	_team_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(_team_title)
	var enemy_title := _section("Oponentes")
	enemy_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(enemy_title)
	for _slot: int in MAX_SLOTS:
		var row := _row(page)
		_team_picks.append(_pick(row))
		_enemy_picks.append(_pick(row))
		_pick_rows.append(row)
	var level_row := _row(page)
	var level_label := _section("Nível")
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_row.add_child(level_label)
	_level.min_value = 1
	_level.max_value = MAX_LEVEL
	_level.custom_minimum_size = Vector2(160.0, BUTTON_HEIGHT)
	level_row.add_child(_level)
	var start := _button("Começar")
	start.pressed.connect(_start)
	page.add_child(start)
	var tutorial := _button("Luta do tutorial")
	tutorial.pressed.connect(_start_tutorial)
	page.add_child(tutorial)
	var tour := _button("Tour do Hub")
	tour.pressed.connect(_start_tour)
	page.add_child(tour)


## A lista de uma vaga: Sorteado (id 0) e depois todas as espécies.
func _pick(row: HBoxContainer) -> OptionButton:
	var pick := OptionButton.new()
	pick.focus_mode = Control.FOCUS_NONE
	pick.custom_minimum_size.y = BUTTON_HEIGHT
	pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick.fit_to_longest_item = false
	pick.clip_text = true
	pick.add_item(RANDOM_TEXT, 0)
	for species: CreatureSpecies in GameData.get_all_species():
		pick.add_item(species.name, species.id)
	row.add_child(pick)
	return pick


func _slots() -> int:
	var pressed := _sizes.get_pressed_button()
	return int(pressed.get_meta(&"slots")) if pressed != null else 1


func _refresh_slots() -> void:
	var slots := _slots()
	var lent := not _own_team.button_pressed
	_team_title.visible = lent
	for slot: int in MAX_SLOTS:
		_pick_rows[slot].visible = slot < slots
		_team_picks[slot].visible = lent


func _start() -> void:
	var slots := _slots()
	var team: Array[int] = []
	if not _own_team.button_pressed:
		team = _chosen(_team_picks, slots)
	hide()
	battle_requested.emit({
		"slots": slots,
		"level": int(_level.value),
		"team": team,
		"enemies": _chosen(_enemy_picks, slots),
	})


func _start_tutorial() -> void:
	hide()
	tutorial_requested.emit()


func _start_tour() -> void:
	hide()
	tour_requested.emit()


func _chosen(picks: Array[OptionButton], slots: int) -> Array[int]:
	var ids: Array[int] = []
	for slot: int in slots:
		ids.append(picks[slot].get_selected_id())
	return ids


func _team_level() -> int:
	var player := Session.player
	if player == null or player.party.is_empty():
		return DEFAULT_LEVEL
	return player.party[0].level


func _add_coins(amount: int, pearls := false) -> void:
	for button: Button in _coin_buttons:
		button.disabled = true
	_message.hide()
	var result: Result = null
	if pearls:
		result = await Session.debug_add_pearls(amount)
	else:
		result = await Session.debug_add_coins(amount)
	for button: Button in _coin_buttons:
		button.disabled = false
	if not result.ok:
		_message.text = result.error
		_message.show()


func _show_coins() -> void:
	var player := Session.player
	_coins.text = "Moedas: %s" % NumberFormat.thousands(player.coins if player != null else 0)
	_pearls.text = "Pérolas: %s" % NumberFormat.thousands(player.pearls if player != null else 0)
	_energy.text = "Energia: %d" % (player.energy if player != null else 0)


func _section(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"SecondaryLabel"
	return label


func _row(page: VBoxContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	page.add_child(row)
	return row


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = &"OutlineButton"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = BUTTON_HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return button


func _build_items(page: VBoxContainer) -> void:
	page.add_child(_section("Item"))
	_item_pick.focus_mode = Control.FOCUS_NONE
	_item_pick.custom_minimum_size.y = BUTTON_HEIGHT
	_item_pick.fit_to_longest_item = false
	_item_pick.clip_text = true
	for item: Item in GameData.get_items():
		_item_pick.add_item(item.name, item.id)
	page.add_child(_item_pick)
	var row := _row(page)
	for amount: int in ITEM_AMOUNTS:
		var button := _button("Dar %d" % amount)
		button.pressed.connect(_give_item.bind(amount))
		row.add_child(button)
		_item_buttons.append(button)


func _give_item(quantity: int) -> void:
	if _item_pick.selected < 0:
		return
	for button: Button in _item_buttons:
		button.disabled = true
	_message.hide()
	var result: Result = await Session.debug_give_item(_item_pick.get_selected_id(), quantity)
	for button: Button in _item_buttons:
		button.disabled = false
	if not result.ok:
		_message.text = result.error
		_message.show()
