class_name TamerEditor
extends VBoxContainer

## O editor da aparência no padrão azul (.specs/tamer-appearance/06-blue-editor.md): as abas
## em ícone, o título da seção, as peças em miniatura e as cores em bolinhas. A tela Aparência
## e a criação por cima da ilha usam este componente, cada uma com a sua prévia.

signal changed(appearance: TamerAppearance)

const BODY_TAB := 0
## Da cabeça aos pés; um lugar que não está aqui vai para o fim, pela camada.
const SLOT_ORDER: Array[String] = ["face", "hair", "headwear", "top", "bottom", "shoes"]
## Nas miniaturas destes lugares o chapéu sai, para o rosto e o cabelo aparecerem.
const HATLESS_SLOTS: Array[String] = ["face", "hair"]
const TAB_HEIGHT := 80.0
const TAB_RADIUS := 20
const TAB_ICON := 42.0
const TAB_GLOW := 8
const HEADING_FONT := 19
const HEADING_VALUE_FONT := 22
const CARD_COLUMNS := 4
const CARD_HEIGHT := 172.0
const CARD_RADIUS := 20.0
const CARD_STEP := 5.0
const CARD_PADDING := 8.0
const CARD_FONT := 17
const CHECK := 30.0
const CHECK_FONT := 18
const SWATCH := 62.0
const SWATCH_COLUMNS := 8
const SWATCH_EDGE := 3
const SWATCH_RING := 5
const SWATCH_GLOW := 7
const GRID_GAP := 12
const SECTION_GAP := 14
const BOTTOM_ROOM := 24
const NONE_TEXT := "Nenhum"
const BODY_TEXT := "Corpo"
const SKIN_TITLE := "PELE"
const COLOR_TITLE := "COR"
const CHECK_TEXT := "✓"

var draft := TamerAppearance.standard()
## Os corpos de criança só aparecem ao vestir um NPC (village-crowd/02).
var allow_child_bodies := false
var _slots: Array[Dictionary] = []
## 0 é Corpo; os outros são o índice + 1 em `_slots`.
var _tab: int = BODY_TAB
var _tabs := HBoxContainer.new()
var _heading_title := Label.new()
var _heading_value := Label.new()
var _scroll := ScrollContainer.new()
var _options := VBoxContainer.new()


func _init() -> void:
	add_theme_constant_override(&"separation", SECTION_GAP)
	_tabs.add_theme_constant_override(&"separation", 8)
	add_child(_tabs)
	var heading := HBoxContainer.new()
	heading.mouse_filter = MOUSE_FILTER_IGNORE
	ShopStyle.text(_heading_title, HEADING_FONT, UiPalette.HUD_DIM)
	_heading_title.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(_heading_title)
	ShopStyle.text(_heading_value, HEADING_VALUE_FONT, UiPalette.HUD_BLUE_BRIGHT)
	heading.add_child(_heading_value)
	add_child(heading)
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_scroll)
	var room := MarginContainer.new()
	room.size_flags_horizontal = SIZE_EXPAND_FILL
	room.add_theme_constant_override(&"margin_bottom", BOTTOM_ROOM)
	room.add_theme_constant_override(&"margin_top", 4)
	_scroll.add_child(room)
	_options.size_flags_horizontal = SIZE_EXPAND_FILL
	_options.add_theme_constant_override(&"separation", SECTION_GAP)
	room.add_child(_options)


## Começa a editar uma cópia da aparência.
func open(appearance: TamerAppearance) -> void:
	draft = appearance.duplicate_appearance()
	_drop_unfit_parts()
	_tab = BODY_TAB
	_build_tabs()
	_wear_required()
	_fill_colors()
	_refresh()


## Sorteia o corpo (de adulto), a pele e, em cada lugar, uma peça (ou nada, se pode) e uma cor.
func randomize_look() -> void:
	var bodies: Array = GameData.get_rows("body_types").filter(func(body: Dictionary) -> bool: return not TamerSprite.is_child_body(body))
	if not bodies.is_empty():
		draft.body_type_id = bodies.pick_random()["id"]
	var skins := _palettes_of("skin")
	if not skins.is_empty():
		draft.skin_palette_id = skins.pick_random()["id"]
	draft.parts.clear()
	_build_tabs()
	for slot: Dictionary in _slots:
		var choices: Array = _parts_of(slot["id"])
		if not slot["required"]:
			choices.append({})
		var part: Dictionary = choices.pick_random()
		if part.is_empty():
			continue
		var palette_id := -1
		if slot["palette_kind"] != null:
			var palettes := _palettes_of(slot["palette_kind"])
			if not palettes.is_empty():
				palette_id = palettes.pick_random()["id"]
		draft.parts.append({"part_id": part["id"], "palette_id": palette_id})
	_wear_required()
	_refresh()


## Um lugar sem peça com arte para o corpo não vira aba (tamer-looks/07).
func _build_tabs() -> void:
	_slots.assign(GameData.get_rows("appearance_slots").filter(func(slot: Dictionary) -> bool: return not _parts_of(slot["id"]).is_empty()))
	_slots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _slot_rank(a) < _slot_rank(b))
	for child: Node in _tabs.get_children():
		_tabs.remove_child(child)
		child.queue_free()
	var keys: Array[String] = [TamerEditorIcons.BODY]
	for slot: Dictionary in _slots:
		keys.append(slot["slug"])
	for index: int in keys.size():
		var button := Button.new()
		button.custom_minimum_size.y = TAB_HEIGHT
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.focus_mode = FOCUS_NONE
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		button.tooltip_text = BODY_TEXT if index == BODY_TAB else _slots[index - 1]["name"]
		var icon := PixelArtRect.new()
		icon.texture = TamerEditorIcons.texture(keys[index])
		icon.side = TAB_ICON
		icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		button.add_child(icon)
		button.pressed.connect(_select_tab.bind(index))
		_tabs.add_child(button)
	_tab = mini(_tab, keys.size() - 1)


func _slot_rank(slot: Dictionary) -> int:
	var at := SLOT_ORDER.find(slot["slug"])
	return at if at >= 0 else SLOT_ORDER.size() + int(slot["layer"])


func _drop_unfit_parts() -> void:
	draft.parts.assign(draft.parts.filter(func(part: Dictionary) -> bool: return _fits(GameData.get_row("appearance_parts", part["part_id"]))))


func _select_tab(index: int) -> void:
	if index == _tab:
		return
	_tab = index
	_refresh()
	_scroll.scroll_vertical = 0


func _refresh() -> void:
	draft.parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _layer_of(a["part_id"]) < _layer_of(b["part_id"]))
	for index: int in _tabs.get_child_count():
		_paint_tab(_tabs.get_child(index) as Button, index == _tab)
	for child: Node in _options.get_children():
		_options.remove_child(child)
		child.queue_free()
	if _tab == BODY_TAB:
		_build_body_options()
	else:
		_build_slot_options(_slots[_tab - 1])
	changed.emit(draft)


func _build_body_options() -> void:
	_heading_title.text = BODY_TEXT.to_upper()
	_heading_value.text = GameData.get_row("body_types", draft.body_type_id).get("name", "")
	var cards: Array[Dictionary] = []
	for body: Dictionary in GameData.get_rows("body_types"):
		if TamerSprite.is_child_body(body) and not allow_child_bodies:
			continue
		var look := draft.duplicate_appearance()
		look.body_type_id = body["id"]
		cards.append({"label": body["name"], "look": look, "selected": body["id"] == draft.body_type_id, "action": _choose_body.bind(body["id"])})
	_options.add_child(_card_grid(cards, TamerEditorIcons.BODY))
	_options.add_child(_section_title(SKIN_TITLE))
	_options.add_child(_swatch_grid("skin", draft.skin_palette_id, _choose_skin))


func _build_slot_options(slot: Dictionary) -> void:
	var worn := _worn(slot["id"])
	_heading_title.text = String(slot["name"]).to_upper()
	_heading_value.text = GameData.get_row("appearance_parts", worn["part_id"]).get("name", "") if not worn.is_empty() else NONE_TEXT
	var cards: Array[Dictionary] = []
	if not slot["required"]:
		cards.append({"label": NONE_TEXT, "look": _look_with(slot, {}), "selected": worn.is_empty(), "action": _take_off.bind(slot["id"])})
	for part: Dictionary in _parts_of(slot["id"]):
		cards.append({"label": part["name"], "look": _look_with(slot, part), "selected": worn.get("part_id", -1) == part["id"], "action": _wear.bind(part)})
	_options.add_child(_card_grid(cards, slot["slug"]))
	var kind: Variant = slot["palette_kind"]
	if kind != null and not worn.is_empty():
		var slot_id: int = slot["id"]
		var choose := func(palette_id: int) -> void: _choose_color(palette_id, slot_id)
		_options.add_child(_section_title(COLOR_TITLE))
		_options.add_child(_swatch_grid(kind, worn["palette_id"], choose))


## O rascunho com a peça no lugar (ou sem nada), na cor que o lugar já tem.
func _look_with(slot: Dictionary, part: Dictionary) -> TamerAppearance:
	var look := draft.duplicate_appearance()
	var palette_id: int = _worn(slot["id"]).get("palette_id", -1)
	var hatless := HATLESS_SLOTS.has(slot["slug"])
	look.parts.assign(look.parts.filter(func(worn: Dictionary) -> bool:
		var other := _slot(_slot_id_of(worn["part_id"]))
		return other.get("id", -1) != slot["id"] and not (hatless and other.get("slug", "") == TamerSprite.HEADWEAR_SLOT)))
	if not part.is_empty():
		if palette_id <= 0 and slot["palette_kind"] != null:
			palette_id = _default_palette(slot["palette_kind"], slot["id"])
		look.parts.append({"part_id": part["id"], "palette_id": palette_id})
		look.parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _layer_of(a["part_id"]) < _layer_of(b["part_id"]))
	return look


func _section_title(text: String) -> Label:
	var label := Label.new()
	ShopStyle.text(label, HEADING_FONT, UiPalette.HUD_DIM)
	label.text = text
	return label


func _card_grid(cards: Array[Dictionary], region: String) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = CARD_COLUMNS
	grid.add_theme_constant_override(&"h_separation", GRID_GAP)
	grid.add_theme_constant_override(&"v_separation", GRID_GAP)
	for card: Dictionary in cards:
		grid.add_child(_card(card, region))
	return grid


func _card(card: Dictionary, region: String) -> Button:
	var on: bool = card["selected"]
	var button := Button.new()
	button.custom_minimum_size.y = CARD_HEIGHT
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	var ring := UiPalette.HUD_BLUE_BRIGHT if on else UiPalette.HUD_BLUE
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	if on:
		body = [UiPalette.HUD_BLUE, UiPalette.HUD_SHOWCASE]
	var normal := ShopStyle.card_box(ring, body, CARD_RADIUS, CARD_STEP)
	var pressed := ShopStyle.card_box(ring, body, CARD_RADIUS, CARD_STEP)
	pressed.shift = Vector2(0, 2)
	ShopStyle.style_button(button, normal, pressed)
	button.pressed.connect(card["action"])
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 2)
	column.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	column.offset_left = CARD_PADDING
	column.offset_right = -CARD_PADDING
	column.offset_top = CARD_PADDING
	column.offset_bottom = -CARD_PADDING - CARD_STEP
	button.add_child(column)
	var thumb := TamerPartThumb.new()
	thumb.size_flags_vertical = SIZE_EXPAND_FILL
	thumb.set_look(card["look"], region)
	column.add_child(thumb)
	var label := Label.new()
	ShopStyle.text(label, CARD_FONT, Color.WHITE if on else UiPalette.HUD_ICE, not on)
	label.text = card["label"]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(label)
	if on:
		button.add_child(_check())
	return button


## O selo redondo do "✓" no canto de cima do cartão escolhido.
func _check() -> Control:
	var seal := PanelContainer.new()
	seal.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_BRIGHT
	style.border_color = UiPalette.HUD_NAVY_DEEP
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(CHECK / 2.0))
	style.anti_aliasing = true
	seal.add_theme_stylebox_override(&"panel", style)
	var mark := Label.new()
	ShopStyle.text(mark, CHECK_FONT, Color.WHITE)
	mark.text = CHECK_TEXT
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal.add_child(mark)
	seal.set_anchors_preset(PRESET_TOP_RIGHT)
	seal.offset_left = -CHECK - 4.0
	seal.offset_right = -4.0
	seal.offset_top = 4.0
	seal.offset_bottom = CHECK + 4.0
	return seal


func _paint_tab(tab: Button, on: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_BRIGHT if on else UiPalette.HUD_BLUE_DISC
	style.border_color = UiPalette.HUD_ICE if on else UiPalette.HUD_BLUE
	style.set_border_width_all(2)
	style.set_corner_radius_all(TAB_RADIUS)
	style.anti_aliasing = true
	if on:
		style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, UiPalette.HUD_GLOW_ALPHA)
		style.shadow_size = TAB_GLOW
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		tab.add_theme_stylebox_override(state, style)


func _swatch_grid(kind: String, selected_id: int, choose: Callable) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = SWATCH_COLUMNS
	grid.add_theme_constant_override(&"h_separation", GRID_GAP)
	grid.add_theme_constant_override(&"v_separation", GRID_GAP)
	for palette: Dictionary in _palettes_of(kind):
		var on: bool = palette["id"] == selected_id
		var swatch := Button.new()
		swatch.custom_minimum_size = Vector2(SWATCH, SWATCH)
		swatch.tooltip_text = palette["name"]
		swatch.focus_mode = FOCUS_NONE
		swatch.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		var style := StyleBoxFlat.new()
		style.bg_color = Color.html(palette["color2_hex"])
		style.set_corner_radius_all(roundi(SWATCH / 2.0))
		style.anti_aliasing = true
		style.border_color = Color.WHITE if on else UiPalette.HUD_NAVY_DEEP
		style.set_border_width_all(SWATCH_RING if on else SWATCH_EDGE)
		if on:
			style.shadow_color = Color(Color.WHITE, UiPalette.HUD_GLOW_ALPHA)
			style.shadow_size = SWATCH_GLOW
		for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
			swatch.add_theme_stylebox_override(state, style)
		swatch.pressed.connect(choose.bind(palette["id"]))
		grid.add_child(swatch)
	return grid


# --- escolhas ----------------------------------------------------------------

func _choose_body(body_id: int) -> void:
	draft.body_type_id = body_id
	_drop_unfit_parts()
	_build_tabs()
	_wear_required()
	_refresh()


func _wear_required() -> void:
	for slot: Dictionary in _slots:
		if slot["required"] and _worn(slot["id"]).is_empty():
			var choices := _parts_of(slot["id"])
			if not choices.is_empty():
				_wear(choices[0], false)


func _choose_skin(palette_id: int) -> void:
	draft.skin_palette_id = palette_id
	_refresh()


func _wear(part: Dictionary, refresh: bool = true) -> void:
	var slot := _slot(part["appearance_slot_id"])
	var palette_id := -1
	var kind: Variant = slot.get("palette_kind")
	if kind != null:
		palette_id = _worn(slot["id"]).get("palette_id", -1)
		if palette_id <= 0:
			palette_id = _default_palette(kind, slot["id"])
	_take_off(slot["id"], false)
	draft.parts.append({"part_id": part["id"], "palette_id": palette_id})
	if refresh:
		_refresh()


## A peça de um lugar com cor que veio sem cor ganha a cor padrão (tamer-looks/08).
func _fill_colors() -> void:
	for part: Dictionary in draft.parts:
		var slot := _slot(_slot_id_of(part["part_id"]))
		var kind: Variant = slot.get("palette_kind")
		if kind != null and int(part["palette_id"]) <= 0:
			part["palette_id"] = _default_palette(kind, slot["id"])


## A cor de outra peça vestida do mesmo tipo (o rosto pega a do cabelo), ou a primeira do tipo.
func _default_palette(kind: String, slot_id: int) -> int:
	for part: Dictionary in draft.parts:
		var other := _slot(_slot_id_of(part["part_id"]))
		if other.get("id", slot_id) != slot_id and other.get("palette_kind") == kind and int(part["palette_id"]) > 0:
			return int(part["palette_id"])
	var palettes := _palettes_of(kind)
	return palettes[0]["id"] if not palettes.is_empty() else -1


func _take_off(slot_id: int, refresh: bool = true) -> void:
	draft.parts.assign(draft.parts.filter(func(part: Dictionary) -> bool: return _slot_id_of(part["part_id"]) != slot_id))
	if refresh:
		_refresh()


func _choose_color(palette_id: int, slot_id: int) -> void:
	for part: Dictionary in draft.parts:
		if _slot_id_of(part["part_id"]) == slot_id:
			part["palette_id"] = palette_id
	_refresh()


# --- catálogo ----------------------------------------------------------------

func _worn(slot_id: int) -> Dictionary:
	for part: Dictionary in draft.parts:
		if _slot_id_of(part["part_id"]) == slot_id:
			return part
	return {}


func _parts_of(slot_id: int) -> Array[Dictionary]:
	var parts: Array[Dictionary] = []
	for part: Dictionary in GameData.get_rows("appearance_parts"):
		if part["appearance_slot_id"] == slot_id and _fits(part):
			parts.append(part)
	return parts


## A peça aparece só com a folha do tamanho do corpo: a criança não mostra as peças só de
## adulto (tamer-looks/02), e o adulto não mostra as que foram para o backup (tamer-looks/07).
func _fits(part: Dictionary) -> bool:
	if part.is_empty() or not TamerSprite.part_fits(part, draft.body_type_id):
		return false
	var body := GameData.get_row("body_types", draft.body_type_id)
	var folder := TamerSprite.CHILD_PART_FOLDER if TamerSprite.is_child_body(body) else TamerSprite.PART_FOLDER
	return TamerSprite.frames_for(folder % part["slug"]) != null


func _palettes_of(kind: String) -> Array[Dictionary]:
	var palettes: Array[Dictionary] = []
	for palette: Dictionary in GameData.get_rows("palettes"):
		if palette["kind"] == kind:
			palettes.append(palette)
	return palettes


func _slot(slot_id: int) -> Dictionary:
	for slot: Dictionary in _slots:
		if slot["id"] == slot_id:
			return slot
	return {}


func _slot_id_of(part_id: int) -> int:
	return GameData.get_row("appearance_parts", part_id).get("appearance_slot_id", -1)


func _layer_of(part_id: int) -> int:
	return _slot(_slot_id_of(part_id)).get("layer", 0)
