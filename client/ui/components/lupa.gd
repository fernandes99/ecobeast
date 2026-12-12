class_name Lupa

const NAME := "Lupa"
const VOICE_SLUG := "high"
const PORTRAITS: Dictionary[StringName, Texture2D] = {
	&"neutral": preload("res://assets/characters/lupa/neutral.png"),
	&"happy": preload("res://assets/characters/lupa/happy.png"),
	&"explaining": preload("res://assets/characters/lupa/explaining.png"),
	&"curious": preload("res://assets/characters/lupa/curious.png"),
	&"surprised": preload("res://assets/characters/lupa/surprised.png"),
}


static func portrait(expression: StringName) -> Texture2D:
	return PORTRAITS.get(expression, PORTRAITS[&"neutral"])


static func say(panel: TamerGreetingPanel, text: String, expression: StringName) -> void:
	panel.say(text, GameData.voice_by_slug(VOICE_SLUG), NAME, portrait(expression))
