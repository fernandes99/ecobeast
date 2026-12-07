class_name NextCreatureRow
extends Button

const NAME_FONT_SIZE := 26
const LEVEL_FONT_SIZE := 20
const LEVEL_ALPHA := 0.75
const DISABLED_ALPHA := 0.5

var _creature: BattleCreature = null
var _display_name: String = ""
var _is_in_field: bool = false

@onready var _portrait: CreatureFace = %Portrait
@onready var _name_label: Label = %NameLabel
@onready var _level_label: Label = %LevelLabel
@onready var _hp_bar: HpBar = %HpBar


func _ready() -> void:
	var pressed_box := BattleHudStyle.card(UiPalette.HUD_BLUE)
	pressed_box.shift = Vector2(0, BattleHudStyle.CARD_STEP)
	ShopStyle.style_button(self, BattleHudStyle.card(UiPalette.HUD_BLUE), pressed_box, BattleHudStyle.card(UiPalette.HUD_BLUE_DISC))
	ShopStyle.text(_name_label, NAME_FONT_SIZE, Color.WHITE)
	ShopStyle.text(_level_label, LEVEL_FONT_SIZE, Color(Color.WHITE, LEVEL_ALPHA), true)
	_refresh()


func set_creature(creature: BattleCreature, display_name: String, is_in_field: bool = false) -> void:
	_creature = creature
	_display_name = display_name
	_is_in_field = is_in_field
	if is_node_ready():
		_refresh()


func _refresh() -> void:
	if _creature == null:
		return
	disabled = _creature.hp == 0 or _is_in_field
	modulate.a = DISABLED_ALPHA if disabled else 1.0
	_portrait.set_species(_creature.species_id)
	_portrait.set_hp(_creature.hp, _creature.max_hp)
	_name_label.text = _display_name
	_level_label.text = "Nv. %d" % _creature.level
	_hp_bar.set_hp(_creature.hp, _creature.max_hp)
