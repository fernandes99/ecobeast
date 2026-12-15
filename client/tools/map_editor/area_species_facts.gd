class_name AreaSpeciesFacts
extends RefCounted
## O que a ferramenta Área e a janela do catálogo mostram de cada Ecobeast (editor-ui/04).

const FACE_PATH := "res://assets/creatures/%s/face.png"
const FRONT_PATH := "res://assets/creatures/%s/front.png"


static func phase_ids(species_id: int) -> Array[int]:
	var found: Array[int] = []
	for row: Dictionary in GameData.get_rows("species_day_phases"):
		if int(row.get("species_id", 0)) == species_id:
			found.append(int(row.get("day_phase_id", 0)))
	return found


static func phases_by_species() -> Dictionary[int, Array]:
	var found: Dictionary[int, Array] = {}
	for row: Dictionary in GameData.get_rows("species_day_phases"):
		var id := int(row.get("species_id", 0))
		if not found.has(id):
			found[id] = []
		found[id].append(int(row.get("day_phase_id", 0)))
	return found


static func herd(species_id: int) -> Vector2i:
	var row := GameData.get_row("species", species_id)
	return Vector2i(int(row.get("herd_min", 1)), int(row.get("herd_max", 1)))


static func herd_text(species_id: int) -> String:
	var range_of := herd(species_id)
	return str(range_of.x) if range_of.x == range_of.y else "%d–%d" % [range_of.x, range_of.y]


static func rarity(species: CreatureSpecies) -> Dictionary:
	return GameData.get_row("rarities", species.rarity_id)


static func rarity_color(species: CreatureSpecies) -> Color:
	return UiPalette.RARITY_COLORS.get(str(rarity(species).get("slug", "")), UiPalette.TEXT_SECONDARY)


static func element_color(species_id: int) -> Color:
	var species := GameData.get_species(species_id)
	if species == null or species.element_ids.is_empty():
		return UiPalette.TEXT_SECONDARY
	var element := GameData.get_element(species.element_ids[0])
	return element.color if element != null else UiPalette.TEXT_SECONDARY


static func stage(species: CreatureSpecies) -> int:
	var count := 1
	var current := species
	for _step: int in 8:
		if current == null or current.evolves_from_species_id <= 0:
			break
		current = GameData.get_species(current.evolves_from_species_id)
		count += 1
	return count


static func face(species_id: int) -> Texture2D:
	var species := GameData.get_species(species_id)
	if species == null:
		return null
	for path: String in [FACE_PATH % species.slug, FRONT_PATH % species.slug]:
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


static func front(species_id: int) -> Texture2D:
	var species := GameData.get_species(species_id)
	if species == null or not ResourceLoader.exists(FRONT_PATH % species.slug):
		return null
	return load(FRONT_PATH % species.slug) as Texture2D


static func number(species_id: int) -> String:
	return "#%03d" % species_id


## A chance de cada entrada da área num sorteio: o peso sobre a soma dos pesos.
static func chances(entries: Array) -> Array[float]:
	var total := 0.0
	for entry: Variant in entries:
		total += maxf(float(entry.get("weight", 0)), 0.0)
	var found: Array[float] = []
	for entry: Variant in entries:
		found.append(maxf(float(entry.get("weight", 0)), 0.0) / total * 100.0 if total > 0.0 else 0.0)
	return found


static func percent(value: float) -> String:
	var text := "%d" % roundi(value) if value >= 10.0 or value == 0.0 else ("%.1f" % value if value >= 1.0 else "%.2f" % value)
	return text.replace(".", ",") + "%"
