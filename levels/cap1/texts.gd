class_name Cap1Texts
extends RefCounted
## Texts of chapter 1, copied from docs/plan/capitulo-1/04-historia.md (pure).

const RADIO: Dictionary[String, String] = {
	"E01": "…¿Me oyes? Bien. Sigues entero. Rueda hacia la luz.",
	"E02": "El frente cayó hace tres días. Eres lo que queda.",
	"E03": "No te quedes en un solo lugar. Ellos escuchan.",
	"E04": "Hay un puesto del ejército adelante. Si la terminal aún funciona, úsala.",
	"E05": "Un bastón. Algo es algo. Cada golpe te va a costar.",
	"E06": "Haces mucho ruido.",
	"E07": "Toma el camino del norte. Está despejado.",
	"E08": "…Mis lecturas estaban mal.",
	"E10": "Aquí peleó tu escuadrón.",
	"E11": "Hay alguien vivo en el hangar. Apúrate.",
	"E12a": "Hiciste lo necesario.",
	"E12b": "Pesan, ¿verdad? …Sigue.",
	"E14": "Al otro lado hay algo grande. Te está esperando.",
	"E15": "No dejes que te toque.",
	"E16": "Mira al este. Ahí tienes que llegar.",
	"E17": "La Aguja. Todo empieza y termina ahí.",
	"EF1": "Hay viento fuerte al este. Deberías moverte.",
	"EF2": "Las corrientes del cañón están fuertes hoy.",
	"EF3": "No es momento. Sigue.",
}

## Over a radio icon within reach, by InputRouter.Device.
const RADIO_PROMPTS: Dictionary[int, String] = {
	InputRouter.Device.KEYBOARD: "F: leer radio",
	InputRouter.Device.GAMEPAD: "USAR: leer radio",
	InputRouter.Device.TOUCH: "USAR: leer radio",
}

const HINTS_PC: Dictionary[String, String] = {
	"H01": "WASD o flechas para rodar. Arrastra el ratón para mirar.",
	"H02": "Espacio para saltar. Mantén para subir un poco más.",
	"H03": "En el aire, Shift para hacer dash.",
	"H04": "Salta contra una pared y vuelve a saltar.",
	"H05": "En el aire, C para caer en picada y romper el suelo.",
	"H06": "F para usar.",
	"H07": "Clic para golpear. Cada 4 golpes gastan 1 voxel.",
	"H08": "Mantén Tab para elegir forma. 1 y 2 también sirven.",
	"H09": "M para ver el mapa.",
	"H10":
	"Salta y salta otra vez en el aire: se abren las alas. Necesitas 8 voxels y cada vuelo gasta 4.",
	"H11": "Las corrientes te elevan. Con 25 voxels o más, mucho más.",
	"H12": "Junta 25 voxels para un planeador grande.",
	"H13": "F para activar la baliza (10 voxels).",
}

## Only the ones that differ from the PC version.
const HINTS_TOUCH: Dictionary[String, String] = {
	"H01": "Arrastra a la izquierda para rodar, a la derecha para mirar.",
	"H02": "SALTO para saltar.",
	"H03": "En el aire, DASH.",
	"H05": "En el aire, ABAJO para caer en picada.",
	"H06": "USAR.",
	"H07": "GOLPE para golpear.",
	"H08": "Mantén FORMA para elegir.",
	"H09": "MAPA arriba a la derecha.",
	"H10": "SALTO dos veces y se abren las alas. Cada vuelo gasta 4 voxels.",
	"H13": "USAR para activar (10 voxels).",
}

const TERMINAL: String = (
	"PUESTO 7 — RED DEL EJÉRCITO\n"
	+ "Estado: sin enlace con el mando.\n"
	+ "Último mensaje recibido: hace 3 días.\n"
	+ "> Descargando mapa de campo…  OK\n"
	+ "> Patrón de arma: BASTÓN (4 voxels)…  OK\n"
	+ "Fin de la transmisión."
)
const CLOSE: String = "Cerrar"

const NEXT_PC: String = "Siguiente » (Enter)"
const NEXT_GAMEPAD: String = "Siguiente » (RB)"
const NEXT_TOUCH: String = "Siguiente » (toca)"

const BRISA_INTRO: Array[String] = [
	"¿Eres tú? Pensé que no quedaba nadie del escuadrón.",
	"No me queda mucho. Escucha: salta, salta otra vez en el aire y abre las alas. Así volaba yo.",
]
const BRISA_RETURN: Array[String] = [
	"Así. Más voxels, alas más grandes.",
	"Lo vi caer desde arriba. No venía de las estrellas. Venía de…",
]

const CHOICE_TITLE: String = "Partes de Brisa"
const CHOICE_USE: String = "Usar"
const CHOICE_KEEP: String = "Guardar"
