class_name SkillFx
extends RefCounted

enum Anchor { MIDDLE, HEAD }

## Os efeitos de Técnica do PVFX Foundry, pelo nome do arquivo em assets/effects/skills/,
## cortados pelo art-source/pvfx/exportar_efeitos.py (board-battle/55). O pivô é o ponto que
## fica no apoio. Um arquivo fora da tabela é do kit antigo: quadros quadrados, centrados no
## corpo, em 1,5×.
const FX: Dictionary[String, Dictionary] = {
	"arranhao": {"size": Vector2i(56, 56), "pivot": Vector2(28, 28), "ms": 50, "anchor": Anchor.MIDDLE},
	"rugido_feroz": {"size": Vector2i(48, 48), "pivot": Vector2(24, 40), "ms": 60, "anchor": Anchor.HEAD},
	"investida_veloz": {"size": Vector2i(72, 32), "pivot": Vector2(58, 16), "ms": 60, "anchor": Anchor.MIDDLE},
}


static func of(name: String) -> Dictionary:
	return FX.get(name, {})


static func cell(name: String, texture: Texture2D) -> Vector2i:
	if FX.has(name):
		return FX[name]["size"]
	return Vector2i(texture.get_height(), texture.get_height())


static func frame_seconds(name: String) -> float:
	if FX.has(name):
		return (FX[name]["ms"] as int) / 1000.0
	return BoardView.EFFECT_FRAME_SECONDS
