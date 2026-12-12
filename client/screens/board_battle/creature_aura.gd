class_name CreatureAura
extends Node2D

const TINT_WEIGHT := 0.45
const FROZEN_WEIGHT := 0.35
const ZAP_WEIGHT := 0.6
const PULSE_SPEED := 6.0
const SLEEP_SPEED := 0.5
const ZAP_PERIOD := 0.7
const ZAP_SECONDS := 0.2
const TREMBLE := 1.5
const ZAP_SHAKE := 2.0
const PATH := "res://assets/effects/status/%s.png"
## O efeito cresce com o Ecobeast: 1× até 44 px de altura, em passos de 0,25, até 1,75×.
const BASE_HEIGHT := 44.0
const SCALE_STEP := 0.25
const MAX_SCALE := 1.75

enum Anchor { FEET, MIDDLE, HEAD, ABOVE, SLEEP, NOTES }

## As tiras do PVFX Foundry de cada estado, cortadas pelo art-source/pvfx/exportar_efeitos.py.
## `intro`: os quadros que tocam uma vez antes do resto repetir.
const FX: Dictionary[String, Dictionary] = {
	"burn": {"size": Vector2i(64, 64), "pivot": Vector2(32, 54), "ms": 75, "anchor": Anchor.FEET},
	"poison": {"size": Vector2i(64, 80), "pivot": Vector2(32, 72), "ms": 80, "anchor": Anchor.FEET},
	"paralysis": {"size": Vector2i(48, 56), "pivot": Vector2(24, 47), "ms": 65, "anchor": Anchor.FEET},
	"sleep": {"size": Vector2i(40, 48), "pivot": Vector2(12, 46), "ms": 80, "anchor": Anchor.SLEEP},
	"freeze": {"size": Vector2i(40, 48), "pivot": Vector2(20, 42), "ms": 70, "anchor": Anchor.FEET},
	"confusion": {"size": Vector2i(50, 52), "pivot": Vector2(25, 48), "ms": 75, "anchor": Anchor.HEAD},
	"fear": {"size": Vector2i(44, 67), "pivot": Vector2(22, 24), "ms": 80, "anchor": Anchor.ABOVE},
	"trapped": {"size": Vector2i(56, 56), "pivot": Vector2(28, 46), "ms": 70, "anchor": Anchor.FEET, "intro": 8},
	"dazed": {"size": Vector2i(48, 32), "pivot": Vector2(24, 16), "ms": 75, "anchor": Anchor.HEAD},
	"soaked": {"size": Vector2i(48, 56), "pivot": Vector2(24, 50), "ms": 75, "anchor": Anchor.FEET},
	"invigorated": {"size": Vector2i(64, 64), "pivot": Vector2(32, 32), "ms": 80, "anchor": Anchor.MIDDLE},
	"protect": {"size": Vector2i(88, 64), "pivot": Vector2(44, 57), "ms": 75, "anchor": Anchor.FEET},
	"calm": {"size": Vector2i(48, 48), "pivot": Vector2(24, 42), "ms": 80, "anchor": Anchor.NOTES},
}

var effects: Array[String] = []:
	set(value):
		effects = value
		_apply()

var _token: BoardView.Token = null
var _time := 0.0
var _sprites: Dictionary[String, Sprite2D] = {}
var _started: Dictionary[String, float] = {}


## O desenho de uma chama ou de uma gota: ponta para cima e fundo redondo.
static func flame_points(at: Vector2, size: float) -> PackedVector2Array:
	var points := PackedVector2Array([at + Vector2(0.0, -size * 2.2)])
	var steps := 8
	for index: int in steps + 1:
		var angle := deg_to_rad(-15.0 + index * 210.0 / steps)
		points.append(at + Vector2.from_angle(angle) * size)
	return points


func attach(token: BoardView.Token) -> void:
	_token = token
	token.add_child(self)
	set_process(false)


func _apply() -> void:
	if _token == null:
		return
	var speed := 1.0
	if effects.has("sleep"):
		speed = SLEEP_SPEED
	if effects.has("freeze"):
		speed = 0.0
	_token.set_speed(speed)
	_sync_sprites()
	set_process(not effects.is_empty())
	_update_body()
	_update_sprites()


func _process(delta: float) -> void:
	_time += delta
	_update_body()
	_update_sprites()


func _sync_sprites() -> void:
	for slug: String in _sprites.keys():
		if not effects.has(slug):
			_sprites[slug].queue_free()
			_sprites.erase(slug)
			_started.erase(slug)
	for slug: String in BattleStatuses.ORDER:
		if not effects.has(slug) or _sprites.has(slug) or not FX.has(slug) or not ResourceLoader.exists(PATH % slug):
			continue
		var fx: Dictionary = FX[slug]
		var texture: Texture2D = load(PATH % slug)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.hframes = roundi(texture.get_width() / float((fx["size"] as Vector2i).x))
		sprite.offset = -(fx["pivot"] as Vector2)
		_sprites[slug] = sprite
		_started[slug] = _time
		add_child(sprite)
	for slug: String in BattleStatuses.ORDER:
		if _sprites.has(slug):
			move_child(_sprites[slug], -1)


func _update_sprites() -> void:
	if _sprites.is_empty():
		return
	var fx_scale := _fx_scale()
	for slug: String in _sprites:
		var fx: Dictionary = FX[slug]
		var sprite := _sprites[slug]
		var count := sprite.hframes
		var intro: int = fx.get("intro", 0)
		var frame := int((_time - _started[slug]) * 1000.0 / (fx["ms"] as int))
		if frame >= count:
			frame = intro + (frame - intro) % (count - intro)
		sprite.frame = frame
		sprite.scale = Vector2.ONE * fx_scale
		sprite.position = _anchor(fx["anchor"], fx_scale).round()


func _anchor(anchor: Anchor, fx_scale: float) -> Vector2:
	var feet := BoardView.FEET_Y
	var head := feet - _token.height
	var half := _token.shadow_radius
	match anchor:
		Anchor.MIDDLE:
			return Vector2(0.0, feet - _token.height / 2.0)
		Anchor.HEAD:
			return Vector2(0.0, head - 2.0)
		Anchor.ABOVE:
			return Vector2(0.0, head - 10.0 * fx_scale)
		Anchor.SLEEP:
			return Vector2(half * 0.5, head + 4.0 * fx_scale)
		Anchor.NOTES:
			return Vector2(half * 0.6, head + 2.0 * fx_scale)
	return Vector2(0.0, feet)


func _fx_scale() -> float:
	return scale_for(_token.height)


static func scale_for(height: float) -> float:
	return clampf(snappedf(height / BASE_HEIGHT, SCALE_STEP), 1.0, MAX_SCALE)


func _update_body() -> void:
	var tint := Color.WHITE
	for slug: String in BattleStatuses.ORDER:
		if not effects.has(slug):
			continue
		match slug:
			"burn", "poison":
				tint = Color.WHITE.lerp(_color(slug), TINT_WEIGHT * (0.5 + 0.5 * sin(_time * PULSE_SPEED)))
			"freeze":
				tint = Color.WHITE.lerp(_color(slug), FROZEN_WEIGHT)
			"paralysis":
				if _zapping():
					tint = Color.WHITE.lerp(_color(slug), ZAP_WEIGHT)
		if tint != Color.WHITE:
			break
	_token.sprite.modulate = tint
	var shift := 0.0
	if effects.has("fear"):
		shift += sin(_time * 45.0) * TREMBLE
	if effects.has("paralysis") and _zapping():
		shift += sin(_time * 90.0) * ZAP_SHAKE
	_token.sprite.position = Vector2(shift, 0.0)


func _zapping() -> bool:
	return fposmod(_time, ZAP_PERIOD) < ZAP_SECONDS


func _color(slug: String) -> Color:
	return UiPalette.STATUS_COLORS.get(slug, UiPalette.WARNING)
