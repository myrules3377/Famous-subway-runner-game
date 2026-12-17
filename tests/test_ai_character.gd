extends SceneTree

const AI_SERVICE = preload("res://scripts/services/ai_character_service.gd")

func _initialize() -> void:
	var rejected := AI_SERVICE.validate_manifest({
		"status": "research",
		"license_verified": false,
		"commercial_use_allowed": false
	})
	assert(not rejected.is_empty(), "Unverified model must be rejected.")

	var accepted_shape := AI_SERVICE.validate_manifest({
		"status": "ready",
		"license_verified": true,
		"commercial_use_allowed": true,
		"model_url": "https://example.com/model.zip",
		"sha256": "a".repeat(64),
		"runtime_adapter": "godot_android",
		"version": "1.0.0"
	})
	assert(accepted_shape.is_empty(), "A fully verified manifest should pass validation.")

	var unsafe_url := AI_SERVICE.validate_manifest({
		"status": "ready",
		"license_verified": true,
		"commercial_use_allowed": true,
		"model_url": "http://example.com/model.zip",
		"sha256": "a".repeat(64),
		"runtime_adapter": "godot_android",
		"version": "1.0.0"
	})
	assert(not unsafe_url.is_empty(), "Non-HTTPS model URLs must be rejected.")

	var safe_archive := AI_SERVICE.validate_archive_entries(PackedStringArray(["weights/model.bin", "config.json"]))
	assert(safe_archive.is_empty(), "Normal model archive paths should be accepted.")
	var traversal_archive := AI_SERVICE.validate_archive_entries(PackedStringArray(["weights/../../outside.bin"]))
	assert(not traversal_archive.is_empty(), "Archive path traversal must be rejected.")
	var absolute_archive := AI_SERVICE.validate_archive_entries(PackedStringArray(["/system/model.bin"]))
	assert(not absolute_archive.is_empty(), "Absolute archive paths must be rejected.")
	var empty_archive := AI_SERVICE.validate_archive_entries(PackedStringArray())
	assert(not empty_archive.is_empty(), "Empty model archives must be rejected.")

	print("AI character package gate tests passed.")
	quit(0)
