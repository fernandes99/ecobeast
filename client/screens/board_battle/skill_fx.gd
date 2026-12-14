class_name SkillFx
extends RefCounted

enum Anchor { MIDDLE, HEAD, FEET, EYE }

## Os efeitos de Técnica do PVFX Foundry, pelo nome do arquivo em assets/effects/skills/,
## cortados pelo art-source/pvfx/exportar_efeitos.py (board-battle/55). O pivô é o ponto que
## fica no apoio. Um arquivo fora da tabela é do kit antigo: quadros quadrados, centrados no
## corpo, em 1,5×.
const FX: Dictionary[String, Dictionary] = {
	"arranhao": {"size": Vector2i(56, 56), "pivot": Vector2(28, 28), "ms": 50, "anchor": Anchor.MIDDLE},
	"rugido_feroz": {"size": Vector2i(48, 48), "pivot": Vector2(24, 40), "ms": 60, "anchor": Anchor.HEAD},
	"investida_veloz": {"size": Vector2i(72, 32), "pivot": Vector2(58, 16), "ms": 60, "anchor": Anchor.MIDDLE},
	"olhar_manhoso": {"size": Vector2i(48, 48), "pivot": Vector2(24, 24), "ms": 60, "anchor": Anchor.MIDDLE},
	"olhar_manhoso_user": {"size": Vector2i(48, 48), "pivot": Vector2(24, 24), "ms": 60, "anchor": Anchor.EYE},
	"beliscao": {"size": Vector2i(48, 40), "pivot": Vector2(22, 20), "ms": 60, "anchor": Anchor.MIDDLE},
	"couraca": {"size": Vector2i(72, 54), "pivot": Vector2(36, 48), "ms": 70, "anchor": Anchor.FEET},
	"espinho_venenoso": {"size": Vector2i(66, 64), "pivot": Vector2(40, 32), "ms": 60, "anchor": Anchor.MIDDLE},
	"nuvem_de_poeira": {"size": Vector2i(64, 56), "pivot": Vector2(32, 50), "ms": 70, "anchor": Anchor.FEET},
	"vento_a_favor": {"size": Vector2i(72, 52), "pivot": Vector2(48, 47), "ms": 60, "anchor": Anchor.FEET},
	"eco_mental": {"size": Vector2i(84, 68), "pivot": Vector2(64, 34), "ms": 60, "anchor": Anchor.MIDDLE},
	"lamina_sombria": {"size": Vector2i(80, 80), "pivot": Vector2(40, 42), "ms": 65, "anchor": Anchor.MIDDLE},
	"garra_de_espinho": {"size": Vector2i(56, 56), "pivot": Vector2(28, 46), "ms": 70, "anchor": Anchor.FEET},
	"espuma_densa": {"size": Vector2i(72, 40), "pivot": Vector2(36, 33), "ms": 70, "anchor": Anchor.FEET},
	"seiva_vital": {"size": Vector2i(96, 48), "pivot": Vector2(78, 24), "ms": 65, "anchor": Anchor.MIDDLE},
	"mare_restauradora": {"size": Vector2i(76, 98), "pivot": Vector2(38, 84), "ms": 70, "anchor": Anchor.FEET},
	"palavra_guardada": {"size": Vector2i(60, 88), "pivot": Vector2(30, 76), "ms": 70, "anchor": Anchor.FEET},
	"tempestade_de_petalas": {"size": Vector2i(80, 56), "pivot": Vector2(17, 27), "ms": 65, "anchor": Anchor.MIDDLE},
	"brotar": {"size": Vector2i(56, 64), "pivot": Vector2(28, 55), "ms": 70, "anchor": Anchor.FEET},
	"fogueira": {"size": Vector2i(96, 64), "pivot": Vector2(48, 44), "ms": 60, "anchor": Anchor.FEET},
	"fumaca_densa": {"size": Vector2i(74, 62), "pivot": Vector2(32, 29), "ms": 70, "anchor": Anchor.MIDDLE},
	"bafo_quente_user": {"size": Vector2i(160, 96), "pivot": Vector2(8, 50), "ms": 60, "anchor": Anchor.EYE},
	"bafo_quente": {"size": Vector2i(64, 64), "pivot": Vector2(22, 60), "ms": 70, "anchor": Anchor.FEET},
	"presa_ignea": {"size": Vector2i(96, 96), "pivot": Vector2(48, 48), "ms": 60, "anchor": Anchor.MIDDLE},
	"uivo": {"size": Vector2i(56, 56), "pivot": Vector2(28, 50), "ms": 70, "anchor": Anchor.FEET},
	"cochilo_user": {"size": Vector2i(40, 48), "pivot": Vector2(12, 46), "ms": 70, "anchor": Anchor.HEAD},
	"cochilo": {"size": Vector2i(48, 64), "pivot": Vector2(24, 57), "ms": 70, "anchor": Anchor.FEET},
	"garra_do_eclipse": {"size": Vector2i(112, 108), "pivot": Vector2(56, 54), "ms": 60, "anchor": Anchor.MIDDLE},
	"halo_protetor": {"size": Vector2i(72, 88), "pivot": Vector2(36, 84), "ms": 75, "anchor": Anchor.FEET},
	"geada_silenciosa": {"size": Vector2i(56, 72), "pivot": Vector2(28, 17), "ms": 70, "anchor": Anchor.HEAD},
	"golpe_de_foice": {"size": Vector2i(96, 92), "pivot": Vector2(44, 58), "ms": 70, "anchor": Anchor.MIDDLE},
	"desabamento": {"size": Vector2i(128, 134), "pivot": Vector2(64, 122), "ms": 60, "anchor": Anchor.FEET},
	"laco_de_raizes": {"size": Vector2i(64, 56), "pivot": Vector2(32, 46), "ms": 70, "anchor": Anchor.FEET},
	"voo_silencioso": {"size": Vector2i(64, 64), "pivot": Vector2(32, 36), "ms": 70, "anchor": Anchor.MIDDLE},
	"cabecada_zen_user": {"size": Vector2i(48, 48), "pivot": Vector2(24, 24), "ms": 60, "anchor": Anchor.HEAD},
	"cabecada_zen": {"size": Vector2i(96, 80), "pivot": Vector2(48, 40), "ms": 70, "anchor": Anchor.MIDDLE},
	"casca_fechada": {"size": Vector2i(70, 76), "pivot": Vector2(35, 70), "ms": 75, "anchor": Anchor.FEET},
	"casco_prismatico": {"size": Vector2i(40, 56), "pivot": Vector2(20, 30), "ms": 60, "anchor": Anchor.MIDDLE},
	"danca_da_foice": {"size": Vector2i(120, 76), "pivot": Vector2(60, 38), "ms": 60, "anchor": Anchor.MIDDLE},
	"emboscada": {"size": Vector2i(104, 64), "pivot": Vector2(52, 32), "ms": 70, "anchor": Anchor.MIDDLE},
	"garra_de_pedra": {"size": Vector2i(64, 56), "pivot": Vector2(30, 28), "ms": 55, "anchor": Anchor.MIDDLE},
	"estalo_d_agua": {"size": Vector2i(50, 48), "pivot": Vector2(24, 24), "ms": 60, "anchor": Anchor.MIDDLE},
	## O avanço (starter-skills/07): `span` é onde o fogo começa e termina na largura, e
	## `head_frames` quantos quadros a cabeça do fogo leva para chegar ao fim.
	"arrancada_flamejante_dash": {"size": Vector2i(128, 56), "pivot": Vector2(64, 46), "ms": 70, "anchor": Anchor.FEET, "span": Vector2(4, 116), "head_frames": 3},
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
