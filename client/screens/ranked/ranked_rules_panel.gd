class_name RankedRulesPanel
extends Control
## O Como funciona do Ranking (ranked-ladder/04): as divisões do catálogo, com a faixa de Glória
## e quanto uma derrota tira em cada uma, e as regras da Glória em frases curtas.

signal closed

const BADGE := 48.0
const RULES: Array[String] = [
	"Vencer quem tem mais Glória rende mais, e perder para quem tem menos custa mais.",
	"A derrota tira só uma parte da perda normal: pouco nas primeiras divisões e mais nas últimas. Só os melhores ficam no alto.",
	"Quando o seu time defende e perde, você perde metade do que o atacante ganhou, também pela sua divisão.",
	"Antes de cada luta, a tela do adversário mostra quanto ela vale.",
]


func open() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var column := RankedStyle.modal(self)
	var title := RankedStyle.label("Como funciona", 36, UiPalette.HUD_ICE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var rows := GameData.ranked_divisions()
	var steps := DivisionBadge.ROMAN.size() - 1
	var step_glory := int(rows[0]["step_glory"]) if not rows.is_empty() else 0
	var intro := RankedStyle.label("Cada divisão tem %d degraus de %d de Glória: do III ao I." % [steps, step_glory], 20, UiPalette.HUD_DIM, true)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(intro)
	var table := VBoxContainer.new()
	table.add_theme_constant_override(&"separation", 8)
	column.add_child(table)
	for index: int in rows.size():
		var next := int(rows[index + 1]["min_glory"]) if index + 1 < rows.size() else -1
		table.add_child(_division_row(rows[index], next))
	column.add_child(ProfileStyle.rule())
	for rule: String in RULES:
		var line := RankedStyle.label("•  " + rule, 19, UiPalette.HUD_ICE, true)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(line)
	var ok := RankedStyle.gold_button("Entendi", 76.0, 30, false)
	ok.pressed.connect(_close)
	column.add_child(ok)


## O escudo, o nome, a faixa ("300 a 599", "1.200 ou mais") e "Uma derrota tira 60%".
func _division_row(row: Dictionary, next_min: int) -> Control:
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 14)
	line.add_child(DivisionBadge.make(int(row["id"]), 0, BADGE))
	var names := VBoxContainer.new()
	names.size_flags_horizontal = SIZE_EXPAND_FILL
	names.add_theme_constant_override(&"separation", -2)
	line.add_child(names)
	names.add_child(RankedStyle.label(String(row["name"]), 24))
	var low := NumberFormat.thousands(int(row["min_glory"]))
	var band := "%s ou mais" % low if next_min < 0 else "%s a %s" % [low, NumberFormat.thousands(next_min - 1)]
	names.add_child(RankedStyle.label(band + " de Glória", 17, UiPalette.HUD_DIM, true))
	var loss := RankedStyle.label("Derrota: %d%%" % int(row["loss_percent"]), 19, UiPalette.HUD_ICE, true)
	loss.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	loss.size_flags_vertical = SIZE_FILL
	line.add_child(loss)
	return line


func _close() -> void:
	closed.emit()
	queue_free()
