class_name HelpTexts
extends RefCounted
## What the help screen says (pure). Button names match TouchControls.

const TITLE: String = "Cómo jugar"
const INTRO: String = (
	"Recoge voxels: son tu vida, tu munición y tu material. "
	+ "Si te golpean cuando no tienes ninguno, vuelves al último punto de control."
)


## Rows of [control, what it does] for a device.
static func rows(device: InputRouter.Device) -> Array[PackedStringArray]:
	match device:
		InputRouter.Device.TOUCH:
			return _touch()
		InputRouter.Device.GAMEPAD:
			return _gamepad()
	return _keyboard()


static func _touch() -> Array[PackedStringArray]:
	return [
		["Izquierda", "Arrastra para rodar."],
		["Derecha", "Arrastra para mirar."],
		["SALTO", _jump()],
		["SALTO 2 veces", _wings()],
		["DASH", _dash()],
		["ABAJO", "Sale cuando estás en el aire. " + _pound()],
		["GOLPE", _attack()],
		["FORMA", "Mantén, arrastra hacia una forma y suelta."],
		["USAR", "Sale cerca de algo que se puede usar."],
		["II", "Pausa."],
	]


static func _keyboard() -> Array[PackedStringArray]:
	return [
		["WASD o flechas", "Rodar."],
		["Ratón", "Mirar. Haz clic en el juego para empezar. Q y E también giran."],
		["Espacio", _jump()],
		["Espacio 2 veces", _wings()],
		["Shift", _dash()],
		["C o Ctrl", "En el aire. " + _pound()],
		["Clic o L", _attack()],
		["Tab", "Mantén, apunta a una forma y suelta. 1 y 2 también sirven."],
		["F", "Usar."],
		["R", "Volver al punto de control."],
		["P o Esc", "Pausa."],
	]


static func _gamepad() -> Array[PackedStringArray]:
	return [
		["Stick izquierdo", "Rodar."],
		["Stick derecho", "Mirar."],
		["A", _jump()],
		["A 2 veces", _wings()],
		["B", _dash()],
		["RT", "En el aire. " + _pound()],
		["X", _attack()],
		["Y", "Usar."],
		["LB", "Mantén, apunta con el stick derecho y suelta para elegir forma."],
		["Start", "Pausa."],
	]


static func _jump() -> String:
	return "Saltar. Mantén para subir más. Contra una pared, salta otra vez."


static func _wings() -> String:
	return (
		"Abre las alas en el aire, si ya tienes el planeador y %d voxels." % Cfg.Glider.MIN_VOXELS
	)


static func _dash() -> String:
	return "Impulso rápido. También golpea enemigos."


static func _pound() -> String:
	return "Caes en picada y rompes el suelo."


static func _attack() -> String:
	return (
		"Si ya tienes el bastón, el primero lo saca (%d voxels) y los demás pegan."
		% Cfg.Staff.ARM_COST
	)
