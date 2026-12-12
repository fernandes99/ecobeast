## Recorta os efeitos das Técnicas do kit "Effect and FX Pixel All Free" (fora do repositório).
## Cada folha do kit tem 9 linhas de cor com os mesmos quadros de 64; a linha vem do Elemento
## (.specs/board-battle/18-element-skill-effects.md).
## godot --headless -s res://assets/effects/skills/cut_effects.gd -- "<pasta Free do kit>" [slugs]
extends SceneTree

const CELL := 64
const OUT := "res://assets/effects/skills/%s.png"

const ELEMENT_ROWS := {
	"volt": 1, "light": 1,
	"toxin": 2, "mind": 2,
	"water": 3, "ice": 3,
	"flora": 4, "bug": 4,
	"beast": 5,
	"wind": 6, "metal": 6, "earth": 6,
	"fire": 8,
	"shadow": 9, "arcane": 9,
}

## Elementos cuja linha é tingida pela cor deles no catálogo (board-battle/20 e /22):
## a cinza vira o verde-água do Vento e o marrom da Terra.
const ELEMENT_TINTS := {
	"wind": Color("#7CC9B8"),
	"earth": Color("#B07A43"),
}

## slug da Técnica: [Elemento, "Part/número"]
const EFFECTS := {
	"mordida_brasa": ["fire", "11/509"],
	"fumaca_densa": ["fire", "10/476"],
	"presa_ignea": ["fire", "10/477"],
	"chama_espiral": ["fire", "6/296"],
	"couraca_de_cinzas": ["fire", "14/674"],
	"erupcao_solar": ["fire", "9/436"],
	"fagulha": ["fire", "10/485"],
	"bafo_quente": ["fire", "11/529"],
	"borrifo": ["water", "10/486"],
	"estalo_d_agua": ["water", "10/485"],
	"mare_vazante": ["water", "12/567"],
	"ressaca": ["water", "11/527"],
	"quebra_mar": ["water", "9/436"],
	"cerca_de_espinhos": ["flora", "11/506"],
	"mergulho_da_fenix": ["flora", "9/448"],
	"fogueira": ["fire", "11/527"],
	"charco": ["water", "10/467"],
	"cabecada_zen": ["mind", "9/427"],
	"mantra_firme": ["mind", "14/674"],
	"olhar_teimoso": ["mind", "14/672"],
	"aura_serena": ["mind", "9/439"],
	"jato_de_mare": ["water", "12/566"],
	"espuma_densa": ["water", "11/519"],
	"garra_de_mare": ["water", "11/509"],
	"casca_fechada": ["water", "11/528"],
	"lamina_d_agua": ["water", "12/589"],
	"mare_restauradora": ["water", "14/673"],
	"torrente": ["water", "10/484"],
	"muralha_de_coral": ["water", "15/712"],
	"maremoto": ["water", "14/654"],
	"chicote_de_raiz": ["flora", "11/516"],
	"esporos_sonolentos": ["flora", "12/568"],
	"seiva_vital": ["flora", "3/135"],
	"folha_navalha": ["flora", "6/283"],
	"banho_de_sol": ["flora", "14/652"],
	"tempestade_de_petalas": ["flora", "4/174"],
	"explosao_florida": ["flora", "2/79"],
	"uivo": ["beast", "12/586"],
	"patada": ["beast", "2/71"],
	"olhar_manhoso": ["beast", "15/703"],
	"lufada_cortante": ["wind", "9/438"],
	"danca_do_vento": ["wind", "12/567"],
	"ciclone": ["wind", "1/03"],
	"lamina_sombria": ["shadow", "5/242"],
	"pinca_de_aco": ["metal", "13/622"],
	"garra_de_picareta": ["metal", "3/126"],
	"beliscao": ["beast", "2/64"],
	"couraca": ["metal", "13/623"],
	"geada_silenciosa": ["ice", "4/176"],
	"nuvem_de_poeira": ["earth", "10/476"],
	"floco_cortante": ["ice", "7/325"],
	"arremesso_de_torrao": ["earth", "2/76"],
	"manto_de_neve": ["ice", "1/26"],
	"eco_mental": ["mind", "10/475"],
	"garra_de_pedra": ["earth", "6/295"],
	"garra_do_eclipse": ["shadow", "3/123"],
	"martelo_de_ferro": ["metal", "10/486"],
	"lanca_de_cristal": ["ice", "11/529"],
	"inverno_mudo": ["ice", "13/615"],
	"grito_congelado": ["mind", "13/633"],
	"palavra_guardada": ["mind", "14/655"],
	"pena_afiada": ["wind", "5/222"],
	"vento_a_favor": ["wind", "6/296"],
	"rajada_de_penas": ["wind", "6/275"],
	"nuvem_de_penas": ["wind", "3/125"],
	"vendaval": ["wind", "10/464"],
	"rasante": ["wind", "7/316"],
	"bicada_de_folha": ["flora", "5/231"],
	"garra_de_espinho": ["flora", "3/126"],
	"asa_semeadora": ["flora", "11/527"],
	"faisca_de_alga": ["volt", "7/324"],
	"corrente_viva": ["volt", "4/195"],
	"mare_eletrica": ["volt", "13/614"],
	"desabamento": ["earth", "13/634"],
	"abalo_profundo": ["earth", "2/70"],
	"tempestade_de_algas": ["volt", "4/196"],
	"esguicho": ["water", "11/517"],
	"poca_d_agua": ["water", "10/466"],
	"laco_de_raizes": ["flora", "3/134"],
	"brotar": ["flora", "4/185"],
	"semear_jardim": ["flora", "12/569"],
	"lama_grudenta": ["earth", "12/577"],
	"areia_movedica": ["earth", "6/286"],
	"chao_de_geada": ["ice", "8/398"],
	"espinho_venenoso": ["toxin", "8/378"],
	"poca_toxica": ["toxin", "10/466"],
	"pena_sombria": ["shadow", "5/222"],
	"olhar_da_lua": ["shadow", "10/475"],
	"voo_silencioso": ["shadow", "12/567"],
	"eclipse_lunar": ["shadow", "2/79"],
	"bote": ["beast", "11/509"],
	"presa_venenosa": ["toxin", "2/64"],
	"constricao": ["beast", "3/134"],
	"cuspe_acido": ["toxin", "12/577"],
	"golpe_de_foice": ["bug", "12/589"],
	"emboscada": ["bug", "13/622"],
	"danca_da_foice": ["bug", "12/586"],
	"raio_de_sol": ["light", "14/652"],
	"lamina_solar": ["light", "5/242"],
	"cometa_de_brasa": ["fire", "9/448"],
	"jato_gotejante": ["water", "7/336"],
	"faisca_rastejante": ["volt", "11/506"],
	"semente_saltitante": ["flora", "13/615"],
	"cometa_de_polen": ["flora", "4/186"],
	"bola_de_lama": ["earth", "11/519"],
	"estaca_de_gelo": ["ice", "2/63"],
	"dardo_gotejante": ["toxin", "9/428"],
	"pena_riscante": ["wind", "1/24"],
	"pinca_firme": ["bug", "2/64"],
	"ferroada_paralisante": ["toxin", "10/485"],
	"enterrar": ["bug", "9/429"],
	"bote_da_duna": ["bug", "2/72"],
	"erva_da_bolsa": ["beast", "4/194"],
	"atadura_firme": ["beast", "1/16"],
	"cochilo": ["beast", "1/25"],
	"ninho_de_ervas": ["beast", "4/184"],
	"lampejo": ["light", "5/230"],
	"casco_prismatico": ["light", "13/623"],
	"halo_protetor": ["light", "9/439"],
	"raio_prismatico": ["light", "6/293"],
	"po_arcano": ["arcane", "7/336"],
	"olhar_do_veu": ["arcane", "15/711"],
	"vortice_do_portal": ["arcane", "1/03"],
	"teleporte": ["arcane", "14/673"],
	"estilhaco": ["metal", "6/274"],
	"jato_de_escoria": ["metal", "12/576"],
	"tempera": ["metal", "14/674"],
	"metal_fundido": ["metal", "11/527"],
	"guarda_de_ferro": ["metal", "15/712"],
	"choque_de_pelo": ["volt", "10/485"],
	"estatica": ["volt", "4/197"],
	"investida_faiscante": ["volt", "9/448"],
	"avalanche_estatica": ["ice", "14/662"],
	"lingua_acida": ["toxin", "11/516"],
	"pele_de_nectar": ["toxin", "11/528"],
	"abraco_da_flor": ["toxin", "4/174"],
	"po_cintilante": ["bug", "7/335"],
	"po_animador": ["mind", "9/446"],
	"ovacao": ["mind", "14/652"],
	"mel_grudento": ["bug", "10/466"],
	"zumbido": ["bug", "10/465"],
	"nuvem_de_polen": ["flora", "1/25"],
	"chuva_de_mel": ["bug", "11/519"],
	"redemoinho": ["wind", "6/295"],
	"mordida_sedenta": ["shadow", "2/64"],
}

const PROJECTILES := {
	"chama_espiral": ["fire", "12/578"],
	"pena_afiada": ["wind", "12/579"],
	"faisca_de_alga": ["volt", "12/579"],
	"jato_de_mare": ["water", "12/579"],
	"folha_navalha": ["flora", "12/579"],
	"lufada_cortante": ["wind", "12/579"],
	"floco_cortante": ["ice", "12/579"],
	"rajada_de_penas": ["wind", "12/579"],
	"lanca_de_cristal": ["ice", "12/579"],
	"arremesso_de_torrao": ["earth", "12/578"],
	"esguicho": ["water", "12/579"],
	"pena_sombria": ["shadow", "12/579"],
	"cuspe_acido": ["toxin", "12/579"],
	"raio_de_sol": ["light", "12/579"],
	"cometa_de_brasa": ["fire", "12/578"],
	"jato_gotejante": ["water", "12/579"],
	"faisca_rastejante": ["volt", "12/579"],
	"semente_saltitante": ["flora", "12/578"],
	"cometa_de_polen": ["flora", "12/578"],
	"bola_de_lama": ["earth", "12/578"],
	"estaca_de_gelo": ["ice", "12/579"],
	"dardo_gotejante": ["toxin", "12/579"],
	"pena_riscante": ["wind", "12/579"],
	"lampejo": ["light", "12/579"],
	"raio_prismatico": ["light", "12/579"],
	"po_arcano": ["arcane", "12/579"],
	"estilhaco": ["metal", "12/579"],
	"jato_de_escoria": ["metal", "12/578"],
	"po_cintilante": ["bug", "12/579"],
	"chuva_de_mel": ["bug", "12/578"],
	"fagulha": ["fire", "12/579"],
	"borrifo": ["water", "12/579"],
}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Passe a pasta Free do kit.")
		quit(1)
		return
	var kit: String = args[0]
	var only := args.slice(1)
	for slug: String in EFFECTS:
		if only.is_empty() or slug in only:
			_cut(kit, EFFECTS[slug], slug)
	for slug: String in PROJECTILES:
		if only.is_empty() or slug in only:
			_cut(kit, PROJECTILES[slug], slug + "_projectile")
	quit()


func _cut(kit: String, entry: Array, name: String) -> void:
	var sheet_id: PackedStringArray = (entry[1] as String).split("/")
	var sheet := Image.load_from_file("%s/Part %s/%s.png" % [kit, sheet_id[0], sheet_id[1]])
	if sheet == null:
		push_error("Folha %s não encontrada." % entry[1])
		return
	sheet.convert(Image.FORMAT_RGBA8)
	var y: int = (ELEMENT_ROWS[entry[0]] - 1) * CELL
	var frames: Array[int] = []
	for frame in sheet.get_width() / CELL:
		if not sheet.get_region(Rect2i(frame * CELL, y, CELL, CELL)).is_invisible():
			frames.append(frame)
	var first: int = frames[0]
	var count: int = frames[-1] - first + 1
	var strip := Image.create(count * CELL, CELL, false, Image.FORMAT_RGBA8)
	strip.blit_rect(sheet, Rect2i(first * CELL, y, count * CELL, CELL), Vector2i.ZERO)
	if ELEMENT_TINTS.has(entry[0]):
		var tint: Color = ELEMENT_TINTS[entry[0]]
		for py in CELL:
			for px in strip.get_width():
				var color := strip.get_pixel(px, py)
				strip.set_pixel(px, py, Color(color.r * tint.r, color.g * tint.g, color.b * tint.b, color.a))
	strip.save_png(ProjectSettings.globalize_path(OUT % name))
	print("%s: %d quadros" % [name, count])
