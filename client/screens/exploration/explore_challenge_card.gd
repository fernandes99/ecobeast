class_name ExploreChallengeCard
extends TapPanel
## O cartão Enfrentar de Explorar (explore-ui/03): o rosto do Ecobeast selvagem do
## hexágono (a sombra com "?", se nunca visto), "<Nome> selvagem", "Enfrentar" e as espadas soltas. Ele entra subindo e sai
## descendo, no pé do pai, e encolhe para caber na largura dele.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const SWORDS := preload("res://assets/ui/hud_icons/swords_pixel.png")
const WIDTH := 400.0
const HEIGHT := 92.0
const CARD_ALPHA := 0.72
const FACE := 72
const SWORDS_SIDE := 52.0
const NAME_FONT := 17
const TITLE_FONT := 28
const WILD := "%s selvagem"
const UNKNOWN := "???"
const MARK := "?"
const MARK_FONT := 40
const MARK_OUTLINE := 8
const RISE := 24.0
const IN_SECONDS := 0.2
const OUT_SECONDS := 0.15

var _face := CreatureFace.new()
var _mark := Label.new()
var _name := Label.new()
var _species_id := -1
var _known := false
var _shown := false
var _tween: Tween = null


func _init() -> void:
	visible = false
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var style := ExplorePlates.card_style(CARD_ALPHA)
	style.content_margin_left = 10
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	add_theme_stylebox_override(&"panel", style)
	custom_minimum_size = Vector2(WIDTH, HEIGHT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(row)
	_face.face_size = FACE
	_face.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(_face)
	_label(_mark, BLACK, MARK_FONT, UiPalette.HUD_ICE)
	_mark.text = MARK
	_mark.clip_text = false
	_mark.add_theme_constant_override(&"outline_size", MARK_OUTLINE)
	_mark.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
	_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mark.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_mark.visible = false
	_face.add_child(_mark)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", -4)
	texts.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(texts)
	_label(_name, EXTRA_BOLD, NAME_FONT, UiPalette.HUD_DIM)
	texts.add_child(_name)
	var title := Label.new()
	_label(title, BLACK, TITLE_FONT, UiPalette.HUD_ICE)
	title.text = "Enfrentar"
	texts.add_child(title)
	var swords := TextureRect.new()
	swords.texture = SWORDS
	swords.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	swords.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	swords.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	swords.custom_minimum_size = Vector2(SWORDS_SIDE, SWORDS_SIDE)
	swords.size_flags_vertical = SIZE_SHRINK_CENTER
	swords.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(swords)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PARENTED and get_parent_control() != null:
		get_parent_control().resized.connect(_fit)


func is_shown() -> bool:
	return _shown


## O Ecobeast do cartão; trocar com ele à vista só troca o rosto e o nome. Nunca visto,
## ele aparece às cegas: a sombra com "?" no rosto e "???" no nome (explore-ui/05).
func set_species(species_id: int, known: bool) -> void:
	if species_id == _species_id and known == _known:
		return
	_species_id = species_id
	_known = known
	_face.set_silhouette(not known)
	_face.set_species(species_id)
	_mark.visible = not known
	var species := GameData.get_species(species_id)
	if species == null:
		_name.text = ""
	else:
		_name.text = WILD % (species.name if known else UNKNOWN)


func appear() -> void:
	if _shown:
		return
	_shown = true
	_fit()
	show()
	_restart()
	modulate.a = 0.0
	position.y = _rest_y() + RISE
	_tween.tween_property(self, "modulate:a", 1.0, IN_SECONDS)
	_tween.tween_property(self, "position:y", _rest_y(), IN_SECONDS)


func vanish() -> void:
	if not _shown:
		return
	_shown = false
	_restart()
	_tween.tween_property(self, "modulate:a", 0.0, OUT_SECONDS)
	_tween.tween_property(self, "position:y", _rest_y() + RISE, OUT_SECONDS)
	_tween.chain().tween_callback(hide)


func hide_now() -> void:
	_shown = false
	if _tween != null:
		_tween.kill()
	hide()


func _restart() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _fit() -> void:
	var parent := get_parent_control()
	if parent == null:
		return
	custom_minimum_size.x = minf(WIDTH, parent.size.x)
	size = custom_minimum_size
	position.x = roundf((parent.size.x - size.x) / 2.0)
	if _tween == null or not _tween.is_running():
		position.y = _rest_y()


func _rest_y() -> float:
	var parent := get_parent_control()
	return parent.size.y - HEIGHT if parent != null else 0.0


func _label(label: Label, font: Font, font_size: int, color: Color) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.mouse_filter = MOUSE_FILTER_IGNORE
