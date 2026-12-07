class_name ProfileHeroCard
extends Control
## O cartão do Domador no Perfil (.specs/hub-start/30-profile-screen.md), no estilo do destaque
## da tela Ecobeasts: o Domador e o parceiro (o idle de frente da luta, ou o front) sobre os brilhos, a etiqueta de campeão,
## a pílula da Glória, o nome, o selo do nível com a barra de XP e o "Domador desde".

const SHIELD_ICON := preload("res://ui/icons/shield.svg")

const HEIGHT := 548.0
const RADIUS := 32
const EDGE := 3
const STEP := 8
const SIDE := 30.0
const TOP := 24.0
const FLOOR_Y := 0.6
const TAMER_SCALE := 7.0
const TAMER_ALONE_X := 0.5
const TAMER_PAIR_X := 0.29
const PARTNER_X := 0.68
const PARTNER_SIZE := Vector2(260.0, 220.0)
const PARTNER_MAX_ZOOM := 14.0
const FRONT_SIZE := Vector2(300.0, 270.0)
const GLOW_RADIUS := 0.3
const FLOOR_SHADOW := Vector2(80.0, 16.0)
const PARTNER_SHADOW := Vector2(110.0, 18.0)
const SHADOW_ALPHA := 0.45
const BOTTOM_SHADE := 0.5
const BOTTOM_SHADE_ALPHA := 0.92
const NAME_FONT := 50
const LEVEL_FONT := 24
const SEAL := 64.0
const SEAL_FONT := 28
const SEAL_FONT_SMALL := 23
const SEAL_RING := 4.0
const XP_FONT := 19
const XP_BAR := 14.0
const SINCE_FONT := 19
const TAG_FONT := 17
const TAG_HEIGHT := 36.0
const GLORY_HEIGHT := 48.0
const GLORY_FONT := 24
const GLORY_ICON := 26.0
const PARTNER_FONT := 18
const PARTNER_TAG_HEIGHT := 34.0
const CHAMPION_TEXT := "★ CAMPEÃO DA LIGA"
const PARTNER_TEXT := "Parceiro · %s lutas"
const MAX_LEVEL_TEXT := "Nível máximo"

var _fill := Panel.new()
var _base := TextureRect.new()
var _tamer_glow := TextureRect.new()
var _partner_glow := TextureRect.new()
var _shadows := Control.new()
var _tamer_holder := Control.new()
var _tamer := TamerSprite.new()
var _partner_holder := Control.new()
var _partner := AnimatedSprite2D.new()
var _partner_art := Rect2i()
var _partner_front := TextureRect.new()
var _shade := TextureRect.new()
var _frame := Panel.new()
var _overlay := Control.new()
var _champion := PanelContainer.new()
var _glory := PanelContainer.new()
var _glory_value := Label.new()
var _partner_tag := PanelContainer.new()
var _partner_text := Label.new()
var _name := Label.new()
var _seal := Control.new()
var _seal_text := Label.new()
var _level := Label.new()
var _xp_text := Label.new()
var _xp_bar: Control = null
var _xp_ratio := 0.0
var _since := Label.new()
var _has_partner := false


func _init() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_build_card()
	_build_overlay()
	resized.connect(_layout)


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_layout)


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_layout)


func set_player(player: Player) -> void:
	_tamer.set_appearance(player.appearance)
	_name.text = player.name
	_seal_text.text = str(player.level)
	_seal_text.add_theme_font_size_override(&"font_size", SEAL_FONT if player.level < 100 else SEAL_FONT_SMALL)
	_level.text = "Nível %d" % player.level
	_xp_ratio = player.level_ratio()
	if player.is_max_level():
		_xp_text.text = MAX_LEVEL_TEXT
	else:
		_xp_text.text = "%s / %s XP" % [NumberFormat.thousands(player.xp - player.level_xp), NumberFormat.thousands(player.next_level_xp - player.level_xp)]
	if _xp_bar != null:
		_xp_bar.queue_redraw()
	_layout()


func set_since(text: String) -> void:
	_since.text = text


## O parceiro é o Ecobeast com mais lutas; 0 o esconde e põe o Domador no meio.
func set_partner(species_id: int, battles: int) -> void:
	var species := GameData.get_species(species_id) if species_id > 0 else null
	_has_partner = species != null
	_partner_holder.hide()
	_partner_front.hide()
	_partner_glow.visible = _has_partner
	_partner_tag.visible = _has_partner
	if _has_partner:
		if _load_idle(species.slug):
			_partner_holder.show()
		else:
			var path := CreaturePortrait.SPRITE_PATH % species.slug
			_partner_front.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
			_partner_front.show()
		var color := UiPalette.HUD_BLUE_BRIGHT
		if not species.element_ids.is_empty():
			color = GameData.get_element(species.element_ids[0]).color
		_partner_glow.texture = TeamShowcase._radial(color)
		_partner_text.text = PARTNER_TEXT % NumberFormat.thousands(battles)
	_layout()


func set_champion(champion: bool) -> void:
	_champion.visible = champion


## A Glória do competitivo; negativa esconde a pílula.
func set_glory(glory: int) -> void:
	_glory.visible = glory >= 0
	_glory_value.text = NumberFormat.thousands(maxi(glory, 0))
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
	for glow: TextureRect in [_tamer_glow, _partner_glow]:
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.mouse_filter = MOUSE_FILTER_IGNORE
		_fill.add_child(glow)
	_tamer_glow.texture = TeamShowcase._radial(UiPalette.HUD_BLUE_BRIGHT)
	_shadows.mouse_filter = MOUSE_FILTER_IGNORE
	_shadows.draw.connect(_draw_shadows)
	_fill.add_child(_shadows)
	_partner_holder.mouse_filter = MOUSE_FILTER_IGNORE
	_partner_holder.texture_filter = TEXTURE_FILTER_NEAREST
	_partner.centered = false
	_partner_holder.add_child(_partner)
	_partner_holder.hide()
	_fill.add_child(_partner_holder)
	_partner_front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_partner_front.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_partner_front.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_partner_front.mouse_filter = MOUSE_FILTER_IGNORE
	_partner_front.hide()
	_fill.add_child(_partner_front)
	_tamer_holder.mouse_filter = MOUSE_FILTER_IGNORE
	_tamer_holder.texture_filter = TEXTURE_FILTER_NEAREST
	_tamer_holder.add_child(_tamer)
	_fill.add_child(_tamer_holder)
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
	_champion.add_theme_stylebox_override(&"panel", _pill_style(UiPalette.HUD_GOLD, UiPalette.HUD_COIN_EDGE, TAG_HEIGHT, 14))
	_champion.add_child(ProfileStyle.label(CHAMPION_TEXT, TAG_FONT, UiPalette.HUD_BROWN))
	_champion.hide()
	_overlay.add_child(_champion)
	_glory.add_theme_stylebox_override(&"panel", _pill_style(UiPalette.HUD_COIN_FILL, UiPalette.RANKED_GLORY_BORDER, GLORY_HEIGHT, 16))
	var glory_row := ShopStyle.row(8)
	var shield := ProfileStyle.picture(SHIELD_ICON, GLORY_ICON)
	shield.modulate = UiPalette.RANKED_GLORY_BORDER
	glory_row.add_child(shield)
	ShopStyle.text(_glory_value, GLORY_FONT, UiPalette.RANKED_GLORY_TEXT)
	glory_row.add_child(_glory_value)
	_glory.add_child(glory_row)
	_glory.hide()
	_overlay.add_child(_glory)
	_partner_tag.add_theme_stylebox_override(&"panel", _pill_style(UiPalette.HUD_COIN_FILL, UiPalette.HUD_BLUE, PARTNER_TAG_HEIGHT, 14))
	ShopStyle.text(_partner_text, PARTNER_FONT, UiPalette.HUD_ICE, true)
	_partner_tag.add_child(_partner_text)
	_partner_tag.hide()
	_overlay.add_child(_partner_tag)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_overlay.add_child(_name)
	_seal.mouse_filter = MOUSE_FILTER_IGNORE
	_seal.draw.connect(_draw_seal)
	ShopStyle.text(_seal_text, SEAL_FONT, UiPalette.HUD_ICE)
	_seal_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seal_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_seal_text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_seal.add_child(_seal_text)
	_overlay.add_child(_seal)
	ShopStyle.text(_level, LEVEL_FONT, UiPalette.HUD_GOLD)
	_overlay.add_child(_level)
	ShopStyle.text(_xp_text, XP_FONT, UiPalette.HUD_DIM, true)
	_xp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_overlay.add_child(_xp_text)
	_xp_bar = Control.new()
	_xp_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_xp_bar.draw.connect(func() -> void:
		var track := Rect2(Vector2.ZERO, _xp_bar.size)
		TeamRow.draw_bar(_xp_bar, track, UiPalette.HUD_TRACK, 1.0)
		TeamRow.draw_bar(_xp_bar, track, UiPalette.HUD_BLUE_BRIGHT, _xp_ratio))
	_overlay.add_child(_xp_bar)
	ShopStyle.text(_since, SINCE_FONT, UiPalette.HUD_DIM, true)
	_overlay.add_child(_since)


static func _pill_style(fill: Color, border: Color, height: float, side: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(height / 2.0))
	style.content_margin_left = side
	style.content_margin_right = side
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.anti_aliasing = true
	return style


## O idle de frente da folha da luta. Sem ela, o cartão usa o front.png: a folha do mapa,
## ampliada, não dá para reconhecer.
func _load_idle(slug: String) -> bool:
	var sheets := BattleSheets.for_slug(slug) if BattleSheets.has_sheets(slug) else null
	if sheets == null:
		return false
	var texture := sheets.textures[BattleSheets.IDLE]
	var cell := sheets.cell
	var count := sheets.frame_count(BattleSheets.IDLE, BattleSheets.IDLE_SOUTH)
	var seconds: float = BattleSheets.FRAME_SECONDS[BattleSheets.IDLE]
	var image := texture.get_image()
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", 1.0 / seconds)
	_partner_art = Rect2i()
	for column: int in count:
		var region := Rect2i(column * cell, 0, cell, cell)
		var used := image.get_region(region).get_used_rect()
		if used.size != Vector2i.ZERO:
			_partner_art = used if _partner_art.size == Vector2i.ZERO else _partner_art.merge(used)
		var frame := AtlasTexture.new()
		frame.atlas = texture
		frame.region = region
		frames.add_frame(&"default", frame)
	_partner.sprite_frames = frames
	_partner.offset = -Vector2(roundf(_partner_art.get_center().x), _partner_art.end.y)
	_partner.play(&"default")
	return true


# --- Leiaute ---


func _layout() -> void:
	var box := size
	if box.x <= 0.0:
		return
	_frame.position = Vector2.ZERO
	_frame.size = box
	_overlay.position = Vector2.ZERO
	_overlay.size = box
	_fill.position = Vector2(EDGE, EDGE)
	_fill.size = box - Vector2(EDGE * 2, EDGE + STEP)
	var inner := _fill.size
	var floor_y := roundf(inner.y * FLOOR_Y)
	var tamer_x := roundf(inner.x * (TAMER_PAIR_X if _has_partner else TAMER_ALONE_X))
	var zoom := PixelSnap.zoom(self, TAMER_SCALE)
	_tamer.scale = Vector2(zoom, zoom)
	_tamer_holder.position = Vector2(tamer_x, floor_y)
	var glow_side := inner.x * GLOW_RADIUS * 2.0
	_tamer_glow.size = Vector2(glow_side, glow_side)
	_tamer_glow.position = Vector2(tamer_x, floor_y - glow_side * 0.42) - Vector2(glow_side, glow_side) / 2.0
	var partner_x := inner.x * PARTNER_X
	_partner_holder.position = Vector2(roundf(partner_x), floor_y)
	_partner_front.size = FRONT_SIZE
	_partner_front.position = Vector2(partner_x - FRONT_SIZE.x / 2.0, floor_y + 6.0 - FRONT_SIZE.y)
	if _partner_art.size.y > 0:
		var fit := minf(PARTNER_SIZE.x / _partner_art.size.x, PARTNER_SIZE.y / _partner_art.size.y)
		var partner_zoom := PixelSnap.zoom(self, minf(fit, PARTNER_MAX_ZOOM))
		_partner.scale = Vector2(partner_zoom, partner_zoom)
	_partner_glow.size = Vector2(glow_side, glow_side)
	_partner_glow.position = Vector2(partner_x, floor_y - glow_side * 0.42) - Vector2(glow_side, glow_side) / 2.0
	_shadows.position = Vector2.ZERO
	_shadows.size = inner
	_shadows.queue_redraw()
	_champion.reset_size()
	_champion.size = Vector2(_champion.get_combined_minimum_size().x, TAG_HEIGHT)
	_champion.position = Vector2(SIDE - 6.0, TOP)
	_glory.reset_size()
	_glory.size = Vector2(_glory.get_combined_minimum_size().x, GLORY_HEIGHT)
	_glory.position = Vector2(box.x - SIDE + 6.0 - _glory.size.x, TOP)
	_partner_tag.reset_size()
	_partner_tag.size = Vector2(_partner_tag.get_combined_minimum_size().x, PARTNER_TAG_HEIGHT)
	_partner_tag.position = Vector2(EDGE + partner_x - _partner_tag.size.x / 2.0, EDGE + floor_y + 22.0)
	var bottom := box.y - STEP
	_since.reset_size()
	_since.position = Vector2(SIDE, bottom - 26.0 - _since.size.y)
	var seal_y := _since.position.y - 16.0 - SEAL
	_seal.size = Vector2(SEAL, SEAL)
	_seal.position = Vector2(SIDE, seal_y)
	_seal.queue_redraw()
	var text_x := SIDE + SEAL + 16.0
	var text_width := box.x - SIDE - text_x
	_level.reset_size()
	_level.position = Vector2(text_x, seal_y + 2.0)
	_xp_text.reset_size()
	_xp_text.size.x = text_width
	_xp_text.position = Vector2(text_x, seal_y + 6.0)
	_xp_bar.size = Vector2(text_width, XP_BAR)
	_xp_bar.position = Vector2(text_x, seal_y + SEAL - XP_BAR - 6.0)
	_xp_bar.queue_redraw()
	_name.reset_size()
	_name.size = Vector2(box.x - SIDE * 2.0, _name.get_combined_minimum_size().y)
	_name.position = Vector2(SIDE, seal_y - 6.0 - _name.size.y)


# --- Desenho ---


func _draw_shadows() -> void:
	var floor_y := roundf(_shadows.size.y * FLOOR_Y)
	var color := Color(UiPalette.HUD_NAVY_DEEP, SHADOW_ALPHA)
	_ellipse(Vector2(_tamer_holder.position.x, floor_y), FLOOR_SHADOW, color)
	if _has_partner:
		_ellipse(Vector2(_shadows.size.x * PARTNER_X, floor_y), PARTNER_SHADOW, color)


func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for step: int in 48:
		var angle := TAU * step / 48.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	_shadows.draw_colored_polygon(points, color)


func _draw_seal() -> void:
	var center := _seal.size / 2.0
	var radius := SEAL / 2.0
	_seal.draw_circle(center, radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_seal.draw_circle(center, radius - 2.0, UiPalette.HUD_BLUE, true, -1.0, true)
	_seal.draw_circle(center, radius - 2.0 - SEAL_RING, UiPalette.HUD_NAVY, true, -1.0, true)
