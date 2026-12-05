extends Control

const RowScene := preload("res://screens/heal_station/heal_creature_row.tscn")

const HEAL_TEXT := "Curar todos"
const HEALING_TEXT := "Curando..."
const ALREADY_HEALED_TEXT := "Equipe já curada"
const HEALED_MESSAGE := "Equipe curada!"
const NO_STATUS := -1
const HEAL_FONT := 30

var _healing: bool = false

## Numa aba do Hub, a tela fica sem o Voltar (hub-start/03).
var _in_tab: bool = false

@onready var _team_list: VBoxContainer = %TeamList
@onready var _message: Label = %Message
@onready var _heal_button: Button = %HealButton
@onready var _back_button: Button = %BackButton
@onready var _title: Label = %Title


func setup(params: Dictionary) -> void:
	_in_tab = params.get("in_tab", false)


func _ready() -> void:
	HudPage.add_background(self)
	HudPage.style_title(_title)
	HudPage.style_action(_heal_button, UiPalette.ACTION_COLORS[&"heal"][0])
	_heal_button.add_theme_font_size_override(&"font_size", HEAL_FONT)
	HudPage.style_tab(_back_button, false)
	_heal_button.pressed.connect(_heal)
	_back_button.visible = not _in_tab
	_back_button.pressed.connect(Router.back)
	_refresh()


func handle_back() -> bool:
	return _healing


func _heal() -> void:
	if not await LeagueGuard.confirm(self):
		return
	_healing = true
	_message.hide()
	_heal_button.text = HEALING_TEXT
	_heal_button.disabled = true
	_back_button.disabled = true
	var result: Result = await Session.heal_team()
	_healing = false
	_back_button.disabled = false
	_refresh()
	if result.ok:
		_show_message(HEALED_MESSAGE, false)
	else:
		_show_message(result.error, true)


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	for row: Node in _team_list.get_children():
		row.queue_free()
	var needs_healing := false
	for creature: CreatureInstance in player.party:
		var row: HealCreatureRow = RowScene.instantiate()
		row.set_creature(creature)
		_team_list.add_child(row)
		needs_healing = needs_healing or _needs_healing(creature)
	_heal_button.text = HEAL_TEXT if needs_healing else ALREADY_HEALED_TEXT
	_heal_button.disabled = not needs_healing


func _show_message(text: String, failed: bool) -> void:
	_message.text = text
	HudPage.style_message(_message, failed)
	_message.show()


static func _needs_healing(creature: CreatureInstance) -> bool:
	if creature.current_hp < creature.stats.hp or creature.status_condition_id != NO_STATUS:
		return true
	for slot: SkillSlot in creature.skills:
		if slot.current_pp < GameData.get_skill(slot.skill_id).max_pp:
			return true
	return false
