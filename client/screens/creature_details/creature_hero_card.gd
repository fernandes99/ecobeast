class_name CreatureHeroCard
extends Control
## O cartão do topo do detalhe azul (creature-details/04), no estilo do destaque da tela
## Ecobeasts: o front sobre o brilho do Elemento, o papel e o Prismático no alto à esquerda, os
## Elementos e os Genes (o DNA, a soma e as estrelas) à direita e, embaixo, o selo do nível
## com o nome e o lápis e uma grade de 3 linhas (XP, HP e Vínculo) com as barras alinhadas.
## Deslizar para os lados pede o Ecobeast vizinho.

signal rename_pressed
signal swiped(step: int)

const PortraitScene := preload("res://ui/components/creature_portrait.tscn")
const ElementBadgeScene := preload("res://ui/components/element_badge.tscn")
const PENCIL := preload("res://ui/icons/pencil.svg")
const DNA := preload("res://ui/icons/dna.svg")

const HEIGHT := 650.0
const RADIUS := 32
const EDGE := 3
const STEP := 8
const SIDE := 28.0
const TOP := 22.0
const BOTTOM := 24.0
const PORTRAIT := 330
const FLOOR_Y := 0.6
const GLOW := 0.82
const SHADOW := Vector2(120.0, 20.0)
const SHADOW_ALPHA := 0.45
const BOTTOM_SHADE := 0.5
const BOTTOM_SHADE_ALPHA := 0.92
const NAME_FONT := 44
const SPECIES_FONT := 20
const SEAL := 72.0
const SEAL_RING := 4.0
const SEAL_TAG_FONT := 13
const SEAL_FONT := 28
const ROW_FONT := 20
const ROW_ICON := 22.0
const BAR := 14.0
const LINE := 30.0
const LINE_GAP := 8
const NAME_GAP := 18
const LABEL_WIDTH := 124.0
const VALUE_WIDTH := 124.0
const TAG_HEIGHT := 36.0
const TAG_FONT := 18
const ROLE_ICON := 24.0
const SWIPE := 90.0
const PRISMATIC_TEXT := "✦ PRISMÁTICO"
const MAX_LEVEL_TEXT := "máximo"
const BOND_MAX := 255
const CROSS_ARM := 0.32
const GENE_STAR := 17.0
const GENES_FONT := 21
const DNA_SIZE := 22.0
const GREAT_GENES := 4

var _fill := Panel.new()
var _base := TextureRect.new()
var _glow := TextureRect.new()
var _shadow := Control.new()
var _portrait: CreaturePortrait = PortraitScene.instantiate()
var _shade := TextureRect.new()
var _frame := Panel.new()
var _overlay := Control.new()
var _tags := VBoxContainer.new()
var _role := PanelContainer.new()
var _role_icon := RoleIcon.new()
var _role_text := Label.new()
var _prismatic := PanelContainer.new()
var _badges := VBoxContainer.new()
var _genes := PanelContainer.new()
var _genes_row := HBoxContainer.new()
var _genes_stars: Control = null
var _genes_total := Label.new()
var _genes_icon := ProfileStyle.picture(DNA, DNA_SIZE)
var _info := VBoxContainer.new()
var _name := Label.new()
var _species := Label.new()
var _pencil := DetailsStyle.round_button(PENCIL)
var _seal := Control.new()
var _seal_text := Label.new()
var _xp_bar := Control.new()
var _xp_value := Label.new()
var _xp_ratio := 0.0
var _hp_bar := Control.new()
var _hp_value := Label.new()
var _hp_ratio := 0.0
var _bond_bar := Control.new()
var _bond_value := Label.new()
var _bond_ratio := 0.0
var _press := Vector2.ZERO
var _pressing := false


func _init() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = MOUSE_FILTER_PASS
	_build_card()
	_build_overlay()
	resized.connect(_layout)
	gui_input.connect(_on_input)


func set_creature(creature: CreatureInstance) -> void:
	var species := GameData.get_species(creature.species_id)
	var color := UiPalette.HUD_BLUE_BRIGHT
	if not species.element_ids.is_empty():
		color = GameData.get_element(species.element_ids[0]).color
	_glow.texture = TeamShowcase._radial(color)
	_portrait.set_species(species.id)
	for child: Node in _badges.get_children():
		_badges.remove_child(child)
		child.queue_free()
	for element_id: int in species.element_ids:
		var badge: ElementBadge = ElementBadgeScene.instantiate()
		badge.set_element(element_id)
		badge.size_flags_horizontal = SIZE_SHRINK_END
		_badges.add_child(badge)
	var role := GameData.get_species_role(species.id)
	var sub_role := GameData.catalog.get_species_sub_role(species.id)
	_role.visible = role != null
	if role != null:
		var role_color: Color = UiPalette.ROLE_COLORS.get(role.slug, UiPalette.HUD_ICE)
		_role_icon.set_role(role.slug)
		_role_text.text = role.name + (" · " + sub_role.name if sub_role != null else "")
		_role_text.add_theme_color_override(&"font_color", role_color)
		_role.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_COIN_FILL, role_color, TAG_HEIGHT, 12))
	_prismatic.visible = creature.is_prismatic
	_show_genes(creature)
	_name.text = creature.display_name(species)
	_species.text = species.name
	_species.visible = not creature.nickname.is_empty()
	_seal_text.text = str(creature.level)
	_xp_ratio = creature.xp_ratio()
	if creature.next_level_xp < 0:
		_xp_value.text = MAX_LEVEL_TEXT
	else:
		_xp_value.text = "faltam %s" % NumberFormat.thousands(creature.next_level_xp - creature.current_xp)
	_hp_ratio = clampf(float(creature.current_hp) / maxi(creature.stats.hp, 1), 0.0, 1.0)
	_hp_value.text = "%d/%d" % [maxi(creature.current_hp, 0), creature.stats.hp]
	_bond_ratio = clampf(float(creature.bond) / BOND_MAX, 0.0, 1.0)
	_bond_value.text = "%d/%d" % [creature.bond, BOND_MAX]
	for bar: Control in [_xp_bar, _hp_bar, _bond_bar]:
		bar.queue_redraw()
	_layout()


# --- Montagem ---


func _build_card() -> void:
	var mask := StyleBoxFlat.new()
	mask.bg_color = Color.WHITE
	mask.set_corner_radius_all(RADIUS)
	mask.anti_aliasing = true
	_fill.add_theme_stylebox_override(&"panel", mask)
	_fill.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fill)
	_base.texture = TeamShowcase._vertical([UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(_base)
	_fill.add_child(_base)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.add_child(_glow)
	_shadow.mouse_filter = MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	_fill.add_child(_shadow)
	_portrait.portrait_size = PORTRAIT
	_portrait.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.add_child(_portrait)
	var clear := Color(UiPalette.HUD_NAVY_DEEP, 0.0)
	var dark := Color(UiPalette.HUD_NAVY_DEEP, BOTTOM_SHADE_ALPHA)
	_shade.texture = TeamShowcase._vertical([clear, dark], [1.0 - BOTTOM_SHADE, 1.0])
	TeamShowcase._stretch(_shade)
	_fill.add_child(_shade)
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = UiPalette.HUD_NAVY_DEEP
	frame.set_border_width_all(EDGE)
	frame.border_width_bottom = STEP
	frame.set_corner_radius_all(RADIUS)
	frame.anti_aliasing = true
	_frame.add_theme_stylebox_override(&"panel", frame)
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_frame)


func _build_overlay() -> void:
	_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_tags.mouse_filter = MOUSE_FILTER_IGNORE
	_tags.add_theme_constant_override(&"separation", 8)
	_overlay.add_child(_tags)
	var role_row := ShopStyle.row(8)
	_role_icon.icon_size = ROLE_ICON
	role_row.add_child(_role_icon)
	ShopStyle.text(_role_text, TAG_FONT, UiPalette.HUD_ICE)
	role_row.add_child(_role_text)
	_role.add_child(role_row)
	_role.mouse_filter = MOUSE_FILTER_IGNORE
	_role.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_tags.add_child(_role)
	_prismatic.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_GOLD, UiPalette.HUD_COIN_EDGE, TAG_HEIGHT, 14))
	_prismatic.add_child(ProfileStyle.label(PRISMATIC_TEXT, TAG_FONT - 1, UiPalette.HUD_BROWN))
	_prismatic.mouse_filter = MOUSE_FILTER_IGNORE
	_prismatic.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_prismatic.hide()
	_tags.add_child(_prismatic)
	_badges.mouse_filter = MOUSE_FILTER_IGNORE
	_badges.add_theme_constant_override(&"separation", 10)
	_overlay.add_child(_badges)

	_genes.mouse_filter = MOUSE_FILTER_IGNORE
	_genes_row.mouse_filter = MOUSE_FILTER_IGNORE
	_genes_row.add_theme_constant_override(&"separation", 8)
	_genes_row.add_child(_genes_icon)
	ShopStyle.text(_genes_total, GENES_FONT, Color.WHITE)
	_genes_row.add_child(_genes_total)
	_genes.add_child(_genes_row)
	_overlay.add_child(_genes)

	_info.mouse_filter = MOUSE_FILTER_IGNORE
	_info.add_theme_constant_override(&"separation", LINE_GAP)
	_overlay.add_child(_info)
	_info.add_child(_build_name_row())
	var gap := Control.new()
	gap.custom_minimum_size.y = NAME_GAP - LINE_GAP
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	_info.add_child(gap)
	_info.add_child(_line(_icon(&"star"), "XP", UiPalette.HUD_BLUE_BRIGHT, _xp_bar, _xp_value))
	_xp_bar.draw.connect(func() -> void: _draw_bar(_xp_bar, UiPalette.HUD_BLUE_BRIGHT, _xp_ratio))
	_info.add_child(_line(_icon(&"cross"), "HP", UiPalette.HUD_UP, _hp_bar, _hp_value))
	_hp_bar.draw.connect(func() -> void: _draw_bar(_hp_bar, TeamRow.hp_color(_hp_ratio), _hp_ratio))
	_info.add_child(_line(DetailsStyle.heart(ROW_ICON), "Vínculo", UiPalette.HUD_BOND, _bond_bar, _bond_value))
	_bond_bar.draw.connect(func() -> void: _draw_bar(_bond_bar, UiPalette.HUD_BOND, _bond_ratio))


## O DNA, a soma dos Genes e as estrelas da faixa; com 4 ou 5 estrelas, o DNA e a borda dourados.
func _show_genes(creature: CreatureInstance) -> void:
	var count: int = UiPalette.GENE_RANK_STARS.get(creature.genes_rank_slug, 0)
	if _genes_stars != null:
		_genes_row.remove_child(_genes_stars)
		_genes_stars.queue_free()
	_genes_stars = DetailsStyle.stars(count, GENE_STAR)
	_genes_row.add_child(_genes_stars)
	_genes_total.text = str(creature.genes_total)
	var great := count >= GREAT_GENES
	_genes_icon.modulate = UiPalette.HUD_GOLD if great else UiPalette.HUD_GEAR
	var border := UiPalette.HUD_GOLD if great else UiPalette.HUD_BLUE
	_genes.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_COIN_FILL, border, TAG_HEIGHT, 12))


## O selo do nível, o nome (e a espécie, com apelido) e o lápis numa linha.
func _build_name_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 16)
	_seal.custom_minimum_size = Vector2(SEAL, SEAL)
	_seal.size_flags_vertical = SIZE_SHRINK_CENTER
	_seal.mouse_filter = MOUSE_FILTER_IGNORE
	_seal.draw.connect(_draw_seal)
	var seal_column := VBoxContainer.new()
	seal_column.mouse_filter = MOUSE_FILTER_IGNORE
	seal_column.alignment = BoxContainer.ALIGNMENT_CENTER
	seal_column.add_theme_constant_override(&"separation", -6)
	seal_column.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tag := ProfileStyle.label("NV", SEAL_TAG_FONT, UiPalette.HUD_GOLD)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_column.add_child(tag)
	ShopStyle.text(_seal_text, SEAL_FONT, Color.WHITE)
	_seal_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_column.add_child(_seal_text)
	_seal.add_child(seal_column)
	row.add_child(_seal)
	var names := VBoxContainer.new()
	names.mouse_filter = MOUSE_FILTER_IGNORE
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override(&"separation", -6)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	names.add_child(_name)
	ShopStyle.text(_species, SPECIES_FONT, UiPalette.HUD_DIM, true)
	names.add_child(_species)
	row.add_child(names)
	_pencil.size_flags_vertical = SIZE_SHRINK_CENTER
	_pencil.mouse_filter = MOUSE_FILTER_STOP
	_pencil.pressed.connect(rename_pressed.emit)
	row.add_child(_pencil)
	return row


## Uma linha da grade: o ícone e o nome numa coluna fixa, a barra e o valor noutra coluna fixa.
func _line(icon: Control, title: String, color: Color, bar: Control, value: Label) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = LINE
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 12)
	var head := ShopStyle.row(8)
	head.alignment = BoxContainer.ALIGNMENT_BEGIN
	head.custom_minimum_size.x = LABEL_WIDTH
	head.mouse_filter = MOUSE_FILTER_IGNORE
	head.add_child(icon)
	var name_label := ProfileStyle.label(title, ROW_FONT, color)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(name_label)
	row.add_child(head)
	bar.custom_minimum_size.y = BAR
	bar.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(bar)
	ShopStyle.text(value, ROW_FONT, Color.WHITE)
	value.custom_minimum_size.x = VALUE_WIDTH
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value)
	return row


## A estrela azul do XP ou a cruz verde do HP, do tamanho do coração do Vínculo.
func _icon(kind: StringName) -> Control:
	var canvas := Control.new()
	canvas.custom_minimum_size = Vector2(ROW_ICON, ROW_ICON)
	canvas.size_flags_vertical = SIZE_SHRINK_CENTER
	canvas.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.draw.connect(func() -> void:
		var side := canvas.size.x
		if kind == &"star":
			TeamRow.draw_star(canvas, Vector2(side, side) / 2.0, side * 0.55, UiPalette.HUD_BLUE_BRIGHT)
			return
		var arm := side * CROSS_ARM
		var color := UiPalette.HUD_UP
		canvas.draw_rect(Rect2((side - arm) / 2.0, side * 0.06, arm, side * 0.88), color)
		canvas.draw_rect(Rect2(side * 0.06, (side - arm) / 2.0, side * 0.88, arm), color))
	return canvas


# --- Leiaute ---


func _layout() -> void:
	var box := size
	if box.x <= 0.0:
		return
	_frame.size = box
	_overlay.size = box
	_fill.position = Vector2(EDGE, EDGE)
	_fill.size = box - Vector2(EDGE * 2, EDGE + STEP)
	var inner := _fill.size
	var floor_y := roundf(inner.y * FLOOR_Y)
	var glow := inner.x * GLOW
	_glow.size = Vector2(glow, glow)
	_glow.position = Vector2(inner.x / 2.0, floor_y - PORTRAIT * 0.45) - _glow.size / 2.0
	_portrait.size = Vector2(PORTRAIT, PORTRAIT)
	_portrait.position = Vector2((inner.x - PORTRAIT) / 2.0, floor_y - PORTRAIT + 12.0)
	_shadow.size = inner
	_shadow.queue_redraw()
	_tags.position = Vector2(SIDE - 6.0, TOP)
	_tags.reset_size()
	_badges.reset_size()
	_badges.position = Vector2(box.x - SIDE + 6.0 - _badges.size.x, TOP)
	_genes.reset_size()
	_genes.position = Vector2(box.x - SIDE + 6.0 - _genes.size.x, TOP + _badges.size.y + 8.0)
	var height := _info.get_combined_minimum_size().y
	_info.size = Vector2(box.x - SIDE * 2.0, height)
	_info.position = Vector2(SIDE, box.y - STEP - BOTTOM - height)
	_seal.queue_redraw()


# --- Desenho ---


func _draw_bar(bar: Control, color: Color, ratio: float) -> void:
	var track := Rect2(Vector2.ZERO, bar.size)
	TeamRow.draw_bar(bar, track, UiPalette.HUD_TRACK, 1.0)
	TeamRow.draw_bar(bar, track, color, ratio)


func _draw_shadow() -> void:
	var center := Vector2(_shadow.size.x / 2.0, roundf(_shadow.size.y * FLOOR_Y))
	var points := PackedVector2Array()
	for step: int in 48:
		var angle := TAU * step / 48.0
		points.append(center + Vector2(cos(angle) * SHADOW.x, sin(angle) * SHADOW.y))
	_shadow.draw_colored_polygon(points, Color(UiPalette.HUD_NAVY_DEEP, SHADOW_ALPHA))


func _draw_seal() -> void:
	var center := _seal.size / 2.0
	var radius := SEAL / 2.0
	_seal.draw_circle(center, radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_seal.draw_circle(center, radius - 2.0, UiPalette.HUD_GOLD, true, -1.0, true)
	_seal.draw_circle(center, radius - 2.0 - SEAL_RING, UiPalette.HUD_NAVY, true, -1.0, true)


func _on_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_press = button.position
		_pressing = true
		return
	if not _pressing:
		return
	_pressing = false
	var travel := button.position - _press
	if absf(travel.x) > SWIPE and absf(travel.x) > absf(travel.y) * 2.0:
		swiped.emit(-1 if travel.x > 0.0 else 1)
