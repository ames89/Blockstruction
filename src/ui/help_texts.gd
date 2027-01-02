class_name HelpTexts
extends RefCounted
## What the help screen says (pure). Button names match TouchControls.

const TITLE: String = "Cómo jugar"
const INTRO: String = (
	"Recoge voxels: son tu vida, tu munición y tu material. "
	+ "Si te golpean cuando no tienes ninguno, vuelves al último punto de control."
)


## Rows of [control, what it does] for a device. A skill's rows only show once
## it is unlocked.
static func rows(device: InputRouter.Device, staff: bool, glider: bool) -> Array[PackedStringArray]:
	var all: Array[PackedStringArray] = []
	match device:
		InputRouter.Device.TOUCH:
			all = _touch(staff, glider)
		InputRouter.Device.GAMEPAD:
			all = _gamepad(staff, glider)
		_:
			all = _keyboard(staff, glider)
	return all.filter(func(row: PackedStringArray) -> bool: return not row[1].is_empty())


static func _touch(staff: bool, glider: bool) -> Array[PackedStringArray]:
	return [
		["Izquierda", "Arrastra para rodar."],
		["Derecha", "Arrastra para mirar."],
		["SALTO", _jump()],
		["SALTO 2 veces", _wings(glider)],
		["DASH", _dash()],
		["ABAJO", "Sale cuando estás en el aire. " + _pound()],
		["GOLPE", _attack(staff)],
		["FORMA", _forms(staff or glider, "Mantén, arrastra hacia una forma y suelta.")],
		["USAR", "Sale cerca de algo que se puede usar."],
		["II", "Pausa."],
	]


static func _keyboard(staff: bool, glider: bool) -> Array[PackedStringArray]:
	return [
		["WASD o flechas", "Rodar."],
		["Ratón", "Mirar. Haz clic en el juego para empezar. Q y E también giran."],
		["Espacio", _jump()],
		["Espacio 2 veces", _wings(glider)],
		["Shift", _dash()],
		["C o Ctrl", "En el aire. " + _pound()],
		["Clic o L", _attack(staff)],
		["Tab", _forms(staff or glider, _wheel_keys(staff))],
		["F", "Usar."],
		["R", "Volver al punto de control."],
		["P o Esc", "Pausa."],
	]


static func _gamepad(staff: bool, glider: bool) -> Array[PackedStringArray]:
	return [
		["Stick izquierdo", "Rodar."],
		["Stick derecho", "Mirar."],
		["A", _jump()],
		["A 2 veces", _wings(glider)],
		["B", _dash()],
		["RT", "En el aire. " + _pound()],
		["X", _attack(staff)],
		[
			"LB",
			_forms(
				staff or glider, "Mantén, apunta con el stick derecho y suelta para elegir forma."
			)
		],
		["Y", "Usar."],
		["Start", "Pausa."],
	]


static func _jump() -> String:
	return "Saltar. Mantén para subir más. Contra una pared, salta otra vez."


static func _wings(glider: bool) -> String:
	if not glider:
		return ""
	return (
		"Abre las alas en el aire, con al menos %d voxels. Cada vuelo gasta %d."
		% [Cfg.Glider.MIN_VOXELS, Cfg.Glider.FLIGHT_COST]
	)


static func _dash() -> String:
	return (
		"Impulso rápido. También golpea enemigos. "
		+ "Justo cuando un enemigo brilla y te ataca, bloquea."
	)


static func _pound() -> String:
	return "Caes en picada y rompes el suelo."


static func _attack(staff: bool) -> String:
	if not staff:
		return ""
	return (
		(
			"El primero saca el bastón (%d voxels) y los demás pegan. "
			+ "Pulsa justo antes del golpe para bloquear."
		)
		% Cfg.Staff.ARM_COST
	)


static func _forms(unlocked: bool, text: String) -> String:
	return text if unlocked else ""


static func _wheel_keys(staff: bool) -> String:
	var text: String = "Mantén, apunta a una forma y suelta."
	return text + " 1 y 2 también sirven." if staff else text
