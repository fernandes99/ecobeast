class_name ArenaGatePanel
extends Control

## A placa da porta de uma Arena (arenas-league/02): o símbolo, a regra da casa, a
## avaliação com a equipe de agora e quem passa do nível máximo, antes de entrar.
## Na Liga (arenas-league/04): as insígnias, a luta da vez, a avaliação contra o Campeão e,
## com uma tentativa aberta, o Desistir (.specs/hub-start/29-explore-hub.md).

signal entered
signal closed

const WIDTH := 600.0
const ICON := 96.0
const TITLE_FONT := 30
const ROW_FONT := 22
const RATING_FONT := 26
const LOCKED_TEXT := "Essa Arena ainda está trancada."
const LEAGUE_LOCKED_TEXT := "A Liga ainda está trancada."
const LEAGUE_NOT_READY_TEXT := "A Liga ainda não foi montada."
const LEAGUE_RULE_TEXT := "4 Guardiões e o Campeão, 5 lutas seguidas sem cura"
const ABANDON_TEXT := "Desistir"
const BLOCKER_TEXT := "%s (nível %d) passa do máximo"

var gate: Dictionary = {}
var _box: VBoxContainer
var _enter: Button


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = UiPalette.OVERLAY
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	var style := ExplorePlates.panel_style()
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override(&"panel", style)
	panel.custom_minimum_size.x = WIDTH
	center.add_child(panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override(&"separation", 10)
	panel.add_child(_box)


func show_gate(data: Dictionary) -> void:
	gate = data
	for child: Node in _box.get_children():
		child.queue_free()
	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 16)
	_box.add_child(header)
	if not is_league(data):
		var icon := BadgeIcon.new()
		icon.custom_minimum_size = Vector2(ICON, ICON)
		icon.set_badge(str(data.get("badge_slug", "")), ArenaBadges.color_of(data), true)
		header.add_child(icon)
	var title := _label(str(data.get("name", "")), TITLE_FONT, UiPalette.TEXT)
	title.theme_type_variation = &"TitleLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(title)
	for line: String in rule_lines(data):
		_box.add_child(_label(line, ROW_FONT, UiPalette.TEXT_SECONDARY))
	var rating: Variant = data.get("rating")
	if rating is Dictionary:
		var color_text := str(rating.get("color", ""))
		var color := Color.html(color_text) if Color.html_is_valid(color_text) else UiPalette.TEXT
		_box.add_child(_label("Com a sua equipe: %s" % rating.get("name", ""), RATING_FONT, color))
	if bool(data.get("locked", false)):
		_box.add_child(_label(LEAGUE_LOCKED_TEXT if is_league(data) else LOCKED_TEXT, ROW_FONT, UiPalette.DANGER))
	elif is_league(data) and not bool(data.get("ready", false)):
		_box.add_child(_label(LEAGUE_NOT_READY_TEXT, ROW_FONT, UiPalette.DANGER))
	for blocker: Variant in data.get("blockers", []):
		if blocker is Dictionary:
			var species := GameData.get_species(int(blocker.get("species_id", 0)))
			var species_name := species.name if species != null else "?"
			_box.add_child(_label(BLOCKER_TEXT % [species_name, int(blocker.get("level", 0))], ROW_FONT, UiPalette.DANGER))
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", 12)
	_box.add_child(buttons)
	var back := Button.new()
	back.text = "Voltar"
	back.theme_type_variation = &"OutlineButton"
	back.pressed.connect(close_panel)
	buttons.add_child(back)
	if is_league(data) and data.get("run") is Dictionary:
		var quit := Button.new()
		quit.text = ABANDON_TEXT
		quit.theme_type_variation = &"DangerButton"
		quit.pressed.connect(_abandon)
		buttons.add_child(quit)
	_enter = Button.new()
	_enter.text = "Entrar"
	_enter.disabled = not can_enter(data)
	_enter.pressed.connect(_on_enter)
	buttons.add_child(_enter)
	show()


func close_panel() -> void:
	hide()
	closed.emit()


## Espera a escolha: verdadeiro no Entrar, falso no Voltar.
func entered_or_closed() -> bool:
	var choice: Array[bool] = []
	var on_enter := func() -> void: choice.append(true)
	var on_close := func() -> void: choice.append(false)
	entered.connect(on_enter, CONNECT_ONE_SHOT)
	closed.connect(on_close, CONNECT_ONE_SHOT)
	while choice.is_empty():
		await get_tree().process_frame
	if entered.is_connected(on_enter):
		entered.disconnect(on_enter)
	if closed.is_connected(on_close):
		closed.disconnect(on_close)
	return choice[0]


func is_enter_disabled() -> bool:
	return _enter == null or _enter.disabled


static func is_league(data: Dictionary) -> bool:
	return data.get("kind") == "league"


static func can_enter(data: Dictionary) -> bool:
	if is_league(data) and not bool(data.get("ready", false)):
		return false
	var blockers: Variant = data.get("blockers", [])
	return not bool(data.get("locked", false)) and (not blockers is Array or (blockers as Array).is_empty())


static func badges_text(badges: int, needed: int) -> String:
	var missing := needed - badges
	if missing == 1:
		return "Falta 1 insígnia para a Liga (%d de %d)" % [badges, needed]
	if missing > 1:
		return "Faltam %d insígnias para a Liga (%d de %d)" % [missing, badges, needed]
	return "Liga aberta! %d insígnias" % badges


static func rule_lines(data: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if is_league(data):
		lines.append(badges_text(int(data.get("badges", 0)), int(data.get("required_badges", 12))))
		lines.append(LEAGUE_RULE_TEXT)
		var run: Variant = data.get("run")
		if run is Dictionary:
			lines.append("Luta %d de 5" % int(run.get("next_position", 1)))
		return lines
	var size_value := int(data.get("size", 1))
	lines.append("Luta %d×%d" % [size_value, size_value])
	for mark: Variant in data.get("marks", []):
		if mark is Dictionary:
			var effect := GameData.get_ground_effect(int(mark.get("ground_effect_id", 0)))
			var effect_name := effect.name if effect != null else "?"
			lines.append("Chão: %s ×%d" % [effect_name, int(mark.get("count", 0))])
	var cap: Variant = data.get("level_cap")
	if cap != null:
		lines.append("Nível máximo: %d" % int(cap))
	return lines


func _abandon() -> void:
	if not await LeagueGuard.ask(self, LeagueGuard.ABANDON_TEXT, ABANDON_TEXT):
		return
	var result: Result = await Session.abandon_league()
	if not result.ok:
		return
	Session.league_run = 0
	var next := gate.duplicate()
	next.erase("run")
	show_gate(next)


func _on_enter() -> void:
	hide()
	entered.emit()


static func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label
