class_name HexMapView
extends Node2D
## O mapa de exploração na tela (wild-battle/04 a 12). Um HexRowView de chão e
## `DEPTH_BANDS` de decoração por linha, de trás para a frente, com uma malha por textura: quem está na frente cobre quem
## está atrás. O ponto da textura vem da posição no mapa, antes da altura, e não
## do hexágono, então cada bioma é uma superfície contínua. Uma linha só é montada
## quando chega perto da tela, porque criar as malhas do mapa inteiro de uma vez
## trava o jogo (.specs/wild-battle/architecture.md).

const STEP_X := 64
const STEP_Y := 42
const ROW_SHIFT := 32
## Altura de cada HexTile.height, em pixels da arte: múltiplos de 8, de 0 a 80
## (terrain-height/02).
const LEVEL_HEIGHTS: Array[float] = [0.0, 8.0, 16.0, 24.0, 32.0, 40.0, 48.0, 56.0, 64.0, 72.0, 80.0]
const SIDE_HEIGHT := 26.0
const TILE_SIZE := Vector2(64.0, 84.0)
const SURFACE_CENTER := Vector2(32.0, 29.0)
const HEX_CORNERS: Array[Vector2] = [
	Vector2(32.0, 0.0),
	Vector2(64.0, 16.0),
	Vector2(64.0, 42.0),
	Vector2(32.0, 58.0),
	Vector2(0.0, 42.0),
	Vector2(0.0, 16.0),
]
const LOWER_NEIGHBORS: Array[Vector2i] = [Vector2i(-1, 1), Vector2i(0, 1)]
const LOWER_EDGE_CORNERS: Array[Vector2i] = [Vector2i(4, 3), Vector2i(3, 2)]
const FACE_COLORS: Array[Color] = [Color.WHITE, Color(0.76, 0.76, 0.76)]
## Quantas linhas além da borda da tela já ficam montadas: com a altura e as
## árvores, uma linha aparece bem antes de a posição dela chegar à tela.
const ROW_MARGIN := 4
## Explorar em pedaços de colunas: uma linha da largura da ilha nunca sai da tela, e o Godot
## desenharia a linha inteira (performance/03).
const EXPLORE_CHUNK_COLUMNS := 16
const ART_SCALE := 2.0
## Pixels da tela lógica por pixel da arte, só inteiros para não borrar (camera-zoom/01).
const MIN_ZOOM := 1
const MAX_ZOOM := 4
## As cenas aproximam mais que a pinça do jogador (story/07).
const STORY_MAX_ZOOM := 10
const DEFAULT_ZOOM := 2
const SURFACE_PATH := "res://assets/terrain/surfaces/%s.png"
const CLIFF_BIOMES: Array[String] = ["stone", "mountain", "glacier"]
## O paredão de colunas de basalto do Vulcão, também na lateral da lava (volcano/01).
const VOLCANO_CLIFF := "volcano_cliff"
## A lateral da água é cachoeira, e o pé dela tem espuma no vizinho de baixo
## (water-motion). Os códigos são os do shader do terreno, no CUSTOM0.w.
const WATERFALL_TEXTURE := "waterfall"
const WATER_CODE := 4.0
const FALL_CODE := 5.0
const FOAM_CODE := 6.0
const SHORE_CODE := 7.0
## A lava corre como a água, num código próprio (volcano/01).
const LAVA_CODE := 10.0
const FOAM_WIDTH := 6.0
## A leitura da altura (terrain-height/05): a beirada clara no alto dos lados sem
## paredão, a sombra no pé do paredão e o tom mais escuro em cada nível de baixo.
const LIP_CODE := 8.0
const SHADOW_CODE := 9.0
const LIP_WIDTH := 2.0
const SHADOW_WIDTH := 6.0
const TINT_STEP := 0.03
const TINT_TOP := 5
## Os hexágonos de onde a água cai sobre este, e a borda de cima dele em cada caso.
const FALL_SOURCES: Array[Vector2i] = [Vector2i(1, -1), Vector2i(0, -1)]
const FALL_EDGE_CORNERS: Array[Vector2i] = [Vector2i(0, 1), Vector2i(5, 0)]
const CONTOUR_TEXTURE := "contour"
## O contorno dos hexágonos, mais fraco e desligado; o menu Debug do mapa o liga (water-motion/03).
const CONTOUR_ALPHA := 0.5
const HIGHLIGHT_TEXTURE := "highlight"
## As faixas de decoração de cada linha, de cima para baixo, pela altura do pé no chão
## plano a partir do topo da linha: os atores entram entre elas pela altura do pé. Um pé
## na ponta de baixo do hexágono passa para a linha seguinte (prop-depth-blocks/01).
const DEPTH_BANDS := 6
const BAND_HEIGHT := 7.0
## Quanto o centro de um enxame de vagalumes fica acima do chão (fireflies/01).
const SWARM_LIFT := 8.0
const PROP_PATH := "res://assets/props/%s/%d.png"
## Quantos pixels o topo dos arbustos dos pacotes anda no vento (vegetation-wind/01).
const PROP_SWAY: Dictionary[String, float] = {
	"autumn_bush": 1.0, "dry_twigs": 1.0, "blue_flower_bush": 1.0, "orange_flower_bush": 1.0,
	"pink_bud_plant": 1.0, "red_bromeliad": 1.0, "round_bush": 1.0, "light_bush": 1.0,
	"wild_fern": 1.0, "star_fern": 1.0, "snowy_bush": 1.0,
}
## As árvores dos pacotes mexem os pixels da copa no vento (vegetation-wind/02).
const TREE_CANOPY: Array[String] = [
	"leafy_tree", "moss_tree", "fruit_tree", "blossom_tree", "autumn_tree", "dead_tree",
	"round_pine", "snowy_pine", "snowy_tree", "broadleaf_tree", "palm_tree",
]
## A fumaça da chaminé (home-pack/01): os quadros em `smoke.png` ao lado da arte, o canto do
## quadro em relação ao pé e quantos quadros por segundo.
const SMOKE_PATH := "res://assets/props/%s/smoke.png"
const PROP_SMOKE: Dictionary[String, Dictionary] = {
	"big_house": {"offset": Vector2i(-63, -144), "size": 48, "frames": 6, "fps": 6.0},
	"small_house": {"offset": Vector2i(-48, -144), "size": 48, "frames": 6, "fps": 6.0},
	"small_townhouse": {"offset": Vector2i(-48, -164), "size": 48, "frames": 6, "fps": 6.0},
	"timber_house": {"offset": Vector2i(-41, -179), "size": 48, "frames": 6, "fps": 6.0},
	"refuge_building": {"offset": Vector2i(-57, -156), "size": 48, "frames": 6, "fps": 6.0},
	"village_cottage": {"offset": Vector2i(-35, -146), "size": 48, "frames": 6, "fps": 6.0},
	"village_house": {"offset": Vector2i(-19, -146), "size": 48, "frames": 6, "fps": 6.0},
	"village_wing_house": {"offset": Vector2i(-11, -162), "size": 48, "frames": 6, "fps": 6.0},
	"village_manor": {"offset": Vector2i(-35, -162), "size": 48, "frames": 6, "fps": 6.0},
	"village_longhouse": {"offset": Vector2i(-35, -162), "size": 48, "frames": 6, "fps": 6.0},
	"village_townhouse": {"offset": Vector2i(-35, -182), "size": 48, "frames": 6, "fps": 6.0},
	"village_large_townhouse": {"offset": Vector2i(-35, -182), "size": 48, "frames": 6, "fps": 6.0},
	"village_long_townhouse": {"offset": Vector2i(-35, -182), "size": 48, "frames": 6, "fps": 6.0},
	"village_twin_house": {"offset": Vector2i(11, -162), "size": 48, "frames": 6, "fps": 6.0},
	"village_row_house": {"offset": Vector2i(59, -162), "size": 48, "frames": 6, "fps": 6.0},
}
## As peças animadas (portal-altar/02): no mapa, a arte da variante vira os quadros lado a
## lado em `<variante>_frames.png`, trocados no shader como os da fumaça.
const FRAMES_PATH := "res://assets/props/%s/%d_frames.png"
const PROP_FRAMES: Dictionary[String, Dictionary] = {
	"portal_altar": {"frames": 16, "fps": 10.0},
	"arena_fortress": {"frames": 8, "fps": 10.0},
	"arena_coliseum": {"frames": 8, "fps": 10.0},
}
const NO_PLACE := Vector2i(-2147483648, 0)
## O corte de altura do editor: acima dele, o hexágono fica transparente (terrain-height/03).
const CUT_HEIGHT := 4
const GHOST_ALPHA := 0.25
## A janela em volta do Domador: dentro dela, o terreno das linhas da frente fica
## transparente. Um hexágono de altura 10 cobre o Domador até 4 linhas à frente:
## (80 + 58) / 42, arredondado para cima.
const REVEAL_ALPHA := 0.2
const REVEAL_MARGIN := 4.0
const REVEAL_ROWS := 4
## O relógio das animações volta a zero como o TIME do Godot: a água fecha voltas nele.
const TIME_ROLLOVER := 3600.0

var fixed_scale := 0.0:
	set(value):
		fixed_scale = value
		if is_inside_tree():
			_update_scale()
var zoom_level := DEFAULT_ZOOM:
	set(value):
		zoom_level = clampi(value, MIN_ZOOM, STORY_MAX_ZOOM)
		if is_inside_tree():
			_update_scale()
## O zoom fracionário do passo de câmera de uma cena, ou 0 fora dele (story/07).
var story_zoom := 0.0:
	set(value):
		story_zoom = clampf(value, MIN_ZOOM, STORY_MAX_ZOOM) if value > 0.0 else 0.0
		if is_inside_tree():
			_update_scale()
var allows_decoration := Callable()
## A altura máxima editável, ou -1 sem corte. Mudar remonta os pedaços já montados.
var height_cut := -1:
	set(value):
		if value == height_cut:
			return
		height_cut = value
		_rebuild_all()

var chunk_columns := 0
## O vento, a água e a fumaça de todos os mapas andam pelo `map_time` dos shaders, passado
## a cada quadro enquanto isto está ligado. Sem o TIME no shader, o Godot no modo de pouco
## processamento só redesenha quando algo muda; o editor de ilhas desliga (editor-performance/01).
static var animated := true
static var contour_visible := false
## As pontas arredondadas onde a altura ou o bioma muda (terrain-height/04).
static var rounded_corners := true
static var height_lips := true
static var foot_shadows := true
static var height_tint := true
## O chão desenhado em páginas (free-trails/02), lido pelo shader do terreno.
var ground_mask := GroundMask.new()

var _map: ExplorationMap = null
var _textures: Dictionary[String, Texture2D] = {}
var _canopy_bases: Dictionary[String, int] = {}
var _rows: Dictionary[Vector2i, HexRowView] = {}
## As decorações de cada pedaço, em nós próprios, porque o vento é um material e vale
## para o nó inteiro: um dicionário por faixa, de trás para a frente.
var _bands: Array[Dictionary] = []
## Os pedaços de cada linha. Na árvore, uma linha tem primeiro o chão de todos os
## pedaços, depois cada faixa de decoração de todos eles: uma árvore que passa da
## borda do hexágono fica por cima do chão do pedaço ao lado.
var _row_chunks: Dictionary[int, Array] = {}
var _wind_material := ShaderMaterial.new()
var _terrain_material := ShaderMaterial.new()
var _reveal_material := ShaderMaterial.new()
var _reveal_rect := Rect2()
var _reveal_row := -1
var _unbuilt_rows: Dictionary[Vector2i, Array] = {}
var _highlighted_row: HexRowView = null
var _hex_triangles := PackedVector2Array()
var _window_scale := Vector2.ONE
var _whole_map_area := Rect2()
var _props_by_chunk: Dictionary[Vector2i, Array] = {}
## Os pedaços das cercas (free-fences/01), `[hexágono onde é desenhado, HexWalls.Piece,
## hexágono do pé, MapWall]`, por pedaço de mapa.
var _walls_by_chunk: Dictionary[Vector2i, Array] = {}
## Os pedaços de cada parede, montados uma vez: o índice é refeito ao mudar o terreno.
var _wall_pieces: Dictionary[MapWall, Array] = {}
## As fatias das pontes (bridges/02), `[hexágono onde é desenhada, HexBridges.Piece]`,
## por pedaço de mapa.
var _bridges_by_chunk: Dictionary[Vector2i, Array] = {}
var _prop_slugs: Dictionary[int, String] = {}
## Os hexágonos de cada linha, sem pedaços de colunas (o mapa do jogo, que não muda).
var _row_tiles: Dictionary[int, Array] = {}


func _init() -> void:
	for _band: int in DEPTH_BANDS:
		var views: Dictionary[Vector2i, HexRowView] = {}
		_bands.append(views)
	_wind_material.shader = load(HexDecorations.WIND_SHADER_PATH) as Shader
	_terrain_material.shader = load(HexGrounds.SHADER_PATH) as Shader
	_reveal_material.shader = _terrain_material.shader
	_reveal_material.set_shader_parameter(&"reveal_on", true)
	_reveal_material.set_shader_parameter(&"reveal_alpha", REVEAL_ALPHA)
	for corner: int in range(1, HEX_CORNERS.size() - 1):
		_hex_triangles.append_array(PackedVector2Array([HEX_CORNERS[0], HEX_CORNERS[corner], HEX_CORNERS[corner + 1]]))
	add_child(ground_mask)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


## O mapa fora da árvore não tem janela: a escala só acompanha a janela enquanto ele
## está nela.
func _enter_tree() -> void:
	get_viewport().size_changed.connect(_update_scale)
	_update_scale()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_update_scale)


func _process(_delta: float) -> void:
	if animated:
		_set_map_time(fmod(Time.get_ticks_msec() / 1000.0, TIME_ROLLOVER))
	if _unbuilt_rows.is_empty():
		return
	var height := _screen_size().y
	var first_row := floori(-position.y / scale.y / STEP_Y) - ROW_MARGIN
	var last_row := ceili((height - position.y) / scale.y / STEP_Y) + ROW_MARGIN
	for key: Vector2i in _unbuilt_rows.keys():
		if key.y >= first_row and key.y <= last_row:
			_build_chunk(key)


func _set_map_time(seconds: float) -> void:
	for shader_material: ShaderMaterial in [_wind_material, _terrain_material, _reveal_material]:
		shader_material.set_shader_parameter(&"map_time", seconds)


func set_map(map: ExplorationMap) -> void:
	_map = map
	var views: Array = _rows.values()
	for band: Dictionary in _bands:
		views.append_array(band.values())
		band.clear()
	for row: HexRowView in views:
		remove_child(row)
		row.queue_free()
	_rows.clear()
	_row_tiles.clear()
	_props_by_chunk.clear()
	_walls_by_chunk.clear()
	_wall_pieces.clear()
	_bridges_by_chunk.clear()
	_row_chunks.clear()
	_unbuilt_rows.clear()
	_highlighted_row = null
	for shader_material: ShaderMaterial in [_terrain_material, _reveal_material]:
		shader_material.set_shader_parameter(&"ground_textures", HexGrounds.texture_array())
		shader_material.set_shader_parameter(&"hardness", HexGrounds.hardness())
	ground_mask.set_map(map)
	for tile: HexTile in map.tiles.values():
		var key := _chunk_of(tile.coord)
		if not _unbuilt_rows.has(key):
			_unbuilt_rows[key] = []
		_unbuilt_rows[key].append(tile)
	_index_walls()
	_index_bridges()
	for key: Vector2i in _unbuilt_rows:
		if not _row_chunks.has(key.y):
			_row_chunks[key.y] = []
		_row_chunks[key.y].append(key.x)
	var row_numbers: Array = _row_chunks.keys()
	row_numbers.sort()
	# Os nós nascem na ordem certa, mesmo que as malhas venham fora de ordem.
	for row_number: int in row_numbers:
		var chunks: Array = _row_chunks[row_number]
		chunks.sort()
		for chunk: int in chunks:
			_rows[Vector2i(chunk, row_number)] = _new_terrain_row()
		for band: Dictionary in _bands:
			for chunk: int in chunks:
				band[Vector2i(chunk, row_number)] = _new_decoration_row()
	_apply_reveal_materials()


## Os hexágonos mudaram no mapa (o editor de ilhas pinta, põe e tira, map-editor/03):
## refaz os pedaços deles e os vizinhos, porque os paredões, os arremates e os
## escorridos de um hexágono dependem dos seis vizinhos. Um pedaço que ainda não foi
## montado só troca a lista; ele é montado ao chegar perto da tela.
func update_tiles(coords: Array[Vector2i]) -> void:
	if _map == null or coords.is_empty():
		return
	ground_mask.update_tiles(coords)
	# Apagar, pôr ou subir um hexágono muda onde cada pedaço de cerca é desenhado.
	_walls_by_chunk.clear()
	_index_walls()
	_bridges_by_chunk.clear()
	_index_bridges()
	# Com pedaços, o vizinho de uma ponta pode estar no pedaço ao lado.
	var spread: Array[int] = [0]
	if chunk_columns > 0:
		spread = [-1, 0, 1]
	var by_chunk: Dictionary[Vector2i, Array] = {}
	for coord: Vector2i in coords:
		for dr: int in [-1, 0, 1]:
			for dq: int in spread:
				by_chunk[_chunk_of(coord + Vector2i(dq, dr))] = []
	if chunk_columns > 0:
		for key: Vector2i in by_chunk:
			for q: int in range(key.x * chunk_columns, (key.x + 1) * chunk_columns):
				var tile := _map.tile_at(Vector2i(q, key.y))
				if tile != null:
					by_chunk[key].append(tile)
	else:
		for tile: HexTile in _map.tiles.values():
			var key := _chunk_of(tile.coord)
			if by_chunk.has(key):
				by_chunk[key].append(tile)
	for key: Vector2i in by_chunk:
		var tiles: Array = by_chunk[key]
		if not _rows.has(key):
			if tiles.is_empty():
				continue
			_add_chunk_nodes(key)
			_unbuilt_rows[key] = tiles
			continue
		if _unbuilt_rows.has(key):
			_unbuilt_rows[key] = tiles
			continue
		_clear_views(key)
		if not tiles.is_empty():
			_build_row(key, tiles)


func set_contour_visible(on: bool) -> void:
	if on == contour_visible:
		return
	contour_visible = on
	_rebuild_all()


func set_rounded_corners(on: bool) -> void:
	if on == rounded_corners:
		return
	rounded_corners = on
	_rebuild_all()


func set_height_cues(lips: bool, shadows: bool, tint: bool) -> void:
	height_lips = lips
	foot_shadows = shadows
	height_tint = tint
	_rebuild_all()


func _rebuild_all() -> void:
	if _map == null:
		return
	var by_chunk: Dictionary[Vector2i, Array] = {}
	for tile: HexTile in _map.tiles.values():
		var key := _chunk_of(tile.coord)
		if not by_chunk.has(key):
			by_chunk[key] = []
		by_chunk[key].append(tile)
	for key: Vector2i in by_chunk:
		if _unbuilt_rows.has(key):
			_unbuilt_rows[key] = by_chunk[key]
		elif _rows.has(key):
			_clear_views(key)
			_build_row(key, by_chunk[key])


func build_all_rows() -> void:
	for key: Vector2i in _unbuilt_rows.keys():
		_build_chunk(key)


## O ator entra pela altura do pé, `foot` no chão plano: na linha dele, ou na de baixo
## pela regra de `spills_down`, na divisa de faixas mais perto do pé. `row` é a linha
## dos pés, para quem está fora de um hexágono do mapa.
func set_actor_depth(actor: Node2D, foot: Vector2, row: int) -> void:
	var place := actor_place(foot, row)
	if place.x != NO_PLACE.x:
		_move_actor(actor, place)


## Como `set_actor_depth`, mas só mexe no nó quando a linha ou a divisa mudam: para quem
## passeia e chama a cada passo.
func follow_depth(actor: Node2D, foot: Vector2, row: int) -> void:
	var place := actor_place(foot, row)
	if place.x == NO_PLACE.x or actor.get_meta(&"depth_place", NO_PLACE) == place:
		return
	_move_actor(actor, place)


## A linha e a divisa de faixas (de 0 a DEPTH_BANDS) de um pé, ou NO_PLACE sem a linha.
func actor_place(foot: Vector2, row: int) -> Vector2i:
	var coord := grid_coord(foot)
	if _map == null or not _map.has(coord):
		coord = Vector2i(coord.x, row)
	var target := coord.y + 1 if _map != null and spills_down(coord, foot.y) else coord.y
	if not _row_chunks.has(target):
		return NO_PLACE
	var gap := clampi(roundi((foot.y - float(STEP_Y * target)) / BAND_HEIGHT), 0, DEPTH_BANDS)
	return Vector2i(target, gap)


func _move_actor(actor: Node2D, place: Vector2i) -> void:
	actor.set_meta(&"depth_place", place)
	var at := _first_index(_bands[place.y], place.x) if place.y < DEPTH_BANDS else _last_index(_bands[DEPTH_BANDS - 1], place.x) + 1
	move_child(actor, at if actor.get_index() > at else at - 1)


## A faixa de uma decoração com o pé `dy` pixels da arte abaixo do centro da linha.
static func band_of(dy: float) -> int:
	return clampi(floori((dy + SURFACE_CENTER.y) / BAND_HEIGHT), 0, DEPTH_BANDS - 1)


## As peças soltas da ilha (free-props/02). Chame depois do `set_map`; depois de montadas
## as linhas, quem muda as peças refaz os hexágonos delas com `update_tiles`.
func set_props(props: Array[MapProp]) -> void:
	_props_by_chunk.clear()
	_prop_slugs.clear()
	for prop: MapProp in props:
		var key := _chunk_of(prop.coord)
		if not _props_by_chunk.has(key):
			_props_by_chunk[key] = []
		_props_by_chunk[key].append(prop)
		if not _prop_slugs.has(prop.prop_type_id):
			_prop_slugs[prop.prop_type_id] = PropArt.slug_of(prop.prop_type_id)


## Os centros dos enxames de vagalumes do mapa, em pixels da arte, acima do chão
## (fireflies/01).
func firefly_swarms() -> PackedVector2Array:
	var swarms := PackedVector2Array()
	if _map == null:
		return swarms
	for tile: HexTile in _map.tiles.values():
		var spot: Variant = HexDecorations.swarm_of(tile, _map.map_seed)
		if spot != null:
			swarms.append(flat_center(tile.coord) - _rise(tile.height) + Vector2(spot as Vector2i) - Vector2(0.0, SWARM_LIFT))
	return swarms


## Os centros dos hexágonos de lava na borda do lago (com um vizinho que não é lava), em
## pixels da arte, já erguidos pela altura: a luz da lava à noite (volcano/01).
func lava_glows() -> PackedVector2Array:
	var glows := PackedVector2Array()
	for coord: Vector2i in lava_glow_tiles():
		glows.append(flat_center(coord) - _rise(_map.tile_at(coord).height))
	return glows


## Os hexágonos de `lava_glows`, na mesma ordem.
func lava_glow_tiles() -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	if _map == null:
		return coords
	for tile: HexTile in _map.tiles.values():
		if not tile.is_lava():
			continue
		for step: Vector2i in HexTransitions.NEIGHBORS:
			var neighbor := _map.tile_at(tile.coord + step)
			if neighbor != null and not neighbor.is_lava():
				coords.append(tile.coord)
				break
	return coords


## Os hexágonos dos enxames de `firefly_swarms`, na mesma ordem.
func firefly_swarm_tiles() -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	if _map == null:
		return coords
	for tile: HexTile in _map.tiles.values():
		if HexDecorations.swarm_of(tile, _map.map_seed) != null:
			coords.append(tile.coord)
	return coords


## Os pontos de luz da noite das peças, em pixels da arte, no ponto em que cada uma é
## desenhada (o pé erguido pela altura do hexágono). Na espelhada, o pixel troca de lado
## (day-night/03).
func prop_lights(props: Array[MapProp]) -> Array[MapLight]:
	var lights: Array[MapLight] = []
	var by_key := GameData.prop_lights_by_key()
	if by_key.is_empty() or _map == null:
		return lights
	for prop: MapProp in props:
		var rows: Array = by_key.get(Vector2i(prop.prop_type_id, prop.variant), by_key.get(Vector2i(prop.prop_type_id, GameData.ALL_VARIANTS), []))
		if rows.is_empty():
			continue
		var tile := _map.tile_at(prop.coord)
		var texture := PropArt.icon(PropArt.slug_of(prop.prop_type_id), prop.variant)
		if tile == null or texture == null:
			continue
		var width := texture.get_width()
		var base := Vector2(Vector2i(flat_center(prop.coord) - _rise(tile.height)) + prop.offset)
		for row: Dictionary in rows:
			var x := int(row["x"])
			if prop.mirrored:
				x = -x - 1 + width % 2
			var light := MapLight.make(base + Vector2(x + 0.5, int(row["y"]) + 0.5), float(row["radius"]), Color(str(row["color"])))
			light.coord = prop.coord
			lights.append(light)
	return lights


## Troca só as peças dos hexágonos de `coords` pelas de `props` (o pincel do editor,
## vegetation-brush/02). Chame `update_tiles` com os mesmos hexágonos depois.
func replace_props(coords: Dictionary[Vector2i, bool], props: Array[MapProp]) -> void:
	var keys: Dictionary[Vector2i, bool] = {}
	for coord: Vector2i in coords:
		keys[_chunk_of(coord)] = true
	for key: Vector2i in keys:
		if _props_by_chunk.has(key):
			_props_by_chunk[key] = _props_by_chunk[key].filter(func(prop: MapProp) -> bool: return not coords.has(prop.coord))
	for prop: MapProp in props:
		var key := _chunk_of(prop.coord)
		if not _props_by_chunk.has(key):
			_props_by_chunk[key] = []
		_props_by_chunk[key].append(prop)
		if not _prop_slugs.has(prop.prop_type_id):
			_prop_slugs[prop.prop_type_id] = PropArt.slug_of(prop.prop_type_id)


## Esconde as faixas de decoração, para a placa de desempenho medir o peso delas (performance/02).
func set_decorations_visible(on: bool) -> void:
	for band: Dictionary in _bands:
		for view: HexRowView in band.values():
			view.visible = on


func _bands_of(key: Vector2i) -> Array[HexRowView]:
	var views: Array[HexRowView] = []
	for band: Dictionary in _bands:
		views.append(band[key])
	return views


func _clear_views(key: Vector2i) -> void:
	var views: Array[HexRowView] = [_rows[key]]
	views.append_array(_bands_of(key))
	for view: HexRowView in views:
		view.meshes.clear()
		view.textures.clear()
		view.ghost_meshes.clear()
		view.ghost_textures.clear()
		view.queue_redraw()


## Põe um filho deste nó logo por cima do terreno de uma linha: por baixo das
## decorações dela, dos atores e das linhas seguintes (islands/03). Chame depois do
## `set_map`, que monta as linhas.
func set_ground_overlay(overlay: Node2D, row: int) -> void:
	if overlay.get_parent() != self:
		add_child(overlay)
	var back := _first_index(_bands[0], row)
	move_child(overlay, back if overlay.get_index() > back else back - 1)


func set_current(coord: Vector2i) -> void:
	if _highlighted_row != null:
		_highlighted_row.highlight = null
		_highlighted_row.queue_redraw()
	_highlighted_row = _rows[_chunk_of(coord)]
	_highlighted_row.highlight = _texture(SURFACE_PATH % HIGHLIGHT_TEXTURE)
	_highlighted_row.highlight_position = _tile_origin(coord) - _rise(_level_at(coord))
	_highlighted_row.queue_redraw()


func _chunk_of(coord: Vector2i) -> Vector2i:
	if chunk_columns <= 0:
		return Vector2i(0, coord.y)
	return Vector2i(floori(float(coord.x) / chunk_columns), coord.y)


func _build_chunk(key: Vector2i) -> void:
	_build_row(key, _unbuilt_rows[key])
	_unbuilt_rows.erase(key)


func _first_index(views: Dictionary[Vector2i, HexRowView], row: int) -> int:
	var first := get_child_count()
	for chunk: int in _row_chunks[row]:
		first = mini(first, views[Vector2i(chunk, row)].get_index())
	return first


func _last_index(views: Dictionary[Vector2i, HexRowView], row: int) -> int:
	var last := -1
	for chunk: int in _row_chunks[row]:
		last = maxi(last, views[Vector2i(chunk, row)].get_index())
	return last


func _add_chunk_nodes(key: Vector2i) -> void:
	var row := key.y
	var terrain := _new_terrain_row()
	var bands: Array[HexRowView] = []
	for _band: int in DEPTH_BANDS:
		bands.append(_new_decoration_row())
	if _row_chunks.has(row):
		move_child(terrain, _first_index(_bands[0], row))
		for band: int in DEPTH_BANDS:
			if band < DEPTH_BANDS - 1:
				move_child(bands[band], _first_index(_bands[band + 1], row))
			else:
				move_child(bands[band], _last_index(_bands[band], row) + 1)
		_row_chunks[row].append(key.x)
	else:
		var next_row := 2147483647
		for existing: int in _row_chunks:
			if existing > row and existing < next_row:
				next_row = existing
		if _row_chunks.has(next_row):
			var at := _first_index(_rows, next_row)
			move_child(terrain, at)
			for band: int in DEPTH_BANDS:
				move_child(bands[band], at + 1 + band)
		_row_chunks[row] = [key.x]
	_rows[key] = terrain
	for band: int in DEPTH_BANDS:
		_bands[band][key] = bands[band]


## Só para depuração: cabe o mapa inteiro em `area`, da tela lógica. Reduzido
## desse jeito, o mapa precisa de filtro suave, e os pixels deixam de ser inteiros.
func show_whole_map(area: Rect2) -> void:
	_whole_map_area = area
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_update_scale()


func show_pixel_art() -> void:
	_whole_map_area = Rect2()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_update_scale()


func surface_center(coord: Vector2i) -> Vector2:
	return _tile_origin(coord) + SURFACE_CENTER - _rise(_level_at(coord))


## O hexágono visível em um ponto, em pixels da arte: a superfície mais alta que
## o contém ou, em um paredão, o dono dele. Não confere se ele existe no mapa.
## Com o corte, passa pelos hexágonos acima dele; dentro da janela do Domador, pelas
## linhas da frente que ela deixa transparentes.
func coord_at(point: Vector2) -> Vector2i:
	var top := LEVEL_HEIGHTS.size() - 1 if height_cut < 0 else mini(height_cut, LEVEL_HEIGHTS.size() - 1)
	var revealed := _reveal_row >= 0 and _reveal_rect.has_point(point)
	for level: int in range(top, -1, -1):
		var coord := grid_coord(point + _rise(level))
		if revealed and _is_revealed_row(coord.y):
			continue
		if _map != null and _map.has(coord) and _level_at(coord) == level:
			return coord
	return grid_coord(point)


## A janela em volta do Domador (terrain-height/03): `rect` em pixels da arte, com a
## borda de baixo nos pés, e `feet_row` a linha dos pés. Trocar só o ponto muda um
## uniforme; trocar a linha troca o material das linhas da frente.
func set_reveal(rect: Rect2, feet_row: int) -> void:
	var pixel_rect := Rect2(rect.position.round(), rect.size.round())
	if pixel_rect != _reveal_rect:
		_reveal_rect = pixel_rect
		_reveal_material.set_shader_parameter(&"reveal_rect", Vector4(pixel_rect.position.x, pixel_rect.position.y, pixel_rect.end.x, pixel_rect.end.y))
	if feet_row != _reveal_row:
		_reveal_row = feet_row
		_apply_reveal_materials()


func clear_reveal() -> void:
	_reveal_row = -1
	_reveal_rect = Rect2()
	_apply_reveal_materials()


func _is_revealed_row(row: int) -> bool:
	return _reveal_row >= 0 and row > _reveal_row and row <= _reveal_row + REVEAL_ROWS


func _apply_reveal_materials() -> void:
	for key: Vector2i in _rows:
		var wanted := _reveal_material if _is_revealed_row(key.y) else _terrain_material
		if _rows[key].material != wanted:
			_rows[key].material = wanted


func pixel_scale() -> Vector2:
	return scale


func art_scale() -> Vector2:
	if story_zoom > 0.0:
		var low := floori(story_zoom)
		return _level_scale(low).lerp(_level_scale(mini(low + 1, STORY_MAX_ZOOM)), story_zoom - low)
	return _level_scale(zoom_level)


func _level_scale(level: int) -> Vector2:
	var pixels := maxi(1, roundi(_window_scale.y * level))
	return Vector2(pixels, pixels) / _window_scale


func snapped_to_pixels(value: Vector2) -> Vector2:
	return (value * _window_scale).round() / _window_scale


static func face_texture(biome: String) -> String:
	if HexTile.WATER_BIOMES.has(biome):
		return WATERFALL_TEXTURE
	if biome == "volcano" or HexTile.LAVA_BIOMES.has(biome):
		return VOLCANO_CLIFF
	return "cliff" if CLIFF_BIOMES.has(biome) else "side"


static func flat_center(coord: Vector2i) -> Vector2:
	return _tile_origin(coord) + SURFACE_CENTER


static func grid_coord(point: Vector2) -> Vector2i:
	var r := floori(point.y / STEP_Y)
	var inside_row := point.y - r * STEP_Y
	var x := point.x - ROW_SHIFT * r
	var q := floori(x / STEP_X)
	var inside_cell := x - q * STEP_X
	var slope_height := HEX_CORNERS[1].y
	if inside_cell < ROW_SHIFT:
		if inside_row < slope_height - inside_cell / 2.0:
			return Vector2i(q, r - 1)
	elif inside_row < (inside_cell - ROW_SHIFT) / 2.0:
		return Vector2i(q + 1, r - 1)
	return Vector2i(q, r)


## Um eixo de cada vez: a tela lógica tem tamanho inteiro, então a escala da
## janela nunca é exatamente igual nos dois, e a diferença se acumula no mapa.
func _update_scale() -> void:
	_window_scale = Vector2(get_window().size) / _screen_size()
	if _whole_map_area.has_area():
		_fit_whole_map()
		return
	scale = Vector2.ONE * fixed_scale if fixed_scale > 0.0 else art_scale()


## A tela lógica da janela, e não a da tela onde o mapa está: no teste da resolução da arte,
## ele fica num SubViewport menor (performance/04).
func _screen_size() -> Vector2:
	return get_window().get_visible_rect().size


func _fit_whole_map() -> void:
	var bounds := _map_bounds()
	var ratio := _whole_map_area.size / bounds.size
	scale = Vector2.ONE * minf(ratio.x, ratio.y)
	position = _whole_map_area.get_center() - bounds.get_center() * scale


## O retângulo dos hexágonos do mapa, com os paredões, em pixels da arte.
func map_bounds() -> Rect2:
	return _map_bounds()


func _map_bounds() -> Rect2:
	var bounds := Rect2()
	for tile: HexTile in _map.tiles.values():
		var rise := _rise(tile.height)
		var box := Rect2(_tile_origin(tile.coord) - rise, TILE_SIZE + rise)
		bounds = box if not bounds.has_area() else bounds.merge(box)
	return bounds


func _new_terrain_row() -> HexRowView:
	var row := HexRowView.new()
	row.material = _terrain_material
	add_child(row)
	return row


func _new_decoration_row() -> HexRowView:
	var row := HexRowView.new()
	row.material = _wind_material
	add_child(row)
	return row


## Numa linha, nada se sobrepõe: cada hexágono fica na sua coluna. Só as decorações
## vêm por cima, e por isso nos nós seguintes.
func _build_row(key: Vector2i, tiles: Array) -> void:
	var row := _rows[key]
	var bands := _bands_of(key)
	var shown := tiles
	var props: Array = _props_by_chunk.get(key, [])
	if height_cut >= 0:
		shown = tiles.filter(func(tile: HexTile) -> bool: return tile.height <= height_cut)
		props = props.filter(func(prop: MapProp) -> bool: return _level_at(prop.coord) <= height_cut)
		_add_terrain(row, tiles.filter(func(tile: HexTile) -> bool: return tile.height > height_cut))
		row.ghost_meshes = row.meshes
		row.ghost_textures = row.textures
		row.ghost_color = Color(1.0, 1.0, 1.0, GHOST_ALPHA)
		var no_meshes: Array[ArrayMesh] = []
		var no_textures: Array[Texture2D] = []
		row.meshes = no_meshes
		row.textures = no_textures
	_add_terrain(row, shown)
	var above := key + Vector2i(0, -1)
	var above_tiles := _tiles_of(above)
	var above_props: Array = _props_by_chunk.get(above, [])
	if height_cut >= 0:
		above_tiles = above_tiles.filter(func(tile: HexTile) -> bool: return tile.height <= height_cut)
		above_props = above_props.filter(func(prop: MapProp) -> bool: return _level_at(prop.coord) <= height_cut)
	_add_decorations(bands, key.y, shown, props, above_tiles, above_props, _wall_entries(key), _bridges_by_chunk.get(key, []))
	row.queue_redraw()
	for band: HexRowView in bands:
		band.queue_redraw()


func _add_terrain(row: HexRowView, tiles: Array) -> void:
	if tiles.is_empty():
		return
	var by_face := _grouped(tiles, func(tile: HexTile) -> String: return face_texture(tile.biome))
	for face: String in by_face:
		if face == WATERFALL_TEXTURE:
			_add_waterfalls(row, by_face[face])
		else:
			_add_faces(row, face, by_face[face])
	_add_drips(row, tiles)
	var by_surface := _grouped(tiles, func(tile: HexTile) -> String: return tile.biome)
	for surface: String in by_surface:
		_add_surface(row, surface, by_surface[surface])
	if height_lips:
		_add_lips(row, tiles)
	_add_transitions(row, tiles)
	_add_grounds(row, tiles)
	_add_fall_foam(row, tiles)
	if foot_shadows:
		_add_foot_shadows(row, tiles)
	if contour_visible:
		_add_surface(row, CONTOUR_TEXTURE, tiles)


func _grouped(tiles: Array, key: Callable) -> Dictionary[String, Array]:
	var groups: Dictionary[String, Array] = {}
	for tile: HexTile in tiles:
		var name_of_group: String = key.call(tile)
		if not groups.has(name_of_group):
			groups[name_of_group] = []
		groups[name_of_group].append(tile)
	return groups


## O ponto da textura é a posição antes da altura, para os vizinhos do mesmo nível
## continuarem a mesma textura. Mover uma lista inteira por um Transform2D é uma
## conta só do Godot: bem mais rápido que um laço por vértice, em um mapa grande.
func _add_surface(row: HexRowView, texture_name: String, tiles: Array) -> void:
	var points := PackedVector2Array()
	var ground := PackedVector2Array()
	var colors := PackedColorArray()
	for tile: HexTile in tiles:
		var origin := _tile_origin(tile.coord)
		var triangles := HexRounding.shape_of(tile, _map).triangles if rounded_corners else _hex_triangles
		ground.append_array(Transform2D(0.0, origin) * triangles)
		points.append_array(Transform2D(0.0, origin - _rise(tile.height)) * triangles)
		var tint := Color(1.0, 1.0, 1.0, CONTOUR_ALPHA) if texture_name == CONTOUR_TEXTURE else _tint(tile)
		for _vertex: int in triangles.size():
			colors.append(tint)
	var custom := PackedFloat32Array()
	if HexTile.WATER_BIOMES.has(texture_name):
		var deep := 1.0 if texture_name == "wdeep" else 0.0
		custom = _repeated(PackedFloat32Array([0.0, 0.0, deep, WATER_CODE]), points.size())
	elif HexTile.LAVA_BIOMES.has(texture_name):
		var deep := 1.0 if texture_name == "ldeep" else 0.0
		custom = _repeated(PackedFloat32Array([0.0, 0.0, deep, LAVA_CODE]), points.size())
	_add_mesh(row, SURFACE_PATH % texture_name, points, ground, colors, custom)


## A cachoeira de cada lateral da água, de uma peça só: a textura se repete para
## baixo, e o shader a faz descer, com a espuma no pé ou o sumiço na borda do mapa.
func _add_waterfalls(row: HexRowView, tiles: Array) -> void:
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var colors := PackedColorArray()
	var custom := PackedFloat32Array()
	for tile: HexTile in tiles:
		var origin := _tile_origin(tile.coord) - _rise(tile.height)
		for face: Array in _front_faces(tile):
			var neighbor: Vector2i = face[2]
			var height := _face_height(neighbor, tile.height)
			if height <= 0.0:
				continue
			var from: Vector2 = origin + face[0]
			var to: Vector2 = origin + face[1]
			var down := Vector2(0.0, height)
			points.append_array(_quad(from, to, down))
			texture_points.append_array(_quad(Vector2(from.x, 0.0), Vector2(to.x, 0.0), down))
			var off_map := 0.0 if _map.has(neighbor) else 1.0
			custom.append_array(_repeated(PackedFloat32Array([height, off_map, 0.0, FALL_CODE]), 6))
			for _vertex: int in 6:
				colors.append(face[3])
	_add_mesh(row, SURFACE_PATH % WATERFALL_TEXTURE, points, texture_points, colors, custom)


## A espuma onde a cachoeira de um hexágono de trás bate neste. Fica na linha deste,
## que se desenha depois da cachoeira, por cima da superfície e do chão dele.
func _add_fall_foam(row: HexRowView, tiles: Array) -> void:
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var down := Vector2(0.0, FOAM_WIDTH)
	for tile: HexTile in tiles:
		var origin := _tile_origin(tile.coord) - _rise(tile.height)
		for side: int in FALL_SOURCES.size():
			var source := _map.tile_at(tile.coord + FALL_SOURCES[side])
			if source == null or not source.is_water() or source.height <= tile.height:
				continue
			var from := origin + HEX_CORNERS[FALL_EDGE_CORNERS[side].x]
			var to := origin + HEX_CORNERS[FALL_EDGE_CORNERS[side].y]
			points.append_array(_quad(from, to, down))
			texture_points.append_array(_quad(Vector2(from.x, 0.0), Vector2(to.x, 0.0), down))
	if points.is_empty():
		return
	var custom := _repeated(PackedFloat32Array([0.0, 0.0, 0.0, FOAM_CODE]), points.size())
	_add_mesh(row, SURFACE_PATH % WATERFALL_TEXTURE, points, texture_points, PackedColorArray(), custom)


static func _repeated(values: PackedFloat32Array, count: int) -> PackedFloat32Array:
	var repeated := PackedFloat32Array()
	repeated.resize(values.size() * count)
	for index: int in repeated.size():
		repeated[index] = values[index % values.size()]
	return repeated


func _add_faces(row: HexRowView, texture_name: String, tiles: Array) -> void:
	var path := SURFACE_PATH % texture_name
	var texture := _texture(path)
	var texture_height := texture.get_height() if texture != null else int(TILE_SIZE.y)
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var colors := PackedColorArray()
	for tile: HexTile in tiles:
		var level := tile.height
		var origin := _tile_origin(tile.coord) - _rise(level)
		for face: Array in _front_faces(tile):
			var height := _face_height(face[2], level)
			if height <= 0.0:
				continue
			var from: Vector2 = origin + face[0]
			var to: Vector2 = origin + face[1]
			for segment: Vector3 in face_segments(height, texture_height):
				var top := Vector2(0.0, segment.x)
				var down := Vector2(0.0, segment.y - segment.x)
				points.append_array(_quad(from + top, to + top, down))
				texture_points.append_array(_quad(Vector2(from.x, segment.z), Vector2(to.x, segment.z), down))
				for _vertex: int in 6:
					colors.append(face[3] * _tint(tile))
	_add_mesh(row, path, points, texture_points, colors)


## Os pedaços de um paredão, de cima para baixo: (início, fim, linha da textura).
## A textura inteira vai em cima, e o resto repete só a metade de baixo dela, para a
## borda clara de cima não aparecer de novo no meio de um paredão alto (terrain-height/02).
## Os lados da frente, com a ponta arredondada: (de, até, vizinho, sombra).
func _front_faces(tile: HexTile) -> Array[Array]:
	var faces: Array[Array] = []
	if not rounded_corners:
		for edge: int in LOWER_NEIGHBORS.size():
			faces.append([HEX_CORNERS[LOWER_EDGE_CORNERS[edge].x], HEX_CORNERS[LOWER_EDGE_CORNERS[edge].y], tile.coord + LOWER_NEIGHBORS[edge], FACE_COLORS[edge]])
		return faces
	for segment: HexRounding.Segment in HexRounding.shape_of(tile, _map).segments:
		if segment.normal.y <= 0.01:
			continue
		var shade := clampf((segment.normal.x + 0.447) / 0.894, 0.0, 1.0)
		faces.append([segment.from, segment.to, segment.owner, FACE_COLORS[0].lerp(FACE_COLORS[1], shade)])
	return faces


## A parte reta de um lado de baixo, de x a y, na posição do hexágono.
func _straight_edge(tile: HexTile, edge: int) -> Vector2:
	var index := HexGrounds.EDGE_NEIGHBORS.find(LOWER_NEIGHBORS[edge])
	for segment: HexRounding.Segment in HexRounding.shape_of(tile, _map).segments:
		if segment.edge == index:
			return Vector2(minf(segment.from.x, segment.to.x), maxf(segment.from.x, segment.to.x))
	return Vector2(HEX_CORNERS[LOWER_EDGE_CORNERS[edge].x].x, HEX_CORNERS[LOWER_EDGE_CORNERS[edge].y].x)


static func face_segments(height: float, texture_height: int) -> Array[Vector3]:
	var segments: Array[Vector3] = [Vector3(0.0, minf(height, texture_height), 0.0)]
	var band := texture_height / 2.0
	var y := float(texture_height)
	while y < height:
		var end := minf(y + band, height)
		segments.append(Vector3(y, end, texture_height - band))
		y = end
	return segments


func _add_drips(row: HexRowView, tiles: Array) -> void:
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var colors := PackedColorArray()
	var size := Vector2(HexTransitions.DRIP_CELL_SIZE)
	for tile: HexTile in tiles:
		var level := tile.height
		var origin := _tile_origin(tile.coord) - _rise(level)
		for edge: int in LOWER_NEIGHBORS.size():
			var height := _face_height(tile.coord + LOWER_NEIGHBORS[edge], level)
			var cell := HexTransitions.drip_cell(tile, edge, height, _map.map_seed)
			if height <= 0.0 or cell == HexTransitions.NO_DRIP:
				continue
			var down := Vector2(0.0, minf(height, size.y))
			var left := HEX_CORNERS[LOWER_EDGE_CORNERS[edge].x]
			var right := HEX_CORNERS[LOWER_EDGE_CORNERS[edge].y]
			var straight := _straight_edge(tile, edge) if rounded_corners else Vector2(left.x, right.x)
			var from := origin + left.lerp(right, (straight.x - left.x) / (right.x - left.x))
			var to := origin + left.lerp(right, (straight.y - left.x) / (right.x - left.x))
			var top_left := Vector2(cell) * size + Vector2(straight.x - left.x, 0.0)
			points.append_array(_quad(from, to, down))
			texture_points.append_array(_quad(top_left, top_left + Vector2(straight.y - straight.x, 0.0), down))
			for _vertex: int in 6:
				colors.append(FACE_COLORS[edge] * _tint(tile))
	_add_mesh(row, HexTransitions.DRIP_TEXTURE_PATH, points, texture_points, colors)


func _add_transitions(row: HexRowView, tiles: Array) -> void:
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var colors := PackedColorArray()
	var foam_points := PackedVector2Array()
	var foam_texture_points := PackedVector2Array()
	var size := Vector2(HexTransitions.CELL_SIZE)
	var width := Vector2(size.x, 0.0)
	var down := Vector2(0.0, size.y)
	for tile: HexTile in tiles:
		var origin := _tile_origin(tile.coord) - _rise(tile.height)
		for transition: HexTransitions.Transition in HexTransitions.transitions_of(tile, _map):
			var top_left := origin
			var cell := Vector2(transition.cell) * size
			if HexTransitions.is_foam(transition):
				foam_points.append_array(_quad(top_left, top_left + width, down))
				foam_texture_points.append_array(_quad(cell, cell + width, down))
			else:
				points.append_array(_quad(top_left, top_left + width, down))
				texture_points.append_array(_quad(cell, cell + width, down))
				for _vertex: int in 6:
					colors.append(_tint(tile))
	_add_mesh(row, HexTransitions.TEXTURE_PATH, points, texture_points, colors)
	if not foam_points.is_empty():
		var custom := _repeated(PackedFloat32Array([0.0, 0.0, 0.0, SHORE_CODE]), foam_points.size())
		_add_mesh(row, HexTransitions.TEXTURE_PATH, foam_points, foam_texture_points, PackedColorArray(), custom)


## A malha de chão dos hexágonos de terra que o chão toca, uma por página da máscara.
func _add_grounds(row: HexRowView, tiles: Array) -> void:
	var batches: Dictionary[Vector2i, HexGrounds.Batch] = {}
	for tile: HexTile in tiles:
		if tile.is_water() or tile.is_lava() or not ground_mask.covers(tile.coord):
			continue
		var page := GroundMask.page_of(flat_center(tile.coord))
		var texture := ground_mask.texture_of(page)
		if texture == null:
			continue
		if not batches.has(page):
			batches[page] = HexGrounds.Batch.new()
		var flat := _tile_origin(tile.coord)
		var faces: Dictionary[int, float] = {}
		for neighbor: Vector2i in LOWER_NEIGHBORS:
			faces[HexGrounds.EDGE_NEIGHBORS.find(neighbor)] = _face_height(tile.coord + neighbor, tile.height)
		var first := batches[page].colors.size()
		HexGrounds.add_tile(batches[page], tile, _map, flat - _rise(tile.height), flat, faces, page)
		var tint := _tint(tile)
		for index: int in range(first, batches[page].colors.size()):
			batches[page].colors[index] *= tint
	for page: Vector2i in batches:
		var batch := batches[page]
		_add_texture_mesh(row, ground_mask.texture_of(page), batch.points, batch.points, batch.colors, batch.custom, batch.extra)


## As decorações da linha `row`: as dos hexágonos dela que ficam nela e as da linha de
## cima que passam para ela (`spills_down`), cada uma na faixa do pé.
func _add_decorations(bands: Array[HexRowView], row: int, tiles: Array, props: Array, above_tiles: Array, above_props: Array, walls: Array = [], bridges: Array = []) -> void:
	var sheet: Array[Array] = []
	var files: Array[Dictionary] = []
	for _band: int in DEPTH_BANDS:
		var decorations: Array[HexDecorations.Decoration] = []
		sheet.append(decorations)
		files.append({})
	_collect_decorations(sheet, files, row, tiles, props, false)
	_collect_decorations(sheet, files, row, above_tiles, above_props, true)
	var fences: Array[Dictionary] = []
	for _band: int in DEPTH_BANDS:
		fences.append({})
	for entry: Array in walls:
		var coord: Vector2i = entry[0]
		var piece: HexWalls.Piece = entry[1]
		var band := band_of(float(piece.flat.y) - flat_center(coord).y)
		if not fences[band].has(piece.slug):
			fences[band][piece.slug] = []
		fences[band][piece.slug].append([Vector2(piece.flat) - _rise(_level_at(entry[2])), piece])
	for band: int in DEPTH_BANDS:
		var decorations: Array[HexDecorations.Decoration] = []
		decorations.assign(sheet[band])
		_add_decoration_mesh(bands[band], decorations)
		for path: String in files[band]:
			_add_file_props(bands[band], path, files[band][path])
		for slug: String in fences[band]:
			_add_wall_mesh(bands[band], slug, fences[band][slug])
	var decks: Array[Dictionary] = []
	for _band: int in DEPTH_BANDS:
		decks.append({})
	for entry: Array in bridges:
		var coord: Vector2i = entry[0]
		var piece: HexBridges.Piece = entry[1]
		var band := band_of(piece.key.y - flat_center(coord).y)
		if not decks[band].has(piece.texture):
			decks[band][piece.texture] = []
		decks[band][piece.texture].append(piece)
	for band: int in DEPTH_BANDS:
		for texture: Texture2D in decks[band]:
			_add_bridge_mesh(bands[band], texture, decks[band][texture])


func _collect_decorations(sheet: Array[Array], files: Array[Dictionary], row: int, tiles: Array, props: Array, spilled: bool) -> void:
	var trails := _trails_near(tiles)
	var no_trails: Array[MapTrail] = []
	var row_center := float(STEP_Y * row) + SURFACE_CENTER.y
	var taken := _prop_spots(props)
	for tile: HexTile in tiles:
		if tile.bare:
			continue
		var flat := flat_center(tile.coord)
		var center := Vector2i(_tile_origin(tile.coord) + SURFACE_CENTER - _rise(tile.height))
		var tile_trails := trails if ground_mask.has_trail(tile.coord) else no_trails
		var tile_taken: Array = taken.get(tile.coord, [])
		for decoration: HexDecorations.Decoration in HexDecorations.decorations_of(tile, _map.map_seed):
			if spills_down(tile.coord, flat.y + decoration.offset.y) != spilled:
				continue
			if _under_prop(decoration, tile_taken):
				continue
			if allows_decoration.is_valid() and not allows_decoration.call(tile.coord, decoration.kind):
				continue
			if _under_bridge(flat + Vector2(decoration.offset)):
				continue
			if not HexGrounds.allows_on(HexGrounds.ground_at(tile, flat + Vector2(decoration.offset), tile_trails), decoration.kind):
				continue
			decoration.base = center + decoration.offset
			sheet[band_of(flat.y + decoration.offset.y - row_center)].append(decoration)
	for prop: MapProp in props:
		var tile := _map.tile_at(prop.coord)
		if tile == null:
			continue
		var flat_y := flat_center(prop.coord).y + prop.offset.y
		if spills_down(prop.coord, flat_y) != spilled:
			continue
		var base := Vector2i(flat_center(prop.coord) - _rise(tile.height)) + prop.offset
		var band := band_of(flat_y - row_center)
		var slug: String = _prop_slugs.get(prop.prop_type_id, "")
		if HexDecorations.KIND_ROWS.has(slug):
			var decoration := HexDecorations.Decoration.new()
			decoration.kind = slug
			decoration.column = clampi(prop.variant - 1, 0, HexDecorations.VARIANTS - 1)
			decoration.offset = prop.offset
			decoration.flipped = prop.mirrored
			decoration.base = base
			sheet[band].append(decoration)
		elif not slug.is_empty():
			var path := PROP_PATH % [slug, prop.variant]
			if not files[band].has(path):
				files[band][path] = []
			files[band][path].append([base, prop.mirrored, prop.no_smoke])


## Os pontos ocupados pelas peças de cada hexágono: `[ponto, raio]` (nature-variety/01).
func _prop_spots(props: Array) -> Dictionary:
	var taken := {}
	for prop: MapProp in props:
		if not taken.has(prop.coord):
			taken[prop.coord] = []
		taken[prop.coord].append([prop.offset, PropArt.radius(_prop_slugs.get(prop.prop_type_id, ""), prop.variant)])
	return taken


func _under_prop(decoration: HexDecorations.Decoration, taken: Array) -> bool:
	var radius: float = HexDecorations.KIND_RADIUS[decoration.kind]
	for entry: Array in taken:
		if Vector2(decoration.offset - (entry[0] as Vector2i)).length() < maxf(radius, entry[1] as float):
			return true
	return false


## Um pé no chão plano a `flat_y`, no hexágono `coord`, é desenhado na linha de baixo
## quando passa do topo dela, ela existe nesse pedaço e os dois vizinhos de baixo não são
## mais altos: senão o paredão deles deixaria de cobri-lo (prop-depth-blocks/01).
func spills_down(coord: Vector2i, flat_y: float) -> bool:
	if flat_y < float(STEP_Y * (coord.y + 1)):
		return false
	if not _rows.has(_chunk_of(coord + Vector2i(0, 1))):
		return false
	var height := _level_at(coord)
	for neighbor: Vector2i in LOWER_NEIGHBORS:
		var tile := _map.tile_at(coord + neighbor)
		if tile != null and tile.height > height:
			return false
	return true


## Os hexágonos de um pedaço, montado ou não.
func _tiles_of(key: Vector2i) -> Array:
	if _unbuilt_rows.has(key):
		return _unbuilt_rows[key]
	var tiles: Array = []
	if not _rows.has(key):
		return tiles
	if chunk_columns > 0:
		for q: int in range(key.x * chunk_columns, (key.x + 1) * chunk_columns):
			var tile := _map.tile_at(Vector2i(q, key.y))
			if tile != null:
				tiles.append(tile)
		return tiles
	if _row_tiles.is_empty():
		for tile: HexTile in _map.tiles.values():
			if not _row_tiles.has(tile.coord.y):
				_row_tiles[tile.coord.y] = []
			_row_tiles[tile.coord.y].append(tile)
	return _row_tiles.get(key.y, tiles)


func _trails_near(tiles: Array) -> Array[MapTrail]:
	var near: Array[MapTrail] = []
	if _map.trails.is_empty() or tiles.is_empty():
		return near
	var area := Rect2(flat_center((tiles[0] as HexTile).coord), Vector2.ZERO)
	for tile: HexTile in tiles:
		area = area.expand(flat_center(tile.coord))
	area = area.grow(STEP_X)
	for trail: MapTrail in _map.trails:
		if GroundMask.trail_bounds(trail).intersects(area):
			near.append(trail)
	return near


## Os traços mudaram (o editor, free-trails/04): redesenha as páginas e refaz os
## hexágonos que os traços de `changed` cortam, para a malha de chão e as decorações.
func set_trails(trails: Array[MapTrail], changed: Array[MapTrail]) -> void:
	if _map == null:
		return
	_map.trails = trails
	ground_mask.set_trails(trails, changed)
	var coords: Dictionary[Vector2i, bool] = {}
	for trail: MapTrail in changed:
		for coord: Vector2i in GroundMask.trail_coords(trail):
			if _map.has(coord):
				coords[coord] = true
	var list: Array[Vector2i] = []
	list.assign(coords.keys())
	update_tiles(list)


## As paredes da ilha (free-fences/01): troca a lista e remonta os pedaços de mapa
## que as paredes de `changed` tocavam ou tocam.
func set_walls(walls: Array[MapWall], changed: Array[MapWall]) -> void:
	if _map == null:
		return
	var coords: Dictionary[Vector2i, bool] = {}
	for wall: MapWall in changed:
		for piece: HexWalls.Piece in HexWalls.pieces(wall):
			var coord := grid_coord(Vector2(piece.flat))
			if _map.has(coord):
				coords[coord] = true
	_map.walls = walls
	# O índice é refeito inteiro, com os pedaços guardados das paredes que não mudaram:
	# as de `changed` podem ser cópias, e um objeto mudado não muda de chave.
	var kept: Dictionary[MapWall, Array] = {}
	for wall: MapWall in walls:
		if _wall_pieces.has(wall) and not changed.has(wall):
			kept[wall] = _wall_pieces[wall]
	_wall_pieces = kept
	_walls_by_chunk.clear()
	_index_walls()
	var list: Array[Vector2i] = []
	list.assign(coords.keys())
	update_tiles(list)


## As pontes da ilha (bridges/02): troca a lista e remonta os pedaços de mapa que as
## pontes de `changed` tocavam ou tocam.
func set_bridges(bridges: Array[MapBridge], changed: Array[MapBridge]) -> void:
	if _map == null:
		return
	var coords: Dictionary[Vector2i, bool] = {}
	for bridge: MapBridge in changed:
		for entry: Array in _bridge_entries(bridge):
			coords[entry[0]] = true
		for end: Vector2 in [bridge.from, bridge.to]:
			if _map.has(grid_coord(end)):
				coords[grid_coord(end)] = true
	_map.bridges = bridges
	_bridges_by_chunk.clear()
	_index_bridges()
	var list: Array[Vector2i] = []
	list.assign(coords.keys())
	update_tiles(list)


func _index_bridges() -> void:
	for bridge: MapBridge in _map.bridges:
		for entry: Array in _bridge_entries(bridge):
			var key := _chunk_of(entry[0])
			if not _bridges_by_chunk.has(key):
				_bridges_by_chunk[key] = []
			_bridges_by_chunk[key].append(entry)


## Se uma decoração natural do bioma no ponto ficaria embaixo do piso de uma ponte:
## ela sai, para a grama não nascer por cima da cabeceira (bridges/06).
func _under_bridge(flat: Vector2) -> bool:
	for bridge: MapBridge in _map.bridges:
		var closest := Geometry2D.get_closest_point_to_segment(flat, bridge.from, bridge.to)
		if flat.distance_to(closest) <= bridge.width / 2.0 + 2.0:
			return true
	return false


## As fatias de uma ponte com o hexágono da linha de cada uma.
func _bridge_entries(bridge: MapBridge) -> Array:
	var entries: Array = []
	var lifts := Vector2(_rise(_level_at(grid_coord(bridge.from))).y, _rise(_level_at(grid_coord(bridge.to))).y)
	for piece: HexBridges.Piece in HexBridges.pieces(bridge, lifts):
		# A linha da fatia é a do pé, como a dos atores: o chão das linhas da frente
		# começa abaixo dela e não a cobre (bridges/05).
		var row := floori(piece.key.y / STEP_Y)
		var coord := grid_coord(Vector2(piece.key.x, row * STEP_Y + SURFACE_CENTER.y))
		if not _map.has(coord):
			for shift: int in [-1, 1, -2, 2]:
				if _map.has(coord + Vector2i(shift, 0)):
					coord += Vector2i(shift, 0)
					break
		if _map.has(coord):
			entries.append([coord, piece])
	return entries


## As fatias de ponte de uma faixa, de trás para a frente.
func _add_bridge_mesh(row: HexRowView, texture: Texture2D, placed: Array) -> void:
	placed.sort_custom(func(a: HexBridges.Piece, b: HexBridges.Piece) -> bool: return a.key.y < b.key.y)
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	for piece: HexBridges.Piece in placed:
		var top_left := piece.top_left - Vector2(0.0, piece.lift)
		var size := Vector2(piece.source.size)
		var source := Vector2(piece.source.position)
		points.append_array(_quad(top_left, top_left + Vector2(size.x, 0.0), Vector2(0.0, size.y)))
		texture_points.append_array(_quad(source, source + Vector2(size.x, 0.0), Vector2(0.0, size.y)))
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([piece.key.x, piece.key.y, HexDecorations.NO_SWAY.x, HexDecorations.NO_SWAY.y]))
	_add_texture_mesh(row, texture, points, texture_points, PackedColorArray(), wind)


## Os pedaços de cerca de um pedaço de mapa, sem os de pé acima do corte de altura.
func _wall_entries(key: Vector2i) -> Array:
	var entries: Array = _walls_by_chunk.get(key, [])
	if height_cut < 0:
		return entries
	return entries.filter(func(entry: Array) -> bool: return _level_at(entry[2]) <= height_cut)


## Um pedaço vai na linha mais à frente que a base dele toca: na linha do pé, o chão
## da linha seguinte cobriria a base de um poste perto da divisa. Um hexágono da frente
## mais alto que o pé fica: ele deve cobrir a base.
func _index_walls() -> void:
	for wall: MapWall in _map.walls:
		_index_wall(wall)


func _index_wall(wall: MapWall) -> void:
	if not _wall_pieces.has(wall):
		_wall_pieces[wall] = HexWalls.pieces(wall)
	for piece: HexWalls.Piece in _wall_pieces[wall]:
		var foot := grid_coord(Vector2(piece.flat))
		if not _map.has(foot):
			continue
		var drawn := foot
		var half := HexWalls.POST_HALF_WIDTH if piece.post else 0.0
		for probe: Vector2 in [Vector2(-half, HexWalls.ART_BELOW), Vector2(half, HexWalls.ART_BELOW)]:
			var under := grid_coord(Vector2(piece.flat) + probe)
			if under.y > drawn.y and _map.has(under) and _level_at(under) <= _level_at(foot):
				drawn = under
		var key := _chunk_of(drawn)
		if not _walls_by_chunk.has(key):
			_walls_by_chunk[key] = []
		_walls_by_chunk[key].append([drawn, piece, foot, wall])


## Os pedaços de cerca de uma faixa, de trás para a frente, com o poste por cima das
## fatias do mesmo ponto: a fatia é a coluna da travessa deitada ou a linha da vista de
## cima, o poste a célula inteira.
func _add_wall_mesh(row: HexRowView, slug: String, placed: Array) -> void:
	var path := HexWalls.ART_PATH % slug
	if _texture(path) == null:
		return
	placed.sort_custom(_wall_order)
	var cell := Vector2(HexWalls.CELL_SIZE)
	var foot := Vector2(HexWalls.CELL_FOOT)
	var top_width := float(HexWalls.top_width(slug))
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	for entry: Array in placed:
		var base: Vector2 = entry[0]
		var piece: HexWalls.Piece = entry[1]
		var top_left := base - foot
		var size := cell
		var source := Vector2.ZERO
		match piece.kind:
			HexWalls.Kind.RAIL:
				top_left = base - Vector2(0.0, foot.y)
				size = Vector2(1.0, cell.y)
				source = Vector2(cell.x + piece.column, 0.0)
			HexWalls.Kind.TOP:
				top_left = base - Vector2(floorf(top_width / 2.0), HexWalls.top_lift(slug))
				size = Vector2(top_width, 1.0)
				source = Vector2(cell.x * 2.0 + foot.x - floorf(top_width / 2.0), piece.column)
		points.append_array(_quad(top_left, top_left + Vector2(size.x, 0.0), Vector2(0.0, size.y)))
		texture_points.append_array(_quad(source, source + Vector2(size.x, 0.0), Vector2(0.0, size.y)))
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([base.x, base.y, HexDecorations.NO_SWAY.x, HexDecorations.NO_SWAY.y]))
	_add_mesh(row, path, points, texture_points, PackedColorArray(), wind)


static func _wall_order(a: Array, b: Array) -> bool:
	var a_y: float = (a[0] as Vector2).y
	var b_y: float = (b[0] as Vector2).y
	if a_y != b_y:
		return a_y < b_y
	return not (a[1] as HexWalls.Piece).post and (b[1] as HexWalls.Piece).post


## Peças com arte própria: o pé no meio da borda de baixo da imagem. A que balança ganha
## uma folga de cada lado para a copa não ser cortada.
func _add_file_props(row: HexRowView, path: String, placed: Array) -> void:
	if TREE_CANOPY.has(path.get_base_dir().get_file()):
		_add_tree_props(row, path, placed)
		return
	var texture := _texture(path)
	if texture == null:
		return
	placed.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector2i).y < (b[0] as Vector2i).y)
	var size := Vector2(texture.get_width(), texture.get_height())
	var animation: Dictionary = PROP_FRAMES.get(path.get_base_dir().get_file(), {})
	if not animation.is_empty():
		_add_frame_props(row, path, size, animation, placed)
		return
	var sway: float = PROP_SWAY.get(path.get_base_dir().get_file(), 0.0)
	var pad := ceilf(sway)
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	for entry: Array in placed:
		var base: Vector2i = entry[0]
		var top_left := Vector2(base) - Vector2(floorf(size.x / 2.0) + pad, size.y)
		points.append_array(_quad(top_left, top_left + Vector2(size.x + 2.0 * pad, 0.0), Vector2(0.0, size.y)))
		var left := size.x + pad if entry[1] else -pad
		var right := -pad if entry[1] else size.x + pad
		texture_points.append_array(_quad(Vector2(left, 0.0), Vector2(right, 0.0), Vector2(0.0, size.y)))
		var push := -sway if entry[1] else sway
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([base.x, base.y, push if sway > 0.0 else HexDecorations.NO_SWAY.x, size.y if sway > 0.0 else HexDecorations.NO_SWAY.y]))
	_add_mesh(row, path, points, texture_points, PackedColorArray(), wind)
	var slug := path.get_base_dir().get_file()
	if PROP_SMOKE.has(slug):
		_add_smoke(row, slug, int(size.x), placed)


## Cada peça animada começa num ponto do ciclo, pelo ponto do pé (o `hash` do shader).
func _add_frame_props(row: HexRowView, path: String, size: Vector2, animation: Dictionary, placed: Array) -> void:
	var variant := int(path.get_file().get_basename())
	var sheet := _texture(FRAMES_PATH % [path.get_base_dir().get_file(), variant])
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	var frames := PackedFloat32Array()
	for entry: Array in placed:
		var base: Vector2i = entry[0]
		var top_left := Vector2(base) - Vector2(floorf(size.x / 2.0), size.y)
		points.append_array(_quad(top_left, top_left + Vector2(size.x, 0.0), Vector2(0.0, size.y)))
		var left := size.x if entry[1] else 0.0
		texture_points.append_array(_quad(Vector2(left, 0.0), Vector2(size.x - left, 0.0), Vector2(0.0, size.y)))
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([base.x, base.y, HexDecorations.NO_SWAY.x, HexDecorations.NO_SWAY.y]))
			frames.append_array(PackedFloat32Array([2.0, float(animation["frames"]), float(animation["fps"]), 0.0]))
	_add_texture_mesh(row, sheet, points, texture_points, PackedColorArray(), wind, frames)


## Os quadros da fumaça trocam no shader, cada casa num ponto do ciclo. A casa marcada
## `no_smoke` fica sem ela (chimney-smoke/01).
func _add_smoke(row: HexRowView, slug: String, width: int, placed: Array) -> void:
	var smoke: Dictionary = PROP_SMOKE[slug]
	var offset: Vector2i = smoke["offset"]
	var frame := float(smoke["size"])
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	var frames := PackedFloat32Array()
	for entry: Array in placed:
		if entry[2]:
			continue
		var base: Vector2i = entry[0]
		var left := float(base.x + offset.x)
		if entry[1]:
			left = float(base.x + width % 2 - offset.x) - frame
		var top_left := Vector2(left, base.y + offset.y)
		points.append_array(_quad(top_left, top_left + Vector2(frame, 0.0), Vector2(0.0, frame)))
		var from := frame if entry[1] else 0.0
		texture_points.append_array(_quad(Vector2(from, 0.0), Vector2(frame - from, 0.0), Vector2(0.0, frame)))
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([base.x, base.y, HexDecorations.NO_SWAY.x, HexDecorations.NO_SWAY.y]))
			frames.append_array(PackedFloat32Array([2.0, float(smoke["frames"]), float(smoke["fps"]), 0.0]))
	_add_texture_mesh(row, _texture(SMOKE_PATH % slug), points, texture_points, PackedColorArray(), wind, frames)


## As árvores: os pixels da copa, da base dela para cima, pegam a cor de um vizinho a
## até 1 px pelo ruído do vento, no shader. A malha tem 1 px de folga em volta.
func _add_tree_props(row: HexRowView, path: String, placed: Array) -> void:
	var texture := _texture(path)
	if texture == null:
		return
	if not _canopy_bases.has(path):
		_canopy_bases[path] = TreeCanopy.base_of(texture.get_image())
	placed.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector2i).y < (b[0] as Vector2i).y)
	var size := Vector2(texture.get_width(), texture.get_height())
	var pad := 1.0
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	var canopy := PackedFloat32Array()
	for entry: Array in placed:
		var base: Vector2i = entry[0]
		var top_left := Vector2(base) - Vector2(floorf(size.x / 2.0) + pad, size.y + pad)
		var full := size + Vector2(2.0 * pad, pad)
		points.append_array(_quad(top_left, top_left + Vector2(full.x, 0.0), Vector2(0.0, full.y)))
		var left := size.x + pad if entry[1] else -pad
		var right := -pad if entry[1] else size.x + pad
		texture_points.append_array(_quad(Vector2(left, -pad), Vector2(right, -pad), Vector2(0.0, full.y)))
		for _vertex: int in 6:
			wind.append_array(PackedFloat32Array([base.x, base.y, -1.0 if entry[1] else 1.0, size.y]))
			canopy.append_array(PackedFloat32Array([1.0, _canopy_bases[path], 0.0, 0.0]))
	_add_texture_mesh(row, texture, points, texture_points, PackedColorArray(), wind, canopy)


func _add_decoration_mesh(row: HexRowView, decorations: Array[HexDecorations.Decoration]) -> void:
	decorations.sort_custom(func(a: HexDecorations.Decoration, b: HexDecorations.Decoration) -> bool: return a.base.y < b.base.y)
	var points := PackedVector2Array()
	var texture_points := PackedVector2Array()
	var wind := PackedFloat32Array()
	points.resize(decorations.size() * 6)
	texture_points.resize(decorations.size() * 6)
	wind.resize(decorations.size() * 6 * 4)
	for index: int in decorations.size():
		_write_decoration(points, texture_points, index * 6, decorations[index])
		_write_wind(wind, index * 6 * 4, decorations[index])
	_add_mesh(row, HexDecorations.TEXTURE_PATH, points, texture_points, PackedColorArray(), wind)


func _write_wind(wind: PackedFloat32Array, first: int, decoration: HexDecorations.Decoration) -> void:
	var sway: Vector2 = HexDecorations.KIND_SWAY.get(decoration.kind, HexDecorations.NO_SWAY)
	var values := PackedFloat32Array([decoration.base.x, decoration.base.y, -sway.x if decoration.flipped else sway.x, sway.y])
	for vertex: int in 6:
		for value: int in values.size():
			wind[first + vertex * values.size() + value] = values[value]


func _write_decoration(points: PackedVector2Array, texture_points: PackedVector2Array, first: int, decoration: HexDecorations.Decoration) -> void:
	var size := HexDecorations.CELL_SIZE
	var top_left := Vector2(decoration.base - HexDecorations.CELL_BASE)
	var right_bottom := top_left + Vector2(size)
	var cell := Vector2i(decoration.column, HexDecorations.KIND_ROWS[decoration.kind]) * size
	var left := float(cell.x + size.x if decoration.flipped else cell.x)
	var right := float(cell.x if decoration.flipped else cell.x + size.x)
	var top := float(cell.y)
	var bottom := float(cell.y + size.y)
	points[first] = top_left
	points[first + 1] = Vector2(right_bottom.x, top_left.y)
	points[first + 2] = right_bottom
	points[first + 3] = top_left
	points[first + 4] = right_bottom
	points[first + 5] = Vector2(top_left.x, right_bottom.y)
	texture_points[first] = Vector2(left, top)
	texture_points[first + 1] = Vector2(right, top)
	texture_points[first + 2] = Vector2(right, bottom)
	texture_points[first + 3] = Vector2(left, top)
	texture_points[first + 4] = Vector2(right, bottom)
	texture_points[first + 5] = Vector2(left, bottom)


## O tom de um hexágono de terra pela altura: cada nível abaixo do TINT_TOP, um pouco mais escuro.
func _tint(tile: HexTile) -> Color:
	if not height_tint or tile.is_water() or tile.is_lava():
		return Color.WHITE
	var value := 1.0 - TINT_STEP * maxi(TINT_TOP - tile.height, 0)
	return Color(value, value, value)


## Os trechos da borda de um hexágono, com a normal para fora e o vizinho do outro lado.
func _outline(tile: HexTile) -> Array[HexRounding.Segment]:
	if rounded_corners:
		return HexRounding.shape_of(tile, _map).segments
	var segments: Array[HexRounding.Segment] = []
	for edge: int in 6:
		var segment := HexRounding.Segment.new()
		segment.from = HEX_CORNERS[edge]
		segment.to = HEX_CORNERS[(edge + 1) % 6]
		var direction := segment.to - segment.from
		segment.normal = Vector2(direction.y, -direction.x).normalized()
		segment.owner = tile.coord + HexGrounds.EDGE_NEIGHBORS[edge]
		segment.edge = edge
		segments.append(segment)
	return segments


## A beirada clara do alto, por dentro da borda, onde o vizinho é mais baixo e não
## há paredão à mostra: a textura do próprio chão, clareada pelo shader. O x do
## CUSTOM0 é a distância até a borda, para o pixel de fora sair mais claro.
func _add_lips(row: HexRowView, tiles: Array) -> void:
	var by_biome: Dictionary[String, Array] = {}
	for tile: HexTile in tiles:
		if tile.is_water() or tile.is_lava():
			continue
		var flat := _tile_origin(tile.coord)
		var raised := flat - _rise(tile.height)
		for segment: HexRounding.Segment in _outline(tile):
			var neighbor := _map.tile_at(segment.owner)
			if segment.normal.y > 0.01 or (neighbor != null and neighbor.height >= tile.height):
				continue
			if not by_biome.has(tile.biome):
				by_biome[tile.biome] = [PackedVector2Array(), PackedVector2Array(), PackedColorArray()]
			var inward := -segment.normal * LIP_WIDTH
			var strip := PackedVector2Array([segment.from, segment.to, segment.to + inward, segment.from, segment.to + inward, segment.from + inward])
			by_biome[tile.biome][0].append_array(Transform2D(0.0, raised) * strip)
			by_biome[tile.biome][1].append_array(Transform2D(0.0, flat) * strip)
			for _vertex: int in 6:
				by_biome[tile.biome][2].append(_tint(tile))
	for biome: String in by_biome:
		var parts: Array = by_biome[biome]
		var custom := PackedFloat32Array()
		for index: int in parts[0].size():
			var distance := LIP_WIDTH if index % 6 in [2, 4, 5] else 0.0
			custom.append_array(PackedFloat32Array([distance, 0.0, 0.0, LIP_CODE]))
		_add_mesh(row, SURFACE_PATH % biome, parts[0], parts[1], parts[2], custom)


## A sombra no chão de baixo, junto ao pé do paredão de um vizinho mais alto. O x do
## CUSTOM0 é a distância até o pé, para o shader esmaecer a sombra em pontilhado.
func _add_foot_shadows(row: HexRowView, tiles: Array) -> void:
	var points := PackedVector2Array()
	var custom := PackedFloat32Array()
	for tile: HexTile in tiles:
		var raised := _tile_origin(tile.coord) - _rise(tile.height)
		for segment: HexRounding.Segment in _outline(tile):
			var neighbor := _map.tile_at(segment.owner)
			if segment.normal.y > -0.01 or neighbor == null or neighbor.is_water() or neighbor.height <= tile.height:
				continue
			var inward := -segment.normal * SHADOW_WIDTH
			var from := raised + segment.from
			var to := raised + segment.to
			points.append_array(PackedVector2Array([from, to, to + inward, from, to + inward, from + inward]))
			for distance: float in [0.0, 0.0, SHADOW_WIDTH, 0.0, SHADOW_WIDTH, SHADOW_WIDTH]:
				custom.append_array(PackedFloat32Array([distance, 0.0, 0.0, SHADOW_CODE]))
	_add_mesh(row, SURFACE_PATH % CONTOUR_TEXTURE, points, points, PackedColorArray(), custom)


func _face_height(neighbor: Vector2i, level: int) -> float:
	if not _map.has(neighbor):
		return LEVEL_HEIGHTS[level] + SIDE_HEIGHT
	return LEVEL_HEIGHTS[level] - LEVEL_HEIGHTS[_level_at(neighbor)]


func _add_mesh(row: HexRowView, path: String, points: PackedVector2Array, texture_points: PackedVector2Array, colors := PackedColorArray(), custom := PackedFloat32Array(), custom1 := PackedFloat32Array()) -> void:
	_add_texture_mesh(row, _texture(path), points, texture_points, colors, custom, custom1)


func _add_texture_mesh(row: HexRowView, texture: Texture2D, points: PackedVector2Array, texture_points: PackedVector2Array, colors := PackedColorArray(), custom := PackedFloat32Array(), custom1 := PackedFloat32Array()) -> void:
	if texture == null or points.is_empty():
		return
	var to_uv := Transform2D(Vector2(1.0 / texture.get_width(), 0.0), Vector2(0.0, 1.0 / texture.get_height()), Vector2.ZERO)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = to_uv * texture_points
	if not colors.is_empty():
		arrays[Mesh.ARRAY_COLOR] = colors
	var flags := 0
	if not custom.is_empty():
		arrays[Mesh.ARRAY_CUSTOM0] = custom
		flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if not custom1.is_empty():
		arrays[Mesh.ARRAY_CUSTOM1] = custom1
		flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	row.meshes.append(mesh)
	row.textures.append(texture)


func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		if ResourceLoader.exists(path):
			_textures[path] = load(path) as Texture2D
		else:
			push_error("HexMapView: falta a textura '%s'" % path)
			_textures[path] = null
	return _textures[path]


static func _quad(from: Vector2, to: Vector2, down: Vector2) -> PackedVector2Array:
	return PackedVector2Array([from, to, to + down, from, to + down, from + down])


func _level_at(coord: Vector2i) -> int:
	var tile: HexTile = _map.tile_at(coord) if _map != null else null
	return tile.height if tile != null else 0


static func _rise(level: int) -> Vector2:
	return Vector2(0.0, LEVEL_HEIGHTS[level])


static func _tile_origin(coord: Vector2i) -> Vector2:
	return Vector2(STEP_X * coord.x + ROW_SHIFT * coord.y, STEP_Y * coord.y)
