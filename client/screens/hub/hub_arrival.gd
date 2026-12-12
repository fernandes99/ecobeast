class_name HubArrival
extends Control
## A chegada no Hub (hub-start/06 e 07): sem nome, a abertura (a ilha de longe entre as
## nuvens, a câmera se aproximando do Domador a cada fala da Lupa) e a criação do Domador por cima
## da ilha; sem inicial, os 3 na ilha, o painel de confirmação ao chegar ao lado de um, o
## som de sucesso e os parabéns da Lupa; sem o Marco do tutorial, o bando chegando e a luta do
## tutorial (tutorial/04). A música de abertura toca do começo ao fim. O Hub esconde a interface
## dele até o `finished`.

signal finished
## A área onde a câmera põe o Domador mudou (`focus_area`).
signal focus_changed

enum Step { OPENING, CREATING, CHOOSING, CONGRATS, HERD, BATTLE }

const ConfirmScene := preload("res://screens/starter_select/confirm_panel.tscn")
const SUCCESS_SOUND := preload("res://assets/sounds/ui/success.wav")
## A expressão da Lupa e a fala.
const OPENING_LINES: Array[Array] = [
	[&"happy", "Oi, oi! Eu sou a Lupa, pesquisadora de Ecobeasts! Que bom te ver no Arquipélago Auralis, um mundo de ilhas que flutua acima do mar."],
	[&"explaining", "Aqui vivem os Ecobeasts, criaturas de quinze Elementos, do Fogo e da Água ao Arcano e ao Inseto."],
	[&"curious", "Uns são calmos, outros teimosos ou brincalhões. Eu passo os dias anotando o jeito de cada um, e ainda não cansei!"],
	[&"explaining", "Quem se une a eles é chamado de Domador: luta junto, explora as ilhas e enfrenta as Arenas atrás das insígnias."],
	[&"happy", "E hoje uma nova história começa aqui, nesta pequena ilha. A sua!"],
	[&"curious", "Mas antes, me conta: como você é?"],
]
## O zoom do começo e o de cada fala, que a câmera alcança enquanto ela é escrita.
const OPENING_ZOOMS: Array[float] = [1.0, 1.5, 2.2, 3.0, 4.0, 5.0, 6.0]
const OPENING_PAUSE := 1.6
const LINE_ZOOM_SECONDS := 2.6
const CREATOR_ZOOM := 6.0
const SKIP_ZOOM_SECONDS := 0.8
const STARTER_ZOOM := 3.0
const STARTER_ZOOM_SECONDS := 1.2
const PANEL_SLIDE_SECONDS := 0.45
const HINT_TEXT := "Escolha o seu primeiro Ecobeast"
const CONGRATS := "Uau, %s! %s combina muito com você. O primeiro Ecobeast a gente nunca esquece!"
const HERD_LINES: Array[Array] = [
	[&"surprised", "Ei, olha lá! Um bando de Budflit!"],
	[&"curious", "Eles estão agitados... acho que querem brigar!"],
	[&"happy", "Toma, leva o Glimshell e o Hopling! Eu te ensino o resto!"],
]
const HERD_PAUSE := 0.5
## Com o bando, a câmera centra a parte de cima da tela, acima da caixa de fala.
const HERD_FOCUS_RATIO := 0.5
const HINT_TOP := 32
const HINT_FONT := 34
const HINT_OUTLINE := 12
const MARGIN := 24
const DIALOGUE_DELAY := 0.9
const MUSIC_FADE := 2.0
const ROUND_BUTTON := 72.0
const ROUND_GAP := 12.0
const FLOATING_ALPHA := 0.8
const FLOATING_RADIUS := 20
const FLOATING_BORDER := 2
const FLOATING_PADDING := 20.0
## As linhas da folha, na ordem do giro, e se cada uma é espelhada (como na tela Aparência).
const TURNS: Array[Array] = [
	[SheetSprite.FRONT_ROW, false],
	[SheetSprite.LOWER_ROW, false],
	[SheetSprite.SIDE_ROW, false],
	[SheetSprite.UPPER_ROW, false],
	[SheetSprite.BACK_ROW, false],
	[SheetSprite.UPPER_ROW, true],
	[SheetSprite.SIDE_ROW, true],
	[SheetSprite.LOWER_ROW, true],
]

var _island: HubIsland = null
var _tamer: TamerSprite = null
var _creator: TamerCreatorPanel = null
var _confirm: StarterConfirmPanel = ConfirmScene.instantiate()
var _greeting := TamerGreetingPanel.new()
var _hint := Label.new()
var _skip := Button.new()
var _turn := TamerEditorIcons.button(TamerEditorIcons.TURN, ROUND_BUTTON)
var _dice := TamerEditorIcons.button(TamerEditorIcons.DICE, ROUND_BUTTON)
var _sound := AudioStreamPlayer.new()
var _tutorial_skip := TutorialSkip.new()
var _step := Step.OPENING
## O treino do F5 (tutorial/04, RF-07): o bando sem a abertura, e a saída sem o Marco.
var _practice := false
var _line := -1
var _turn_index := 0


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	_hint.text = HINT_TEXT
	_hint.theme_type_variation = &"TitleLabel"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override(&"font_size", HINT_FONT)
	_hint.add_theme_constant_override(&"outline_size", HINT_OUTLINE)
	_hint.add_theme_color_override(&"font_outline_color", UiPalette.TEXT_OUTLINE)
	_hint.set_anchors_preset(PRESET_TOP_WIDE)
	_hint.offset_left = MARGIN
	_hint.offset_right = -MARGIN
	_hint.offset_top = insets[1] + HINT_TOP
	_hint.hide()
	add_child(_hint)
	_skip.text = "Pular"
	_paint_floating(_skip)
	_skip.set_anchors_preset(PRESET_TOP_RIGHT)
	_skip.grow_horizontal = GROW_DIRECTION_BEGIN
	_skip.offset_right = -MARGIN
	_skip.offset_top = insets[1] + MARGIN
	_skip.pressed.connect(_end_opening)
	_skip.hide()
	add_child(_skip)
	for index: int in 2:
		var button: Button = [_dice, _turn][index]
		button.tooltip_text = ["Sortear", "Girar"][index]
		button.anchor_left = 1.0
		button.anchor_right = 1.0
		button.anchor_top = TamerCreatorPanel.TOP_RATIO
		button.anchor_bottom = TamerCreatorPanel.TOP_RATIO
		var right := MARGIN + index * (ROUND_BUTTON + ROUND_GAP)
		button.offset_left = -(right + ROUND_BUTTON)
		button.offset_right = -right
		button.offset_top = -(MARGIN + ROUND_BUTTON)
		button.offset_bottom = -MARGIN
		button.hide()
		add_child(button)
	_turn.pressed.connect(_turn_tamer)
	_dice.pressed.connect(func() -> void:
		if _creator != null:
			_creator.randomize_look())
	_greeting.anchor_left = 0.0
	_greeting.anchor_right = 1.0
	_greeting.anchor_top = 1.0
	_greeting.anchor_bottom = 1.0
	_greeting.offset_left = MARGIN
	_greeting.offset_right = -MARGIN
	_greeting.offset_bottom = -(MARGIN + insets[3])
	_greeting.offset_top = _greeting.offset_bottom
	_greeting.grow_vertical = GROW_DIRECTION_BEGIN
	_greeting.hide()
	_greeting.tapped.connect(_on_greeting_tapped)
	add_child(_greeting)
	add_child(_confirm)
	_confirm.choose_pressed.connect(_choose)
	_sound.stream = SUCCESS_SOUND
	_sound.bus = AudioSettings.SFX_BUS
	add_child(_sound)
	_tutorial_skip.hide()
	_tutorial_skip.confirmed.connect(_skip_tutorial)
	add_child(_tutorial_skip)


## Os botões por cima da ilha ganham um fundo escuro, para não sumir na grama.
static func _paint_floating(button: Button) -> void:
	button.focus_mode = FOCUS_NONE
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = UiPalette.BACKGROUND_DEEP if state != &"pressed" else UiPalette.SURFACE_RAISED
		style.bg_color.a = FLOATING_ALPHA
		style.border_color = UiPalette.ACCENT
		style.set_border_width_all(FLOATING_BORDER)
		style.set_corner_radius_all(FLOATING_RADIUS)
		style.content_margin_left = FLOATING_PADDING
		style.content_margin_right = FLOATING_PADDING
		button.add_theme_stylebox_override(state, style)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color"]:
		button.add_theme_color_override(state, UiPalette.TEXT)


## Começa pelo que falta ao Domador: o nome (com a abertura), o inicial e o tutorial; `practice`
## começa direto no bando.
func begin(island: HubIsland, tamer: TamerSprite, practice := false) -> void:
	_island = island
	_tamer = tamer
	_practice = practice
	_island.starter_reached.connect(_on_starter_reached)
	_island.set_clear_sky(true)
	_island.walk_locked = true
	Music.play_opening()
	if practice:
		_start_herd()
	elif Session.player.has_name():
		_show_starters()
	else:
		_start_opening()


## Na criação, a parte de cima da tela, livre do painel; com o bando, a parte acima da caixa de
## fala; fora delas, nenhuma (o palco).
func focus_area() -> Rect2:
	var ratio := 0.0
	if _step == Step.CREATING:
		ratio = TamerCreatorPanel.TOP_RATIO
	elif _step in [Step.HERD, Step.BATTLE]:
		ratio = HERD_FOCUS_RATIO
	if ratio <= 0.0:
		return Rect2()
	var rect := get_global_rect()
	return Rect2(rect.position, Vector2(rect.size.x, rect.size.y * ratio))


## O painel de confirmação fecha no Voltar; sem ele, o Voltar não sai da chegada.
func handle_back() -> bool:
	if _tutorial_skip.handle_back():
		return true
	if _confirm.visible:
		_confirm.close()
	elif _creator != null:
		_creator.handle_back()
	return true


# --- A abertura ---


func _start_opening() -> void:
	_step = Step.OPENING
	_island.set_zoom(OPENING_ZOOMS[0])
	_skip.show()
	await get_tree().create_timer(OPENING_PAUSE).timeout
	if _step == Step.OPENING and _line < 0:
		_next_line()


func _next_line() -> void:
	_line += 1
	if _line >= OPENING_LINES.size():
		_end_opening()
		return
	Lupa.say(_greeting, OPENING_LINES[_line][1], OPENING_LINES[_line][0])
	_island.zoom_to(OPENING_ZOOMS[_line + 1], LINE_ZOOM_SECONDS)


func _end_opening() -> void:
	if _step != Step.OPENING:
		return
	_skip.hide()
	_greeting.close()
	if not is_equal_approx(_island.zoom(), CREATOR_ZOOM):
		_island.zoom_to(CREATOR_ZOOM, SKIP_ZOOM_SECONDS)
	_open_creator()


# --- A criação ---


func _open_creator() -> void:
	_step = Step.CREATING
	_creator = TamerCreatorPanel.new()
	_creator.set_title("Crie o seu Domador")
	var bottom := float(SafeArea.screen_insets(get_viewport())[3])
	var slide := size.y * (1.0 - TamerCreatorPanel.TOP_RATIO)
	_creator.offset_top = slide
	_creator.offset_bottom = slide - bottom
	_creator.appearance_changed.connect(_tamer.set_appearance)
	_creator.done.connect(_on_creator_done)
	add_child(_creator)
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_creator, "offset_top", 0.0, PANEL_SLIDE_SECONDS)
	tween.tween_property(_creator, "offset_bottom", -bottom, PANEL_SLIDE_SECONDS)
	tween.chain().tween_callback(func() -> void:
		_turn.show()
		_dice.show())
	focus_changed.emit()


func _turn_tamer() -> void:
	_turn_index = (_turn_index + 1) % TURNS.size()
	_tamer.face_row(TURNS[_turn_index][0], TURNS[_turn_index][1])


func _on_creator_done() -> void:
	_creator.queue_free()
	_creator = null
	_turn.hide()
	_dice.hide()
	_island.zoom_to(STARTER_ZOOM, STARTER_ZOOM_SECONDS)
	_show_starters()


# --- A escolha ---


func _show_starters() -> void:
	if Session.player.has_starter():
		_after_starter()
		return
	_step = Step.CHOOSING
	_island.walk_locked = false
	focus_changed.emit()
	_island.show_starters(GameData.get_starters())
	_hint.show()


func _on_starter_reached(species_id: int) -> void:
	if _step == Step.CHOOSING:
		_confirm.open(GameData.get_species(species_id))


func _choose(species_id: int) -> void:
	_confirm.set_busy(true)
	_island.prepare_follower(species_id)
	var result: Result = await Session.choose_starter(species_id)
	_confirm.set_busy(false)
	if not result.ok:
		_confirm.show_error(result.error)
		return
	_step = Step.CONGRATS
	_confirm.close()
	_hint.hide()
	_island.release_starters(species_id)
	_sound.play()
	await get_tree().create_timer(DIALOGUE_DELAY).timeout
	Lupa.say(_greeting, CONGRATS % [Session.player.name, GameData.get_species(species_id).name], &"surprised")


func _on_greeting_tapped() -> void:
	if _step == Step.OPENING:
		_next_line()
	elif _step == Step.CONGRATS:
		_greeting.close()
		_after_starter()
	elif _step == Step.HERD and _line >= 0:
		_next_herd_line()


func _after_starter() -> void:
	if TutorialFlow.pending():
		_start_herd()
	else:
		_finish()


# --- O bando do tutorial ---


func _start_herd() -> void:
	_step = Step.HERD
	_line = -1
	_hint.hide()
	_island.walk_locked = true
	_tutorial_skip.show()
	focus_changed.emit()
	_island.bring_herd(GameData.get_species(TutorialFlow.HERD_SPECIES_ID), TutorialFlow.HERD_SIZE)
	await _island.herd_arrived
	await get_tree().create_timer(HERD_PAUSE).timeout
	if _step == Step.HERD and _line < 0:
		_next_herd_line()


func _next_herd_line() -> void:
	_line += 1
	if _line < HERD_LINES.size():
		Lupa.say(_greeting, HERD_LINES[_line][1], HERD_LINES[_line][0])
		return
	_step = Step.BATTLE
	_greeting.close()
	if not await TutorialFlow.open_battle(_island.herd_point(), _practice):
		_step = Step.HERD
		_line = HERD_LINES.size() - 2
		_next_herd_line()


func _skip_tutorial() -> void:
	_step = Step.BATTLE
	_greeting.close()
	if _practice:
		TutorialFlow.leave_practice()
	else:
		TutorialFlow.finish()


func _finish() -> void:
	_island.walk_locked = false
	_island.set_clear_sky(false)
	Music.fade_out(MUSIC_FADE)
	finished.emit()
