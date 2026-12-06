class_name RoleIcon
extends Control
## O ícone da família de papel (.specs/hub-start/20-ecobeasts-screen.md), desenhado por
## código na cor de `UiPalette.ROLE_COLORS`: o escudo, a cruz, a espiral, as espadas e o punho.

const ARC_POINTS := 24
const SPIRAL_TURNS := 2.2
const SPIRAL_POINTS := 48

@export var icon_size: float = 28.0:
	set(value):
		icon_size = value
		custom_minimum_size = Vector2(value, value)
		queue_redraw()

var _slug := ""


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(icon_size, icon_size)


func set_role(slug: String) -> void:
	_slug = slug
	queue_redraw()


func _draw() -> void:
	var color: Color = UiPalette.ROLE_COLORS.get(_slug, UiPalette.HUD_ICE)
	var side := minf(size.x, size.y)
	var origin := (size - Vector2(side, side)) / 2.0
	match _slug:
		"guardian":
			_shield(origin, side, color)
		"support":
			_cross(origin, side, color)
		"controller":
			_spiral(origin, side, color)
		"attacker":
			_swords(origin, side, color)
		"fighter":
			_fist(origin, side, color)


func _at(origin: Vector2, side: float, x: float, y: float) -> Vector2:
	return origin + Vector2(x, y) * side


func _shield(origin: Vector2, side: float, color: Color) -> void:
	var points := PackedVector2Array()
	points.append(_at(origin, side, 0.5, 0.06))
	points.append(_at(origin, side, 0.86, 0.2))
	points.append(_at(origin, side, 0.84, 0.5))
	points.append(_at(origin, side, 0.72, 0.74))
	points.append(_at(origin, side, 0.5, 0.94))
	points.append(_at(origin, side, 0.28, 0.74))
	points.append(_at(origin, side, 0.16, 0.5))
	points.append(_at(origin, side, 0.14, 0.2))
	draw_colored_polygon(points, color)
	var half := PackedVector2Array([points[0], points[4], points[5], points[6], points[7]])
	draw_colored_polygon(half, color.lightened(0.35))


func _cross(origin: Vector2, side: float, color: Color) -> void:
	var arm := side * 0.3
	draw_rect(Rect2(_at(origin, side, 0.5, 0.5) - Vector2(arm / 2.0, side * 0.42), Vector2(arm, side * 0.84)), color)
	draw_rect(Rect2(_at(origin, side, 0.5, 0.5) - Vector2(side * 0.42, arm / 2.0), Vector2(side * 0.84, arm)), color)


func _spiral(origin: Vector2, side: float, color: Color) -> void:
	var center := _at(origin, side, 0.5, 0.5)
	draw_circle(center, side * 0.46, color, true, -1.0, true)
	var points := PackedVector2Array()
	for step: int in SPIRAL_POINTS + 1:
		var t := float(step) / SPIRAL_POINTS
		var angle := t * TAU * SPIRAL_TURNS
		points.append(center + Vector2(cos(angle), sin(angle)) * side * 0.36 * t)
	draw_polyline(points, UiPalette.HUD_NAVY_DEEP, maxf(side * 0.09, 1.5), true)


func _swords(origin: Vector2, side: float, color: Color) -> void:
	var width := maxf(side * 0.12, 2.0)
	for flip: float in [1.0, -1.0]:
		var tip := _at(origin, side, 0.5 + 0.38 * flip, 0.1)
		var hilt := _at(origin, side, 0.5 - 0.3 * flip, 0.78)
		draw_line(tip, hilt, color, width, true)
		var along := (hilt - tip).normalized()
		var across := Vector2(-along.y, along.x)
		var guard := tip.lerp(hilt, 0.78)
		draw_line(guard - across * side * 0.14, guard + across * side * 0.14, color, width, true)
		draw_line(hilt, hilt + along * side * 0.12, color.darkened(0.25), width, true)


func _fist(origin: Vector2, side: float, color: Color) -> void:
	var body := Rect2(_at(origin, side, 0.18, 0.3), Vector2(side * 0.64, side * 0.56))
	_round_rect(body, side * 0.14, color)
	for knuckle: int in 4:
		var x := 0.2 + knuckle * 0.15
		_round_rect(Rect2(_at(origin, side, x, 0.14), Vector2(side * 0.15, side * 0.3)), side * 0.07, color)
	for line: int in 3:
		var x := 0.35 + line * 0.15
		draw_line(_at(origin, side, x, 0.2), _at(origin, side, x, 0.42), UiPalette.HUD_NAVY_DEEP, maxf(side * 0.05, 1.0), true)
	draw_line(_at(origin, side, 0.24, 0.6), _at(origin, side, 0.52, 0.6), UiPalette.HUD_NAVY_DEEP, maxf(side * 0.05, 1.0), true)


func _round_rect(rect: Rect2, radius: float, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(radius))
	style.anti_aliasing = true
	draw_style_box(style, rect)
