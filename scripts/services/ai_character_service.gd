extends Node
## Downloads a separately licensed AI model package. Inference is deliberately gated
## until a compatible Android runtime adapter is present in the project.

signal status_changed(state: String, message: String, progress: float)

enum State { IDLE, CHECKING, AVAILABLE, DOWNLOADING, VERIFYING, PACKAGE_READY, RUNTIME_PENDING, ERROR }

const MANIFEST_URL := "https://raw.githubusercontent.com/myrules3377/Famous-subway-runner-game/godot-phase-03-5-ai-character/ai/model_manifest.json"
const MODEL_DIR := "user://ai_models"
const PACKAGE_PATH := "user://ai_models/character_model.zip"

var current_state: State = State.IDLE
var _manifest_request: HTTPRequest
var _package_request: HTTPRequest
var _manifest: Dictionary = {}

func _ready() -> void:
	_manifest_request = HTTPRequest.new()
	_manifest_request.timeout = 30.0
	add_child(_manifest_request)
	_manifest_request.request_completed.connect(_on_manifest_completed)
	_package_request = HTTPRequest.new()
	_package_request.timeout = 180.0
	add_child(_package_request)
	_package_request.request_completed.connect(_on_package_completed)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MODEL_DIR))

func check_model() -> void:
	if _manifest_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	current_state = State.CHECKING
	status_changed.emit("checking", "Checking the official AI model package…", 0.0)
	var error := _manifest_request.request(MANIFEST_URL)
	if error != OK:
		_fail("Could not start the model check. Please try again.")

func _on_manifest_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_fail("Model information could not be reached. The game itself still works offline.")
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		_fail("The model information is not valid JSON.")
		return
	_manifest = parsed
	var validation_error := validate_manifest(_manifest)
	if not validation_error.is_empty():
		current_state = State.AVAILABLE
		status_changed.emit("not_ready", validation_error, 0.0)
		return
	current_state = State.AVAILABLE
	status_changed.emit("available", "A verified model package is available.", 0.0)

func download_model() -> void:
	if _manifest.is_empty():
		_fail("Check model availability first.")
		return
	var validation_error := validate_manifest(_manifest)
	if not validation_error.is_empty():
		_fail(validation_error)
		return
	current_state = State.DOWNLOADING
	status_changed.emit("downloading", "Downloading the AI model package…", 0.0)
	_package_request.download_file = PACKAGE_PATH
	var error := _package_request.request(str(_manifest["model_url"]))
	if error != OK:
		_package_request.download_file = ""
		_fail("Could not start the model download.")

func _on_package_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_package_request.download_file = ""
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		_fail("The model download failed. You can continue playing without it.")
		return
	current_state = State.VERIFYING
	status_changed.emit("verifying", "Checking package integrity…", 1.0)
	var actual_hash := sha256_file(PACKAGE_PATH)
	if actual_hash.is_empty() or actual_hash.to_lower() != str(_manifest["sha256"]).to_lower():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PACKAGE_PATH))
		_fail("Model package integrity check failed. The file was rejected.")
		return
	if not install_verified_package():
		return
	current_state = State.RUNTIME_PENDING
	status_changed.emit("runtime_pending", "Model files are installed locally. Android inference runtime is still required before photo processing can start.", 1.0)

static func validate_archive_entries(entries: PackedStringArray) -> String:
	if entries.is_empty():
		return "The model archive is empty."
	if entries.size() > 20000:
		return "The model archive contains too many files."
	for entry in entries:
		var normalized := entry.replace("\\\\", "/")
		if normalized.begins_with("/") or normalized.contains(":"):
			return "The model archive contains an unsafe file path."
		for segment in normalized.split("/"):
			if segment == ".." or segment == ".":
				return "The model archive contains an unsafe file path."
	return ""

func install_verified_package() -> bool:
	if not FileAccess.file_exists(PACKAGE_PATH):
		_fail("The verified model package is missing.")
		return false
	var archive := ZIPReader.new()
	var open_error := archive.open(PACKAGE_PATH)
	if open_error != OK:
		_fail("The model package is not a readable ZIP archive.")
		return false
	var entries := archive.get_files()
	var path_error := validate_archive_entries(entries)
	if not path_error.is_empty():
		archive.close()
		_fail(path_error)
		return false
	var install_dir := MODEL_DIR + "/installed"
	var absolute_install := ProjectSettings.globalize_path(install_dir)
	DirAccess.make_dir_recursive_absolute(absolute_install)
	for entry in entries:
		if entry.ends_with("/"):
			continue
		var bytes := archive.read_file(entry)
		if bytes.is_empty():
			archive.close()
			_fail("A model package file could not be read.")
			return false
		var destination := install_dir.path_join(entry)
		var parent := destination.get_base_dir()
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(parent))
		var output := FileAccess.open(destination, FileAccess.WRITE)
		if output == null:
			archive.close()
			_fail("The model package could not be installed on this device.")
			return false
		output.store_buffer(bytes)
		output.close()
	archive.close()
	current_state = State.PACKAGE_READY
	status_changed.emit("package_ready", "Verified model files are installed locally. Android inference still requires its approved runtime.", 1.0)
	return true

static func validate_manifest(data: Dictionary) -> String:
	if str(data.get("status", "")) != "ready":
		return "The AI model is still being checked for Android compatibility and licensing."
	if not bool(data.get("license_verified", false)) or not bool(data.get("commercial_use_allowed", false)):
		return "This model cannot be downloaded until commercial-use permission is verified."
	var url := str(data.get("model_url", ""))
	if not url.begins_with("https://"):
		return "The model package must use a secure HTTPS download."
	var digest := str(data.get("sha256", ""))
	if digest.length() != 64 or not digest.is_valid_hex_number():
		return "The model package is missing a valid SHA-256 checksum."
	if str(data.get("runtime_adapter", "")) != "godot_android":
		return "A compatible Godot Android inference runtime is not configured."
	if str(data.get("version", "")).is_empty():
		return "The model package version is missing."
	return ""

static func sha256_file(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var context := HashingContext.new()
	if context.start(HashingContext.HASH_SHA256) != OK:
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	while not file.eof_reached():
		var chunk := file.get_buffer(1024 * 1024)
		if chunk.is_empty():
			break
		context.update(chunk)
	return context.finish().hex_encode()

func _fail(message: String) -> void:
	current_state = State.ERROR
	status_changed.emit("error", message, 0.0)
