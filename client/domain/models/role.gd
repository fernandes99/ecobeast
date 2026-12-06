class_name Role
extends RefCounted
## Uma família de papel na luta (creature-roles/02). Só desenho: nenhuma regra lê.

var id: int
var slug: String
var name: String
var sort_order: int


static func from_row(row: Dictionary) -> Role:
	var role := Role.new()
	role.id = row["id"]
	role.slug = row["slug"]
	role.name = row["name"]
	role.sort_order = row["sort_order"]
	return role
