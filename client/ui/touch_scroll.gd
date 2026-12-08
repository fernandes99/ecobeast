class_name TouchScroll
extends RefCounted
## Arrastar o dedo por cima dos cartões e botões de uma lista rola a lista. Um Control
## STOP guarda o toque só para ele e o ScrollContainer não vê o arrasto; em PASS o toque
## sobe até a lista. Os botões soltam o toque sozinhos quando a lista começa a rolar
## (NOTIFICATION_SCROLL_BEGIN); os painéis de toque próprios precisam fazer o mesmo.


static func watch(tree: SceneTree) -> void:
	tree.node_added.connect(_on_node_added)
	for node: Node in tree.root.find_children("*", "Control", true, false):
		_on_node_added(node)


static func _on_node_added(node: Node) -> void:
	var control := node as Control
	if control == null or control.mouse_filter != Control.MOUSE_FILTER_STOP or _keeps_drag(control):
		return
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			control.mouse_filter = Control.MOUSE_FILTER_PASS
			return
		parent = parent.get_parent()


## Os que usam o arrasto para eles mesmos: outra lista, barras, campos de texto.
static func _keeps_drag(control: Control) -> bool:
	return control is ScrollContainer or control is Range or control is LineEdit or control is TextEdit or control is ItemList or control is Tree
