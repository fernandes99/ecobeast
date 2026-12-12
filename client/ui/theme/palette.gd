class_name UiPalette
extends RefCounted

const BACKGROUND := Color("#0F2337")
const BACKGROUND_DEEP := Color("#0A1A2B")
const SURFACE := Color("#142A43")
const SURFACE_RAISED := Color("#1E3C58")
const BORDER := Color("#1D4665")
const TRACK := Color("#103654")
const TEXT := Color("#FFFFFF")
const TEXT_SECONDARY := Color("#9DB7D2")
const TEXT_MUTED := Color("#59708E")
const PRIMARY := Color("#0E5FAF")
const PRIMARY_PRESSED := Color("#094C92")
const ACCENT := Color("#0DA4F6")
const WARNING := Color("#F2B33D")
const DANGER := Color("#E5534B")
const DANGER_PRESSED := Color("#C0433C")
const HP_HIGH := Color("#68C661")
const OVERLAY := Color(0.0, 0.0, 0.0, 0.6)
## O escurecer do tutorial (tutorial/03) e a borda que pulsa em volta do alvo.
const TUTORIAL_SHADE := Color(0.0, 0.0, 0.0, 0.65)
const TUTORIAL_SPOT := Color("#FFF1BF")
const SILHOUETTE := Color("#060E18")

const SKY := Color("#52C4F5")
## O céu da Home do Hub em cada parte do dia (`day_phases.slug`): o alto e o pé (hub-start/04).
const HUB_SKY: Dictionary[String, Array] = {
	"morning": [Color("#5FB6EE"), Color("#F6DDB0")],
	"afternoon": [Color("#2F86D6"), Color("#9ED6F5")],
	"dusk": [Color("#3A2C6B"), Color("#F0895A")],
	"night": [Color("#070F26"), Color("#1F3263")],
}
## A cor das nuvens da Home em cada parte do dia, multiplicada pela arte (hub-start/05).
const HUB_CLOUD_TINT: Dictionary[String, Color] = {
	"morning": Color("#FFF6EA"),
	"afternoon": Color("#FFFFFF"),
	"dusk": Color("#F2C2B0"),
	"night": Color("#4A5A86"),
}
## O anel de luz no chão de um inicial e os brilhos dele, no foco de luz (hub-start/08).
const HUB_STARTER_HALO := Color("#FFEE8C")
const HUB_STARTER_SPARK := Color("#FFF8C0")
## O contorno escuro dos textos grandes do Hub.
const TEXT_OUTLINE := Color("#06111F")
## O nome da parte do dia na placa de Explorar (explore-hud/04).
const HUD_PHASE_COLORS: Dictionary[String, Color] = {
	"morning": Color("#FFE08A"),
	"afternoon": Color("#FFC94A"),
	"dusk": Color("#FF9A5A"),
	"night": Color("#A9B4FF"),
}
const MAP_ROUTE := Color("#FFFFFFD9")
const MAP_ROUTE_SHADOW := Color("#0000004D")
const MAP_AREA_COLORS: Array[Color] = [
	Color("#E8C547"),
	Color("#E0607E"),
	Color("#4FC3F7"),
	Color("#9C6ADE"),
	Color("#F28C38"),
	Color("#5BD38A"),
	Color("#F25F5C"),
	Color("#B0BEC5"),
]

const ACTION_COLORS: Dictionary[StringName, Array] = {
	&"explore": [Color("#3E9B4F"), Color("#0B4436")],
	&"islands": [Color("#2C8FA8"), Color("#0B3A47")],
	&"travel": [Color("#2C8FA8"), Color("#0B3A47")],
	&"challenge": [Color("#B9473F"), Color("#3A2433")],
	&"arenas": [Color("#4A52C8"), Color("#1D335F")],
	&"shop": [Color("#D08A22"), Color("#4D3C28")],
	&"heal": [Color("#159080"), Color("#044247")],
	&"storage": [Color("#6A44C2"), Color("#2A2360")],
	&"codex": [Color("#1E7FD0"), Color("#0E3C61")],
	&"bag": [Color("#9C6E43"), Color("#3E362F")],
	&"quests": [Color("#3F6FC6"), Color("#16305A")],
}

## O competitivo (competitive/05 e 06): o cartão dourado da Glória e a faixa do adversário.
const RANKED_GLORY_FROM := Color("#3A2A10")
const RANKED_GLORY_TO := Color("#A8741C")
const RANKED_GLORY_BORDER := Color("#F0C24A")
const RANKED_GLORY_TEXT := Color("#FFE08A")
const RANKED_GLORY_LABEL := Color("#F3DFB0")
const RANKED_ATTACKER := Color("#C2453F")

## O miolo e o contorno dos ícones desenhados e do texto da HUD da hub-start/11.
const HUD_BODY: Array[Color] = [Color("#054C96"), Color("#023C81"), Color("#02397C")]
const HUD_OUTLINE := Color("#06153B")
## Os ícones desenhados (HudIcon): a moeda, o "+" verde, a engrenagem, a prancheta das
## Missões e o "!" vermelho, cada um com a borda fina na própria cor.
const HUD_COIN: Array[Color] = [Color("#FFE98F"), Color("#F7BE34"), Color("#D98A14")]
const HUD_COIN_INNER: Array[Color] = [Color("#E39A1E"), Color("#F7BE34"), Color("#FFDB6A")]
const HUD_COIN_EDGE := Color("#8A5208")
const HUD_PLUS_SHADOW := Color(0.0, 0.25, 0.0, 0.35)
const HUD_GEAR_TOP := Color("#E6EEF8")
const HUD_GEAR_BOTTOM := Color("#9DB2D0")
const HUD_GEAR_EDGE := Color("#6F86AB")
const HUD_BOARD: Array[Color] = [Color("#D9975A"), Color("#B0703A")]
const HUD_BOARD_EDGE := Color("#6E3F17")
const HUD_PAPER: Array[Color] = [Color("#FFFFFF"), Color("#DCE8F7")]
const HUD_PAPER_LINE := Color("#5B86C6")
const HUD_CLIP: Array[Color] = [Color("#F1F5FA"), Color("#A9B9CE")]
const HUD_CHECK := Color("#5BDD4F")
const HUD_CHECK_EDGE := Color("#1E7A1E")
const HUD_ALERT: Array[Color] = [Color("#FF7A70"), Color("#E5392F"), Color("#B8221B")]
## A HUD do protótipo do Figma, na paleta curta da hub-start/15: o dourado liso, o marrom
## dos contornos e dos miolos, o escuro do nome, o creme dos fundos e o painel das abas.
const HUD_GOLD := Color("#FFBA31")
const HUD_BROWN := Color("#542710")
const HUD_DARK := Color("#382F2A")
const HUD_CREAM := Color("#FFF7F0")
const HUD_BAR_PANEL := Color("#F3E7D7")
## Os textos e as pílulas da Loja do Figma (.specs/hub-start/16-figma-shop.md).
const HUD_INK := Color("#6B5F4E")
const HUD_PILL := Color("#DFCFB9")
## A HUD azul da Home (.specs/hub-start/18-blue-hud.md).
const HUD_NAVY_DEEP := Color("#000F24")
const HUD_NAVY := Color("#00214C")
const HUD_BLUE := Color("#004FBE")
const HUD_BLUE_DISC := Color("#022A60")
const HUD_BLUE_BRIGHT := Color("#1B7AFF")
const HUD_ICE := Color("#E2EEFF")
const HUD_GEAR := Color("#599EFF")
const HUD_COIN_FILL := Color("#000A12E6")
## A barra da splash (.specs/visual-theme/05-splash.md), medida na prova do dono.
const SPLASH_RING: Array[Color] = [Color("#4E89B5"), Color("#34597F")]
const SPLASH_FILL: Array[Color] = [Color("#14E6F3"), Color("#08BAFF"), Color("#0093FE")]
## O Explorar verde da vitrine da Home (hub-start/31): o miolo de cima a baixo e o contorno.
const EXPLORE_FILL: Array[Color] = [Color("#7ADE48"), Color("#2EA028")]
const EXPLORE_EDGE := Color("#104A14")
## A tela Ecobeasts na HUD azul (.specs/hub-start/20-ecobeasts-screen.md).
const HUD_SHOWCASE := Color("#0B3A78")
const HUD_TRACK := Color("#000A1A")
const HUD_STAR_OFF := Color("#2B3B55")
const HUD_UP := Color("#5BDD7A")
const HUD_DOWN := Color("#FF6B6B")
const HUD_BOND := Color("#FF6FA3")
const HUD_DIM := Color("#9DB4D6")
const HUD_GLOW_ALPHA := 0.55
## A cor do selo de cada família de papel (creature-roles), pelo slug.
const ROLE_COLORS: Dictionary[String, Color] = {
	"guardian": Color("#A9C8FF"),
	"support": Color("#6EE08A"),
	"controller": Color("#B28CFF"),
	"attacker": Color("#FF9A4D"),
	"fighter": Color("#FF6B5B"),
}
## O rodapé das telas azuis (HudFooter): a faixa, o botão, o aro escuro por fora e a seta.
const HUD_FOOTER := Color("#042A56")
const HUD_BUTTON := Color("#104BAB")
const HUD_BUTTON_EDGE := Color("#04173F")
const HUD_ARROW := Color("#C4E8FB")
## Os ícones desenhados do Perfil (.specs/hub-start/30-profile-screen.md): o livro do Bestiário
## e o relógio do tempo jogado.
const PROFILE_BOOK_COVER := Color("#3E7BE0")
const PROFILE_BOOK_SPINE := Color("#2556AD")
const PROFILE_BOOK_PAGES := Color("#F4ECD8")
const PROFILE_CLOCK_FACE := Color("#FFF7E6")
const PROFILE_CLOCK_HAND := Color("#1C2E4A")
## A cor de cada categoria da Loja, pelo slug (22-shop-screen.md); sem cor, `HUD_BLUE_BRIGHT`.
const SHOP_CATEGORY_COLORS: Dictionary[String, Color] = {
	"capture": Color("#2FC4D8"),
	"heal": Color("#E5545A"),
	"quest": Color("#A673FF"),
	"berry": Color("#F2873A"),
	"held": Color("#E0B84A"),
	"battle": Color("#E94F8A"),
	"care": Color("#59C96B"),
	"evolution": Color("#B98A5E"),
	"tamer": Color("#8C9EFF"),
}
## Quantas das 5 estrelas cada faixa dos Genes acende, pelo slug.
const GENE_RANK_STARS: Dictionary[String, int] = {
	"common": 1,
	"uncommon": 2,
	"rare": 3,
	"epic": 4,
	"exceptional": 5,
}
## O botão de ação desligado nas abas do Hub (hub-start/14).
const HUD_DISABLED := Color("#A39A91")

const GENE_RANK_COLORS: Dictionary[String, Color] = {
	"common": SURFACE_RAISED,
	"uncommon": HP_HIGH,
	"rare": WARNING,
	"epic": Color("#A56BE8"),
	"exceptional": Color("#E86AA8"),
}

const ITEM_CATEGORY_COLORS: Dictionary[String, Color] = {
	"capture": ACCENT,
	"heal": HP_HIGH,
	"quest": WARNING,
	"battle": Color("#E94F8A"),
	"care": Color("#59C96B"),
	"evolution": Color("#B98A5E"),
	"tamer": Color("#8C9EFF"),
}

const BATTLE_PANEL := Color("#0E1C33E6")
const BATTLE_PANEL_BORDER := Color("#3D6FB0")
const BATTLE_LEVEL_ENEMY := Color("#C62828")
const BATTLE_LEVEL_PLAYER := Color("#2E7D32")
const BATTLE_ACTION_COLORS: Dictionary[StringName, Color] = {
	&"fight": Color("#E8481F"),
	&"team": Color("#2370E0"),
	&"bag": Color("#46A82C"),
	&"flee": Color("#8A45E6"),
}

const BOARD_OUTSIDE := Color("#0000004D")
const BOARD_EDGE := Color("#FFFFFFB3")
const BOARD_ACTIVE_CELL := Color("#1F6FE08C")
const BOARD_ACTIVE_GLOW := Color("#7FD8FF")
const BOARD_ACTIVE_ENEMY_CELL := Color("#E0402A8C")
const BOARD_ACTIVE_ENEMY_GLOW := Color("#FF8A5C")
const BOARD_REACH := Color("#C8F5D447")
const BOARD_TARGET := Color("#F2B33D80")
const BOARD_AREA := Color("#FFFFFF99")
const BOARD_ACTIVE := Color("#FFD54A")
const BOARD_PLAYER := BATTLE_LEVEL_PLAYER
## As cores das frases do log da luta, claras para ler sobre o painel azul.
const BATTLE_LOG_PLAYER := Color("#7CC4FF")
const BATTLE_LOG_ENEMY := Color("#FF8A80")
const BATTLE_LOG_CRITICAL := Color("#FF5E7A")
## O quanto a cor do Elemento clareia no log, para as escuras (Sombra, Metal) aparecerem.
const BATTLE_LOG_ELEMENT_LIGHTEN := 0.25
const BOARD_ENEMY := BATTLE_LEVEL_ENEMY

const HP_MID := WARNING
const HP_LOW := DANGER
## O laranja do meio do degradê do anel de HP do rosto (creature-faces/02).
const HP_ORANGE := Color("#F28C38")
const XP_LINE := Color("#7FD8FF")

const STAT_UP := HP_HIGH
const STAT_DOWN := DANGER
const STATUS_COLORS: Dictionary[String, Color] = {
	"burn": Color("#F04438"),
	"poison": Color("#5CCB4A"),
	"paralysis": Color("#F2D13D"),
	"sleep": Color("#9DB7D2"),
	"freeze": Color("#7FD8FF"),
	"confusion": Color("#F28AD0"),
	"fear": Color("#8C7AE6"),
	"trapped": Color("#C9A66B"),
	"dazed": Color("#F2B84B"),
	"soaked": Color("#4A90D9"),
	"sprouting": Color("#7FCB6B"),
	"protect": Color("#5AA9FF"),
	"berry": Color("#F2873A"),
	"calm": Color("#9FE3C8"),
}
## Os efeitos que duram no corpo e no chão (board-battle/23).
const AURA_FLAME_CORE := Color("#FFE27A")
const AURA_STAR := Color("#FFE27A")
const AURA_SWEAT := Color("#BFE9FF")
const AURA_SHINE := Color("#FFFFFF")
## O desenho de cada marca no chão (board-battle/35).
const GROUND_FEATHER := Color("#FFFFFF")
const GROUND_FEATHER_SHAFT := Color("#9CC4BA")
const GROUND_WHIRL := Color("#E4FFF8")
const GROUND_WHIRL_DUST := Color("#4E9C8A")
const GROUND_THORN := Color("#4A2F1C")
const GROUND_THORN_LIGHT := Color("#B08A5A")
const GROUND_TIDE_WAVE := Color("#BFE6FF")
const GROUND_TIDE_SPARK := Color("#FFE45C")
const GROUND_MUD_BLOT := Color("#4A321E")
const GROUND_MUD := Color("#5E4128")
const GROUND_MUD_SHINE := Color("#A88560")
const GROUND_FROST := Color("#6FB3DE")
const GROUND_FROST_CORE := Color("#FFFFFF")
const GROUND_TOXIC := Color("#B565D9")
const GROUND_TOXIC_SHINE := Color("#E8C6F5")
const GROUND_TOXIC_VAPOR := Color("#C79BE0")
const GROUND_SAND_RING := Color("#9C7440")
const GROUND_SAND_GRAIN := Color("#6E5028")
const GROUND_STEM := Color("#3F7A2E")
const GROUND_PETALS: Array[Color] = [Color("#F7A8C8"), Color("#FFE27A"), Color("#FFFFFF")]
const GROUND_FLOWER_CORE := Color("#F2B33D")
const GROUND_GARDEN_SPARKLE := Color("#E9FFD9")
const GROUND_RIPPLE := Color("#DDF0FF")
const GROUND_HONEY := Color("#E8A33A")
const GROUND_HONEY_DARK := Color("#B8741E")
const GROUND_HONEY_SHINE := Color("#FFE9A8")
## A Semente e as raízes da captura (capture/03).
const CAPTURE_OUTLINE := Color("#1E1428")
const CAPTURE_ROOT := Color("#6E4A2E")
const CAPTURE_ROOT_LIGHT := Color("#A8784A")
const CAPTURE_DIRT := Color("#3D2A1EBF")
const CAPTURE_LEAF := Color("#4F9A3A")
const CAPTURE_LEAF_LIGHT := Color("#86CF5C")
const CAPTURE_PETAL := Color("#F58FB6")
const CAPTURE_PETAL_LIGHT := Color("#FFD0E2")
const CAPTURE_FLOWER_CORE := Color("#FFD75E")
const CAPTURE_GLOW := Color(1.3, 1.25, 1.0)
const CAPTURE_SEED: Dictionary[String, Color] = {
	"o": Color("#1E1428"), "a": Color("#D89A45"), "h": Color("#F3C977"), "d": Color("#9C6430"),
	"g": Color("#5AA83E"), "G": Color("#8BD45E"),
}

## O "!" e o "?" em cima do Ecobeast hostil (hostile-creatures/02) e o "!" das missões. A revisar.
const ALERT_OUTLINE := Color("#3A2210")
const ALERT_WARN_FILL := Color("#FFD23F")
const ALERT_WARN_SHADE := Color("#E39A1E")
const ALERT_CHASE_FILL := Color("#E8413A")
const ALERT_CHASE_SHADE := Color("#A8231E")
const ALERT_LOST_OUTLINE := Color("#2A2E3A")
const ALERT_LOST_FILL := Color("#E8EEF8")
const ALERT_LOST_SHADE := Color("#9AA4BC")
## Modulate de um painel tocável enquanto o dedo está nele: clareia, porque
## escurecer não aparece no fundo escuro.
const PRESSED_TINT := Color(1.25, 1.25, 1.25)

## A cor de cada grupo de passo na ferramenta Cenas do editor (story/06). A revisar.
const STORY_STEP_COLORS: Dictionary[String, Color] = {
	"talk": Color("#7C5CD6"),
	"choice": Color("#D6455C"),
	"mark": Color("#4A7BD1"),
	"actor": Color("#2E9E5B"),
	"camera": Color("#C27A1A"),
	"screen": Color("#5B7590"),
}
