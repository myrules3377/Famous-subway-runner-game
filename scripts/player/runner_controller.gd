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
	_character_visual = Node3D.new()
	_character_visual.name = "ProceduralCharacter"
	_character_visual.set_script(load("res://scripts/characters/runner_character_visual.gd"))
	add_child(_character_visual)
	_character_visual.call("setup", CharacterCatalog.selected_id)

func _physics_process(delta: float) -> void:
	if not GameStateMachine.is_running():
		velocity = Vector3.ZERO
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
