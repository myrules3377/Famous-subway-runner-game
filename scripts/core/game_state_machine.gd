extends Node
## Central state authority. Systems request transitions instead of changing state directly.

enum State {
	BOOT,
	MENU,
	RUNNING,
	PAUSED,
	GAME_OVER
}

signal state_changed(previous_state: State, new_state: State)

var current_state: State = State.BOOT
var _allowed_transitions: Dictionary = {
	State.BOOT: [State.MENU],
	State.MENU: [State.RUNNING],
	State.RUNNING: [State.PAUSED, State.GAME_OVER, State.MENU],
	State.PAUSED: [State.RUNNING, State.MENU],
	State.GAME_OVER: [State.MENU, State.RUNNING]
}

func transition_to(next_state: State) -> bool:
	if next_state == current_state:
		return true
	var allowed: Array = _allowed_transitions.get(current_state, [])
	if not allowed.has(next_state):
		push_warning("Rejected game state transition: %s -> %s" % [current_state, next_state])
		return false
	var previous := current_state
	current_state = next_state
	state_changed.emit(previous, current_state)
	EventBus.run_state_changed.emit(previous, current_state)
	return true

func is_running() -> bool:
	return current_state == State.RUNNING
