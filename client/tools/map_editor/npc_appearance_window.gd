class_name NpcAppearanceWindow
extends RefCounted

## A tela Aparência no modo NPC, numa janela por cima do editor (liora-intro/02), aberta
## pela ferramenta NPC do mapa e pela das salas (arena-rooms/02).

const SCREEN := "res://screens/appearance/appearance_screen.tscn"
const WINDOW_SIZE := Vector2i(540, 960)


## `on_saved` roda depois de salvar, com o catálogo já baixado de novo.
static func open(parent: Node, npc_id: int, on_saved: Callable) -> void:
	var window := Window.new()
	window.title = "Aparência de %s" % GameData.get_npc(npc_id).get("name", "")
	window.size = WINDOW_SIZE
	window.exclusive = true
	var screen: Control = (load(SCREEN) as PackedScene).instantiate()
	screen.call(&"setup", {"npc_id": npc_id})
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	window.add_child(screen)
	screen.connect(&"closed", func(saved: bool) -> void:
		window.queue_free()
		if saved:
			on_saved.call())
	window.close_requested.connect(window.queue_free)
	parent.add_child(window)
	window.popup_centered()
