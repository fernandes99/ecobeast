class_name DayPhaseIcon
extends TextureRect
## O ícone da parte do dia na Home (.specs/hub-start/15-figma-hud-v2.md), do atlas da HUD:
## o sol com a nuvem de manhã, o sol à tarde, o pôr do sol no final da tarde e a lua à
## noite. Escondido até o relógio sincronizar.

const ICON_PATH := "res://assets/ui/hud_icons/phase_%s.png"


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	WorldClock.phase_changed.connect(_show_phase)
	_show_phase(WorldClock.phase())


func _show_phase(phase: DayPhase) -> void:
	var path := ICON_PATH % phase.slug if phase != null else ""
	visible = path != "" and ResourceLoader.exists(path)
	texture = load(path) as Texture2D if visible else null
