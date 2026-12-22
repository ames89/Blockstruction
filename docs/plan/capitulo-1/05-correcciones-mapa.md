# Correcciones de fondo del mapa

**Estado: corregido en T14.** Las medidas finales están en
[`03-mapa.md`](03-mapa.md), que es la fuente del mapa. Este documento queda como
registro: qué estaba mal, por qué y qué lo comprueba.

Al construir el nivel (T08) aparecieron medidas que se contradecían o no se podían
jugar. T08 las parchó y [T14](tareas/T14-correcciones-mapa.md) las corrigió de fondo.
En cada fallo, "Parche de T08" ya no existe en el nivel.

## Resumen

| # | Fallo |
|---|---|
| F1 | CP5 estaba dentro de la arena del jefe |
| F2 | Se llegaba al mirador sin pelear con el jefe |
| F3 | La zanja del dash se rodeaba caminando |
| F4 | CP4 estaba dentro de la escalera del cañón |
| F5 | La torre de lanzamiento no cabía |
| F6 | Los escalones de los pilares AP no se podían subir |
| F7 | El muro del borde tapaba la Aguja desde el mirador |
| F8 | El puente roto estaba enterrado en la mesa |
| F9 | La torre de la baliza estaba sobre el camino |
| F10 | Secretos C1, C2 y C4: tapados o sin salida |
| F11 | Torretas y cristales sobre torres huecas |
| F12 | Columnas del mundo sin terreno definido |
| F13 | Un voxel dentro del muro de salto |
| F14 | Bases de corrientes dentro del bloque Vent |
| F15 | Los cráteres no se distinguían en `mapa-cap1.png` |
| F16 | Las alas se acababan antes de cruzar el cañón |
| F17 | T3 y T4 no veían el suelo |

**Causa común:** `03-mapa.md` describe cada elemento por separado y nada
comprobaba que dos elementos no ocuparan el mismo sitio. Por eso T14 incluye
pruebas de reglas generales (al final), no solo mover cosas.

## Lo que cambió al construirlo

Donde esta lista y una "Corrección de fondo" difieren, vale esta lista.

- **F2:** el muro sube a `y = 47`, no a 40: desde las corrientes de la arena
  (cima 42) se podía planear por encima. La mitad este del muro de la arena también.
- **F3:** el pozo se abre al norte, hacia donde se aterriza, no al sur.
- **F6:** la escalera del pilar toca el disco: no hay hueco que saltar.
- **F8:** el apoyo está en `z 16..18`, y los bloques sueltos cayeron al fondo para
  dejar 4 m limpios entre las mitades.
- **F10:** el hueco es de 4×4 porque el golpe al suelo rompe 3×3. Así, un golpe
  cerca del centro siempre destapa la salida. C2 no usa `secret_cave`: se entra de
  lado y no necesita escalones.
- **F11:** el piso queda una capa bajo el borde roto. Las dos torres sin piso
  tienen puerta, para que nadie quede atrapado.

## Alta gravedad

### F1 — CP5 dentro de la arena

- **Fallo:** CP5 en `(248, 26, 64)` y centro de la arena en `(262, 26, 64)` dan
  una distancia de 14 m. La pelea empieza en `r < 15`. Al reaparecer, el jugador
  entraba a la pelea al instante, sobre el anillo que se cae en la fase 3.
- **Parche de T08:** arena en `(265, 26, 64)`, CP5 en `(246, 26, 64)`, mirador en
  `(285, 26, 64)`. Entre el abismo y el muro quedan 4 m, y otros 4 m al este.
  No cabe más: el mundo mide 288.
- **Corrección de fondo:** hacer sitio, no apretar.
  1. `Cfg.World.SIZE_X`: 288 → 304 (un trozo más). Mesa en `x 244..302`.
  2. Arena con centro `(276, 26, 64)`. El muro va de `x = 259` a `x = 293`.
  3. CP5 en `(250, 26, 64)`: antesala de unos 15 m entre el borde y la arena.
  4. Mirador en `(298, 26, 64)`.
  5. CP5 se activa al pisar la mesa en `x 244..256` en cualquier `z`, no solo a
     2.5 m del pilar. Quien aterriza lejos hoy no lo activa y, si muere, vuelve a
     CP4. Hace falta un campo `box` opcional en `checkpoint` y que
     `CheckpointNode` lo use.
- **Se comprueba con:** CP5 a más de `ARENA_WALL_R + 5` del centro; al reaparecer
  no se emite `radio E15`; aterrizar en `z = 30` activa CP5.

### F2 — Al mirador sin pasar por el jefe

- **Fallo:** la mesa es abierta al norte y al sur de la arena. Comprobado con el
  jugador real: por `z = 84` se rodea y se llega al mirador. Se vería el final sin
  vencer al Colector.
- **Parche de T08:** nada lo impide. No hay trigger de E17 para que no suene antes de tiempo.
- **Corrección de fondo:** que la única salida al este sea la arena.
  1. Muro de Basalt de `y 26..40` en `x = 276`, desde el muro de la arena hasta
     los bordes norte y sur del mundo. Al norte, el hueco del puente (F8) debe
     quedar del lado oeste o cerrado también.
  2. Puerta este en el muro de la arena, `z 61..67`, cerrada desde el inicio. Se
     abre al vencer, junto con la oeste.
  3. En T10, el final exige además `flags.boss_defeated`.
- **Se comprueba con:** la prueba de ruta por `z = 84` ya no pasa; con la puerta
  abierta, sí se llega.

### F3 — La zanja del dash se rodea

- **Fallo:** `03-mapa.md` dice "sin dash no se cruza", pero la zanja solo ocupa
  `z 56..72` y el terreno a los lados es plano. Comprobado: por `z = 50` se llega
  al pozo caminando. El jugador puede no aprender el dash.
- **Parche de T08:** construida como dice el plan.
- **Corrección de fondo:** la zanja cruza toda la zona, `x 50..57, y 14..19,
  z 1..126`, como una grieta del impacto.
  1. La escalera de vuelta sube solo al oeste, en `z 56..57`, y se repite en
     `z 20..21` y `z 106..107` para que nadie camine de más.
  2. Dejar 4 m planos al este (`x 58..61`) para aterrizar. Quitar de esa franja la
     pared del pozo entre `z 61..67` obliga a mover el pozo: ponlo en `z 72..78` y
     deja `z 56..70` libre frente al spawn.
  3. H03 cubre todo el borde oeste (`x 46..49, z 1..126`).
- **Se comprueba con:** ninguna ruta sin dash llega de `x = 48` a `x = 59`; con
  salto y dash desde `z = 64`, sí.

### F4 — CP4 dentro de la escalera del cañón

- **Fallo:** CP4 `(206, 20, 64)` caía dentro de la escalera `x 204..207,
  z 62..66`. Además, 4 columnas no dan para 6 niveles.
- **Parche de T08:** la escalera sube de sur a norte en `z 66..72`. El impulso no va hacia
  el pilar P1: hay que girar en el aire.
- **Corrección de fondo:** una rampa de despegue alineada con P1.
  1. CP4 en `(198, 20, 64)`.
  2. Rampa RuinMetal de `x 202..207`, `z 62..66`, un nivel por bloque hacia el
     este: superficie 21 en `x = 202` y 26 en `x = 207`.
  3. E14 y H12 siguen a CP4.
- **Se comprueba con:** rodar recto hacia el este desde CP4 lleva a `y = 26`; con
  25 voxels, saltar y abrir las alas al final alcanza la corriente U4 sin girar.

### F6 — Escalones de los pilares AP

- **Fallo:** los escalones de 1×1 en `y = 27, 29, 31` flotaban. Comprobado: del
  primero (cima 28) no se pasa al segundo (cima 30). El salto sube 1.85 m y solo
  se superan 2 bloques si hay una pared en que apoyarse.
- **Parche de T08:** tres escalones de 1×1×2 en fila en la cara oeste. Se suben, pero en la
  fase 3 el anillo cae y no hay cómo llegar al primero sin planear.
- **Corrección de fondo:** una escalera de caracol que sirva en las tres fases.
  1. Siete escalones de 1 bloque alrededor del pilar 2×2 (tiene 12 celdas de
     borde): superficies 27 a 33. No necesita saltos.
  2. El primer escalón mira al centro de la arena y queda a 2 m o menos del disco
     de piedra (`r = 8`), con un apoyo Stone 2×2 en `y = 25`.
  3. Los escalones y el apoyo tienen columna hasta `y = 3`: no caen con el anillo.
  4. Los cuatro pilares se giran para quedar simétricos respecto al centro.
- **Se comprueba con:** subir los 4 pilares con el anillo entero y con el anillo
  quitado, partiendo del disco central.

## Media gravedad

### F5 — Torre de lanzamiento de CP3

- **Fallo:** de `(183, 20, 92)` a `(186, 25, 92)` hay 4 columnas para 6 niveles.
- **Parche de T08:** sube de sur a norte en `x 184..186, z 90..97`. Al llegar arriba hay que
  girar 90° hacia la corriente U1.
- **Corrección de fondo:** rampa hacia el este en `x 184..189`, `z 91..93`,
  superficies 21 a 26. El cráter de práctica se corre 3 m: `x 190..203`. U1, su
  Vent, A1 y los 6 voxels se corren 3 m con él. La veta `(204, h, 90)` pasa a
  `(206, h, 106)`.
- **Se comprueba con:** rodar recto desde CP3 lleva a `y = 26`; planear recto
  entra en U1.

### F7 — La Aguja no se veía desde el mirador

- **Fallo:** el muro del borde llega a `y = 40` y el mirador está en `y = 26`, a
  2 m del muro. Tapaba toda la Aguja.
- **Parche de T08:** ventana en el muro (`y 28..40`, `z 57..71`). Se nota que es un recorte y
  se puede saltar fuera del mundo (se muere por `KILL_Y`).
- **Corrección de fondo:** el lado este de la mesa es un acantilado, no un muro.
  1. Sin Basalt por encima de `y = 26` en el borde este entre `z 40` y `z 88`; a
     los lados, roca que baja por escalones.
  2. Baranda RuinMetal de 1 bloque y, detrás, una colisión invisible hasta
     `y = 63` (`StaticBody3D` en `cap1.tscn`; nueva entidad `kind = "barrier"`).
- **Se comprueba con:** el rayo de la cámara del mirador a la cima y a la mitad de
  la Aguja no toca bloques; el jugador no puede salir del mundo.

### F8 — Puente roto

- **Fallo:** la losa iba en `y = 25` dentro de la mesa, que es sólida ahí. No
  "terminaba en el aire".
- **Parche de T08:** se quitó la mesa en `z 1..20` y hay un volumen de muerte abajo. El
  puente sobresale 13 m sobre un hueco.
- **Corrección de fondo:** que se lea como un puente que se rompió.
  1. Cañón al norte con borde irregular (±2 bloques con el ruido del nivel).
  2. Un pilar de apoyo RuinMetal 3×3 en `z = 16`, y al otro lado, en `z 1..3`, el
     arranque de la otra mitad.
  3. Tres bloques sueltos en `z 5..7` y el final del puente roto al azar con la
     semilla.
- **Se comprueba con:** hay aire bajo `z 8..15` y entre las dos mitades quedan al
  menos 4 m sin bloques.

### F9 — Torre de la baliza sobre el camino

- **Fallo:** la línea `(108,44) → (116,64)` atraviesa la torre `x 108..112,
  z 50..54`.
- **Parche de T08:** el camino rodea la torre por `(103,50)` y `(103,58)`.
- **Corrección de fondo:** conservar el desvío y hacerlo útil: un ramal de Dirt de
  3 de ancho va de `(103,54)` a la puerta `(108,52)`, y H13 se muestra también en
  la puerta. Hoy sale a 4 m de la baliza, cuando ya se subió.
- **Se comprueba con:** la regla G2.

### F10 — Secretos C1, C2 y C4

- **Fallo:**
  - C1: el suelo frágil (`y = 12`) quedaba bajo el talud del cráter, sin verse.
    La cueva mide 4 de hondo y no tenía salida.
  - C2: la pared frágil quedaba detrás de una capa de piedra, y las esquinas del
    techo de la cueva quedaban abiertas.
  - C4: hoyo de 5 de hondo sin salida.
- **Parche de T08:** rebaje sobre C1, escalones Stone bajo el hueco en C1 y C4, y hueco de
  entrada y caja de piedra en C2.
- **Corrección de fondo:**
  1. Una función `secret_cave(hole, floor_y, exit)` en el constructor que siempre
     deja: frágil a la vista, techo cerrado y una salida sin saltos difíciles.
     Las tres cuevas la usan.
  2. C1 sale del talud: hueco `x 19..21, z 67..69`, donde el suelo es plano
     (`h = 13`). Una mancha de Dirt alrededor lo sugiere.
  3. C4: el último tramo hoy pide saltar. Debe salirse rodando: deja 2 bloques de
     aire sobre cada escalón (`STEP_UP_HEADROOM`).
- **Se comprueba con:** la regla G3 en las tres cuevas.

## Baja gravedad

### F11 — Encima de torres huecas

- **Fallo:** T3, T4 y los 6 cristales de U3 iban sobre torres sin techo.
- **Parche de T08:** techo completo en esas tres torres. Las alturas (10, 9, 12, 11, 13 y
  18) son fijas para que U2 y U3 suban más que sus torres.
- **Corrección de fondo:** `ruin_tower` recibe un piso opcional (`floor_y`) y deja
  las capas rotas por encima como parapeto. La torreta queda a la vista por los
  huecos. Escribir las alturas en la tabla de Z2.

### F12 — Columnas sin terreno

- **Fallo:** nadie definía `x 1..3`, `x = 208` ni `x 284..286`. Quedaban zanjas
  hasta `y = 2` de las que no se sale.
- **Parche de T08:** las zonas vecinas se alargan.
- **Corrección de fondo:** rangos sin huecos en `03-mapa.md` y la regla G1.

### F13 — Voxel dentro del muro de salto

- **Fallo:** la línea de 10 voxels cruza `x = 33`, donde está el muro.
- **Parche de T08:** la línea salta `x = 33` y llega a `x = 40`.
- **Corrección de fondo:** que enseñe el salto: 3 voxels en el suelo antes del
  muro, 3 en arco sobre él (alturas 14.5, 15.5 y 14.5) y 4 después. Siguen siendo
  25 en Z0.

### F14 — Bases de corrientes

- **Fallo:** U4 a U6 empezaban en el mismo `y` que su bloque Vent.
- **Parche de T08:** la base es la cara de arriba del Vent y la cima no cambia.
- **Corrección de fondo:** escribir en `03-mapa.md`: "la base de una corriente es
  la superficie del Vent; el alto se mide hasta la cima indicada".

### F15 — Cráteres invisibles en el mapa

- **Fallo:** el mapa pinta solo el color del bloque. Un cráter que muestra Dirt no
  se distingue del suelo de Dirt.
- **Corrección de fondo:** en `tools/map_png.gd`, aclarar u oscurecer cada píxel
  según la diferencia de altura con el bloque del oeste. La pantalla de mapa de
  T09 debe usar la misma regla.

### F16 — Las alas se acababan antes de cruzar el cañón

- **Fallo:** se descubrió al probar T14. Con los 25 voxels de CP4 (3.5 s de vuelo),
  la ruta U4 → U5 → U6 dejaba 0 s al salir de U6 y se caía junto a la mesa. El
  zigzag de los pilares (`z` 64, 56 y 70) alargaba los tramos.
- **Corrección de fondo:** pilares en `z` 64, 59 y 64. Quedan 0.6 s al llegar arriba
  de U6 y se aterriza unos 5 m dentro de la mesa.
- **Se comprueba con:** `test_the_canyon_can_be_crossed`.

### F17 — T3 y T4 no veían el suelo

- **Fallo:** en el centro de un techo de 5×5, el borde tapa la vista hacia abajo. Las
  torretas nunca habrían disparado a quien pasa por el camino.
- **Corrección de fondo:** están en un hueco del borde, del lado del camino.
- **Se comprueba con:** `test_turrets_on_towers_see_the_path`.

## Reglas generales

Están en `tests/unit/test_cap1_rules.gd`, para que un cambio futuro del mapa no
repita estos fallos.

| Regla | Qué comprueba |
|---|---|
| G1 | Toda columna de `x 1..SIZE_X-2, z 1..126` tiene suelo a la altura de su zona o está sobre un volumen de muerte |
| G2 | Ningún edificio toca un camino, salvo en sus puertas |
| G3 | De toda cueva o zanja se sale: hay un recorrido con pasos de 1 bloque y 2 de aire encima |
| G4 | Todo punto de control tiene 3×3 bloques de suelo plano y 2 de aire, fuera de todo trigger de pelea |
| G5 | Lo obligatorio no se rodea: sin la zanja, el pozo o la arena, no hay camino a pie entre los dos lados |

G5 se prueba con una búsqueda en anchura sobre la cuadrícula: celdas donde cabe la
esfera, pasos de 1 bloque hacia arriba y cualquier caída.

## Lo que falta comprobar jugando

- Subir el pozo y las corrientes con un jugador real: las pruebas usan un control
  automático que no duda ni se equivoca (T12).
- F2 y F1 dependen también de T09 (usar `area` y `barrier`) y T10 (abrir y cerrar las
  puertas, y exigir `boss_defeated` para el final).
