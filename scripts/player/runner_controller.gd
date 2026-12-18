extends CharacterBody3D
## Three-lane auto-runner controller with keyboard and touch-swipe input.

signal obstacle_hit(hit_kind: StringName)

@export var forward_speed: float = 12.0
@export var lane_width: float = 2.4
@export var lane_change_speed: float = 14.0
@export var jump_velocity: float = 8.5
@export var gravity: float = 22.0
@export var slide_duration: float = 0.85

@onready var body_shape: CollisionShape3D = $RunnerCollision
@onready var body_mesh: MeshInstance3D = $RunnerMesh

var lane_index: int = 1
var target_x: float = 0.0
var is_sliding: bool = false
var _slide_timer: float = 0.0
var _touch_start: Vector2 = Vector2.ZERO
var _touch_active: bool = false
var _normal_capsule_height: float = 1.8
var _normal_mesh_position: Vector3 = Vector3.ZERO
var _character_visual: Node3D
var _character_animation_player: AnimationPlayer
var _current_character_animation: StringName = &""

func _ready() -> void:
	add_to_group("runner")
	var capsule := body_shape.shape as CapsuleShape3D
	if capsule != null:
		_normal_capsule_height = capsule.height
	_normal_mesh_position = body_mesh.position
	body_mesh.visible = false
	CharacterCatalog.character_selected.connect(_on_character_selected)
	_apply_selected_character()


func _on_character_selected(_character_id: int) -> void:
	_apply_selected_character()

func _apply_selected_character() -> void:
	if _character_visual != null and is_instance_valid(_character_visual):
		_character_visual.queue_free()
	var model_path := CharacterCatalog.get_character_model_path(CharacterCatalog.selected_id)
	var model_scene := load(model_path) as PackedScene
	if model_scene == null:
		push_error("Selected runner model could not be loaded: " + model_path)
		return
	_character_visual = model_scene.instantiate() as Node3D
	if _character_visual == null:
		push_error("Selected runner scene root is not Node3D: " + model_path)
		return
	_character_visual.name = "SelectedVIPCharacter"
	_character_visual.position = Vector3(0.0, -0.9, 0.0)
	_character_visual.rotation.y = PI
	add_child(_character_visual)
	_character_animation_player = _find_animation_player(_character_visual)
	_current_character_animation = &""
	_play_character_animation("parado")


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_character_animation(hint: String) -> void:
	if _character_animation_player == null:
		return
	for animation_name in _character_animation_player.get_animation_list():
		var normalized := String(animation_name).to_lower()
		if normalized.contains(hint.to_lower()):
			if _current_character_animation != animation_name:
				_character_animation_player.play(animation_name)
				_current_character_animation = StringName(animation_name)
			return
	# If the requested clip is absent, use the first non-reset clip safely.
	if hint != "parado":
		for animation_name in _character_animation_player.get_animation_list():
			if String(animation_name).to_lower() != "reset":
				if _current_character_animation != animation_name:
					_character_animation_player.play(animation_name)
					_current_character_animation = StringName(animation_name)
				return
func _physics_process(delta: float) -> void:
	if not GameStateMachine.is_running():
		velocity = Vector3.ZERO
		_play_character_animation("parado")
		# Keep floor contacts current while in the menu or paused state.
		move_and_slide()
		return

	if Input.is_action_just_pressed("move_left"):
		request_lane_change(-1)
	if Input.is_action_just_pressed("move_right"):
		request_lane_change(1)
	if Input.is_action_just_pressed("jump"):
		request_jump()
	if Input.is_action_just_pressed("slide"):
		request_slide()

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	if is_sliding:
		_slide_timer -= delta
		if _slide_timer <= 0.0:
			_end_slide()

	target_x = float(lane_index - 1) * lane_width
	position.x = move_toward(position.x, target_x, lane_change_speed * delta)
	velocity.x = 0.0
	velocity.z = -forward_speed
	move_and_slide()
	if is_on_floor() and not is_sliding:
		_play_character_animation("correr")

	for index in get_slide_collision_count():
		var collider := get_slide_collision(index).get_collider()
		if collider is Node and collider.is_in_group("hazards"):
			obstacle_hit.emit(&"barrier")

func request_lane_change(direction: int) -> void:
	if not GameStateMachine.is_running() or direction == 0:
		return
	lane_index = clampi(lane_index + signi(direction), 0, 2)

func request_jump() -> bool:
	if not GameStateMachine.is_running() or not is_on_floor() or is_sliding:
		return false
	velocity.y = jump_velocity
	_play_character_animation("pular")
	return true

func request_slide() -> bool:
	if not GameStateMachine.is_running() or is_sliding or not is_on_floor():
		return false
	is_sliding = true
	_slide_timer = slide_duration
	var capsule := body_shape.shape as CapsuleShape3D
	if capsule != null:
		capsule.height = 0.9
	body_shape.position.y = -0.45
	body_mesh.scale.y = 0.5
	body_mesh.position = _normal_mesh_position + Vector3(0.0, -0.45, 0.0)
	if _character_visual != null:
		_character_visual.scale.y = 0.5
		_character_visual.position.y = -0.51
	return true

func _end_slide() -> void:
	is_sliding = false
	var capsule := body_shape.shape as CapsuleShape3D
	if capsule != null:
		capsule.height = _normal_capsule_height
	body_shape.position.y = 0.0
	body_mesh.scale = Vector3.ONE
	body_mesh.position = _normal_mesh_position
	if _character_visual != null:
		_character_visual.scale = Vector3.ONE
		_character_visual.position.y = -0.9
		_play_character_animation("correr" if GameStateMachine.is_running() else "parado")

func reset_runner() -> void:
	_end_slide()
	lane_index = 1
	target_x = 0.0
	position = Vector3(0.0, 0.9, 1.0)
	velocity = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if not GameStateMachine.is_running():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
			_touch_active = true
		elif _touch_active:
			_handle_swipe(event.position - _touch_start)
			_touch_active = false
	elif event is InputEventScreenDrag and _touch_active:
		var drag_event := event as InputEventScreenDrag
		var swipe_delta: Vector2 = drag_event.position - _touch_start
		if swipe_delta.length() >= 70.0:
			_handle_swipe(swipe_delta)
			_touch_active = false

func _handle_swipe(delta: Vector2) -> void:
	if delta.length() < 45.0:
		return
	if absf(delta.x) > absf(delta.y):
		request_lane_change(1 if delta.x > 0.0 else -1)
	elif delta.y < 0.0:
		request_jump()
	else:
		request_slide()
