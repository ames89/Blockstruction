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


func select_from_aim(aim: Vector2, forms: Array[Form]) -> Form:
	if forms.is_empty() or aim.length() < Cfg.Wheel.DEADZONE:
		return Form.SPHERE
	var requested: Form = Form.SPHERE
	if aim.y < -Cfg.Wheel.DEADZONE:
		requested = Form.GLIDER
	elif aim.x > Cfg.Wheel.DEADZONE:
		requested = Form.STAFF
	return requested if forms.has(requested) else Form.SPHERE
