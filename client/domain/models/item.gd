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


func can_be_used() -> bool:
	return heal_amount > 0 or cures_status


func can_capture() -> bool:
	return capture_bonus > 0.0


func can_feed() -> bool:
	return capture_boost > 0.0


func can_hold() -> bool:
	return xp_boost > 0.0 or end_turn_heal > 0 or bond_boost > 0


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
	return item
