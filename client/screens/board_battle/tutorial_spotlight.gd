class_name TutorialSpotlight
extends Control

## O escurecer do tutorial (tutorial/03): a tela inteira escura, menos o buraco no alvo, com a
## borda que pulsa. Não recebe toque: quem decide o que passa é o `TutorialDirector`.

const SHADER := preload("res://screens/board_battle/tutorial_spot.gdshader")
const PAD := 8.0
const FADE_SECONDS := 0.15

var _shade := ColorRect.new()
var _material := ShaderMaterial.new()
var _fade: Tween = null
var _on := false


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_material.shader = SHADER
	_material.set_shader_parameter("shade", Color(UiPalette.TUTORIAL_SHADE, 1.0))
	_material.set_shader_parameter("dim", UiPalette.TUTORIAL_SHADE.a)
	_material.set_shader_parameter("border_color", UiPalette.TUTORIAL_SPOT)
	_shade.material = _material
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	_shade.set_anchors_preset(PRESET_FULL_RECT)
	_shade.resized.connect(func() -> void: _material.set_shader_parameter("rect_size", _shade.size))
	add_child(_shade)
	modulate.a = 0.0
	hide()


## Escurece a tela com o buraco em `hole` (global); `Rect2()` escurece sem buraco.
func darken(hole: Rect2) -> void:
	var local := Rect2()
	if hole.has_area():
		local = get_global_transform().affine_inverse() * hole.grow(PAD)
	_material.set_shader_parameter("hole", Vector4(local.position.x, local.position.y, local.size.x, local.size.y))
	if _on:
		return
	_on = true
	show()
	_fade_to(1.0)


func clear() -> void:
	if not _on:
		return
	_on = false
	_fade_to(0.0)
	_fade.finished.connect(hide)


func _fade_to(alpha: float) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, ^"modulate:a", alpha, FADE_SECONDS)
