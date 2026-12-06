extends Control

const ElementBadgeScene := preload("res://ui/components/element_badge.tscn")
const SkillRowScene := preload("res://screens/creature_details/skill_row.tscn")
const GeneRowScene := preload("res://screens/creature_details/gene_row.tscn")

const SKILL_SLOTS := 3
const GLOW_ALPHA := 0.55
const LIGHT_RANK_LUMINANCE := 0.3
const NO_ITEM := "Nenhum"
const MAX_LEVEL_TEXT := "Nível máximo"
const GENDERS: Dictionary[String, String] = {"male": "Macho", "female": "Fêmea", "none": "Sem gênero"}

var _uid: String = ""
var _rank_style: StyleBoxFlat

@onready var _glow: TextureRect = %Glow
@onready var _portrait: CreaturePortrait = %Portrait
@onready var _back_button: Button = %BackButton
@onready var _name_label: Label = %NameLabel
@onready var _rename_button: Button = %RenameButton
@onready var _level_label: Label = %LevelLabel
@onready var _badges: HBoxContainer = %Badges
@onready var _species_label: Label = %SpeciesLabel
@onready var _hp_bar: HpBar = %HpBar
@onready var _xp_bar: ProgressBar = %XpBar
@onready var _xp_label: Label = %XpLabel
@onready var _tabs: Array[Button] = [%ResumoTab, %AtributosTab, %GenesTab, %TecnicasTab]
@onready var _pages: Array[Control] = [%ResumoPage, %AtributosPage, %GenesPage, %TecnicasPage]
@onready var _description_label: Label = %DescriptionLabel
@onready var _temperament_label: Label = %TemperamentLabel
@onready var _trait_name_label: Label = %TraitNameLabel
@onready var _trait_description_label: Label = %TraitDescriptionLabel
@onready var _item_label: Label = %ItemLabel
@onready var _gender_label: Label = %GenderLabel
@onready var _radar: StatRadar = %Radar
@onready var _temperament_note: Label = %TemperamentNote
@onready var _genes_total_label: Label = %GenesTotalLabel
@onready var _rank_badge: PanelContainer = %RankBadge
@onready var _rank_label: Label = %RankLabel
@onready var _gene_rows: VBoxContainer = %GeneRows
@onready var _skill_rows: VBoxContainer = %SkillRows
@onready var _nickname_panel: NicknamePanel = %NicknamePanel
@onready var _release_button: Button = %ReleaseButton
@onready var _release_hint: Label = %ReleaseHint
@onready var _release_panel: ReleasePanel = %ReleasePanel


func setup(params: Dictionary) -> void:
	_uid = params.get("uid", "")


func _ready() -> void:
	_back_button.pressed.connect(Router.back)
	_rename_button.pressed.connect(_open_nickname_panel)
	_nickname_panel.save_pressed.connect(_save_nickname)
	_release_button.pressed.connect(_open_release_panel)
	_release_panel.release_pressed.connect(_release)
	for index: int in _tabs.size():
		_tabs[index].pressed.connect(_show_page.bind(index))
	for index: int in SKILL_SLOTS:
		_skill_rows.add_child(SkillRowScene.instantiate())
	for slug: String in StatBlock.SLUGS:
		_gene_rows.add_child(GeneRowScene.instantiate())
	_rank_style = (_rank_badge.get_theme_stylebox(&"panel") as StyleBoxFlat).duplicate()
	_rank_badge.add_theme_stylebox_override(&"panel", _rank_style)
	_show_page(0)
	Session.player_changed.connect(_refresh)
	_refresh()


func handle_back() -> bool:
	if _nickname_panel.visible:
		_nickname_panel.close()
		return true
	if _release_panel.visible:
		_release_panel.close()
		return true
	return false


func _show_page(current: int) -> void:
	for index: int in _pages.size():
		_pages[index].visible = index == current
		_tabs[index].theme_type_variation = &"" if index == current else &"OutlineButton"


func _creature() -> CreatureInstance:
	if Session.player == null:
		return null
	for creature: CreatureInstance in Session.player.party + Session.storage:
		if creature.uid == _uid:
			return creature
	return null


func _refresh() -> void:
	var creature := _creature()
	# Sem criatura só enquanto o Router troca de tela (a sessão caiu, por exemplo).
	if creature == null:
		return
	var species := GameData.get_species(creature.species_id)
	_show_identity(creature, species)
	_show_xp(creature)
	_show_summary(creature, species)
	_show_attributes(creature)
	_show_genes(creature)
	_show_skills(creature)
	_show_release(creature)


func _show_identity(creature: CreatureInstance, species: CreatureSpecies) -> void:
	_glow.texture = _glow_gradient(GameData.get_element(species.element_ids[0]).color)
	_portrait.set_species(species.id)
	_name_label.text = creature.display_name(species)
	_level_label.text = "Nv. %d" % creature.level
	_species_label.text = species.name
	_species_label.visible = not creature.nickname.is_empty()
	for badge: Node in _badges.get_children():
		_badges.remove_child(badge)
		badge.queue_free()
	for element_id: int in species.element_ids:
		var badge: ElementBadge = ElementBadgeScene.instantiate()
		badge.set_element(element_id)
		_badges.add_child(badge)
	_hp_bar.set_hp(creature.current_hp, creature.stats.hp)


func _glow_gradient(color: Color) -> GradientTexture2D:
	var clear := color
	clear.a = 0.0
	var center := color
	center.a = GLOW_ALPHA
	var gradient := Gradient.new()
	gradient.set_color(0, center)
	gradient.set_color(1, clear)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _show_xp(creature: CreatureInstance) -> void:
	if creature.next_level_xp < 0:
		_xp_bar.value = 1.0
		_xp_label.text = MAX_LEVEL_TEXT
		return
	var span := creature.next_level_xp - creature.level_xp
	_xp_bar.value = float(creature.current_xp - creature.level_xp) / span
	_xp_label.text = "faltam %d XP" % (creature.next_level_xp - creature.current_xp)


func _show_summary(creature: CreatureInstance, species: CreatureSpecies) -> void:
	var creature_trait := GameData.get_trait(creature.trait_id)
	_description_label.text = species.description
	_temperament_label.text = GameData.get_temperament(creature.temperament_id).name
	_trait_name_label.text = creature_trait.name
	_trait_description_label.text = creature_trait.description
	_item_label.text = NO_ITEM
	_gender_label.text = GENDERS[creature.gender]


func _show_attributes(creature: CreatureInstance) -> void:
	var temperament := GameData.get_temperament(creature.temperament_id)
	if temperament.is_neutral():
		_radar.set_stats(creature.stats, "", "")
		_temperament_note.text = "%s: sem efeito nos stats" % temperament.name
		return
	_radar.set_stats(creature.stats, temperament.increased_stat_slug, temperament.decreased_stat_slug)
	_temperament_note.text = "%s: +10%% em %s, −10%% em %s" % [
		temperament.name,
		GameData.get_row("stats", temperament.increased_stat_id)["short_name"],
		GameData.get_row("stats", temperament.decreased_stat_id)["short_name"],
	]


func _show_genes(creature: CreatureInstance) -> void:
	_genes_total_label.text = str(creature.genes_total)
	_rank_label.text = creature.genes_rank_name
	var color: Color = UiPalette.GENE_RANK_COLORS.get(creature.genes_rank_slug, UiPalette.SURFACE_RAISED)
	_rank_style.bg_color = color
	var is_light := color.get_luminance() > LIGHT_RANK_LUMINANCE
	_rank_label.add_theme_color_override(&"font_color", UiPalette.BACKGROUND if is_light else UiPalette.TEXT)
	for index: int in StatBlock.SLUGS.size():
		var slug: String = StatBlock.SLUGS[index]
		var short_name: String = GameData.get_row("stats", GameData.get_stat_id(slug))["short_name"]
		(_gene_rows.get_child(index) as GeneRow).set_gene(short_name, creature.genes.get_value(slug))


func _show_skills(creature: CreatureInstance) -> void:
	for index: int in SKILL_SLOTS:
		var row := _skill_rows.get_child(index) as SkillRow
		if index < creature.skills.size():
			row.set_skill(creature.skills[index])
		else:
			row.set_empty()


func _show_release(creature: CreatureInstance) -> void:
	var is_last := Session.player.party.size() == 1 and Session.player.party.has(creature)
	_release_button.disabled = is_last
	_release_hint.visible = is_last


func _open_nickname_panel() -> void:
	var creature := _creature()
	if creature != null:
		_nickname_panel.open(creature.nickname)


func _save_nickname(nickname: String) -> void:
	_nickname_panel.set_busy(true)
	var result: Result = await Session.set_nickname(_uid, nickname)
	_nickname_panel.set_busy(false)
	if result.ok:
		_nickname_panel.close()
	else:
		_nickname_panel.show_error(result.error)


func _open_release_panel() -> void:
	var creature := _creature()
	if creature != null:
		_release_panel.open(creature.display_name(GameData.get_species(creature.species_id)))


func _release() -> void:
	var creature := _creature()
	if creature != null and Session.player.party.has(creature) and not await LeagueGuard.confirm(self):
		_release_panel.close()
		return
	_release_panel.set_busy(true)
	var result: Result = await Session.release_creature(_uid)
	_release_panel.set_busy(false)
	if result.ok:
		_release_panel.close()
		Router.back()
	else:
		_release_panel.show_error(result.error)
