class_name NpcVoiceRow
extends VBoxContainer

## A voz do NPC (dialogue-voices/03): a lista das vozes, gravada na hora para o NPC em
## todo lugar, o Ouvir, que toca a primeira fala, e a caixa de fala da prévia. Usada pela
## ferramenta NPC do mapa e pela das salas (arena-rooms/02).

signal message(text: String, error: bool)

const LISTEN_FALLBACK := "Olá! Tudo bem por aqui?"

## Devolve o texto das falas do NPC, de onde ele está posto.
var dialogue_of: Callable = func() -> String: return ""

var _npc_id := 0
var _option: OptionButton
var _preview: TamerGreetingPanel


func _init(show_note := true) -> void:
	add_theme_constant_override(&"separation", 6)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	add_child(row)
	var label := Label.new()
	label.text = "Voz"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	_option = OptionButton.new()
	_option.focus_mode = Control.FOCUS_NONE
	for voice: Dictionary in GameData.get_rows("voices"):
		_option.add_item(str(voice.get("name", "")), int(voice.get("id", 0)))
	_option.item_selected.connect(_on_selected)
	row.add_child(_option)
	var listen := Button.new()
	listen.text = "Ouvir"
	listen.icon = load(MapEditor.ICONS % "play") as Texture2D
	listen.expand_icon = false
	listen.add_theme_constant_override(&"icon_max_width", 16)
	listen.focus_mode = Control.FOCUS_NONE
	listen.tooltip_text = "Toca a primeira fala do NPC com a voz da lista."
	listen.pressed.connect(_listen)
	row.add_child(listen)
	if show_note:
		var note := Label.new()
		note.text = "A voz vale para este NPC em todas as ilhas."
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
		add_child(note)
	_preview = TamerGreetingPanel.new()
	_preview.hide()
	_preview.tapped.connect(_preview.close)
	add_child(_preview)


func set_npc(id: int) -> void:
	if id != _npc_id:
		_preview.close()
	_npc_id = id
	var voice_id := int(GameData.get_npc(id).get("voice_id", 0))
	_option.select(maxi(0, _option.get_item_index(voice_id)))


func close_preview() -> void:
	_preview.close()


func _on_selected(item: int) -> void:
	var id := _npc_id
	if id <= 0:
		return
	var before := int(GameData.get_npc(id).get("voice_id", 0))
	var voice_id := _option.get_item_id(item)
	if voice_id == before:
		return
	_option.disabled = true
	var response := await EditorApi.set_npc_voice(id, voice_id)
	_option.disabled = false
	var npc_name := str(GameData.get_npc(id).get("name", ""))
	if not response.ok:
		if _npc_id == id:
			_option.select(maxi(0, _option.get_item_index(before)))
		message.emit(response.error, true)
		return
	GameData.set_npc_voice(id, voice_id)
	message.emit("Voz de %s: %s." % [npc_name, GameData.get_voice(voice_id).get("name", "")], false)


func _listen() -> void:
	if _npc_id <= 0:
		return
	var npc := MapNpc.new()
	npc.dialogue = str(dialogue_of.call())
	var lines := npc.lines()
	var text := lines[0] if not lines.is_empty() else LISTEN_FALLBACK
	var voice := GameData.get_voice(_option.get_selected_id())
	_preview.say(text, voice, str(GameData.get_npc(_npc_id).get("name", "")), NpcBust.for_npc(_npc_id, text))
