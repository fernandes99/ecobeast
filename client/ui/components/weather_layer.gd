class_name WeatherLayer
extends ColorRect
## O tempo desenhado por cima do mapa, da ilha da Home e do tabuleiro
## (.specs/weather/architecture.md#o-desenho). Fica depois do mapa e antes do
## DayLightLayer; o clarão do relâmpago (`flash`) vai logo depois do DayLightLayer.

const SHADER_PATH := "res://ui/components/weather.gdshader"
const INGREDIENTS: Array[StringName] = [&"cloud_cover", &"cloud_dark", &"sun", &"rain", &"lightning", &"snow", &"fog", &"wind", &"sand"]
## Cada tempo é uma receita de ingredientes de 0 a 1, somadas pela força de cada tempo.
## A revisar no aparelho.
const PRESETS := {
	"clear": {},
	"cloudy": {&"cloud_cover": 0.6},
	"sunny": {&"sun": 1.0},
	"rain": {&"cloud_cover": 0.9, &"cloud_dark": 0.5, &"rain": 0.7},
	"storm": {&"cloud_cover": 1.0, &"cloud_dark": 0.9, &"rain": 1.0, &"lightning": 1.0},
	"snow": {&"cloud_cover": 0.8, &"snow": 0.8},
	"fog": {&"fog": 0.8},
	"gale": {&"cloud_cover": 0.3, &"wind": 1.0},
	"sandstorm": {&"sand": 1.0, &"wind": 0.6},
}
## Quanto cada ingrediente anda por segundo atrás da receita: a troca de bioma leva ~3 s.
const FOLLOW_PER_SECOND := 0.35
const FLASH_MIN_SECONDS := 20.0
const FLASH_MAX_SECONDS := 60.0
const FLASH_PEAK := 0.55
## Abaixo disso o relâmpago não cai: a tempestade ainda está chegando.
const FLASH_FROM := 0.4

## O bioma do mapa que traduz o tempo (o do hexágono do Domador, ou a Planície na Home).
var biome := "temperate"
## Multiplica todos os ingredientes (a luta usa a metade).
var strength_scale := 1.0
## O teto da neblina (a luta usa 0,3, para não esconder o tabuleiro).
var fog_cap := 1.0
## O tempo fixo no lugar do relógio do mundo (a luta guarda o do começo); 0 segue o mundo.
var fixed_weather_id := 0
## Céu limpo, sem seguir o mundo (a chegada do Hub).
var clear_sky := false
## O clarão do relâmpago, que quem usa a camada põe depois do DayLightLayer.
var flash := ColorRect.new()
## Quanto passa de cada borda do pai, como o `DayLightLayer.margin`.
var margin := 0.0
## O som do tempo e o trovão (weather/05).
var sound := WeatherSound.new()

var _material := ShaderMaterial.new()
var _now: Dictionary[StringName, float] = {}
var _clock := 0.0
var _next_flash := FLASH_MIN_SECONDS
var _flash_tween: Tween = null
var _snap := true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	_material.shader = load(SHADER_PATH) as Shader
	material = _material
	visible = false
	for ingredient: StringName in INGREDIENTS:
		_now[ingredient] = 0.0
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.color = Color(1.0, 1.0, 1.0, 0.0)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = add
	flash.visible = false
	add_child(sound)


func _ready() -> void:
	for rect: Control in [self, flash] as Array[Control]:
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rect.offset_left = -margin
		rect.offset_top = -margin
		rect.offset_right = margin
		rect.offset_bottom = margin


func _process(delta: float) -> void:
	_clock += delta
	var blend := _blend()
	sound.update(blend, strength_scale, _on_screen(), delta)
	var target := recipe(blend)
	var any := false
	for ingredient: StringName in INGREDIENTS:
		var goal: float = target.get(ingredient, 0.0) * strength_scale
		if ingredient == &"fog":
			goal = minf(goal, fog_cap)
		_now[ingredient] = goal if _snap else move_toward(_now[ingredient], goal, FOLLOW_PER_SECOND * delta)
		any = any or _now[ingredient] > 0.001
	_snap = false
	visible = any
	if not any:
		return
	for ingredient: StringName in INGREDIENTS:
		if ingredient != &"lightning":
			_material.set_shader_parameter(ingredient, _now[ingredient])
	_material.set_shader_parameter(&"rect_size", size)
	_material.set_shader_parameter(&"clock", fmod(_clock, 3600.0))
	_lightning(delta)


## A posição do ponto (0, 0) da arte, nas coordenadas deste retângulo, e os pixels por
## pixel da arte.
func set_view(art_origin: Vector2, art_scale: float) -> void:
	_material.set_shader_parameter(&"art_origin", art_origin + Vector2(margin, margin))
	_material.set_shader_parameter(&"art_scale", maxf(art_scale, 0.0001))


## O Domador, em pixels da arte, para a neblina abrir em volta dele.
func set_player(art_point: Vector2) -> void:
	_material.set_shader_parameter(&"player", art_point)
	_material.set_shader_parameter(&"has_player", true)


## Pula a troca suave na próxima vez (ao abrir a tela, o tempo já aparece pronto).
func snap() -> void:
	_snap = true


## A soma das receitas pela força de cada tempo.
static func recipe(blend: Array[Dictionary]) -> Dictionary[StringName, float]:
	var total: Dictionary[StringName, float] = {}
	for part: Dictionary in blend:
		var weather := GameData.get_weather(part["id"])
		var preset: Dictionary = PRESETS.get(weather.slug if weather else "", {})
		for ingredient: StringName in preset:
			total[ingredient] = total.get(ingredient, 0.0) + float(preset[ingredient]) * float(part["strength"])
	return total


func _blend() -> Array[Dictionary]:
	if clear_sky:
		return []
	if fixed_weather_id > 0:
		return [{"id": fixed_weather_id, "strength": 1.0}]
	return WorldWeather.shown_blend(biome)


## A camada some sozinha sem tempo; o que diz se a tela aparece é o pai.
func _on_screen() -> bool:
	var parent := get_parent() as CanvasItem
	return parent != null and parent.is_visible_in_tree()


func _lightning(delta: float) -> void:
	var power: float = _now[&"lightning"]
	if power < FLASH_FROM:
		return
	_next_flash -= delta * power
	if _next_flash > 0.0:
		return
	_next_flash = randf_range(FLASH_MIN_SECONDS, FLASH_MAX_SECONDS)
	if _flash_tween:
		_flash_tween.kill()
	flash.visible = true
	var peak := FLASH_PEAK * power
	sound.thunder(power)
	_flash_tween = flash.create_tween()
	_flash_tween.tween_property(flash, "color:a", peak, 0.04)
	_flash_tween.tween_property(flash, "color:a", peak * 0.2, 0.08)
	_flash_tween.tween_property(flash, "color:a", peak * 0.8, 0.05)
	_flash_tween.tween_property(flash, "color:a", 0.0, 0.35)
	_flash_tween.tween_callback(func() -> void: flash.visible = false)
