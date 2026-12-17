extends Node3D
## Run coordinator and touch-friendly HUD.

@onready var runner: CharacterBody3D = $Runner
@onready var camera: Camera3D = $Camera3D
@onready var director: Node3D = $GameplayDirector

var _hud: CanvasLayer
var _status_label: Label
var _start_button: Button
var _ai_button: Button
var _ai_panel: PanelContainer
var _ai_status_label: Label
var _ai_download_button: Button
var _pause_button: Button
var _game_over_panel: VBoxContainer
var _distance_label: Label

func _ready() -> void:
	_configure_input_actions()
	runner.obstacle_hit.connect(_on_obstacle_hit)
	EventBus.player_hit.connect(_on_player_hit)
	director.stats_updated.connect(_on_stats_updated)
	AICharacterService.status_changed.connect(_on_ai_status_changed)
	if GameStateMachine.current_state != GameStateMachine.State.MENU:
		GameStateMachine.transition_to(GameStateMachine.State.MENU)
	_build_hud()
	_update_hud()

func _process(_delta: float) -> void:
	var target := runner.global_position + Vector3(0.0, 4.5, 8.0)
	camera.global_position = camera.global_position.lerp(target, 0.08)
	camera.look_at(runner.global_position + Vector3(0.0, 1.0, -7.0), Vector3.UP)
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func _configure_input_actions() -> void:
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("slide", KEY_S)
	_add_key("pause", KEY_ESCAPE)

func _add_key(action_name: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _build_hud() -> void:
	_hud = CanvasLayer.new()
	add_child(_hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(root)
	var title := Label.new()
	title.text = "SUBWAY NEXUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.2))
	title.anchor_left = 0.1
	title.anchor_right = 0.9
	title.offset_top = 22
	title.offset_bottom = 66
	root.add_child(title)
	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 17)
	_status_label.anchor_left = 0.1
	_status_label.anchor_right = 0.9
	_status_label.offset_top = 74
	_status_label.offset_bottom = 108
	root.add_child(_status_label)
	_distance_label = Label.new()
	_distance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_distance_label.add_theme_font_size_override("font_size", 16)
	_distance_label.anchor_left = 0.1
	_distance_label.anchor_right = 0.9
	_distance_label.offset_top = 112
	_distance_label.offset_bottom = 142
	root.add_child(_distance_label)
	_start_button = _make_button("START RUN", Vector2(0.25, 0.46), Vector2(0.75, 0.53), root)
	_start_button.pressed.connect(start_run)
	_ai_button = _make_button("✦  CREATE YOUR RUNNER", Vector2(0.16, 0.55), Vector2(0.84, 0.62), root)
	_ai_button.add_theme_color_override("font_color", Color(0.0, 0.88, 1.0))
	_ai_button.pressed.connect(_show_ai_panel)
	_pause_button = _make_button("Ⅱ", Vector2(0.82, 0.04), Vector2(0.97, 0.11), root)
	_pause_button.pressed.connect(toggle_pause)
	_game_over_panel = VBoxContainer.new()
	_game_over_panel.anchor_left = 0.2
	_game_over_panel.anchor_right = 0.8
	_game_over_panel.anchor_top = 0.42
	_game_over_panel.anchor_bottom = 0.62
	_game_over_panel.add_theme_constant_override("separation", 14)
	root.add_child(_game_over_panel)
	var game_over_label := Label.new()
	game_over_label.text = "RUN OVER"
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 28)
	game_over_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3))
	_game_over_panel.add_child(game_over_label)
	var restart_button := Button.new()
	restart_button.text = "PLAY AGAIN"
	restart_button.custom_minimum_size = Vector2(0, 56)
	_game_over_panel.add_child(restart_button)
	restart_button.pressed.connect(start_run)
	_game_over_panel.visible = false
	_build_ai_panel(root)

func _build_ai_panel(root: Control) -> void:
	_ai_panel = PanelContainer.new()
	_ai_panel.anchor_left = 0.07
	_ai_panel.anchor_top = 0.22
	_ai_panel.anchor_right = 0.93
	_ai_panel.anchor_bottom = 0.72
	_ai_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.045, 0.075, 0.97)
	panel_style.border_color = Color(1.0, 0.78, 0.18, 0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(22)
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22
	_ai_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(_ai_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	_ai_panel.add_child(content)
	var heading := Label.new()
	heading.text = "AI RUNNER STUDIO"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 25)
	heading.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	content.add_child(heading)
	var description := Label.new()
	description.text = "Choose a fully clothed photo you own or have permission to use. The planned AI will process it on this device; your photo will not be uploaded. The 3D AI model is still being adapted for Android."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 16)
	content.add_child(description)
	_ai_status_label = Label.new()
	_ai_status_label.text = "Research candidate: Meta SAM 3D Body. Android inference is not ready, so model download and photo processing are disabled."
	_ai_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ai_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ai_status_label.add_theme_color_override("font_color", Color(0.0, 0.88, 1.0))
	content.add_child(_ai_status_label)
	var check_button := Button.new()
	check_button.text = "CHECK MODEL AVAILABILITY"
	check_button.custom_minimum_size = Vector2(0, 54)
	content.add_child(check_button)
	check_button.pressed.connect(AICharacterService.check_model)
	_ai_download_button = Button.new()
	_ai_download_button.text = "DOWNLOAD AI MODEL"
	_ai_download_button.custom_minimum_size = Vector2(0, 54)
	_ai_download_button.disabled = true
	content.add_child(_ai_download_button)
	_ai_download_button.pressed.connect(AICharacterService.download_model)
	var close_button := Button.new()
	close_button.text = "BACK TO GAME"
	close_button.custom_minimum_size = Vector2(0, 48)
	content.add_child(close_button)
	close_button.pressed.connect(func() -> void: _ai_panel.visible = false)

func _show_ai_panel() -> void:
	_ai_panel.visible = true
	_ai_status_label.text = "The selected AI candidate still needs an Android inference adapter and verified checkpoint redistribution. No photo is uploaded."

func _on_ai_status_changed(state: String, message: String, _progress: float) -> void:
	if _ai_status_label != null:
		_ai_status_label.text = message
	if _ai_download_button != null:
		_ai_download_button.disabled = state != "available"

func _make_button(label_text: String, top_left: Vector2, bottom_right: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = label_text
	button.anchor_left = top_left.x
	button.anchor_top = top_left.y
	button.anchor_right = bottom_right.x
	button.anchor_bottom = bottom_right.y
	button.add_theme_font_size_override("font_size", 20)
	parent.add_child(button)
	return button

func start_run() -> void:
	if GameStateMachine.current_state == GameStateMachine.State.PAUSED:
		GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
	else:
		runner.call("reset_runner")
		director.call("start_run")
		if GameStateMachine.current_state != GameStateMachine.State.RUNNING:
			GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
	_update_hud()

func toggle_pause() -> void:
	if GameStateMachine.current_state == GameStateMachine.State.RUNNING:
		GameStateMachine.transition_to(GameStateMachine.State.PAUSED)
	elif GameStateMachine.current_state == GameStateMachine.State.PAUSED:
		GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
	_update_hud()

func _on_obstacle_hit(_kind: StringName) -> void:
	if GameStateMachine.is_running():
		GameStateMachine.transition_to(GameStateMachine.State.GAME_OVER)
		EventBus.run_finished.emit(int(director.get("score")), float(director.get("distance_meters")))
		_update_hud()

func _on_player_hit(_kind: StringName) -> void:
	_on_obstacle_hit(_kind)

func _on_stats_updated(distance_value: float, score_value: int, speed_value: float, difficulty_value: int) -> void:
	if _distance_label != null:
		_distance_label.text = "DISTANCE %dm   •   SCORE %d   •   SPEED %.1f   •   LEVEL %d" % [int(distance_value), score_value, speed_value, difficulty_value]

func _update_hud() -> void:
	if _status_label == null:
		return
	match GameStateMachine.current_state:
		GameStateMachine.State.MENU:
			_status_label.text = "Swipe to move • Up to jump • Down to slide"
			_start_button.text = "START RUN"
			_start_button.visible = true
			_ai_button.visible = true
			_game_over_panel.visible = false
		GameStateMachine.State.RUNNING:
			_status_label.text = "RUNNING  •  Swipe / A-D / Space / S"
			_start_button.visible = false
			_ai_button.visible = false
			_game_over_panel.visible = false
		GameStateMachine.State.PAUSED:
			_status_label.text = "PAUSED  •  Tap Ⅱ or press Escape to resume"
			_start_button.text = "RESUME"
			_start_button.visible = true
			_ai_button.visible = false
			_game_over_panel.visible = false
		GameStateMachine.State.GAME_OVER:
			_status_label.text = "Obstacle hit! Try another route."
			_start_button.visible = false
			_ai_button.visible = false
			_game_over_panel.visible = true
