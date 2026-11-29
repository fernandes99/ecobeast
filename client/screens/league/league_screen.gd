extends Control

## A Liga no Hub (arenas-league/05): as insígnias, os 4 Guardiões e o Campeão, a
## tentativa, a avaliação, a Mochila, o Desafiar e o Desistir.

const LOADING_TEXT := "Carregando..."
const NOT_READY_TEXT := "A Liga ainda não foi montada."
const MEMBER_TITLES: Array[String] = ["Guardião 1", "Guardião 2", "Guardião 3", "Guardião 4", "Campeão"]

var _league: Dictionary = {}

@onready var _message: Label = %Message
@onready var _list: VBoxContainer = %DestinationList
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	_back_button.pressed.connect(Router.back)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_load())
	_load()


func _load() -> void:
	_message.text = LOADING_TEXT
	_message.show()
	var result: Result = await Session.load_badges()
	if not is_inside_tree():
		return
	if not result.ok:
		_message.text = result.error
		return
	_message.hide()
	var case := result.data as ArenaBadges
	_league = case.league
	var run: Variant = _league.get("run")
	Session.league_run = int(run.get("next_position", 0)) if run is Dictionary else 0
	_fill(case)


func _fill(case: ArenaBadges) -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	if _league.is_empty() or not bool(_league.get("ready", false)):
		_message.text = NOT_READY_TEXT
		_message.show()
		return
	var needed := int(_league.get("required_badges", 12))
	var progress := Label.new()
	progress.theme_type_variation = &"BoldLabel"
	progress.text = header_text(case.badges, needed)
	_list.add_child(progress)
	var turn := maxi(1, Session.league_run)
	for member: Variant in _league.get("members", []):
		if member is Dictionary:
			_list.add_child(_member_row(member, turn))
	var rating: Variant = _league.get("rating")
	if rating is Dictionary:
		var color_text := str(rating.get("color", ""))
		var label := Label.new()
		label.text = "Com a sua equipe: %s" % rating.get("name", "")
		label.add_theme_color_override(&"font_color", Color.html(color_text) if Color.html_is_valid(color_text) else UiPalette.TEXT)
		_list.add_child(label)
	if bool(_league.get("champion", false)):
		var title := Label.new()
		title.text = "Campeão da Liga · %d vitória(s)" % (_league.get("wins", []) as Array).size()
		title.add_theme_color_override(&"font_color", UiPalette.WARNING)
		_list.add_child(title)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 12)
	_list.add_child(buttons)
	var bag := Button.new()
	bag.text = "Mochila"
	bag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bag.pressed.connect(Router.push.bind(&"bag"))
	buttons.add_child(bag)
	if Session.league_run > 0:
		var quit := Button.new()
		quit.text = "Desistir"
		quit.theme_type_variation = &"DangerButton"
		quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		quit.pressed.connect(_abandon)
		buttons.add_child(quit)
	var fight := Button.new()
	fight.text = "Desafiar"
	fight.custom_minimum_size.y = 80
	fight.disabled = bool(_league.get("locked", true))
	fight.pressed.connect(_fight)
	_list.add_child(fight)


static func header_text(badges: int, needed: int) -> String:
	return ArenaGatePanel.badges_text(badges, needed)


func _member_row(member: Dictionary, turn: int) -> Control:
	var position_value := int(member.get("position", 0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	var mark := Label.new()
	mark.custom_minimum_size.x = 28
	mark.text = "▶" if position_value == turn and Session.league_run > 0 else ("✓" if position_value < turn and Session.league_run > 0 else "")
	row.add_child(mark)
	var title := Label.new()
	title.text = MEMBER_TITLES[clampi(position_value - 1, 0, MEMBER_TITLES.size() - 1)]
	title.theme_type_variation = &"BoldLabel"
	title.custom_minimum_size.x = 180
	row.add_child(title)
	var npc_name := Label.new()
	npc_name.text = str(member.get("name", ""))
	npc_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(npc_name)
	return row


func _fight() -> void:
	if await BattleIntro.cover(get_viewport_rect().size / 2.0, &"tamer"):
		Router.push(&"board_battle", {"league": true})


func _abandon() -> void:
	if not await LeagueGuard.ask(self, LeagueGuard.ABANDON_TEXT, "Desistir"):
		return
	var result: Result = await Session.abandon_league()
	if result.ok:
		_load()
