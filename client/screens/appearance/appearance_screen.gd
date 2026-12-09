extends Control
## A tela Aparência no padrão azul (.specs/tamer-appearance/06-blue-editor.md): o título, o
## palco com o Domador que gira e o dado, o `TamerEditor` embaixo e o rodapé do Voltar e do
## Salvar, que só acende quando algo muda. No modo NPC (liora-intro/02), aberta pelo F2 numa
## janela, veste um NPC pessoa e avisa pelo `closed`.

## Só no modo NPC: a janela fecha, com `saved` verdadeiro depois de salvar.
signal closed(saved: bool)

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
## A altura do palco, pela da tela: a janela do F2 é menor.
const STAGE_RATIO := 0.3
const STAGE_MAX := 384.0
const GAP := 22.0
const FOOTER_GAP := 12.0
const MESSAGE_FONT := 22
const MESSAGE_HEIGHT := 34.0
const TITLE_TEXT := "Aparência"
const NPC_TITLE_TEXT := "Aparência de %s"
const SAVE_TEXT := "Salvar"
const SAVING_TEXT := "Salvando..."

var _npc_id: int = 0
var _saving: bool = false
var _saved_look: Dictionary = {}

var _title := Label.new()
var _stage := TamerStage.new()
var _editor := TamerEditor.new()
var _message := Label.new()
var _footer := HudFooter.new()
var _save_button: Button = null


func setup(params: Dictionary) -> void:
	_npc_id = int(params.get("npc_id", 0))


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_title)
	_stage.randomize_pressed.connect(_editor.randomize_look)
	add_child(_stage)
	_editor.changed.connect(_on_changed)
	add_child(_editor)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_DOWN, true)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	add_child(_message)
	_footer.back.pressed.connect(_leave)
	_save_button = _footer.add_button(SAVE_TEXT)
	_save_button.pressed.connect(_save)
	add_child(_footer)

	var appearance := TamerAppearance.standard()
	_title.text = TITLE_TEXT
	if _npc_id > 0:
		var look := TamerAppearance.for_npc(_npc_id)
		if look != null:
			appearance = look
		_title.text = NPC_TITLE_TEXT % GameData.get_npc(_npc_id).get("name", "")
	elif Session.player != null:
		appearance = Session.player.appearance
	_editor.allow_child_bodies = _npc_id > 0
	_editor.open(appearance)
	_saved_look = _editor.draft.to_dict()
	_update_save()
	resized.connect(_layout)
	_layout()


func handle_back() -> bool:
	return _saving


func _leave() -> void:
	if _saving:
		return
	if _npc_id > 0:
		closed.emit(false)
	else:
		Router.back()


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(SIDE, top, size.x - SIDE * 2.0, BAR))
	var y := top + BAR + 8.0
	var stage := minf(roundf(size.y * STAGE_RATIO), STAGE_MAX)
	_place(_stage, Rect2(SIDE, y, size.x - SIDE * 2.0, stage))
	y += stage + GAP
	var bottom := size.y - insets[3] - HudFooter.BAR_HEIGHT - FOOTER_GAP
	if _message.visible:
		bottom -= MESSAGE_HEIGHT
		_place(_message, Rect2(SIDE, bottom, size.x - SIDE * 2.0, MESSAGE_HEIGHT))
	_place(_editor, Rect2(SIDE, y, size.x - SIDE * 2.0, bottom - y))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


func _on_changed(appearance: TamerAppearance) -> void:
	_stage.set_appearance(appearance)
	_update_save()


func _update_save() -> void:
	if _save_button != null:
		_save_button.disabled = _saving or _editor.draft.to_dict() == _saved_look


func _show_message(text: String) -> void:
	_message.text = text
	_message.visible = not text.is_empty()
	_layout()


func _save() -> void:
	if _saving:
		return
	_saving = true
	_show_message("")
	_save_button.text = SAVING_TEXT
	_footer.back.disabled = true
	_update_save()
	var result := await _store()
	_saving = false
	_footer.back.disabled = false
	_save_button.text = SAVE_TEXT
	if not result.ok:
		_update_save()
		_show_message(result.error)
		return
	_saved_look = _editor.draft.to_dict()
	_update_save()
	if _npc_id > 0:
		closed.emit(true)
	else:
		Router.back()


## O Domador pelo Session; o NPC pela rota do editor, e o catálogo vem de novo.
func _store() -> Result:
	if _npc_id > 0:
		var response: ApiResponse = await EditorApi.set_npc_appearance(_npc_id, _editor.draft.to_dict())
		if not response.ok:
			return Result.failure(response.error)
		await GameData.load_catalog()
		return Result.success(null)
	return await Session.update_appearance(_editor.draft)
