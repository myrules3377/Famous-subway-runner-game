extends Node
## Versioned JSON profile storage with a backup recovery path.

const SAVE_PATH := "user://profile.json"
const TEMP_PATH := "user://profile.tmp"
const BACKUP_PATH := "user://profile.bak"
const SAVE_VERSION := 1

func save_profile(profile: Dictionary) -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"profile": profile
	}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Cannot open temporary save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	file.close()

	var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(backup_absolute)
		var backup_error := DirAccess.rename_absolute(save_absolute, backup_absolute)
		if backup_error != OK:
			push_error("Could not rotate save backup: %s" % error_string(backup_error))
			return false
	var rename_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
	if rename_error != OK:
		if FileAccess.file_exists(BACKUP_PATH) and not FileAccess.file_exists(SAVE_PATH):
			DirAccess.rename_absolute(backup_absolute, save_absolute)
		push_error("Could not commit save file: %s" % error_string(rename_error))
		return false
	return true

func load_profile() -> Dictionary:
	var main_data := _read_save(SAVE_PATH)
	if not main_data.is_empty():
		return main_data
	var backup_data := _read_save(BACKUP_PATH)
	if not backup_data.is_empty():
		push_warning("Primary profile was invalid; restored data from backup.")
		return backup_data
	return {
		"best_score": 0,
		"total_coins": 0,
		"runs_completed": 0
	}

func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	if int(parsed.get("version", -1)) != SAVE_VERSION:
		return {}
	var profile: Variant = parsed.get("profile", {})
	if typeof(profile) != TYPE_DICTIONARY:
		return {}
	return profile.duplicate(true)
