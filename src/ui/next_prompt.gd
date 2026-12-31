class_name NextPrompt
extends RefCounted
## The "next" mark of dialogs: its text for the device in use and what presses it.

const ACTION: StringName = &"next"


static func text() -> String:
	match InputRouter.current_device():
		InputRouter.Device.TOUCH:
			return Cap1Texts.NEXT_TOUCH
		InputRouter.Device.GAMEPAD:
			return Cap1Texts.NEXT_GAMEPAD
	return Cap1Texts.NEXT_PC


## A key, a button, a tap or a free mouse click. `area` limits taps and clicks.
static func pressed(event: InputEvent, area: Rect2) -> bool:
	if event.is_action_pressed(ACTION):
		return true
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		return touch.pressed and area.has_point(touch.position)
	var click: InputEventMouseButton = event as InputEventMouseButton
	return (
		click != null
		and click.pressed
		and click.button_index == MOUSE_BUTTON_LEFT
		and click.device != InputEvent.DEVICE_ID_EMULATION
		and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
		and area.has_point(click.position)
	)
