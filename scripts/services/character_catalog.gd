extends Node
## Offline catalog of 50 original procedural runner characters.
## Selection is stored locally through the existing profile save service.

signal character_selected(character_id: int)

const CHARACTER_COUNT := 50
const PROFILE_KEY := "selected_character"
var selected_id: int = 0

func _ready() -> void:
	var profile: Dictionary = SaveService.load_profile()
	selected_id = clampi(int(profile.get(PROFILE_KEY, 0)), 0, CHARACTER_COUNT - 1)

func select_character(character_id: int) -> bool:
	if character_id < 0 or character_id >= CHARACTER_COUNT:
		return false
	selected_id = character_id
	var profile: Dictionary = SaveService.load_profile()
	profile[PROFILE_KEY] = selected_id
	if not SaveService.save_profile(profile):
		return false
	character_selected.emit(selected_id)
	return true

func get_character_name(character_id: int) -> String:
	if character_id < 0 or character_id >= CHARACTER_COUNT:
		return "Unknown Runner"
	return "Nexus Runner %02d" % (character_id + 1)

func get_character_count() -> int:
	return CHARACTER_COUNT
