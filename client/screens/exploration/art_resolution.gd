class_name ArtResolution
extends Node
## O mapa desenhado na resolução da arte (performance/04, o padrão desde a 05): as camadas do mapa vão
## para um SubViewport com `texels` pixels por pixel da arte, mostrado ampliado sem
## suavizar no lugar delas. A tela segue contando em pixels lógicos: o `_shift` passa o
## lógico para os pixels do SubViewport e prende o mapa na grade da arte, e o resto vai no
## deslocamento da imagem, para a câmera rolar suave.

var texels := 0
var _area: Control = null
var _moved: Array[Node] = []
var _layouts: Dictionary[Control, Array] = {}
var _sub := SubViewport.new()
var _shift := Node2D.new()
var _view := TextureRect.new()
var _texel := 0.0


func _init() -> void:
	_sub.transparent_bg = true
	_sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_sub.add_child(_shift)
	_view.texture = _sub.get_texture()
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.stretch_mode = TextureRect.STRETCH_SCALE
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for node: Variant in [_sub, _view]:
			if is_instance_valid(node) and not (node as Node).is_inside_tree():
				(node as Node).free()


func is_on() -> bool:
	return texels > 0


func viewport_rid() -> RID:
	return _sub.get_viewport_rid() if is_on() else RID()


## Leva para dentro do SubViewport os filhos de `area` que vêm antes de `until`.
func enable(area: Control, until: Control, texels_per_art_pixel: int) -> void:
	if is_on():
		texels = texels_per_art_pixel
		return
	texels = texels_per_art_pixel
	_area = area
	var root := area.get_viewport()
	_sub.canvas_item_default_texture_filter = root.canvas_item_default_texture_filter
	_sub.canvas_item_default_texture_repeat = root.canvas_item_default_texture_repeat
	# Um ator a meio pixel da grade perderia ou repetiria colunas da arte.
	_sub.snap_2d_transforms_to_pixel = true
	_sub.snap_2d_vertices_to_pixel = root.snap_2d_vertices_to_pixel
	_moved.clear()
	for child: Node in area.get_children():
		if child == until:
			break
		_moved.append(child)
	area.add_child(_sub)
	area.add_child(_view)
	area.visibility_changed.connect(_follow_visibility)
	area.move_child(_view, 0)
	for node: Node in _moved:
		var control := node as Control
		if control != null:
			_layouts[control] = [control.anchor_left, control.anchor_top, control.anchor_right, control.anchor_bottom,
				control.offset_left, control.offset_top, control.offset_right, control.offset_bottom]
		node.reparent(_shift, false)
		if control != null:
			control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_texel = 0.0


func disable() -> void:
	if not is_on():
		return
	texels = 0
	var at := _view.get_index()
	for node: Node in _moved:
		node.reparent(_area, false)
		_area.move_child(node, at)
		at += 1
		var control := node as Control
		if control != null and _layouts.has(control):
			var layout: Array = _layouts[control]
			control.anchor_left = layout[0]
			control.anchor_top = layout[1]
			control.anchor_right = layout[2]
			control.anchor_bottom = layout[3]
			control.offset_left = layout[4]
			control.offset_top = layout[5]
			control.offset_right = layout[6]
			control.offset_bottom = layout[7]
	_moved.clear()
	_layouts.clear()
	_area.visibility_changed.disconnect(_follow_visibility)
	_area.remove_child(_view)
	_area.remove_child(_sub)
	_area = null


# Escondido atrás da luta ou de uma tela por cima, o mapa não é desenhado, como sem ele.
func _follow_visibility() -> void:
	_sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS if _area.is_visible_in_tree() else SubViewport.UPDATE_DISABLED


## `map_position` é a posição do mapa no `area`, e `art_pixel` o tamanho lógico de um pixel
## da arte. Com o zoom fracionário (a pinça, as cenas), desenha em pixels reais.
func sync(map_position: Vector2, art_pixel: float, window_scale: float) -> void:
	if not is_on():
		return
	var physical := 1.0 / window_scale
	var pixels := art_pixel * window_scale
	var texel := physical
	if absf(pixels - roundf(pixels)) < 0.01:
		texel = maxf(art_pixel / texels, physical)
	var size := Vector2i((_area.size / texel).ceil()) + Vector2i(2, 2)
	if texel != _texel or size != _sub.size:
		_texel = texel
		_sub.size = size
		_shift.scale = Vector2.ONE / texel
	var offset := Vector2(texel, texel) - Vector2(fposmod(map_position.x, texel), fposmod(map_position.y, texel))
	_shift.position = offset / texel
	_view.position = -offset
	_view.size = Vector2(size) * texel
	var area_size := _area.size
	for control: Control in _layouts:
		var layout: Array = _layouts[control]
		var start := Vector2(layout[0] * area_size.x + layout[4], layout[1] * area_size.y + layout[5])
		var end := Vector2(layout[2] * area_size.x + layout[6], layout[3] * area_size.y + layout[7])
		control.position = start
		control.size = end - start
