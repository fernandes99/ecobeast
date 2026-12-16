class_name BattleSkillButton
extends Button

## Tocar e soltar escolhe a Técnica; segurar mostra o detalhe dela (skill-cooldown/02).
## O cartão é pintado na cor do Elemento (board-battle/47).
signal chosen
signal hold_started(button: BattleSkillButton)
signal hold_ended
## Tocado com uma recusa que a tela já sabe, como a do Provocado (creature-roles/04).
signal refused(text: String)

const HOLD_SECONDS := 0.4
const NAME_FONT_SIZE := 22
const PP_FONT_SIZE := 18
const PP_ALPHA := 0.75
const EMPTY_TEXT_ALPHA := 0.45
const VEIL_ALPHA := 0.6

var _slot: SkillSlot = null
var _blocked_text := ""
var _selected := false
var _held := false
var _hold_timer := Timer.new()

@onready var _details: HBoxContainer = %Details
@onready var _icon: TextureRect = %Icon
@onready var _name_label: Label = %NameLabel
@onready var _pp_label: Label = %PpLabel
@onready var _veil: Panel = %Veil
@onready var _countdown_label: Label = %CountdownLabel
@onready var _empty_label: Label = %EmptyLabel


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	ShopStyle.text(_name_label, NAME_FONT_SIZE, Color.WHITE)
	ShopStyle.text(_pp_label, PP_FONT_SIZE, Color(Color.WHITE, PP_ALPHA), true)
	ShopStyle.text(_empty_label, NAME_FONT_SIZE, Color(Color.WHITE, EMPTY_TEXT_ALPHA))
	ShopStyle.text(_countdown_label, 56, Color.WHITE)
	var veil_style := StyleBoxFlat.new()
	veil_style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, VEIL_ALPHA)
	veil_style.set_corner_radius_all(int(BattleHudStyle.SKILL_RADIUS))
	veil_style.expand_margin_bottom = -BattleHudStyle.SKILL_STEP
	_veil.add_theme_stylebox_override(&"panel", veil_style)
	_hold_timer.one_shot = true
	_hold_timer.wait_time = HOLD_SECONDS
	_hold_timer.timeout.connect(_on_hold)
	add_child(_hold_timer)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	pressed.connect(_on_pressed)
	_refresh()


func set_skill(slot: SkillSlot) -> void:
	_slot = slot
	if is_node_ready():
		_refresh()


func set_blocked(text: String) -> void:
	_blocked_text = text
	if is_node_ready():
		_refresh()


func get_slot() -> SkillSlot:
	return _slot


func set_selected(selected: bool) -> void:
	if _selected == selected:
		return
	_selected = selected
	if is_node_ready():
		_refresh()


func is_usable() -> bool:
	return _slot != null and _slot.current_pp > 0 and _slot.cooldown_left == 0 and _blocked_text.is_empty()


func _refresh() -> void:
	var skill: Skill = GameData.get_skill(_slot.skill_id) if _slot != null else null
	_details.visible = skill != null
	_empty_label.visible = skill == null
	_veil.visible = skill != null and not is_usable()
	if skill == null:
		var empty := BattleHudStyle.empty_skill_box()
		ShopStyle.style_button(self, empty, empty)
		return
	var icon_path := ContentFiles.SKILL_ICON_PATH % skill.slug
	_icon.texture = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null
	_name_label.text = skill.name
	_pp_label.text = "PP %d/%d" % [_slot.current_pp, skill.max_pp]
	_countdown_label.text = str(_slot.cooldown_left) if _slot.cooldown_left > 0 else ""
	var color := GameData.get_element(skill.element_id).color
	ShopStyle.style_button(self, BattleHudStyle.skill_box(color, _selected, false), BattleHudStyle.skill_box(color, _selected, true))


func _on_down() -> void:
	_held = false
	if _slot != null:
		_hold_timer.start()


func _on_hold() -> void:
	_held = true
	hold_started.emit(self)


func _on_up() -> void:
	_hold_timer.stop()
	if _held:
		hold_ended.emit()


func _on_pressed() -> void:
	# O "pressed" chega ao soltar: depois de segurar, ele só fecha o detalhe.
	if _held:
		return
	if is_usable():
		chosen.emit()
	elif not _blocked_text.is_empty():
		refused.emit(_blocked_text)
