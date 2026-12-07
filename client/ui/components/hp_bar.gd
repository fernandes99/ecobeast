class_name HpBar
extends HBoxContainer

const MID_RATIO := 0.5
const LOW_RATIO := 0.2
## A vida descendo aos poucos na luta: a barra cheia leva 1 s, e nenhuma descida menos que 0,35 s.
const DRAIN_FULL_SECONDS := 1.0
const DRAIN_MIN_SECONDS := 0.35

@export var show_numbers: bool = false
@export var bar_height: int = 16

var _current: int = 0
var _maximum: int = 0
var _fill: StyleBoxFlat
var _drain: Tween

@onready var _bar: ProgressBar = %Bar
@onready var _numbers: Label = %Numbers


func _ready() -> void:
	_bar.custom_minimum_size.y = bar_height
	_fill = (_bar.get_theme_stylebox(&"fill") as StyleBoxFlat).duplicate()
	_bar.add_theme_stylebox_override(&"fill", _fill)
	_refresh()


static func drain_seconds(from_ratio: float, to_ratio: float) -> float:
	return clampf(absf(from_ratio - to_ratio) * DRAIN_FULL_SECONDS, DRAIN_MIN_SECONDS, DRAIN_FULL_SECONDS)


## Com `animate`, a barra vai do valor de agora ao novo aos poucos (drain_seconds).
func set_hp(current: int, maximum: int, animate: bool = false) -> void:
	var from_ratio := _bar.value if is_node_ready() else 0.0
	var same_bar := maximum == _maximum
	_maximum = maxi(maximum, 0)
	_current = clampi(current, 0, _maximum)
	if not is_node_ready():
		return
	if _drain != null:
		_drain.kill()
	var to_ratio := _ratio()
	if animate and same_bar and not is_equal_approx(from_ratio, to_ratio):
		_drain = create_tween()
		_drain.tween_method(_paint, from_ratio, to_ratio, drain_seconds(from_ratio, to_ratio))
		_numbers.text = "%d/%d" % [_current, _maximum]
		return
	_refresh()


func _ratio() -> float:
	return float(_current) / _maximum if _maximum > 0 else 0.0


func _refresh() -> void:
	_paint(_ratio())
	_numbers.visible = show_numbers
	_numbers.text = "%d/%d" % [_current, _maximum]


func _paint(ratio: float) -> void:
	_bar.value = ratio
	if ratio > MID_RATIO:
		_fill.bg_color = UiPalette.HP_HIGH
	elif ratio > LOW_RATIO:
		_fill.bg_color = UiPalette.HP_MID
	else:
		_fill.bg_color = UiPalette.HP_LOW
