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

	print("AI character package gate tests passed.")
	quit(0)
