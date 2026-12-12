class_name TutorialFlow
extends RefCounted

## O fluxo do tutorial (tutorial/04): quando ele vale, a luta aberta pela chegada do bando no
## Hub e a saída, com o Marco `tutorial_concluido` e a Home. O treino do F5 sai sem o Marco.

const MARK := "tutorial_concluido"
const HERD_SPECIES_ID := 45
const HERD_SIZE := 3

## Quem já saiu do tutorial nesta abertura do jogo, mesmo com o Marco recusado pela rede (RF-05).
static var _left_ids: Dictionary[String, bool] = {}
static var _leaving := false


## O jogador tem Ecobeast, não tem o Marco e não saiu do tutorial nesta abertura.
static func pending() -> bool:
	return pending_for(Session.player)


static func pending_for(player: Player) -> bool:
	return player != null and player.has_starter() and not player.story_marks.has(MARK) and not _left_ids.has(player.id)


## A abertura de sempre e a luta gravada; `practice` é o treino do F5, que sai sem o Marco.
static func open_battle(focus: Vector2, practice: bool) -> bool:
	if not await BattleIntro.cover(focus, &"wild"):
		return false
	Router.push(&"board_battle", {"tutorial": true})
	var screen := Router.current_screen() as BoardBattleScreen
	if screen != null:
		screen.tutorial_finished.connect(func() -> void:
			if practice:
				leave_practice()
			else:
				finish())
	return true


## Grava o Marco e abre a Home; sem rede, a Home abre do mesmo jeito.
static func finish() -> void:
	if _leaving:
		return
	_leaving = true
	var player := Session.player
	if player != null:
		_left_ids[player.id] = true
		var marks: Array[String] = [MARK]
		@warning_ignore("redundant_await")
		var result: Result = await Session.add_story_marks(marks)
		if not result.ok:
			push_warning("Tutorial: o Marco %s não foi gravado (%s)." % [MARK, result.error])
	_leaving = false
	_go_home()


static func leave_practice() -> void:
	_go_home()


## A música da abertura ou da luta para antes, e o Hub toca a dele.
static func _go_home() -> void:
	Music.fade_out()
	Home.go()
