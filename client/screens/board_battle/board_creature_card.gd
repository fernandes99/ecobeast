class_name BoardCreatureCard
extends PanelContainer
## O cartão de um lado da luta, no padrão azul (board-battle/47): o rosto, o nome, os
## Elementos, o item, o nível, a vida e, no do jogador, o XP e o Trocar.

signal swap_pressed

const HpBarScene := preload("res://ui/components/hp_bar.tscn")
const ElementBadgeScene := preload("res://ui/components/element_badge.tscn")
const ItemIconScene := preload("res://ui/components/item_icon.tscn")

const PORTRAIT_SIZE := 76
const NAME_FONT_SIZE := 26
const SMALL_FONT_SIZE := 18
const BAR_HEIGHT := 14
const XP_HEIGHT := 4
const LEVEL_BUMP := Vector2(1.25, 1.25)
const BUMP_TIME := 0.12
const HELD_ICON_SIZE := 32
const SWAP_SIZE := Vector2(96, 84)
const SWAP_ICON_SIZE := 36
const SWAP_TEXT := "Trocar"

@export var is_enemy: bool = false

var _face := CreatureFace.new()
var _name_label := Label.new()
var _level_label := Label.new()
var _elements := HBoxContainer.new()
var _hp_bar: HpBar = null
var _species_id := -1
var _hp_label := Label.new()
var _pill: PanelContainer = null
var _xp_line: XpLine = null
var _shield_line := ProgressBar.new()
var _swap_button: Button = null


func _ready() -> void:
	add_theme_stylebox_override(&"panel", BattleHudStyle.card(UiPalette.BATTLE_LOG_ENEMY if is_enemy else UiPalette.BATTLE_LOG_PLAYER))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	add_child(row)

	_face.face_size = PORTRAIT_SIZE
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_face)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override(&"separation", 6)
	row.add_child(info)

	var title := HBoxContainer.new()
	title.add_theme_constant_override(&"separation", 8)
	info.add_child(title)
	ShopStyle.text(_name_label, NAME_FONT_SIZE, Color.WHITE)
	title.add_child(_name_label)
	_elements.add_theme_constant_override(&"separation", 6)
	_elements.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_elements.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.add_child(_elements)
	# A fila guarda a altura de um selo desde já: o cartão vazio tem a mesma altura do
	# cheio, e o tabuleiro não muda de lugar (board-battle/08).
	var sample: ElementBadge = ElementBadgeScene.instantiate()
	_elements.add_child(sample)
	_elements.custom_minimum_size.y = sample.get_combined_minimum_size().y
	_elements.remove_child(sample)
	sample.queue_free()
	_pill = PanelContainer.new()
	_pill.add_theme_stylebox_override(&"panel", BattleHudStyle.pill())
	_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ShopStyle.text(_level_label, SMALL_FONT_SIZE, UiPalette.HUD_ICE)
	_pill.add_child(_level_label)
	title.add_child(_pill)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override(&"separation", 10)
	info.add_child(hp_row)
	var bars := VBoxContainer.new()
	bars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bars.add_theme_constant_override(&"separation", 3)
	hp_row.add_child(bars)
	_build_shield_line()
	bars.add_child(_shield_line)
	_hp_bar = HpBarScene.instantiate()
	_hp_bar.bar_height = BAR_HEIGHT
	bars.add_child(_hp_bar)
	if not is_enemy:
		_xp_line = XpLine.new(XP_HEIGHT)
		bars.add_child(_xp_line)
	ShopStyle.text(_hp_label, SMALL_FONT_SIZE, UiPalette.HUD_ICE)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hp_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp_row.add_child(_hp_label)

	if not is_enemy:
		row.add_child(_make_swap_button())


## O Trocar (board-battle/47): as duas setas em cima do nome.
func _make_swap_button() -> Button:
	_swap_button = Button.new()
	_swap_button.custom_minimum_size = SWAP_SIZE
	_swap_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	BattleHudStyle.blue_button(_swap_button, SMALL_FONT_SIZE)
	_swap_button.text = SWAP_TEXT
	_swap_button.icon = BattleHudStyle.SWAP_ICON
	_swap_button.expand_icon = true
	_swap_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_swap_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	_swap_button.add_theme_constant_override(&"icon_max_width", SWAP_ICON_SIZE)
	_swap_button.add_theme_constant_override(&"h_separation", 2)
	_swap_button.pressed.connect(swap_pressed.emit)
	_swap_button.disabled = true
	return _swap_button


func set_swap_enabled(enabled: bool) -> void:
	if _swap_button != null:
		_swap_button.disabled = not enabled


func set_creature(species_id: int, display_name: String, level: int, hp: int, max_hp: int, held_item_id: int = 0) -> void:
	var species := GameData.get_species(species_id)
	# A vida só desce aos poucos no mesmo Ecobeast, e não ao trocar de quem o cartão mostra.
	var same_creature := species_id == _species_id
	_species_id = species_id
	_face.set_species(species_id)
	_name_label.text = display_name
	_level_label.text = "Nv. %d" % level
	for child: Node in _elements.get_children():
		_elements.remove_child(child)
		child.queue_free()
	for element_id: int in species.element_ids:
		_elements.add_child(_element_badge(element_id))
	var held := GameData.get_item(held_item_id) if held_item_id > 0 else null
	if held != null:
		var icon: ItemIcon = ItemIconScene.instantiate()
		icon.icon_size = HELD_ICON_SIZE
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.set_item(held)
		_elements.add_child(icon)
	set_hp(hp, max_hp, same_creature)
	modulate.a = 1.0


## Sem Ecobeast, o cartão fica transparente, mas guarda o lugar, para o tabuleiro
## não mudar de lugar quando ele aparece (board-battle/08).
func clear() -> void:
	_species_id = -1
	modulate.a = 0.0


## A linha do escudo em cima da barra de vida (creature-roles/07), sem trilho: some sem escudo.
func set_shield(shield: int, max_hp: int) -> void:
	_shield_line.value = float(shield) / max_hp if max_hp > 0 else 0.0


func _build_shield_line() -> void:
	_shield_line.custom_minimum_size.y = XP_HEIGHT
	_shield_line.max_value = 1.0
	_shield_line.step = 0.0
	_shield_line.show_percentage = false
	_shield_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = UiPalette.SHIELD
	fill.set_corner_radius_all(XP_HEIGHT)
	_shield_line.add_theme_stylebox_override(&"background", StyleBoxEmpty.new())
	_shield_line.add_theme_stylebox_override(&"fill", fill)


func set_hp(hp: int, max_hp: int, animate: bool = false) -> void:
	_hp_bar.set_hp(hp, max_hp, animate)
	_face.set_hp(hp, max_hp)
	_hp_label.text = "%d/%d" % [hp, max_hp]


## Negativo esconde a linha, mas guarda o lugar dela.
func set_xp(ratio: float) -> void:
	if _xp_line == null:
		return
	_xp_line.modulate.a = 1.0 if ratio >= 0.0 else 0.0
	_xp_line.set_ratio(maxf(ratio, 0.0))


func fill_xp(ratio: float) -> void:
	if _xp_line == null:
		return
	_xp_line.modulate.a = 1.0
	await _xp_line.fill_to(ratio)


func level_up_to(level: int) -> void:
	if _xp_line == null:
		return
	_level_label.text = "Nv. %d" % level
	_pill.pivot_offset = _pill.size / 2.0
	var bump := create_tween()
	bump.tween_property(_pill, ^"scale", LEVEL_BUMP, BUMP_TIME)
	bump.tween_property(_pill, ^"scale", Vector2.ONE, BUMP_TIME)
	await _xp_line.flash()
	_xp_line.set_ratio(0.0)


func _element_badge(element_id: int) -> ElementBadge:
	var badge: ElementBadge = ElementBadgeScene.instantiate()
	badge.set_element(element_id)
	return badge
