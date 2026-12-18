class_name BoardHpBar
extends Control

## A barra de vida em pixel em cima do Ecobeast, com o branco do dano descendo (board-battle/49).
const PIXEL := 2.0
const COLUMNS := 34
const ROWS := 5
const SIZE := Vector2(COLUMNS + 2, ROWS + 2) * PIXEL
const SHINE := 0.45
const SHADE := 0.3
const TRAIL_HOLD_SHARE := 0.4
const TRAIL_HOLD_MAX := 0.2
## A linha do escudo em cima da barra (creature-roles/07): 2 linhas de pixel com a borda.
const SHIELD_ROWS := 2
const SHIELD_HEIGHT := (SHIELD_ROWS + 1) * PIXEL

var _current := 0
var _maximum := 0
var _shown := 0.0
var _trail := 0.0
var _tween: Tween
var _shield := 0.0


func _ready() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_hp(current: int, maximum: int, animate: bool = false) -> void:
	var same_bar := maximum == _maximum
	_maximum = maxi(maximum, 0)
	_current = clampi(current, 0, _maximum)
	var target := _ratio()
	if _tween != null:
		_tween.kill()
	if not animate or not same_bar or not is_inside_tree():
		_shown = target
		_trail = target
		queue_redraw()
		return
	var seconds := HpBar.drain_seconds(maxf(_shown, _trail), target)
	_tween = create_tween()
	if target < _shown:
		_trail = maxf(_trail, _shown)
		_shown = target
		var hold := minf(seconds * TRAIL_HOLD_SHARE, TRAIL_HOLD_MAX)
		_tween.tween_interval(hold)
		_tween.tween_method(_set_trail, _trail, target, seconds - hold)
	else:
		_trail = _shown
		_tween.tween_method(_set_shown, _shown, target, seconds)
	queue_redraw()


func set_shield(shield: int, maximum: int) -> void:
	_shield = float(shield) / maximum if maximum > 0 else 0.0
	queue_redraw()


func _ratio() -> float:
	return float(_current) / _maximum if _maximum > 0 else 0.0


func _set_trail(value: float) -> void:
	_trail = value
	queue_redraw()


func _set_shown(value: float) -> void:
	_shown = value
	_trail = value
	queue_redraw()


func _columns(ratio: float) -> int:
	if ratio <= 0.0:
		return 0
	return clampi(roundi(COLUMNS * ratio), 1, COLUMNS)


func _color(ratio: float) -> Color:
	if ratio > HpBar.MID_RATIO:
		return UiPalette.HP_HIGH
	if ratio > HpBar.LOW_RATIO:
		return UiPalette.HP_MID
	return UiPalette.HP_LOW


func _draw() -> void:
	var edge := UiPalette.HUD_NAVY_DEEP
	_draw_shield(edge)
	draw_rect(Rect2(PIXEL, 0.0, COLUMNS * PIXEL, SIZE.y), edge)
	draw_rect(Rect2(0.0, PIXEL, SIZE.x, ROWS * PIXEL), edge)
	var inside := Rect2(PIXEL, PIXEL, COLUMNS * PIXEL, ROWS * PIXEL)
	draw_rect(inside, UiPalette.HUD_NAVY)
	var filled := _columns(_shown)
	var trail := maxi(_columns(_trail), filled)
	if trail > filled:
		draw_rect(Rect2(inside.position + Vector2(filled * PIXEL, 0.0), Vector2((trail - filled) * PIXEL, inside.size.y)), Color.WHITE)
	if filled == 0:
		return
	var color := _color(_shown)
	var width := filled * PIXEL
	draw_rect(Rect2(inside.position, Vector2(width, inside.size.y)), color)
	draw_rect(Rect2(inside.position, Vector2(width, PIXEL)), color.lightened(SHINE))
	draw_rect(Rect2(inside.position + Vector2(0.0, (ROWS - 1) * PIXEL), Vector2(width, PIXEL)), color.darkened(SHADE))


func _draw_shield(edge: Color) -> void:
	var columns := _columns(_shield)
	if columns == 0:
		return
	var top := -SHIELD_HEIGHT
	draw_rect(Rect2(0.0, top, (columns + 2) * PIXEL, SHIELD_HEIGHT + PIXEL), edge)
	draw_rect(Rect2(PIXEL, top + PIXEL, columns * PIXEL, SHIELD_ROWS * PIXEL), UiPalette.SHIELD)
	draw_rect(Rect2(PIXEL, top + PIXEL, columns * PIXEL, PIXEL), UiPalette.SHIELD.lightened(SHINE))
