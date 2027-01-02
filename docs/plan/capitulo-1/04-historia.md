# Historia del capítulo 1: textos y disparadores

Regla de la historia: casi todo se cuenta con el entorno. El juego nunca explica
una pista ni confirma una sospecha. Los textos son cortos. No agregues líneas
nuevas; si falta una, anótalo en `aprendizajes.md`.

Todos los textos van en `levels/cap1/texts.gd` con su id (`const E01 := "…"`).

## El protagonista: Bolo

Sus amigos le dicen «boliche» y sus enemigos «bull-o». Soldado raso, engreído,
obtuso y muy ocurrente. Humor ácido, estúpido y negro, también cuando descubre
que es un arma. Brisa y su escuadrón lo reconocen por ese humor. Todavía no hay
líneas suyas escritas; no las inventes.

## Radio de Eco

Los diálogos largos salen en páginas. Si queda más por leer, aparece
**Siguiente » (Enter)**, **(RB)** con gamepad o **(toca)** en táctil. También
avanzan solos, con un mínimo de lectura por letra. En Android web, la radio y las
burbujas no avanzan solas: esperan a que las toques.

Eco habla por radio, pero **nada se abre solo**. Cada mensaje es un **icono celeste
en el mapa** (punto con dos anillos, flota y gira). El jugador se acerca (2.5 m) y
usa **F** / **USAR**; ahí sale el texto y el icono desaparece. Los iconos de un
lugar (E02, E03, E04, E07, E10, E11, E14, E15) están desde el inicio; los de un
hecho (E01, E05, E06, E08, E12) aparecen cuando el hecho pasa. Posiciones en
`levels/cap1/entities.gd`; E06 aparece donde está el jugador.

El texto se ve como un subtítulo abajo a la izquierda con un ícono de
onda, letra por letra a 40 caracteres por segundo. Cada línea queda 2.5 s después
de terminar. Un sonido de estática corto al empezar. Si llega una línea mientras
otra suena, espera en cola. Cada línea suena **una sola vez** por partida (se
guarda).

| Id | Cuándo | Texto |
|---|---|---|
| E01 | 2 s después de empezar | …¿Me oyes? Bien. Sigues entero. Rueda hacia la luz. |
| E02 | Al llegar a `y ≥ 30` sobre la barrera | El frente cayó hace tres días. Eres lo que queda. |
| E03 | Al entrar al bosque (`x ≥ 68`) | No te quedes en un solo lugar. Ellos escuchan. |
| E04 | A 18 m de la terminal | Hay un puesto del ejército adelante. Si la terminal aún funciona, úsala. |
| E05 | Al cerrar la terminal | Un bastón. Algo es algo. Cada golpe te va a costar. |
| E06 | La primera vez que el ruido pasa de 7 | Haces mucho ruido. |
| E07 | En la bifurcación | Toma el camino del norte. Está despejado. |
| E08 | Al vencer la emboscada | …Mis lecturas estaban mal. |
| E10 | Al entrar a las ruinas (`x ≥ 140`) | Aquí peleó tu escuadrón. |
| E11 | A 20 m de Brisa | Hay alguien vivo en el hangar. Apúrate. |
| E12a | Después de la decisión, si usaste las partes | Hiciste lo necesario. |
| E12b | Después de la decisión, si las guardaste | Pesan, ¿verdad? …Sigue. |
| E14 | En CP4 | Al otro lado hay algo grande. Te está esperando. |
| E15 | Al entrar a la arena | No dejes que te toque. |
| E16 | Al vencer al jefe | Mira al este. Ahí tienes que llegar. |
| E17 | En el mirador | La Aguja. Todo empieza y termina ahí. |

Nota: E07 manda al jugador a una emboscada a propósito. Eco nunca se disculpa más
que con E08. Si el jugador toma el camino sur, E08 no suena y no pasa nada más.

### Eco cambia de tema

En la pausa, la pestaña **Inventario** muestra los fragmentos. Al elegir uno
aparece el botón **Preguntar a Eco**. Eco responde con la siguiente línea de esta
lista (en orden, y vuelve a empezar). Nunca habla del símbolo.

| Id | Texto |
|---|---|
| EF1 | Hay viento fuerte al este. Deberías moverte. |
| EF2 | Las corrientes del cañón están fuertes hoy. |
| EF3 | No es momento. Sigue. |

Además, justo después de recoger cada fragmento, suena una de esas líneas
(EF1 con F1, EF2 con F2), como si Eco desviara la atención.

## Pistas en pantalla (HUD)

Arriba al centro, fondo oscuro semitransparente. Se van solas tras 6 s o cuando
el jugador hace la acción. Cada una sale una vez. Hay versión de PC y táctil.

| Id | Cuándo | PC | Táctil |
|---|---|---|---|
| H01 | Al iniciar | WASD o flechas para rodar. Arrastra el ratón para mirar. | Arrastra a la izquierda para rodar, a la derecha para mirar. |
| H02 | Cerca del muro de salto | Espacio para saltar. Mantén para subir un poco más. | SALTO para saltar. |
| H03 | Cerca de la zanja | En el aire, Shift para hacer dash. | En el aire, DASH. |
| H04 | Al entrar al pozo | Salta contra una pared y vuelve a saltar. | Salta contra una pared y vuelve a saltar. |
| H05 | Sobre la barrera | En el aire, C para caer en picada y romper el suelo. | En el aire, ABAJO para caer en picada. |
| H06 | Cerca de la terminal | F para usar. | USAR. |
| H07 | Después de H08 | Clic para golpear. Cada 4 golpes gastan 1 voxel. | GOLPE para golpear. |
| H08 | Al recibir el bastón | Mantén Tab para elegir forma. 1 y 2 también sirven. | Mantén FORMA para elegir. |
| H09 | Al recibir el mapa | M para ver el mapa. | MAPA arriba a la derecha. |
| H10 | Al aprender el planeador | Salta y salta otra vez en el aire: se abren las alas. Necesitas 8 voxels y cada vuelo gasta 4. | SALTO dos veces y se abren las alas. Cada vuelo gasta 4 voxels. |
| H11 | Al entrar a la primera corriente planeando | Las corrientes te elevan. Con 25 voxels o más, mucho más. | Igual |
| H12 | En CP4 si tienes menos de 25 voxels | Junta 25 voxels para un planeador grande. | Igual |
| H13 | Al acercarte a la baliza | F para activar la baliza (10 voxels). | USAR para activar (10 voxels). |

## Armas encontradas

Al recoger un arma aparece 2 s su nombre, como en las chapas, y luego su pista. Eco
no dice nada. La pista del bastón es H07.

| Id | Nombre | PC | Táctil |
|---|---|---|---|
| H14 | Pistola | Clic para disparar. Cada disparo gasta 1 voxel. | GOLPE para disparar. Cada disparo gasta 1 voxel. |
| H15 | Espada | Pega más fuerte que el bastón. Cada 3 golpes gastan 1 voxel. | Igual |
| H16 | Escopeta | Dispara de cerca. Cada disparo gasta 3 voxels. | Igual |
| H17 | Bazuca | Aléjate de la explosión. Cada cohete gasta 5 voxels. | Igual |

## La terminal del Puesto 7

Al usarla se abre una pantalla verde de terminal, letra por letra:

```
PUESTO 7 — RED DEL EJÉRCITO
Estado: sin enlace con el mando.
Último mensaje recibido: hace 3 días.
> Descargando mapa de campo…  OK
> Patrón de arma: BASTÓN (4 voxels)…  OK
Fin de la transmisión.
```

Botón **Cerrar**. Al cerrar: se desbloquean el mapa y el bastón, suenan E05 y las
pistas H08, H07 y H09 (en ese orden, una tras otra: primero armar, luego golpear).

## Brisa

Brisa es una esfera azul claro, del tamaño de la tuya, con un tercio de su
cuerpo convertido en cubos morados que flotan un poco separados. Está quieta en
el hangar.

Secuencia (se dispara al llegar a 3 m de ella):

1. La cámara se acerca suave (1 s). El jugador no se mueve hasta el paso 3.
2. Burbujas de texto sobre Brisa, una tras otra, 3 s cada una:
   - **B01:** ¿Eres tú? Pensé que no quedaba nadie del escuadrón.
   - **B02:** No me queda mucho. Escucha: salta, salta otra vez en el aire y abre las alas. Así volaba yo.
3. Se desbloquea el planeador (`glider_unlocked`). Pista H10. El jugador recupera
   el control. Puede practicar en el hangar o salir.
4. Cuando el jugador planea por primera vez (en cualquier lugar) y vuelve a
   estar a 6 m de Brisa, ella dice:
   - **B03:** Así. Más voxels, alas más grandes.
   - **B04:** Lo vi caer desde arriba. No venía de las estrellas. Venía de…
5. B04 se corta. Brisa termina de convertirse en cubos (animación de 2 s: los
   cubos se separan y quedan flotando en círculo). Quedan **12 voxels de Brisa**
   (color azul claro con borde dorado).
6. Aparece una elección sin explicación:
   - Título: **Partes de Brisa**
   - Botones: **Usar** · **Guardar**
7. **Usar:** los 12 voxels entran a la bolsa como tipo `brisa`. Cuentan doble para
   el planeador y suben el máximo a 8 s ("Alas de Brisa": las alas se ven azul
   claro). Huella +12. Suena E12a.
8. **Guardar:** van al Relicario. Ocupan 12 de capacidad (99 → 87). No se pueden
   gastar ni perder. Suena E12b.
9. La decisión se guarda al momento y no se puede cambiar. Morir después no quita las
   partes. Si la bolsa está llena, los 12 entran siempre: los genéricos que sobran
   se sueltan alrededor. El cristal no se toca (T15).

Si el jugador se va del hangar antes del paso 4, Brisa espera. Si llega a CP4 sin
haber hecho el paso 4, la secuencia sigue pendiente; no bloquea el avance.
**Ojo:** si no hizo la decisión, cuenta como "Guardar" para el final del capítulo,
pero sin las líneas.

## Fragmentos marcados

Cuando muere un élite, suelta además de su botín un **fragmento marcado**: un
cubo gris oscuro con el símbolo del Consejo (círculo con un arco horizontal
dentro). Gira despacio y no desaparece. Al recogerlo, aparece 2 s en el centro de
la pantalla con el nombre **Fragmento marcado** y nada más. Luego suena EF1 o EF2.

## Chapas del escuadrón

Placas metálicas pequeñas que brillan. Al recoger una aparece 2 s su nombre:

| Id | Nombre |
|---|---|
| C1 | Chapa: Cabo Trébol |
| C2 | Chapa: Soldado Lumen |
| C3 | Chapa: Soldado Pira |
| C4 | Chapa: Sargento Ancla |

Cada secreto también tiene voxels (ver `03-mapa.md`). En la pausa, la pestaña
Inventario muestra las chapas encontradas.

## Huella (oculta)

Nunca se muestra. `Game.huella` guarda `taken`:

- `taken`: +1 por cada voxel que sale de romper terreno (no los de enemigos ni
  los sueltos del mapa). +12 si se usan las partes de Brisa.
- `returned`: 0 en este capítulo (restaurar llega en el capítulo 2).

## Final del capítulo

1. Al vencer al jefe suena E16 y se abre la arena.
2. En el mirador la cámara gira lenta hacia la Aguja (3 s). Suena E17.
3. Si las partes de Brisa están en el Relicario, el Relicario brilla y aparece en
   burbuja, sin nombre: **…de la Aguja.**
4. 4 s después, fundido a negro y pantalla de fin:

```
CAPÍTULO 1 — SOBREVIVIR
Completado

Tiempo            mm:ss
Voxels recogidos  N
Chapas            n / 4
Fragmentos        n / 2

[Continuar]
```

Continuar vuelve al título. El guardado marca `chapter1_done = true`.

## Banderas de historia (`Game.flags`)

`map_unlocked`, `staff_unlocked`, `pistol_unlocked`, `sword_unlocked`,
`shotgun_unlocked`, `bazooka_unlocked`, `glider_unlocked`, `brisa_met`,
`brisa_glide_seen`, `brisa_choice` (`"use"`, `"keep"` o `""`), `ambush_done`,
`beacon_b1`, `boss_defeated`, `chapter1_done`, `radio_played: Array[String]`,
`hints_shown: Array[String]`, `fragments: Array[String]`, `chapas: Array[String]`.
