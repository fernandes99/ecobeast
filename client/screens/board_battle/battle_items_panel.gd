class_name BattleItemsPanel
extends Control

signal chosen(item_id: int, team_index: int)
signal capture_chosen(item_id: int)
signal berry_chosen(item_id: int)
## new-items/02: o Néctar, com a vaga da Técnica; o Apito, que mira um selvagem; a Fumaça, sem alvo.
signal skill_chosen(item_id: int, team_index: int, skill_slot: int)
signal calm_chosen(item_id: int)
signal flee_chosen(item_id: int)
## creature-roles/03: o caído que a Técnica de Reviver levanta.
signal revive_chosen(team_index: int)

const ItemRowScene := preload("res://screens/bag/bag_item_row.tscn")
const TargetRowScene := preload("res://screens/board_battle/next_creature_row.tscn")

const ITEMS_TITLE := "Usar um item"
const TARGET_TITLE := "Usar %s em:"
const SKILL_TITLE := "Qual Técnica?"
const SKILL_ROW := "%s · PP %d/%d"
const SKILL_ROW_HEIGHT := 72.0
const DUST_USES := "%s · %d/%d"

var _slots: Array[InventorySlot] = []
var _team: Array[BattleCreature] = []
var _names: Array[String] = []
var _allow_capture: bool = true
var _actives: Array[int] = []
var _reviving := false

@onready var _dim: ColorRect = %Dim
@onready var _title: Label = %Title
@onready var _empty_label: Label = %EmptyLabel
@onready var _item_list: VBoxContainer = %ItemList
@onready var _target_list: VBoxContainer = %TargetList
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	hide()
	_dim.color = UiPalette.OVERLAY
	_close_button.pressed.connect(go_back)


func open(slots: Array[InventorySlot], team: Array[BattleCreature], names: Array[String], allow_capture: bool = true, actives: Array[int] = []) -> void:
	_allow_capture = allow_capture
	_actives = actives
	_slots = slots.duplicate()
	_slots.sort_custom(func(first: InventorySlot, second: InventorySlot) -> bool:
		return GameData.get_item(first.item_id).sort_order < GameData.get_item(second.item_id).sort_order)
	_team = team
	_names = names
	_reviving = false
	_show_items()
	show()


## Só a lista dos caídos, para a Técnica de Reviver; o voltar fecha o painel.
func open_revive(title: String, team: Array[BattleCreature], names: Array[String]) -> void:
	_team = team
	_names = names
	_reviving = true
	_title.text = title
	_item_list.hide()
	_empty_label.hide()
	_clear(_target_list)
	for index: int in team.size():
		if team[index].hp <= 0:
			_add_target_row(index, names[index]).pressed.connect(func() -> void: revive_chosen.emit(index))
	_target_list.show()
	show()


func close() -> void:
	hide()


func go_back() -> void:
	if _target_list.visible and not _reviving:
		_show_items()
	else:
		close()


func _show_items() -> void:
	_title.text = ITEMS_TITLE
	_target_list.hide()
	_clear(_item_list)
	for slot: InventorySlot in _slots:
		var item := GameData.get_item(slot.item_id)
		if _offers(item):
			var row: BagItemRow = ItemRowScene.instantiate()
			row.item = item
			row.quantity = slot.quantity
			row.offer_capture = true
			row.use_pressed.connect(_choose_item)
			_item_list.add_child(row)
	_item_list.show()
	_empty_label.visible = _item_list.get_child_count() == 0


## A Fumaça e o Apito só valem contra selvagens, como a Semente e a Fruta.
func _offers(item: Item) -> bool:
	if item.can_be_used() or item.battle_stat_id > 0:
		return true
	return (item.can_capture() or item.can_feed() or item.sure_flee or item.calm_turns > 0) and _allow_capture


func _choose_item(item: Item) -> void:
	if item.can_capture():
		capture_chosen.emit(item.id)
	elif item.can_feed():
		berry_chosen.emit(item.id)
	elif item.sure_flee:
		flee_chosen.emit(item.id)
	elif item.calm_turns > 0:
		calm_chosen.emit(item.id)
	else:
		_choose_target(item)


func _choose_target(item: Item) -> void:
	var targets := _targets_for(item)
	if targets.size() == 1 and _team.size() == 1:
		_pick_creature(item, targets[0])
		return
	_title.text = TARGET_TITLE % item.name
	_item_list.hide()
	_clear(_target_list)
	for index: int in targets:
		var label := _names[index]
		if item.battle_stat_id > 0:
			label = DUST_USES % [label, _team[index].item_uses.get(item.id, 0), item.battle_stat_max]
		_add_target_row(index, label).pressed.connect(_pick_creature.bind(item, index))
	_target_list.show()


func _add_target_row(index: int, label: String) -> NextCreatureRow:
	var row: NextCreatureRow = TargetRowScene.instantiate()
	row.set_creature(_team[index], label)
	row.set_meta(&"team_index", index)
	_target_list.add_child(row)
	# O Sopro e o Reviver miram quem caiu, que a linha apagaria.
	row.disabled = false
	row.modulate.a = 1.0
	return row


## O Sopro mira só os caídos; os Pós, só quem está no tabuleiro; os outros, quem está de pé.
func _targets_for(item: Item) -> Array[int]:
	var targets: Array[int] = []
	for index: int in _team.size():
		var down := _team[index].hp <= 0
		if item.can_revive():
			if down:
				targets.append(index)
		elif item.battle_stat_id > 0:
			if not down and _actives.has(index):
				targets.append(index)
		elif not down:
			targets.append(index)
	return targets


func _pick_creature(item: Item, index: int) -> void:
	if item.restores_pp:
		_choose_skill(item, index)
	else:
		chosen.emit(item.id, index)


func _choose_skill(item: Item, index: int) -> void:
	_title.text = SKILL_TITLE
	_item_list.hide()
	_clear(_target_list)
	var creature := _team[index]
	for position: int in creature.skills.size():
		var learned := creature.skills[position]
		var skill := GameData.get_skill(learned.skill_id)
		if skill == null:
			continue
		var button := Button.new()
		button.text = SKILL_ROW % [skill.name, learned.current_pp, skill.max_pp]
		button.custom_minimum_size.y = SKILL_ROW_HEIGHT
		button.disabled = learned.current_pp >= skill.max_pp
		button.pressed.connect(func() -> void: skill_chosen.emit(item.id, index, position + 1))
		_target_list.add_child(button)
	_target_list.show()


func is_choosing_target() -> bool:
	return visible and _target_list.visible


## O botão de usar do item no painel aberto (tutorial/03), ou `Rect2()`.
func item_rect(slug: String) -> Rect2:
	if not visible or not _item_list.visible:
		return Rect2()
	for row: Node in _item_list.get_children():
		if row is BagItemRow and (row as BagItemRow).item.slug == slug and not row.is_queued_for_deletion():
			return (row.get_node(^"%UseButton") as Control).get_global_rect()
	return Rect2()


## A linha do Ecobeast na escolha de quem usa o item (tutorial/03), ou `Rect2()`.
func target_rect(team_index: int) -> Rect2:
	if not is_choosing_target():
		return Rect2()
	for row: Node in _target_list.get_children():
		if row.get_meta(&"team_index", -1) == team_index and not row.is_queued_for_deletion():
			return (row as Control).get_global_rect()
	return Rect2()


func _clear(list: Control) -> void:
	for child: Node in list.get_children():
		list.remove_child(child)
		child.queue_free()
