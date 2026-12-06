class_name SubRole
extends RefCounted
## Um subpapel de uma família (creature-roles/02); a espécie aponta para um.

var id: int
var slug: String
var name: String
var role_id: int
var sort_order: int


static func from_row(row: Dictionary) -> SubRole:
	var sub_role := SubRole.new()
	sub_role.id = row["id"]
	sub_role.slug = row["slug"]
	sub_role.name = row["name"]
	sub_role.role_id = row["role_id"]
	sub_role.sort_order = row["sort_order"]
	return sub_role
