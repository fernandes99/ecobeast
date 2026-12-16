class_name QuestStyle
extends RefCounted
## As peças da tela de Missões (.specs/hub-start/28-quest-screen.md): o ícone do tipo num disco,
## a barra de progresso, as pílulas das recompensas e as bolinhas da continuidade.

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")
const HUD_ICON_PATH := "res://assets/ui/hud_icons/%s.png"
const SPHERE := preload("res://assets/items/bond_sphere.png")
const ICON_BY_TYPE: Dictionary[StringName, String] = {
	&"defeat_any": "swords",
	&"find_species": "swords",
	&"defeat_species": "swords",
	&"defeat_tamer": "swords",
	&"explore_percent": "map",
	&"reach_place": "map",
	&"stay_minutes": "map",
	&"talk_npc": "scroll",
	&"find_item": "tab_bag",
	FIRST_STEP: "gift",
}
const CAPTURE := &"capture_any"
const FIRST_STEP := &"first_step"
const ICON_RATIO := 0.66
const DISC_EDGE := 3
const BAR_RADIUS := 7
const PILL_RADIUS := 16
const DOT_EDGE := 3.0
const PART_TEXT := "Parte %d de %d"
const XP_TEXT := "+%d XP"
const COUNT_TEXT := "×%d"


static func icon_disc(type: StringName, side: float, ring: Color) -> PanelContainer:
	var disc := PanelContainer.new()
	disc.custom_minimum_size = Vector2(side, side)
	disc.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_DISC
	style.border_color = ring
	style.set_border_width_all(DISC_EDGE)
	style.set_corner_radius_all(roundi(side / 2.0))
	style.anti_aliasing = true
	disc.add_theme_stylebox_override(&"panel", style)
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2.ONE * roundf(side * ICON_RATIO)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if type == CAPTURE:
		picture.texture = SPHERE
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		picture.texture = load(HUD_ICON_PATH % ICON_BY_TYPE.get(type, "scroll"))
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	disc.add_child(picture)
	return disc


static func progress_bar(ratio: float, height: float, fill: Color) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size.y = height
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = UiPalette.HUD_TRACK
	track.set_corner_radius_all(BAR_RADIUS)
	track.anti_aliasing = true
	var full := track.duplicate() as StyleBoxFlat
	full.bg_color = fill
	bar.draw.connect(func() -> void:
		bar.draw_style_box(track, Rect2(Vector2.ZERO, bar.size))
		var width := bar.size.x * clampf(ratio, 0.0, 1.0)
		if width > 0.0:
			bar.draw_style_box(full, Rect2(0.0, 0.0, maxf(width, height), bar.size.y)))
	return bar


## As recompensas em pílulas: as moedas, o XP e o item com o "×N".
static func rewards(quest: ActiveQuest, font: int, icon: float) -> HBoxContainer:
	return gifts(quest.reward_coins, 0, quest.reward_xp, quest.reward_item_id, quest.reward_item_quantity, font, icon)


## As pílulas na ordem moedas, Pérolas, XP e item; os zerados não aparecem.
static func gifts(coins: int, pearls: int, xp: int, item_id: int, item_quantity: int, font: int, icon: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 8)
	if coins > 0:
		var content := ShopStyle.row(6)
		content.add_child(ShopStyle.coin(icon))
		content.add_child(_label(NumberFormat.thousands(coins), font, Color.WHITE))
		row.add_child(_pill(content, font))
	if pearls > 0:
		var content := ShopStyle.row(6)
		content.add_child(ShopStyle.coin(icon, ShopStyle.PEARL))
		content.add_child(_label(NumberFormat.thousands(pearls), font, Color.WHITE))
		row.add_child(_pill(content, font))
	if xp > 0:
		var content := ShopStyle.row(0)
		content.add_child(_label(XP_TEXT % xp, font, UiPalette.HUD_GEAR))
		row.add_child(_pill(content, font))
	var item := GameData.get_item(item_id) if item_id > 0 else null
	if item != null:
		var content := ShopStyle.row(4)
		var picture: ItemIcon = ICON_SCENE.instantiate()
		picture.icon_size = roundi(icon)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(picture)
		picture.set_item(item)
		content.add_child(_label(COUNT_TEXT % maxi(1, item_quantity), font, Color.WHITE))
		row.add_child(_pill(content, font))
	return row


## Uma bolinha por parte: cheia nas entregues, com aro na de agora e vazia nas que vêm.
static func part_dots(quest: ActiveQuest, side: float) -> Control:
	var dots := Control.new()
	var gap := side * 0.5
	dots.custom_minimum_size = Vector2(quest.parts * side + (quest.parts - 1) * gap, side)
	dots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dots.draw.connect(func() -> void:
		var radius := side / 2.0
		for index in quest.parts:
			var center := Vector2(radius + index * (side + gap), radius)
			var part := index + 1
			if part < quest.part or (part == quest.part and quest.is_claimed()):
				dots.draw_circle(center, radius, UiPalette.HUD_UP, true, -1.0, true)
			elif part == quest.part:
				dots.draw_circle(center, radius, UiPalette.HUD_BLUE_BRIGHT, true, -1.0, true)
				dots.draw_circle(center, radius - DOT_EDGE / 2.0, UiPalette.HUD_ICE, false, DOT_EDGE, true)
			else:
				dots.draw_circle(center, radius - DOT_EDGE / 2.0, UiPalette.HUD_STAR_OFF, false, DOT_EDGE, true))
	return dots


static func part_text(quest: ActiveQuest) -> String:
	return PART_TEXT % [quest.part, quest.parts]


static func _pill(content: Control, font: int) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_TRACK
	style.border_color = Color(UiPalette.HUD_BLUE, 0.6)
	style.set_border_width_all(2)
	style.set_corner_radius_all(PILL_RADIUS)
	style.content_margin_left = roundf(font * 0.55)
	style.content_margin_right = roundf(font * 0.65)
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	style.anti_aliasing = true
	pill.add_theme_stylebox_override(&"panel", style)
	pill.add_child(content)
	return pill


static func _label(text: String, font: int, color: Color) -> Label:
	var label := Label.new()
	ShopStyle.text(label, font, color, true)
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label
