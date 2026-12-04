class_name DayPhaseIcon
extends Control
## O ícone discreto da parte do dia na Home (.specs/hub-start/11-hud-code.md), desenhado por
## código, sem fundo e com uma sombra leve: o sol claro da manhã, o sol forte da tarde, o sol
## se pondo na linha e a lua com duas estrelas. Escondido até o relógio sincronizar.

## O desenho é feito num quadrado de 30 e esticado para o tamanho do nó.
const BASE := 30.0
const SHADOW := Color(0.0, 0.0, 0.0, 0.35)
const SHADOW_DROP := Vector2(0, 1.5)
const SUN_RAYS := 8
const DUSK_RAYS := 5
const MOON_STEPS := 90

const MORNING_SUN := Color("#FFE9A0")
const MORNING_RAY := Color("#FFF3C4")
const AFTERNOON_SUN := Color("#FFC93C")
const AFTERNOON_RAY := Color("#FFB020")
const SUN_SHINE := Color(1.0, 1.0, 1.0, 0.55)
const DUSK_SUN := Color("#FF9A5A")
const DUSK_RAY := Color("#FFB07A")
const DUSK_HORIZON := Color("#FFD9B8")
const MOON := Color("#E8EEFF")
const STAR := Color("#FFF3C4")

var _slug := ""


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	WorldClock.phase_changed.connect(_show_phase)
	_show_phase(WorldClock.phase())


func _show_phase(phase: DayPhase) -> void:
	visible = phase != null
	_slug = phase.slug if phase != null else ""
	queue_redraw()


func _draw() -> void:
	var zoom := minf(size.x, size.y) / BASE
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(zoom, zoom))
	var center := Vector2(BASE, BASE) / 2.0
	for shadow: bool in [true, false]:
		var at := center + (SHADOW_DROP if shadow else Vector2.ZERO)
		match _slug:
			"morning":
				_draw_sun(at, MORNING_SUN, MORNING_RAY, shadow)
			"afternoon":
				_draw_sun(at, AFTERNOON_SUN, AFTERNOON_RAY, shadow)
			"dusk":
				_draw_dusk(at + Vector2(0, 3), shadow)
			"night":
				draw_colored_polygon(crescent(at, 9.0, Vector2(3.5, -2.5), 7.0), SHADOW if shadow else MOON)
	match _slug:
		"morning", "afternoon":
			draw_circle(center + Vector2(-2, -2), 2.5, SUN_SHINE, true, -1.0, true)
		"night":
			draw_circle(center + Vector2(8, -8), 1.6, STAR, true, -1.0, true)
			draw_circle(center + Vector2(10.5, 1), 1.1, STAR, true, -1.0, true)


func _draw_sun(at: Vector2, core: Color, ray: Color, shadow: bool) -> void:
	for step: int in SUN_RAYS:
		var dir := Vector2.from_angle(TAU * step / SUN_RAYS)
		draw_line(at + dir * 9.5, at + dir * 13.0, SHADOW if shadow else ray, 2.5, true)
	draw_circle(at, 7.0, SHADOW if shadow else core, true, -1.0, true)


func _draw_dusk(at: Vector2, shadow: bool) -> void:
	var half := PackedVector2Array()
	for step: int in 17:
		half.append(at + Vector2.from_angle(PI + PI * step / 16.0) * 8.0)
	draw_colored_polygon(half, SHADOW if shadow else DUSK_SUN)
	for step: int in DUSK_RAYS:
		var dir := Vector2.from_angle(PI + PI * step / (DUSK_RAYS - 1))
		draw_line(at + dir * 10.5, at + dir * 13.5, SHADOW if shadow else DUSK_RAY, 2.5, true)
	draw_line(at + Vector2(-13, 0.5), at + Vector2(13, 0.5), SHADOW if shadow else DUSK_HORIZON, 2.0, true)


## A lua crescente: o arco do círculo de fora que fica fora do círculo que a corta e, de
## volta, o arco do círculo que corta que fica dentro do de fora.
static func crescent(center: Vector2, radius: float, cut_offset: Vector2, cut_radius: float) -> PackedVector2Array:
	var cut := center + cut_offset
	var away := (-cut_offset).angle()
	var step_angle := TAU / MOON_STEPS
	var start := away
	while start > away - PI and (center + Vector2.from_angle(start - step_angle) * radius).distance_to(cut) > cut_radius:
		start -= step_angle
	var finish := away
	while finish < away + PI and (center + Vector2.from_angle(finish + step_angle) * radius).distance_to(cut) > cut_radius:
		finish += step_angle
	var points := PackedVector2Array()
	for step: int in MOON_STEPS + 1:
		points.append(center + Vector2.from_angle(lerpf(start, finish, float(step) / MOON_STEPS)) * radius)
	var from_angle := (points[-1] - cut).angle()
	var to_angle := (points[0] - cut).angle()
	while to_angle > from_angle:
		to_angle -= TAU
	for step: int in range(1, MOON_STEPS):
		points.append(cut + Vector2.from_angle(lerpf(from_angle, to_angle, float(step) / MOON_STEPS)) * cut_radius)
	return points
