extends Node3D
## Minimal startup coordinator. Gameplay systems are added in later phases.

func _ready() -> void:
	_configure_input_actions()
	if not GameStateMachine.transition_to(GameStateMachine.State.MENU):
		push_error("Game could not enter the initial menu state.")
	print("Subway Nexus %s — foundation booted." % ProjectSettings.get_setting("application/config/version"))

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
