extends Control
## O Perfil azul (.specs/hub-start/30-profile-screen.md): o título fixo e, numa página que rola,
## o cartão do Domador com o parceiro, os 4 destaques, as insígnias e os números por pílula, com
## o rodapé do Voltar e da Aparência. Tocar nas insígnias abre o Estojo.

const SPHERE := preload("res://assets/items/bond_sphere.png")
const SWORDS := preload("res://assets/ui/hud_icons/swords.png")
const COIN := preload("res://assets/ui/hud_icons/coin_pixel.png")
const PHASE_ICON := "res://assets/ui/hud_icons/phase_%s.png"

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
const GAP := 26
const SECTION_GAP := 12
const TILE_GAP := 12
const PILL_GAP := 10
const BLEED := 4
const FADE := 60.0
const FOOTER_GAP := 16.0
const BOTTOM_ROOM := 24.0
const STRIP_COLUMNS := 6
const STRIP_GAP := 12
const RING := 196.0
const MINI_FONT := 32
const MINI_LABEL_FONT := 19
const SUB_GAP := 18
const ELEMENT_ICON := 34
const ELEMENT_BAR := 16.0
const ELEMENT_NAME := 116.0
const PHASE_ICON_SIZE := 48.0
const PHASE_FONT := 26
const PHASE_LABEL_FONT := 16
const ERROR_FONT := 22
const EMPTY_FONT := 21
const LOADING_TEXT := "…"
const NONE_TEXT := "—"
const PILLS: Array[String] = ["Luta", "Captura", "Mapa", "Geral"]
const BADGES_TITLE := "INSÍGNIAS"
const STATS_TITLE := "ESTATÍSTICAS"
const NO_ARENAS := "As Arenas aparecem quando o Arquipélago abrir."

var _codex: Codex = null
var _counters: PlayerCounters = null
var _badges: ArenaBadges = null
var _error := ""
var _page := 0

var _title := Label.new()
var _scroll := ScrollContainer.new()
var _column := VBoxContainer.new()
var _fade := TextureRect.new()
var _hero := ProfileHeroCard.new()
var _tiles: Array[Label] = []
var _badges_heading := HBoxContainer.new()
var _badges_card: PanelContainer = null
var _pills: Array[Button] = []
var _stats_card: PanelContainer = null
var _footer := HudFooter.new()
var _case_panel := BadgeCasePanel.new()


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Perfil"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_build_page()
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_footer.back.pressed.connect(Router.back)
	_footer.add_button("Aparência").pressed.connect(Router.push.bind(&"appearance"))
	add_child(_footer)
	add_child(_case_panel)
	resized.connect(_layout)
	Session.player_changed.connect(_refresh_player)
	_refresh_player()
	_show_page(0)
	_load()
	_load_badges()
	_load_glory()
	_layout()


func handle_back() -> bool:
	if _case_panel.visible:
		_case_panel.close_panel()
		return true
	return false


# --- Montagem ---


func _build_page() -> void:
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", roundi(BOTTOM_ROOM))
	_column.size_flags_horizontal = SIZE_EXPAND_FILL
	_column.add_theme_constant_override(&"separation", GAP)
	bleed.add_child(_column)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_column.add_child(_hero)
	_column.add_child(_build_tiles())
	_column.add_child(_build_badges())
	_column.add_child(_build_stats())


func _build_tiles() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", TILE_GAP)
	var icons: Array[Control] = [
		ProfileStyle.picture(SWORDS, 0.0),
		ProfileStyle.picture(SPHERE, 0.0, true),
		ProfileStyle.book_icon(),
		ProfileStyle.clock_icon(),
	]
	var titles: Array[String] = ["Vitórias", "Capturas", "Bestiário", "Tempo"]
	for index: int in icons.size():
		var parts := ProfileStyle.tile(icons[index], titles[index])
		row.add_child(parts[0])
		_tiles.append(parts[1] as Label)
	return row


func _build_badges() -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override(&"separation", SECTION_GAP)
	_badges_heading = ProfileStyle.heading(BADGES_TITLE)
	section.add_child(_badges_heading)
	_badges_card = ProfileStyle.card()
	var tap := Button.new()
	tap.flat = true
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		tap.add_theme_stylebox_override(state, empty)
	tap.focus_mode = FOCUS_NONE
	tap.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	tap.pressed.connect(_open_case)
	tap.button_down.connect(func() -> void: _badges_card.modulate = UiPalette.PRESSED_TINT)
	tap.button_up.connect(func() -> void: _badges_card.modulate = Color.WHITE)
	_badges_card.add_child(tap)
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.add_theme_constant_override(&"separation", SUB_GAP)
	body.add_child(ProfileStyle.label(LOADING_TEXT, EMPTY_FONT, UiPalette.HUD_DIM, true))
	_badges_card.add_child(body)
	section.add_child(_badges_card)
	return section


func _build_stats() -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override(&"separation", SECTION_GAP + 4)
	section.add_child(ProfileStyle.heading(STATS_TITLE))
	var pills := HBoxContainer.new()
	pills.add_theme_constant_override(&"separation", PILL_GAP)
	for index: int in PILLS.size():
		var pill := Button.new()
		pill.text = PILLS[index]
		ProfileStyle.build_pill(pill)
		pill.pressed.connect(_show_page.bind(index))
		pills.add_child(pill)
		_pills.append(pill)
	section.add_child(pills)
	_stats_card = ProfileStyle.card()
	_stats_card.add_child(VBoxContainer.new())
	section.add_child(_stats_card)
	return section


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var y := top + BAR + 8.0
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var list := Rect2(SIDE - BLEED, y, size.x - SIDE * 2.0 + BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, list)
	_place(_fade, Rect2(list.position.x, list.end.y - FADE, list.size.x, FADE))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Dados ---


func _refresh_player() -> void:
	var player := Session.player
	if player == null:
		return
	_hero.set_player(player)
	if _counters != null and _page == 3:
		_fill_stats()


func _load() -> void:
	var results: Array[Result] = [await Session.load_counters(), await Session.load_codex()]
	if not is_inside_tree():
		return
	for result: Result in results:
		if not result.ok:
			_error = result.error
			for label: Label in _tiles:
				label.text = NONE_TEXT
			_fill_stats()
			return
	_counters = results[0].data as PlayerCounters
	_codex = results[1].data as Codex
	_hero.set_since("Domador desde %s" % _date_text(_counters.created_at))
	_hero.set_partner(_counters.partner_species_id, _counters.partner_battles)
	_tiles[0].text = _number(_wins())
	_tiles[1].text = _number(_value("captures"))
	_tiles[2].text = "%d/%d" % [_codex.caught_count(), GameData.get_all_species().size()]
	_tiles[2].add_theme_font_size_override(&"font_size", ProfileStyle.TILE_SMALL_FONT)
	_tiles[3].text = _short_time(_value("play_seconds"))
	_fill_stats()


func _load_badges() -> void:
	var result: Result = await Session.load_badges()
	if not is_inside_tree() or not result.ok:
		return
	_badges = result.data as ArenaBadges
	_hero.set_champion(bool(_badges.league.get("champion", false)))
	_fill_badges()


func _load_glory() -> void:
	var result: Result = await Session.load_ranked()
	if not is_inside_tree() or not result.ok:
		return
	_hero.set_glory((result.data as RankedProfile).glory)


func _open_case() -> void:
	if _badges != null and not _badges.arenas.is_empty():
		_case_panel.open(_badges)


func _fill_badges() -> void:
	var old := _badges_heading
	_badges_heading = ProfileStyle.heading(BADGES_TITLE, "%d de %d ›" % [_badges.badges, _badges.league_badges])
	old.add_sibling(_badges_heading)
	old.queue_free()
	var body := _badges_card.get_child(1) as VBoxContainer
	for child: Node in body.get_children():
		body.remove_child(child)
		child.queue_free()
	var cells := BadgeCasePanel.cells(_badges)
	if cells.is_empty():
		var empty := ProfileStyle.label(NO_ARENAS, EMPTY_FONT, UiPalette.HUD_DIM, true)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(empty)
		return
	var grid := GridContainer.new()
	grid.columns = STRIP_COLUMNS
	grid.mouse_filter = MOUSE_FILTER_IGNORE
	grid.add_theme_constant_override(&"h_separation", STRIP_GAP)
	grid.add_theme_constant_override(&"v_separation", STRIP_GAP)
	var width := size.x - SIDE * 2.0 - ProfileStyle.PADDING * 2.0
	var side := floorf((width - STRIP_GAP * (STRIP_COLUMNS - 1)) / STRIP_COLUMNS)
	for cell: Dictionary in cells:
		grid.add_child(BadgeCasePanel.badge(cell, side))
	body.add_child(grid)
	body.add_child(BadgeCasePanel.progress(_badges, MINI_LABEL_FONT + 2))


# --- Números ---


func _show_page(index: int) -> void:
	_page = index
	for pill_index: int in _pills.size():
		ProfileStyle.paint_pill(_pills[pill_index], pill_index == index)
	_fill_stats()


func _fill_stats() -> void:
	var old := _stats_card.get_child(0)
	_stats_card.remove_child(old)
	old.queue_free()
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.add_theme_constant_override(&"separation", 0)
	_stats_card.add_child(body)
	if not _error.is_empty():
		var message := ProfileStyle.label(_error, ERROR_FONT, UiPalette.HUD_DOWN, true)
		message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(message)
		return
	match _page:
		0:
			_fill_battle(body)
		1:
			_fill_capture(body)
		2:
			_fill_map(body)
		_:
			_fill_general(body)


func _fill_battle(body: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 26)
	var rate := _win_ratio()
	row.add_child(ProfileStyle.ring(maxf(rate, 0.0), _win_rate(), "de vitórias", RING))
	var column := VBoxContainer.new()
	column.size_flags_horizontal = SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 10)
	var lines: Array[Control] = [
		_mini("Contra selvagens", _number(_value("wins_wild")), Color.WHITE),
		_mini("Contra Domadores", _number(_value("wins_tamer")), Color.WHITE),
		_mini("Derrotas", _number(_value("defeats")), UiPalette.HUD_DOWN),
	]
	for index: int in lines.size():
		if index > 0:
			column.add_child(ProfileStyle.rule())
		column.add_child(lines[index])
	row.add_child(column)
	body.add_child(row)


func _mini(title: String, value: String, color: Color) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	var name_label := ProfileStyle.label(title, MINI_LABEL_FONT + 2, UiPalette.HUD_DIM, true)
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	name_label.size_flags_vertical = SIZE_SHRINK_CENTER
	line.add_child(name_label)
	line.add_child(ProfileStyle.label(value, MINI_FONT, color))
	return line


func _fill_capture(body: VBoxContainer) -> void:
	var lines: Array[Control] = [
		ProfileStyle.row("Capturas", _number(_value("captures"))),
		ProfileStyle.row("Sementes usadas", _number(_value("spheres_used"))),
		ProfileStyle.row("Na primeira Semente", _number(_value("captures_first_sphere"))),
		ProfileStyle.row("Espécies vistas", LOADING_TEXT if _codex == null else _number(_codex.seen_count())),
		ProfileStyle.row("Espécies capturadas", LOADING_TEXT if _codex == null else _number(_codex.caught_count())),
	]
	ProfileStyle.add_rows(body, lines)
	if _counters == null:
		return
	var by_element := _counters.by_subject(GameData.counter_id("captures_by_element"))
	if not by_element.is_empty():
		body.add_child(_spacer())
		body.add_child(ProfileStyle.heading("POR ELEMENTO"))
		body.add_child(_spacer(10))
		var most := 1
		for count: int in by_element.values():
			most = maxi(most, count)
		var bars := VBoxContainer.new()
		bars.mouse_filter = MOUSE_FILTER_IGNORE
		bars.add_theme_constant_override(&"separation", 12)
		for element: Element in GameData.get_elements():
			if by_element.has(element.id):
				bars.add_child(_element_bar(element, by_element[element.id], most))
		body.add_child(bars)
	var by_phase := _counters.by_subject(GameData.counter_id("captures_by_day_phase"))
	body.add_child(_spacer())
	body.add_child(ProfileStyle.heading("POR PARTE DO DIA"))
	body.add_child(_spacer(10))
	var phases := HBoxContainer.new()
	phases.mouse_filter = MOUSE_FILTER_IGNORE
	phases.add_theme_constant_override(&"separation", 8)
	for phase: DayPhase in GameData.get_day_phases():
		phases.add_child(_phase_cell(phase, by_phase.get(phase.id, 0)))
	body.add_child(phases)


func _element_bar(element: Element, count: int, most: int) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 12)
	var icon := ElementIcon.new()
	icon.icon_size = ELEMENT_ICON
	icon.set_element(element.id)
	line.add_child(icon)
	var name_label := ProfileStyle.label(element.name, MINI_LABEL_FONT, element.color)
	name_label.custom_minimum_size.x = ELEMENT_NAME
	name_label.size_flags_vertical = SIZE_SHRINK_CENTER
	line.add_child(name_label)
	line.add_child(ProfileStyle.bar(float(count) / most, element.color, ELEMENT_BAR))
	var value := ProfileStyle.label(_number(count), MINI_LABEL_FONT + 3, Color.WHITE)
	value.custom_minimum_size.x = 44
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.size_flags_vertical = SIZE_SHRINK_CENTER
	line.add_child(value)
	return line


func _phase_cell(phase: DayPhase, count: int) -> VBoxContainer:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = SIZE_EXPAND_FILL
	cell.mouse_filter = MOUSE_FILTER_IGNORE
	cell.add_theme_constant_override(&"separation", 2)
	var path := PHASE_ICON % phase.slug
	if ResourceLoader.exists(path):
		cell.add_child(ProfileStyle.picture(load(path) as Texture2D, PHASE_ICON_SIZE))
	var value := ProfileStyle.label(_number(count), PHASE_FONT, Color.WHITE if count > 0 else UiPalette.HUD_DIM)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(value)
	var name_label := ProfileStyle.label(phase.name, PHASE_LABEL_FONT, UiPalette.HUD_DIM, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cell.add_child(name_label)
	return cell


func _fill_map(body: VBoxContainer) -> void:
	var walked := 0
	var total := 0
	if _counters != null:
		walked = _counters.by_subject(GameData.counter_id("biome_hexes")).size()
		total = _counters.walkable_biomes
	var lines: Array[Control] = [
		ProfileStyle.row("Hexágonos andados", _number(_value("hexes_walked"))),
		ProfileStyle.row("Mapas explorados", _number(_value("maps_explored"))),
		ProfileStyle.row("Biomas pisados", LOADING_TEXT if _counters == null else "%d de %d" % [walked, total]),
	]
	ProfileStyle.add_rows(body, lines)
	body.add_child(_spacer(6))
	body.add_child(ProfileStyle.bar(float(walked) / maxi(total, 1), UiPalette.HUD_UP))


func _fill_general(body: VBoxContainer) -> void:
	var player := Session.player
	var lines: Array[Control] = [
		ProfileStyle.row("Tempo jogado", _long_time(_value("play_seconds"))),
		ProfileStyle.row("Dias jogados", _number(_value("play_days"))),
		ProfileStyle.row("Dias seguidos", _number(_value("play_streak"))),
		ProfileStyle.row("XP dos Ecobeasts", _number(_value("xp_gained"))),
		ProfileStyle.row("Moedas", NumberFormat.thousands(player.coins) if player != null else LOADING_TEXT, ProfileStyle.picture(COIN, 0.0), UiPalette.HUD_GOLD),
		ProfileStyle.row("Moedas ganhas", _number(_value("coins_earned"))),
		ProfileStyle.row("Moedas gastas", _number(_value("coins_spent"))),
		ProfileStyle.row("Curas no Refúgio", _number(_value("heals"))),
	]
	ProfileStyle.add_rows(body, lines)


func _spacer(height := 22) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	return gap


## -1 enquanto os contadores não chegaram.
func _value(slug: String) -> int:
	if _counters == null:
		return -1
	return _counters.value(GameData.counter_id(slug))


func _number(value: int) -> String:
	return LOADING_TEXT if value < 0 else NumberFormat.thousands(value)


func _wins() -> int:
	if _counters == null:
		return -1
	return _value("wins_wild") + _value("wins_tamer")


## -1 sem luta ou enquanto os contadores não chegaram.
func _win_ratio() -> float:
	if _counters == null:
		return -1.0
	var played := _wins() + _value("defeats")
	return -1.0 if played == 0 else float(_wins()) / played


func _win_rate() -> String:
	if _counters == null:
		return LOADING_TEXT
	var ratio := _win_ratio()
	return NONE_TEXT if ratio < 0.0 else "%d%%" % roundi(100.0 * ratio)


func _short_time(seconds: int) -> String:
	if seconds < 0:
		return LOADING_TEXT
	var minutes := floori(seconds / 60.0)
	return "%dh" % floori(minutes / 60.0) if minutes >= 60 else "%dmin" % minutes


func _long_time(seconds: int) -> String:
	if seconds < 0:
		return LOADING_TEXT
	var minutes := floori(seconds / 60.0)
	if minutes < 60:
		return "%dmin" % minutes
	return "%dh %dmin" % [floori(minutes / 60.0), minutes % 60]


func _date_text(iso: String) -> String:
	if iso.is_empty():
		return NONE_TEXT
	var unix := Time.get_unix_time_from_datetime_string(iso)
	unix += Time.get_time_zone_from_system().get("bias", 0) * 60
	var date := Time.get_date_dict_from_unix_time(unix)
	return "%02d/%02d/%04d" % [date["day"], date["month"], date["year"]]
