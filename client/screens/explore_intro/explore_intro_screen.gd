extends Control
## A apresentação antes do primeiro mapa sorteado (.specs/explore-intro/02-intro-screen.md):
## 7 paisagens do gerador, uma por fala, com a câmera descendo na diagonal da janela de
## cada uma e a troca por uma foto da tela que some por cima da paisagem nova.

## As falas de cada paisagem, pelo slug (a revisar pelo dono).
const LINES: Dictionary[String, String] = {
	"plains": "Além do Arquipélago existem mundos selvagens que nascem de novo a cada viagem. Nenhum é igual ao outro.",
	"ocean": "Neles vivem Ecobeasts de todo tipo, uns fracos, outros fortíssimos. É aqui que você e a sua equipe vão explorar, lutar e crescer.",
	"forest": "Há itens escondidos, construções raras e Ecobeasts que pouca gente já viu. Alguns só saem quando cai a noite.",
	"desert": "Há Domadores que só aparecem nesses mundos, e Arenas com insígnias que não existem em nenhum outro lugar.",
	"mountain": "Cada bioma tem a sua natureza e os seus moradores. O que vive no alto da montanha não vive no deserto.",
	"snow": "É um mundo de mistérios que poucos Domadores desvendam. Tem Domador que vai passar a vida inteira sem ver tudo.",
	"volcano": "E nada disso é fácil de encontrar. Mas quem explora sempre volta com alguma coisa. Pronto para a primeira viagem?",
}
## O ícone da placa de cada paisagem (`assets/ui/biomes/`).
const ICONS: Dictionary[String, String] = {
	"plains": "temperate", "ocean": "wdeep", "forest": "boreal", "desert": "desert",
	"mountain": "mountain", "snow": "glacier", "volcano": "volcano",
}
const BIOME_ICON := "res://assets/ui/biomes/%s.png"
const LOADING_TEXT := "Carregando…"
const SKIP_TEXT := "Pular"
const ZOOM := 1
const PAN_SECONDS := 12.0
const FADE_SECONDS := 0.8
const OPEN_SECONDS := 0.6
const CLOSE_SECONDS := 0.5
const PLATE_SECONDS := 0.3
const MARGIN := 24
const PLATE_TOP := 24
const PLATE_FONT := 30
const PLATE_ICON := 40
const OUTLINE := 8
## Onde o terreno começa numa linha da tela: as ímpares ficam meio hexágono à direita.
const HALF_HEX := 32.0

var _stage := Control.new()
var _map_view := HexMapView.new()
var _day_light := DayLightLayer.new()
var _snapshot := TextureRect.new()
var _cover := ColorRect.new()
var _loading := Label.new()
var _plate := PanelContainer.new()
var _plate_icon := TextureRect.new()
var _plate_title := Label.new()
var _skip := Button.new()
var _greeting := TamerGreetingPanel.new()

var _showcases: Array[ExploreShowcase] = []
var _index := -1
var _map: ExplorationMap = null
var _sprites: Array[CreatureSprite] = []
var _lights: Array[MapLight] = []
var _swarms := PackedVector2Array()
var _glows := PackedVector2Array()
var _pan_from := Vector2.ZERO
var _pan_to := Vector2.ZERO
var _pan: Tween = null
var _busy := true
var _leaving := false


func _ready() -> void:
	_build()
	_load.call_deferred()


## O Voltar do aparelho volta à escolha, sem gravar o Marco (RF-13).
func handle_back() -> bool:
	return _leaving


func _build() -> void:
	_stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_stage.clip_contents = true
	_stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stage)
	_map_view.zoom_level = ZOOM
	_map_view.hide()
	_stage.add_child(_map_view)
	_stage.add_child(_day_light)
	_snapshot.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_snapshot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_snapshot.stretch_mode = TextureRect.STRETCH_SCALE
	_snapshot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_snapshot.mouse_filter = MOUSE_FILTER_IGNORE
	_snapshot.hide()
	add_child(_snapshot)
	var insets := SafeArea.screen_insets(get_viewport())
	_build_plate(insets[1])
	_skip.text = SKIP_TEXT
	_skip.focus_mode = FOCUS_NONE
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		_skip.add_theme_stylebox_override(state, ExplorePlates.panel_style())
	_skip.set_anchors_preset(PRESET_TOP_RIGHT)
	_skip.grow_horizontal = GROW_DIRECTION_BEGIN
	_skip.offset_right = -MARGIN
	_skip.offset_top = insets[1] + MARGIN
	_skip.pressed.connect(_finish)
	_skip.hide()
	add_child(_skip)
	_greeting.anchor_left = 0.0
	_greeting.anchor_right = 1.0
	_greeting.anchor_top = 1.0
	_greeting.anchor_bottom = 1.0
	_greeting.offset_left = MARGIN
	_greeting.offset_right = -MARGIN
	_greeting.offset_bottom = -(MARGIN + insets[3])
	_greeting.offset_top = _greeting.offset_bottom
	_greeting.grow_vertical = GROW_DIRECTION_BEGIN
	_greeting.hide()
	_greeting.tapped.connect(_next)
	add_child(_greeting)
	_cover.color = UiPalette.BACKGROUND_DEEP
	_cover.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_cover.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_cover)
	_loading.text = LOADING_TEXT
	_loading.theme_type_variation = &"SecondaryLabel"
	_loading.set_anchors_and_offsets_preset(PRESET_CENTER)
	_loading.grow_horizontal = GROW_DIRECTION_BOTH
	_loading.grow_vertical = GROW_DIRECTION_BOTH
	add_child(_loading)


func _build_plate(top_inset: int) -> void:
	_plate.add_theme_stylebox_override(&"panel", ExplorePlates.panel_style())
	_plate.mouse_filter = MOUSE_FILTER_IGNORE
	_plate.set_anchors_preset(PRESET_CENTER_TOP)
	_plate.grow_horizontal = GROW_DIRECTION_BOTH
	_plate.offset_top = top_inset + PLATE_TOP
	_plate.modulate.a = 0.0
	add_child(_plate)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	_plate.add_child(row)
	_plate_icon.custom_minimum_size = Vector2(PLATE_ICON, PLATE_ICON)
	_plate_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plate_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_plate_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_plate_icon.size_flags_vertical = SIZE_SHRINK_CENTER
	_plate_icon.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(_plate_icon)
	_plate_title.theme_type_variation = &"TitleLabel"
	_plate_title.add_theme_font_size_override(&"font_size", PLATE_FONT)
	_plate_title.add_theme_constant_override(&"outline_size", OUTLINE)
	_plate_title.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)
	_plate_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_plate_title.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(_plate_title)


func _load() -> void:
	var result: Result = await Session.load_explore_intro()
	if not is_inside_tree():
		return
	if not result.ok:
		Router.go_to(&"exploration")
		return
	_showcases = result.data
	_loading.hide()
	_show(0)
	Music.play_explore()
	_skip.show()
	var tween := create_tween()
	tween.tween_property(_cover, "modulate:a", 0.0, OPEN_SECONDS)
	await tween.finished
	_cover.hide()
	_say()


## O toque no fim de uma fala: a paisagem seguinte, ou o fim depois da última.
func _next() -> void:
	if _busy or _leaving:
		return
	if _index + 1 >= _showcases.size():
		_finish()
		return
	_busy = true
	_greeting.hide()
	_plate.modulate.a = 0.0
	await RenderingServer.frame_post_draw
	if _leaving or not is_inside_tree():
		return
	_snapshot.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	_snapshot.modulate.a = 1.0
	_snapshot.show()
	_show(_index + 1)
	var tween := create_tween()
	tween.tween_property(_snapshot, "modulate:a", 0.0, FADE_SECONDS)
	await tween.finished
	_snapshot.hide()
	_snapshot.texture = null
	_say()


func _say() -> void:
	if _leaving:
		return
	var showcase := _showcases[_index]
	_greeting.say(LINES.get(showcase.slug, ""), GameData.voice_by_slug(StoryPlayer.NARRATION_VOICE))
	create_tween().tween_property(_plate, "modulate:a", 1.0, PLATE_SECONDS)
	_busy = false


## Monta a paisagem `index` no palco, com a câmera no canto de cima à esquerda da janela.
func _show(index: int) -> void:
	_index = index
	var showcase := _showcases[index]
	for sprite: CreatureSprite in _sprites:
		sprite.queue_free()
	_sprites.clear()
	_map = showcase.map
	_map.set_prop_lines(GameData.prop_blocks_by_key())
	_map_view.set_map(_map)
	_map_view.set_props(_map.props)
	_map_view.show_pixel_art()
	_map_view.show()
	_lights = _map_view.prop_lights(_map.props)
	_swarms = _map_view.firefly_swarms()
	_glows = _map_view.lava_glows()
	_day_light.set_lava_map(_map)
	_day_light.fixed_hour = _hour_of(showcase.day_part)
	_plate_title.text = showcase.title
	var icon := BIOME_ICON % ICONS.get(showcase.slug, "temperate")
	_plate_icon.texture = load(icon) as Texture2D if ResourceLoader.exists(icon) else null
	_add_creatures()
	_start_pan(showcase.window)


func _add_creatures() -> void:
	var sprite_scale := _map_view.art_scale() / _map_view.pixel_scale()
	for creature: MapCreature in _map.creatures.values():
		var species := GameData.get_species(creature.species_id)
		if species == null or not CreatureSprite.has_sheets(species.slug):
			continue
		var sprite := CreatureSprite.new(species.slug)
		_map_view.add_child(sprite)
		sprite.depth_view = _map_view
		sprite.wander_in(creature.coord, _map_view.surface_center(creature.coord), _map)
		sprite.scale = sprite_scale
		_sprites.append(sprite)


## A janela em pixels da arte: da borda de cima à esquerda da primeira linha até a de
## baixo à direita da última, sem os meios hexágonos que as linhas ímpares deixam.
func _window_rect(window: Rect2i) -> Rect2:
	var left := HexMapView.STEP_X * window.position.x + HALF_HEX
	var top := float(HexMapView.STEP_Y * window.position.y)
	var right := float(HexMapView.STEP_X * window.end.x)
	var bottom := float(HexMapView.STEP_Y * window.end.y)
	return Rect2(left, top, right - left, bottom - top)


## A câmera desce do canto de cima à esquerda ao de baixo à direita; num eixo em que a
## janela cabe inteira na tela, ela fica no meio.
func _start_pan(window: Rect2i) -> void:
	if _pan != null:
		_pan.kill()
	var art := _window_rect(window)
	var pixel := _map_view.pixel_scale().x
	var view := size / pixel
	_pan_from = Vector2.ZERO
	_pan_to = Vector2.ZERO
	for axis: int in [0, 1]:
		if view[axis] >= art.size[axis]:
			var middle := size[axis] / 2.0 - art.get_center()[axis] * pixel
			_pan_from[axis] = middle
			_pan_to[axis] = middle
		else:
			_pan_from[axis] = -art.position[axis] * pixel
			_pan_to[axis] = size[axis] - art.end[axis] * pixel
	_move(0.0)
	_pan = create_tween()
	_pan.tween_method(_move, 0.0, 1.0, PAN_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _move(progress: float) -> void:
	_map_view.position = _map_view.snapped_to_pixels(_pan_from.lerp(_pan_to, progress))
	var pixel := _map_view.pixel_scale().x
	_day_light.set_view(_map_view.position, pixel)
	var view := Rect2(-_map_view.position / pixel, size / pixel)
	var lights: Array[MapLight] = []
	for light: MapLight in _lights:
		if lights.size() < DayLightLayer.MAX_LIGHTS and view.grow(light.radius).has_point(light.position):
			lights.append(light)
	_day_light.set_lights(lights)
	_day_light.set_swarms(_inside(_swarms, view.grow(DayLightLayer.SWARM_REACH), DayLightLayer.MAX_SWARMS))
	_day_light.set_lava_glows(_inside(_glows, view.grow(DayLightLayer.LAVA_REACH), DayLightLayer.MAX_LAVA_GLOWS))


static func _inside(points: PackedVector2Array, view: Rect2, limit: int) -> PackedVector2Array:
	var inside := PackedVector2Array()
	for point: Vector2 in points:
		if inside.size() >= limit:
			break
		if view.has_point(point):
			inside.append(point)
	return inside


## O meio da parte do dia, em horas, pelas faixas de `day_phases`.
static func _hour_of(slug: String) -> float:
	var phases := GameData.get_day_phases()
	phases.sort_custom(func(a: DayPhase, b: DayPhase) -> bool: return a.start_minute < b.start_minute)
	for index: int in phases.size():
		if phases[index].slug != slug:
			continue
		var start := float(phases[index].start_minute)
		var next := float(phases[(index + 1) % phases.size()].start_minute)
		var length := fposmod(next - start, WorldClock.MINUTES_PER_DAY)
		if is_zero_approx(length):
			length = WorldClock.MINUTES_PER_DAY
		return fposmod(start + length / 2.0, WorldClock.MINUTES_PER_DAY) / 60.0
	return 12.0


## O fim e o Pular: grava o Marco e vai ao mapa sorteado, mesmo se a gravação falhar.
func _finish() -> void:
	if _leaving:
		return
	_leaving = true
	_skip.disabled = true
	_greeting.hide()
	var marks: Array[String] = [ExploreEntry.INTRO_MARK]
	_cover.modulate.a = 0.0
	_cover.show()
	var tween := create_tween()
	tween.tween_property(_cover, "modulate:a", 1.0, CLOSE_SECONDS)
	await Session.add_story_marks(marks)
	if tween.is_running():
		await tween.finished
	if is_inside_tree():
		Router.go_to(&"exploration")
