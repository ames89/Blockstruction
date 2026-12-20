class_name MotorTest
extends GutTest
## Shared helpers for the PlayerMotor tests: no physics, faked contacts.

const DT: float = 1.0 / 60.0
const TOLERANCE: float = 0.05  ## relative

var motor: PlayerMotor
var input: Types.InputState
var contacts: PlayerMotor.Contacts
var position: Vector3
var events: Array[PlayerMotor.Event]


func before_each() -> void:
	motor = PlayerMotor.new()
	input = Types.InputState.new()
	contacts = PlayerMotor.Contacts.new()
	position = Vector3.ZERO
	events = []


## One motor step with the current input and contacts. "pressed" lasts one step.
func _step() -> PlayerMotor.Result:
	var result: PlayerMotor.Result = motor.step(input, DT, contacts)
	position += result.velocity * DT
	events.append_array(result.events)
	input.jump_pressed = false
	input.dash_pressed = false
	input.pound_pressed = false
	return result


func _run(seconds: float) -> void:
	for _i: int in roundi(seconds / DT):
		_step()


func _stand() -> void:
	contacts.on_floor = true
	_run(0.1)
	position = Vector3.ZERO
	events = []


func _leave_floor() -> void:
	contacts.on_floor = false


func _press_jump(held: bool = true) -> void:
	input.jump_pressed = true
	input.jump_held = held


func _assert_near(value: float, expected: float, text: String = "") -> void:
	assert_almost_eq(value, expected, expected * TOLERANCE, text)


## Jumps from the floor and returns the highest point reached.
func _jump_height(held: bool) -> float:
	_stand()
	_press_jump(held)
	_step()
	_leave_floor()
	var top: float = position.y
	for _i: int in 120:
		_step()
		top = maxf(top, position.y)
	return top


func _unlock(generic: int = 20) -> void:
	motor.set_glider_unlocked(true)
	motor.set_glider_inventory(generic)


func _open_glider(
	generic: int, crystal: int = 0, brisa: int = 0, dir: Vector2 = Vector2.RIGHT
) -> void:
	motor.set_glider_unlocked(true)
	motor.set_glider_inventory(generic, crystal, brisa)
	_leave_floor()
	input.move = dir
	_press_jump()
	_step()
