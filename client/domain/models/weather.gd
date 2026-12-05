class_name Weather
extends RefCounted
## Um tempo do mundo (.specs/weather/architecture.md).

const CLEAR := 1

var id: int
var slug: String
var name: String
## 0 quando o tempo não dá bônus.
var element_id: int
var bonus_percent: int
## Em que tempo este vira à noite; 0 quando não muda.
var night_weather_id: int


static func from_row(row: Dictionary) -> Weather:
	var weather := Weather.new()
	weather.id = row["id"]
	weather.slug = row["slug"]
	weather.name = row["name"]
	weather.element_id = row["element_id"] if row["element_id"] != null else 0
	weather.bonus_percent = row["bonus_percent"]
	weather.night_weather_id = row["night_weather_id"] if row["night_weather_id"] != null else 0
	return weather
