class_name Item
extends RefCounted

var id: int
var slug: String
var name: String
var description: String
var item_category_id: int
## 0: sem preço, fora da Loja (auralis/11).
var price: int = 0
## 0: não se compra com Pérolas (premium-currency/01).
var pearl_price: int = 0
var sort_order: int
var capture_bonus: float = 0.0
## O multiplicador da Fruta lançada no selvagem; 0 no que não é fruta (berries/01).
var capture_boost: float = 0.0
## O multiplicador do XP de quem segura o item; 0 no que não é equipável (held-items/01).
var xp_boost: float = 0.0
## O divisor do HP máximo curado no fim da vez de quem segura; 0 sem o efeito (held-items/01).
var end_turn_heal: int = 0
## Os pontos somados a cada ganho de Vínculo de quem segura; 0 sem o efeito (bond/01).
var bond_boost: int = 0
var heal_amount: int = 0
var cures_status: bool = false
## 0: a Loja vende sempre; senão, só com tantas insígnias (arenas-league/03).
var required_badges: int = 0
## Os consumíveis da new-items/01; 0 ou falso sem o efeito.
var heal_percent: int = 0
var revive_percent: int = 0
var restores_pp: bool = false
var battle_stat_id: int = 0
var battle_stat_percent: int = 0
var battle_stat_max: int = 0
var sure_flee: bool = false
var calm_turns: int = 0
## Os equipáveis da new-items/03.
var status_chance_factor: float = 0.0
var endure_once: bool = false
var moves_first: bool = false
var immovable: bool = false
## A porcentagem de cada atributo (pelo id) em quem segura, de `item_stat_modifiers`.
var stat_modifiers: Dictionary[int, int] = {}
## Os itens de cuidado da new-items/04; 0 ou falso sem o efeito.
var xp_amount: int = 0
var training_points: int = 0
var rerolls_temperament: bool = false
var relearns_skill: bool = false
## O Pergaminho (new-items/05); 0 sem Técnica.
var teaches_skill_id: int = 0
## A Pedra: alguma evolução usa este item; o catálogo marca ao montar.
var evolves: bool = false
## O item do Domador (new-items/06): age no jogador por `effect_minutes`; 0 sem efeito.
var tamer_effect_id: int = 0
var effect_minutes: int = 0
var effect_value: float = 0.0


func can_be_used() -> bool:
	return heal_amount > 0 or cures_status or heal_percent > 0 or restores_pp or revive_percent > 0


func can_revive() -> bool:
	return revive_percent > 0


func is_tamer_item() -> bool:
	return tamer_effect_id > 0


## Os que mudam o Ecobeast fora da luta (new-items/04 e 05).
func can_care() -> bool:
	return xp_amount > 0 or training_points > 0 or rerolls_temperament or relearns_skill \
		or teaches_skill_id > 0 or evolves


## Os Pós, a Fumaça e o Apito: só valem dentro da luta.
func battle_only() -> bool:
	return battle_stat_id > 0 or sure_flee or calm_turns > 0


func can_capture() -> bool:
	return capture_bonus > 0.0


func can_feed() -> bool:
	return capture_boost > 0.0


func can_hold() -> bool:
	return xp_boost > 0.0 or end_turn_heal > 0 or bond_boost > 0 or status_chance_factor > 0.0 \
		or endure_once or moves_first or immovable or not stat_modifiers.is_empty()


func for_sale() -> bool:
	return price > 0


func for_pearls() -> bool:
	return pearl_price > 0


static func from_row(row: Dictionary) -> Item:
	var item := Item.new()
	item.id = row["id"]
	item.slug = row["slug"]
	item.name = row["name"]
	item.description = row["description"]
	item.item_category_id = row["item_category_id"]
	if row["price"] != null:
		item.price = row["price"]
	if row.get("pearl_price") != null:
		item.pearl_price = row["pearl_price"]
	if row.get("required_badges") != null:
		item.required_badges = row["required_badges"]
	item.sort_order = row["sort_order"]
	if row["capture_bonus"] != null:
		item.capture_bonus = row["capture_bonus"]
	if row.get("capture_boost") != null:
		item.capture_boost = row["capture_boost"]
	if row.get("xp_boost") != null:
		item.xp_boost = row["xp_boost"]
	if row.get("end_turn_heal") != null:
		item.end_turn_heal = row["end_turn_heal"]
	if row.get("bond_boost") != null:
		item.bond_boost = row["bond_boost"]
	if row["heal_amount"] != null:
		item.heal_amount = row["heal_amount"]
	item.cures_status = row["cures_status"]
	item.heal_percent = _int_or_zero(row, "heal_percent")
	item.revive_percent = _int_or_zero(row, "revive_percent")
	item.restores_pp = row.get("restores_pp", false) == true
	item.battle_stat_id = _int_or_zero(row, "battle_stat_id")
	item.battle_stat_percent = _int_or_zero(row, "battle_stat_percent")
	item.battle_stat_max = _int_or_zero(row, "battle_stat_max")
	item.sure_flee = row.get("sure_flee", false) == true
	item.calm_turns = _int_or_zero(row, "calm_turns")
	if row.get("status_chance_factor") != null:
		item.status_chance_factor = row["status_chance_factor"]
	item.endure_once = row.get("endure_once", false) == true
	item.moves_first = row.get("moves_first", false) == true
	item.immovable = row.get("immovable", false) == true
	item.xp_amount = _int_or_zero(row, "xp_amount")
	item.training_points = _int_or_zero(row, "training_points")
	item.rerolls_temperament = row.get("rerolls_temperament", false) == true
	item.relearns_skill = row.get("relearns_skill", false) == true
	item.teaches_skill_id = _int_or_zero(row, "teaches_skill_id")
	item.tamer_effect_id = _int_or_zero(row, "tamer_effect_id")
	item.effect_minutes = _int_or_zero(row, "effect_minutes")
	item.effect_value = float(row["effect_value"]) if row.get("effect_value") != null else 0.0
	return item


static func _int_or_zero(row: Dictionary, key: String) -> int:
	var value: Variant = row.get(key)
	return int(value) if value != null else 0
