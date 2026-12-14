class_name NpcBustRow
extends HBoxContainer

## O busto do NPC (npc-busts/01): a miniatura do parado e o Escolher, que abre a grade
## (`BustPicker`) e grava na hora, para o NPC em todo lugar. Usada pela ferramenta NPC do
## mapa e pela das salas, como o `NpcVoiceRow`.

signal message(text: String, error: bool)

const THUMB := 48.0

var _npc_id := 0
var _thumb: PixelArtRect
var _none: Label
var _choose: Button


func _init() -> void:
	add_theme_constant_override(&"separation", 6)
	var label := Label.new()
	label.text = "Busto"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(label)
	_thumb = PixelArtRect.new()
	_thumb.side = THUMB
	_thumb.custom_minimum_size = Vector2(THUMB, THUMB)
	add_child(_thumb)
	_none = Label.new()
	_none.text = "Sem busto"
	_none.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	add_child(_none)
	_choose = Button.new()
	_choose.text = "Escolher"
	_choose.focus_mode = Control.FOCUS_NONE
	_choose.tooltip_text = "O busto vale para este NPC em todas as ilhas."
	_choose.pressed.connect(_open_picker)
	add_child(_choose)


func set_npc(id: int) -> void:
	_npc_id = id
	_render()


func _bust() -> String:
	var bust: Variant = GameData.get_npc(_npc_id).get("bust")
	return bust if bust is String else ""


func _render() -> void:
	var texture := NpcBust.texture(_bust(), &"neutral")
	_thumb.texture = texture
	_thumb.visible = texture != null
	_none.visible = texture == null
	_none.text = "Sem busto" if _bust().is_empty() else "%s (sem arte)" % _bust()


func _open_picker() -> void:
	if _npc_id <= 0:
		return
	var picker := BustPicker.new()
	picker.setup(_bust(), "Busto de %s" % GameData.get_npc(_npc_id).get("name", ""))
	picker.picked.connect(_save.bind(_npc_id))
	add_child(picker)
	picker.popup_centered()


func _save(bust: String, id: int) -> void:
	if bust == _bust():
		return
	_choose.disabled = true
	var value: Variant = bust if not bust.is_empty() else null
	var response := await EditorApi.set_npc_bust(id, value)
	_choose.disabled = false
	if not response.ok:
		message.emit(response.error, true)
		return
	GameData.set_npc_bust(id, value)
	if _npc_id == id:
		_render()
	var npc_name := str(GameData.get_npc(id).get("name", ""))
	message.emit("Busto de %s: %s." % [npc_name, bust] if not bust.is_empty() else "Busto de %s: sem busto." % npc_name, false)
