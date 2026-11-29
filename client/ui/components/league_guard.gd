class_name LeagueGuard
extends RefCounted

## O aviso antes do que encerra a tentativa da Liga (arenas-league/04): curar, trazer ou
## guardar um Ecobeast e começar outra luta. Sem tentativa, segue direto.

const TEXT := "Isso encerra a sua tentativa na Liga. Continuar?"
const ABANDON_TEXT := "Desistir da tentativa? A Liga recomeça do primeiro Guardião."


static func confirm(host: Node) -> bool:
	if Session.league_run <= 0:
		return true
	var accepted := await ask(host, TEXT)
	if accepted:
		Session.league_run = 0
	return accepted


## A pergunta de sim ou não da Liga; verdadeiro no botão de seguir.
static func ask(host: Node, text: String, ok_text := "Encerrar", title := "Liga") -> bool:
	var dialog := ConfirmationDialog.new()
	dialog.title = title
	dialog.dialog_text = text
	dialog.ok_button_text = ok_text
	dialog.cancel_button_text = "Voltar"
	host.add_child(dialog)
	var answer: Array[bool] = []
	dialog.confirmed.connect(func() -> void: answer.append(true))
	dialog.canceled.connect(func() -> void: answer.append(false))
	dialog.popup_centered()
	while answer.is_empty() and is_instance_valid(dialog):
		await host.get_tree().process_frame
	if is_instance_valid(dialog):
		dialog.queue_free()
	return not answer.is_empty() and answer[0]
