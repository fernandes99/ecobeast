class_name PartyStrip
extends TapPanel

## O líder da equipe no canto de baixo de Explorar (explore-hud/02, explore-ui/03): o rosto
## do primeiro com o anel de HP, a pílula do nível embaixo e, com mais gente, o "+N" no
## canto. Tocar avisa a tela.

signal tapped

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const FACE := 88
const TOP := 8.0
const MORE := 40.0
const MORE_OUTLINE := 3.0
const MORE_FONT := 17
const PILL_HEIGHT := 26.0
const PILL_ALPHA := 0.92
const PILL_FONT := 16
const PILL_SINK := 14.0
const PILL_PADDING := 10.0
const LEVEL := "Nv.%d"

var _art := Control.new()
var _face := CreatureFace.new()
var _pill := Panel.new()
var _level := Label.new()
var _more := Control.new()
var _more_label := Label.new()


func _init() -> void:
	add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	size_flags_vertical = SIZE_SHRINK_END
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	pressed.connect(tapped.emit)
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.custom_minimum_size = Vector2(FACE + MORE / 2.0 + 4.0, TOP + FACE + PILL_HEIGHT - PILL_SINK)
	add_child(_art)
	_face.face_size = FACE
	_face.position = Vector2(0.0, TOP)
	_art.add_child(_face)
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, PILL_ALPHA)
	pill_style.border_color = UiPalette.HUD_BLUE_DISC
	pill_style.set_border_width_all(2)
	pill_style.set_corner_radius_all(int(PILL_HEIGHT / 2.0))
	pill_style.anti_aliasing = true
	_pill.add_theme_stylebox_override(&"panel", pill_style)
	_pill.mouse_filter = MOUSE_FILTER_IGNORE
	_text(_level, EXTRA_BOLD, PILL_FONT)
	_pill.add_child(_level)
	_art.add_child(_pill)
	_more.mouse_filter = MOUSE_FILTER_IGNORE
	_more.position = Vector2(FACE - MORE / 2.0 - 2.0, 0.0)
	_more.size = Vector2(MORE, MORE)
	_more.add_child(HudShape.disc(Rect2(Vector2.ZERO, _more.size), UiPalette.HUD_BLUE_BRIGHT, MORE_OUTLINE, UiPalette.HUD_NAVY_DEEP))
	_text(_more_label, BLACK, MORE_FONT)
	_more_label.size = _more.size
	_more.add_child(_more_label)
	_art.add_child(_more)


func set_team(team: Array[CreatureInstance]) -> void:
	_art.visible = not team.is_empty()
	if team.is_empty():
		return
	var leader := team[0]
	_face.set_creature(leader)
	_level.text = LEVEL % leader.level
	var width := ceilf(EXTRA_BOLD.get_string_size(_level.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, PILL_FONT).x) + PILL_PADDING * 2.0
	_pill.size = Vector2(width, PILL_HEIGHT)
	_pill.position = Vector2(roundf((FACE - width) / 2.0), TOP + FACE - PILL_SINK)
	_level.size = _pill.size
	_level.position.y = roundf((PILL_HEIGHT - _level.get_combined_minimum_size().y) / 2.0)
	_more.visible = team.size() > 1
	_more_label.text = "+%d" % (team.size() - 1)


func _text(label: Label, font: Font, font_size: int) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", UiPalette.HUD_ICE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
