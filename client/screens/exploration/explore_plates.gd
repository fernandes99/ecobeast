class_name ExplorePlates
extends PanelContainer
## O cartão do canto de cima de Explorar (.specs/explore-hud/04-top-info.md,
## explore-ui/02): em cima, o ícone e o nome do bioma do hexágono do Domador; embaixo, o
## ícone da parte do dia, a hora do mundo e a parte na cor dela, e o tempo.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const BIOME_ICON := "res://assets/ui/biomes/%s.png"
const PHASE_ICON := "res://assets/ui/day_phases/%s.png"
const WEATHER_ICON := "res://assets/weather/%s.png"
const SEPARATOR := " · "
const BIOME_ICON_SIDE := 40
const SMALL_ICON_SIDE := 26
const NAME_FONT := 30
const LINE_FONT := 20
const NAME_ROW_HEIGHT := 44.0
const CARD_ALPHA := 0.6
const CARD_RADIUS := 20
const MARGIN_X := 16
const MARGIN_Y := 8
const SWAP_SECONDS := 0.12
const SWAP_LIFT := 6.0
## O painel escuro antigo dos cantos de Explorar, ainda usado pela placa da Arena, pela
## sala, pela apresentação do mapa e pelo selo do tempo.
const PANEL_ALPHA := 0.88
const PANEL_RADIUS := 18
const OUTLINE := 6

var _name_row := HBoxContainer.new()
var _biome_icon := PixelArtRect.new()
var _biome_name := Label.new()
var _time_row := HBoxContainer.new()
var _phase_icon := PixelArtRect.new()
var _clock := Label.new()
var _weather_icon := PixelArtRect.new()
var _weather_name := Label.new()
var _phase: DayPhase = null
var _weather_biome := "temperate"
var _weather_id := 0
var _timer := Timer.new()
var _biome := ""
var _swap: Tween = null
static var _names: Dictionary[String, String] = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_theme_stylebox_override(&"panel", card_style())
	clip_contents = true
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	var name_holder := Control.new()
	name_holder.custom_minimum_size = Vector2(0.0, NAME_ROW_HEIGHT)
	name_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_holder)
	_name_row.add_theme_constant_override(&"separation", 10)
	_name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	name_holder.add_child(_name_row)
	_icon_rect(_biome_icon, BIOME_ICON_SIDE)
	_name_row.add_child(_biome_icon)
	_text(_biome_name, BLACK, NAME_FONT, UiPalette.HUD_ICE)
	_biome_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_row.add_child(_biome_name)
	_time_row.add_theme_constant_override(&"separation", 8)
	_time_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_time_row)
	_icon_rect(_phase_icon, SMALL_ICON_SIDE)
	_time_row.add_child(_phase_icon)
	_text(_clock, EXTRA_BOLD, LINE_FONT, UiPalette.HUD_GOLD)
	_time_row.add_child(_clock)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(6.0, 0.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_time_row.add_child(gap)
	_icon_rect(_weather_icon, SMALL_ICON_SIDE)
	_time_row.add_child(_weather_icon)
	_text(_weather_name, EXTRA_BOLD, LINE_FONT, UiPalette.HUD_DIM)
	_weather_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weather_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_weather_name.clip_text = true
	_time_row.add_child(_weather_name)
	_timer.wait_time = 1.0
	_timer.timeout.connect(_show_clock)
	_timer.timeout.connect(_show_weather)
	add_child(_timer)


func _ready() -> void:
	WorldClock.phase_changed.connect(_show_phase)
	_show_phase(WorldClock.phase())
	_show_weather()
	_timer.start()


## O cartão escuro da Home (o do `HubQuestCard`), usado pelo topo e pelo aviso.
static func card_style(alpha := CARD_ALPHA) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, alpha)
	style.set_corner_radius_all(CARD_RADIUS)
	style.anti_aliasing = true
	style.content_margin_left = MARGIN_X
	style.content_margin_right = MARGIN_X
	style.content_margin_top = MARGIN_Y
	style.content_margin_bottom = MARGIN_Y
	return style


## O painel escuro antigo (explore-hud/02), das telas que ainda não mudaram.
static func panel_style(radius: int = PANEL_RADIUS) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.BACKGROUND_DEEP, PANEL_ALPHA)
	style.border_color = UiPalette.BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


## O bioma do hexágono do Domador; vazio esconde o cartão. A troca passa com a linha de
## cima subindo e apagando, e a nova entrando de baixo (explore-ui/02 RF-04).
func set_biome(slug: String) -> void:
	if slug == _biome:
		return
	var first := _biome.is_empty()
	_biome = slug
	visible = not slug.is_empty()
	if first or not is_inside_tree():
		_fill_biome()
		return
	if _swap != null:
		_swap.kill()
	_swap = create_tween().set_trans(Tween.TRANS_SINE)
	_swap.tween_property(_name_row, "position:y", -SWAP_LIFT, SWAP_SECONDS).set_ease(Tween.EASE_IN)
	_swap.parallel().tween_property(_name_row, "modulate:a", 0.0, SWAP_SECONDS)
	_swap.tween_callback(func() -> void:
		_fill_biome()
		_name_row.position.y = SWAP_LIFT)
	_swap.tween_property(_name_row, "position:y", 0.0, SWAP_SECONDS).set_ease(Tween.EASE_OUT)
	_swap.parallel().tween_property(_name_row, "modulate:a", 1.0, SWAP_SECONDS)


func biome() -> String:
	return _biome


func biome_icon() -> Texture2D:
	return _biome_icon.texture


func biome_title() -> String:
	return biome_name(_biome)


## "hora · parte · tempo", a linha de baixo do aviso do bioma (explore-ui/04).
func time_line() -> String:
	var parts: Array[String] = [_clock.text]
	if _weather_name.visible and not _weather_name.text.is_empty():
		parts.append(_weather_name.text)
	return SEPARATOR.join(parts)


## O bioma do hexágono do Domador, que traduz o tempo (weather/02).
func set_weather_biome(slug: String) -> void:
	_weather_biome = slug
	_show_weather()


func _fill_biome() -> void:
	var path := BIOME_ICON % _biome
	_biome_icon.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_biome_icon.visible = _biome_icon.texture != null
	_biome_name.text = biome_name(_biome)


## O tempo mais forte que aparece agora, no lugar do "brilho" do protótipo.
func _show_weather() -> void:
	var weather := GameData.get_weather(WorldWeather.shown_id(_weather_biome))
	var id := weather.id if weather != null else 0
	if id == _weather_id:
		return
	_weather_id = id
	_weather_icon.visible = weather != null
	_weather_name.visible = weather != null
	if weather == null:
		return
	var path := WEATHER_ICON % weather.slug
	_weather_icon.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_weather_name.text = weather.name


static func biome_name(slug: String) -> String:
	if _names.is_empty():
		for row: Dictionary in GameData.get_rows("biomes"):
			_names[str(row.get("slug", ""))] = str(row.get("name", ""))
	return _names.get(slug, slug)


func _show_phase(phase: DayPhase) -> void:
	_phase = phase
	_time_row.visible = phase != null
	if phase == null:
		return
	var path := PHASE_ICON % phase.slug
	_phase_icon.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_clock.add_theme_color_override(&"font_color", UiPalette.HUD_PHASE_COLORS.get(phase.slug, UiPalette.HUD_GOLD))
	_show_clock()


func _show_clock() -> void:
	var minute := int(WorldClock.minute_of_day())
	var time := "%02d:%02d" % [floori(minute / 60.0), minute % 60]
	_clock.text = time + SEPARATOR + _phase.name if _phase != null else time


func _icon_rect(rect: PixelArtRect, side: int) -> void:
	rect.side = side
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _text(label: Label, font: Font, font_size: int, color: Color) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
