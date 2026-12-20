class_name PlayerForms
extends RefCounted
## Pure rules for the forms shown and selected by the quick wheel.

enum Form { SPHERE, STAFF, GLIDER }


func visible_forms(staff_unlocked: bool, glider_unlocked: bool) -> Array[Form]:
	var forms: Array[Form] = [Form.SPHERE]
	if staff_unlocked:
		forms.append(Form.STAFF)
	if glider_unlocked:
		forms.append(Form.GLIDER)
	return forms


func missing_staff_voxels(available: int) -> int:
	return maxi(Cfg.Staff.ARM_COST - available, 0)


## Up is the glider, right is the staff, anything else is the sphere. Inside the
## dead zone nothing changes, so opening and closing the wheel keeps `current`.
func select_from_aim(aim: Vector2, forms: Array[Form], current: Form = Form.SPHERE) -> Form:
	if aim.length() < Cfg.Wheel.DEADZONE:
		return current
	if aim.y < -Cfg.Wheel.DEADZONE and forms.has(Form.GLIDER):
		return Form.GLIDER
	if aim.x > Cfg.Wheel.DEADZONE and forms.has(Form.STAFF):
		return Form.STAFF
	return Form.SPHERE
