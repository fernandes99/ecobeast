class_name HubFirstStepsCard
extends HubQuestCard
## O cartão dos Primeiros passos na Home (hub-tour/04, RF-03), embaixo do da missão: o
## presente, o nome com o número à direita, o título e a barra de ponta a ponta. Pronto, o
## aro, a barra e o "Pronto!" ficam dourados.

const GIFT := preload("res://assets/ui/hud_icons/gift.png")
const STEPS_LABEL := "Primeiros passos"
const STEP_READY := "Pronto!"
const READY_BORDER := 3


func _init() -> void:
	super()
	_icon.texture = GIFT
	_label.text = STEPS_LABEL
	_style.border_color = UiPalette.HUD_GOLD


func set_step(step: FirstStep) -> void:
	var done := step.is_ready()
	_title.text = step.title
	_bar.value = 1.0 if done else clampf(float(step.progress) / maxi(step.amount, 1), 0.0, 1.0)
	_count.text = STEP_READY if done else "%d/%d" % [mini(step.progress, step.amount), step.amount]
	_count.add_theme_color_override(&"font_color", UiPalette.HUD_GOLD if done else UiPalette.HUD_ICE)
	_count.reset_size()
	_at_baseline(_count, COUNT_RIGHT - _count.size.x, LABEL_BASELINE)
	_bar.size = Vector2(COUNT_RIGHT - TEXT_X, BAR_HEIGHT)
	_bar.add_theme_stylebox_override(&"fill", _bar_style(UiPalette.HUD_GOLD if done else UiPalette.HP_HIGH))
	_style.set_border_width_all(READY_BORDER if done else 0)
