extends Node
## Builds one InputState per physics step. Real devices are added by T03.

var _override: Types.InputState = null


## Makes read() return this state until clear_override(). Used by tests.
## The "pressed" fields are delivered only once.
func override(state: Types.InputState) -> void:
	_override = state


func clear_override() -> void:
	_override = null


## The input of this physics step. Call once per step.
func read() -> Types.InputState:
	var state: Types.InputState = Types.InputState.new()
	if _override == null:
		return state
	state.move = _override.move
	state.cam_delta = _override.cam_delta
	state.jump_held = _override.jump_held
	state.jump_pressed = _override.jump_pressed
	state.dash_held = _override.dash_held
	state.dash_pressed = _override.dash_pressed
	state.attack_pressed = _override.attack_pressed
	state.pound_pressed = _override.pound_pressed
	state.interact_pressed = _override.interact_pressed
	state.wheel_held = _override.wheel_held
	state.wheel_aim = _override.wheel_aim
	state.quick_form = _override.quick_form
	state.map_pressed = _override.map_pressed
	state.pause_pressed = _override.pause_pressed
	state.respawn_pressed = _override.respawn_pressed

	_override.jump_pressed = false
	_override.dash_pressed = false
	_override.attack_pressed = false
	_override.pound_pressed = false
	_override.interact_pressed = false
	_override.map_pressed = false
	_override.pause_pressed = false
	_override.respawn_pressed = false
	_override.quick_form = 0
	return state
