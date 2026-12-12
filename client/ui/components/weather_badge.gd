class_name WeatherBadge
extends PanelContainer
## O selo do tempo da luta (.specs/weather/04-battle-weather.md): o ícone, o nome e o bônus
## na cor do Elemento ("Chuva · Água +5%"). Some sem tempo ou sem bônus.

const ICON_SIDE := 32
const FONT_SIZE := 20
## Abaixo desta luminância, a cor do Elemento clareia para ler no painel escuro (a Sombra).
const MIN_LUMINANCE := 0.4

var _icon := PixelArtRect.new()
var _name := Label.new()
var _bonus := Label.new()


func _init() -> void:
	add_theme_stylebox_override(&"panel", ExplorePlates.panel_style())
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_icon.side = ICON_SIDE
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_icon)
	for label: Label in [_name, _bonus] as Array[Label]:
		label.theme_type_variation = &"BoldLabel"
		label.add_theme_font_size_override(&"font_size", FONT_SIZE)
		label.add_theme_constant_override(&"outline_size", ExplorePlates.OUTLINE)
		label.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)


func set_weather(weather_id: int, element_id: int, bonus_percent: int) -> void:
	var weather := GameData.get_weather(weather_id)
	# Sem tempo, o elemento vem 0, e procurá-lo no catálogo acusa erro.
	var element := GameData.get_element(element_id) if weather != null and bonus_percent > 0 else null
	visible = element != null
	if not visible:
		return
	var path := ExplorePlates.WEATHER_ICON % weather.slug
	_icon.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_name.text = "%s ·" % weather.name
	_bonus.text = "%s +%d%%" % [element.name, bonus_percent]
	var color := element.color
	if color.get_luminance() < MIN_LUMINANCE:
		color = color.lightened(0.45)
	_bonus.add_theme_color_override(&"font_color", color)
