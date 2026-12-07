extends VBoxContainer
## O log da luta: as 3 últimas frases, da mais velha (em cima, mais apagada) à nova
## (embaixo, inteira), em BBCode para as cores. Um aviso ocupa o log sozinho até sumir.

const LINES := 3
const ALPHAS: Array[float] = [0.35, 0.6, 1.0]
const FONT_SIZE := 22

## O aviso que está no lugar das frases; vazio quando o log mostra as frases.
var notice := ""
var _lines: Array[String] = []
var _labels: Array[RichTextLabel] = []
var _typing: Tween = null


## As linhas nascem aqui, para o log aceitar frases antes de entrar na árvore.
func _init() -> void:
	add_theme_constant_override(&"separation", 0)
	for _index: int in LINES:
		var label := RichTextLabel.new()
		label.bbcode_enabled = true
		label.scroll_active = false
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.clip_contents = true
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override(&"normal_font_size", FONT_SIZE)
		add_child(label)
		_labels.append(label)
	_render()


func _ready() -> void:
	var line_height := get_theme_font(&"normal_font", &"RichTextLabel").get_height(FONT_SIZE)
	for label: RichTextLabel in _labels:
		label.custom_minimum_size.y = line_height


## Põe a frase embaixo e começa a escrevê-la; devolve quantos segundos a escrita leva.
func push(bbcode: String, chars_per_second: float) -> float:
	_stop_typing()
	notice = ""
	_lines.append(bbcode)
	if _lines.size() > LINES:
		_lines.pop_front()
	_render()
	if not is_inside_tree():
		return 0.0
	var newest := _labels[-1]
	var count := newest.get_total_character_count()
	newest.visible_characters = 0
	var seconds := count / chars_per_second
	_typing = create_tween()
	_typing.tween_property(newest, ^"visible_characters", count, seconds)
	return seconds


func finish_typing() -> void:
	_stop_typing()
	_labels[-1].visible_characters = -1


## Sem texto, o log volta às frases.
func show_notice(text: String) -> void:
	_stop_typing()
	notice = text
	if text.is_empty():
		_render()
		return
	for label: RichTextLabel in _labels:
		label.text = ""
		label.visible_characters = -1
	_labels[-1].text = text.replace("[", "[lb]")
	_labels[-1].modulate.a = 1.0


func _render() -> void:
	var empty := LINES - _lines.size()
	for index: int in LINES:
		var label := _labels[index]
		label.visible_characters = -1
		label.modulate.a = ALPHAS[index]
		label.text = "" if index < empty else _lines[index - empty]


func _stop_typing() -> void:
	if _typing != null:
		_typing.kill()
		_typing = null
