class_name HudShape
extends ColorRect
## Uma forma lisa da HUD do protótipo do Figma (.specs/hub-start/13-figma-hud.md), desenhada
## no shader pela distância até a borda, com o contorno por dentro e o dourado de corte seco
## no meio: o disco, a pílula das moedas e o retângulo de lados cortados por círculos.

enum Kind { DISC, COIN_PILL, NOTCHED }

const SHADER := preload("res://ui/components/hud_shape.gdshader")


static func make(kind: Kind, rect: Rect2, fill: Variant, outline := 0.0, outline_color := UiPalette.HUD_BROWN) -> HudShape:
	var shape := HudShape.new()
	shape.mouse_filter = MOUSE_FILTER_IGNORE
	shape.position = rect.position
	shape.size = rect.size
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"shape", kind)
	material.set_shader_parameter(&"box", rect.size)
	material.set_shader_parameter(&"outline", outline)
	material.set_shader_parameter(&"outline_color", outline_color)
	if fill is Color:
		material.set_shader_parameter(&"fill", fill)
	else:
		var gold: Array = fill
		material.set_shader_parameter(&"gold", true)
		for index: int in 4:
			material.set_shader_parameter(StringName("gold_" + "abcd"[index]), gold[index])
	shape.material = material
	return shape


static func disc(rect: Rect2, fill: Variant, outline := 0.0, outline_color := UiPalette.HUD_BROWN) -> HudShape:
	return make(Kind.DISC, rect, fill, outline, outline_color)


## O disco vira um aro de `width` px, vazado no meio.
func set_hole(width: float) -> HudShape:
	(material as ShaderMaterial).set_shader_parameter(&"hole", minf(size.x, size.y) / 2.0 - width)
	return self


## A cápsula sai do meio do disco e vai até a borda direita, de `top` a `top + height`.
func set_capsule(top: float, height: float) -> HudShape:
	(material as ShaderMaterial).set_shader_parameter(&"capsule_top", top)
	(material as ShaderMaterial).set_shader_parameter(&"capsule_height", height)
	return self


## Os círculos que cortam os lados, em coordenadas do retângulo: (x, y, raio).
func set_cuts(left: Vector3, right: Vector3) -> HudShape:
	(material as ShaderMaterial).set_shader_parameter(&"cut_left", left)
	(material as ShaderMaterial).set_shader_parameter(&"cut_right", right)
	return self
