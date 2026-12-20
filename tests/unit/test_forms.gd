extends GutTest


func test_only_unlocked_forms_are_listed() -> void:
	var forms: PlayerForms = PlayerForms.new()
	assert_eq(forms.visible_forms(false, false), [PlayerForms.Form.SPHERE])
	assert_eq(forms.visible_forms(true, false), [PlayerForms.Form.SPHERE, PlayerForms.Form.STAFF])
	assert_eq(
		forms.visible_forms(true, true),
		[PlayerForms.Form.SPHERE, PlayerForms.Form.STAFF, PlayerForms.Form.GLIDER]
	)


func test_unlocked_glider_selection_uses_up_direction() -> void:
	var forms: PlayerForms = PlayerForms.new()
	var visible: Array[PlayerForms.Form] = forms.visible_forms(true, true)
	assert_eq(forms.select_from_aim(Vector2.ZERO, visible), PlayerForms.Form.SPHERE)
	assert_eq(forms.select_from_aim(Vector2.RIGHT, visible), PlayerForms.Form.STAFF)
	assert_eq(forms.select_from_aim(Vector2.UP, visible), PlayerForms.Form.GLIDER)


func test_no_aim_keeps_the_form_and_locked_glider_is_skipped() -> void:
	var forms: PlayerForms = PlayerForms.new()
	var visible: Array[PlayerForms.Form] = forms.visible_forms(true, false)
	assert_eq(
		forms.select_from_aim(Vector2.ZERO, visible, PlayerForms.Form.STAFF), PlayerForms.Form.STAFF
	)
	assert_eq(forms.select_from_aim(Vector2(0.7, -0.7), visible), PlayerForms.Form.STAFF)


func test_locked_staff_falls_back_to_sphere_and_reports_missing_cost() -> void:
	var forms: PlayerForms = PlayerForms.new()
	assert_eq(
		forms.select_from_aim(Vector2.RIGHT, forms.visible_forms(false, true)),
		PlayerForms.Form.SPHERE
	)
	assert_eq(forms.missing_staff_voxels(2), Cfg.Staff.ARM_COST - 2)
