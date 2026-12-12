class_name TamerGreetingPanel
extends PanelContainer

signal tapped
## Um bipe da voz tocou, na letra `letter` da fala (dialogue-voices/02).
signal blipped(letter: int)

const CHARS_PER_SECOND := 60.0
const VOICE_PATH := "res://assets/sounds/voices/%s.wav"
const VOICE_BUS := &"Voices"
const FONT_SIZE := 34
const NAME_FONT_SIZE := 28
const OUTLINE_SIZE := 6
const LINE_SPACING := 4
const MIN_HEIGHT := 230.0
const MORE_ICON_SIZE := 30.0
## Quanto da plaquinha do nome sobe acima da borda da caixa.
const TAG_RISE := 0.6
const TAG_LEFT := -2.0
## O canto da seta, medido do canto de baixo à direita do texto.
const MORE_OFFSET := Vector2(-22.0, -18.0)
const PORTRAIT_ZOOM := 2.0
const PORTRAIT_LEFT := 12.0
## Quanto da base do busto fica escondido atrás da borda de cima da caixa.
const PORTRAIT_SINK := 40.0
const PORTRAIT_RISE := 28.0
const PORTRAIT_RISE_SECONDS := 0.15
const TAG_GAP := -16.0

const TEXT_FONT := preload("res://ui/theme/fonts/figtree_bold.tres")
const NAME_FONT := preload("res://ui/theme/fonts/figtree_extra_bold.tres")

var _label := Label.new()
var _name_tag := PanelContainer.new()
var _name_label := Label.new()
var _more_icon := TextureRect.new()
var _portrait_clip := Control.new()
var _portrait := PixelArtRect.new()
var _portrait_tween: Tween = null
var _rise := 0.0
var _typing: Tween = null
var _player := AudioStreamPlayer.new()
var _voice: Dictionary = {}
## A letra de cada caractere da fala, ou -1 no espaço e na pontuação.
var _letters: PackedInt32Array = []
var _shown := 0

static var _streams: Dictionary[String, AudioStream] = {}


func _init() -> void:
	theme = BattleTheme.get_theme()
	theme_type_variation = BattleTheme.DIALOG
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size.y = MIN_HEIGHT + BattleTheme.DIALOG_TAG_ROOM
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_label.size_flags_vertical = Control.SIZE_FILL
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_text(_label, TEXT_FONT, FONT_SIZE)
	_label.add_theme_constant_override(&"line_spacing", LINE_SPACING)
	add_child(_label)
	var overlay := Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	_portrait_clip.clip_contents = true
	_portrait_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_clip.visible = false
	overlay.add_child(_portrait_clip)
	_portrait.resized.connect(_place_portrait)
	_portrait_clip.add_child(_portrait)
	_name_tag.theme_type_variation = BattleTheme.NAME_TAG
	_name_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_tag.visible = false
	_name_tag.resized.connect(_place_name_tag)
	_style_text(_name_label, NAME_FONT, NAME_FONT_SIZE)
	_name_tag.add_child(_name_label)
	overlay.add_child(_name_tag)
	_more_icon.texture = BattleTheme.icon("more")
	_more_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_more_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_more_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_more_icon.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_more_icon.offset_left = MORE_OFFSET.x
	_more_icon.offset_top = MORE_OFFSET.y
	_more_icon.offset_right = MORE_OFFSET.x + MORE_ICON_SIZE
	_more_icon.offset_bottom = MORE_OFFSET.y + MORE_ICON_SIZE
	_more_icon.visible = false
	overlay.add_child(_more_icon)
	gui_input.connect(_on_input)
	_player.bus = VOICE_BUS
	_player.max_polyphony = 2
	add_child(_player)
	visibility_changed.connect(func() -> void:
		if not visible:
			_set_portrait(null))


## A fala aparece no ritmo da voz (`GameData.get_voice`), com os bipes dela; sem voz,
## a 60 letras por segundo e calada. Com `speaker`, o nome vai na plaquinha em cima, e com
## `portrait`, o busto sobe por trás da borda de cima, à esquerda.
func say(text: String, voice: Dictionary = {}, speaker := "", portrait: Texture2D = null) -> void:
	if _typing != null:
		_typing.kill()
	_player.stop()
	_more_icon.visible = false
	_set_portrait(portrait)
	_set_speaker(speaker)
	_label.text = text
	_label.visible_characters = 0
	show()
	_voice = voice
	_player.stream = _stream(str(voice.get("slug", ""))) if not voice.is_empty() else null
	_letters = _letter_indexes(text)
	_shown = 0
	var count := _label.get_total_character_count()
	var speed := float(voice.get("chars_per_second", CHARS_PER_SECOND))
	_typing = create_tween()
	_typing.tween_method(_reveal, 0.0, float(count), count / speed)
	_typing.finished.connect(_finish_line.bind(false))


func close() -> void:
	if _typing != null:
		_typing.kill()
	_player.stop()
	_set_portrait(null)
	hide()


## Ruído de -1 a 1 que só depende da letra, para a mesma fala soar igual.
static func pitch_noise(letter: int) -> float:
	var hashed := (letter * 1103515245 + 12345) & 0x7fffffff
	return float(hashed % 2001) / 1000.0 - 1.0


static func _letter_indexes(text: String) -> PackedInt32Array:
	var indexes := PackedInt32Array()
	var letter := 0
	for i: int in text.length():
		var c := text[i]
		if c.to_upper() != c.to_lower() or (c >= "0" and c <= "9"):
			indexes.append(letter)
			letter += 1
		else:
			indexes.append(-1)
	return indexes


func _reveal(characters: float) -> void:
	var shown := int(characters)
	if shown == _shown:
		return
	_label.visible_characters = shown
	var blip := -1
	if _player.stream != null:
		var every := maxi(1, int(_voice.get("letters_per_blip", 1)))
		for i: int in range(_shown, mini(shown, _letters.size())):
			if _letters[i] >= 0 and _letters[i] % every == 0:
				blip = _letters[i]
				break
	_shown = shown
	if blip >= 0:
		_player.pitch_scale = 1.0 + float(_voice.get("pitch_variation", 0)) / 100.0 * pitch_noise(blip)
		_player.play()
		blipped.emit(blip)


static func _stream(slug: String) -> AudioStream:
	if not _streams.has(slug):
		var path := VOICE_PATH % slug
		_streams[slug] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _streams[slug]


func _on_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT or click.pressed:
		return
	advance()


## O mesmo que tocar na caixa: termina de escrever a fala ou, já escrita, emite o `tapped`.
func advance() -> void:
	if _more_icon.visible:
		tapped.emit()
	else:
		_finish_line()


## No fim do texto, o último bipe soa até o fim; o toque o corta.
func _finish_line(cut_voice := true) -> void:
	if _typing != null:
		_typing.kill()
	if cut_voice:
		_player.stop()
	_label.visible_characters = -1
	_more_icon.visible = true


func _set_speaker(speaker: String) -> void:
	_name_label.text = speaker
	_name_tag.visible = not speaker.is_empty()
	_name_tag.reset_size()
	_place_name_tag()


func _place_name_tag() -> void:
	var left := TAG_LEFT
	if _portrait_clip.visible:
		left = _portrait_clip.position.x + _portrait.position.x + _portrait.size.x + TAG_GAP
	_name_tag.position = Vector2(left, -BattleTheme.DIALOG_MARGIN_TOP - _name_tag.size.y * TAG_RISE)


func _set_portrait(portrait: Texture2D) -> void:
	if portrait == null:
		if _portrait_tween != null:
			_portrait_tween.kill()
		_portrait_clip.visible = false
		return
	_portrait.texture = portrait
	_portrait.side = maxf(portrait.get_width(), portrait.get_height()) * PORTRAIT_ZOOM
	if _portrait_clip.visible:
		return
	_portrait_clip.visible = true
	if _portrait_tween != null:
		_portrait_tween.kill()
	_portrait.modulate.a = 0.0
	_set_rise(PORTRAIT_RISE)
	_portrait_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_portrait_tween.tween_method(_set_rise, PORTRAIT_RISE, 0.0, PORTRAIT_RISE_SECONDS)
	_portrait_tween.tween_property(_portrait, "modulate:a", 1.0, PORTRAIT_RISE_SECONDS)


func _set_rise(rise: float) -> void:
	_rise = rise
	_place_portrait()


## O recorte termina na borda de cima da caixa, e o busto passa dela, escondendo a base.
func _place_portrait() -> void:
	_portrait.size = _portrait.custom_minimum_size
	var height := _portrait.size.y + PORTRAIT_RISE
	_portrait_clip.position = Vector2(-BattleTheme.DIALOG_MARGIN_X, -BattleTheme.DIALOG_MARGIN_TOP - height)
	_portrait_clip.size = Vector2(PORTRAIT_LEFT + _portrait.size.x, height)
	_portrait.position = Vector2(PORTRAIT_LEFT, height + PORTRAIT_SINK - _portrait.size.y + _rise)
	_place_name_tag()


static func _style_text(label: Label, font: Font, font_size: int) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", BattleTheme.TEXT)
	label.add_theme_color_override(&"font_outline_color", BattleTheme.TEXT_OUTLINE)
	label.add_theme_constant_override(&"outline_size", OUTLINE_SIZE)
