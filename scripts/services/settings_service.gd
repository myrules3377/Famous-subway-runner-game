extends Node
## Local settings with safe defaults and a single change notification.

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULTS := {
	"audio": {"master_volume": 1.0, "music_volume": 0.8, "sfx_volume": 1.0},
	"gameplay": {"vibration": true, "left_handed": false},
	"graphics": {"quality": 1, "target_fps": 60}
}

var _config := ConfigFile.new()

func _ready() -> void:
	var error := _config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Settings could not be loaded; defaults will be used.")

func get_setting(section: String, key: String, default_value: Variant = null) -> Variant:
	var fallback: Variant = default_value
	if fallback == null:
		fallback = DEFAULTS.get(section, {}).get(key)
	return _config.get_value(section, key, fallback)

func set_setting(section: String, key: String, value: Variant) -> bool:
	if section == "audio" and key.ends_with("volume"):
		value = clampf(float(value), 0.0, 1.0)
	elif section == "graphics" and key == "quality":
		value = clampi(int(value), 0, 2)
	elif section == "graphics" and key == "target_fps":
		value = clampi(int(value), 30, 120)
	_config.set_value(section, key, value)
	var error := _config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Could not save settings: %s" % error_string(error))
		return false
	EventBus.settings_changed.emit(StringName("%s.%s" % [section, key]), value)
	return true
