class_name PartyBubble
extends TapPanel
## Um Ecobeast da pilha da equipe na Home do Hub (hub-start/19): o rosto com o anel de HP
## (creature-faces/02), o selo azul do nível no canto, que só aparece com a pilha aberta, e o
## aro azul vivo de quem está na ilha. O tom do rosto e o aro vêm da `PartyStack`.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")

const SIZE := 96
const BADGE := 34.0
const BADGE_INSET := 2.4
const BADGE_EDGE := 2.0
const BADGE_FONT := 17
const BADGE_SECONDS := 0.22
const RING_GAP := 3.0
const RING_WIDTH := 4.0
const RING_POINTS := 64

var _creature: CreatureInstance = null
var _ring := false
var _face := CreatureFace.new()
var _badge := Control.new()
var _badge_art := Control.new()
var _level := Label.new()
var _tint_tween: Tween = null
var _badge_tween: Tween = null


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_face.face_size = SIZE
	add_child(_face)
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	_badge.custom_minimum_size = Vector2(BADGE, BADGE)
	_badge.size_flags_horizontal = SIZE_SHRINK_END
	_badge.size_flags_vertical = SIZE_SHRINK_END
	# O container volta a escala do filho direto para 1: o pulinho do selo é no desenho de dentro.
	_badge_art.mouse_filter = MOUSE_FILTER_IGNORE
	_badge_art.size = Vector2(BADGE, BADGE)
	_badge_art.pivot_offset = Vector2(BADGE, BADGE) / 2.0
	_badge_art.scale = Vector2.ZERO
	_badge.add_child(_badge_art)
	_badge_art.add_child(HudShape.disc(Rect2(0, 0, BADGE, BADGE), UiPalette.HUD_BLUE, BADGE_EDGE, UiPalette.HUD_NAVY))
	var inner := BADGE - BADGE_INSET * 2.0
	_badge_art.add_child(HudShape.disc(Rect2(BADGE_INSET, BADGE_INSET, inner, inner), UiPalette.HUD_NAVY))
	_level.mouse_filter = MOUSE_FILTER_IGNORE
	_level.add_theme_font_override(&"font", BLACK)
	_level.add_theme_font_size_override(&"font_size", BADGE_FONT)
	_level.add_theme_color_override(&"font_color", UiPalette.HUD_ICE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level.position = Vector2(0, -1)
	_level.size = Vector2(BADGE, BADGE)
	_badge_art.add_child(_level)
	add_child(_badge)
	resized.connect(func() -> void: pivot_offset = Vector2(size.x / 2.0, size.y))


func set_creature(creature: CreatureInstance) -> void:
	_creature = creature
	_face.set_creature(creature)
	if creature != null:
		_level.text = str(creature.level)


func set_look(tint: Color, ring: bool, seconds: float) -> void:
	_ring = ring
	if _tint_tween != null:
		_tint_tween.kill()
	if seconds <= 0.0:
		_face.modulate = tint
	else:
		_tint_tween = create_tween()
		_tint_tween.tween_property(_face, "modulate", tint, seconds)
	queue_redraw()


func show_badge(on: bool, delay: float, animate := true) -> void:
	if _badge_tween != null:
		_badge_tween.kill()
	var wanted := Vector2.ONE if on else Vector2.ZERO
	if not animate:
		_badge_art.scale = wanted
		return
	_badge_tween = create_tween()
	if on:
		_badge_tween.tween_property(_badge_art, "scale", wanted, BADGE_SECONDS).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_badge_tween.tween_property(_badge_art, "scale", wanted, BADGE_SECONDS / 2.0).set_delay(delay)


func _draw() -> void:
	if _ring and _creature != null:
		draw_arc(size / 2.0, size.x / 2.0 + RING_GAP + RING_WIDTH / 2.0, 0.0, TAU, RING_POINTS, UiPalette.HUD_BLUE_BRIGHT, RING_WIDTH, true)
