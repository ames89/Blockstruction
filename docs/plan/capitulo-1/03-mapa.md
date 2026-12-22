# Mapa del capítulo 1

## Convenciones

- Coordenadas en bloques: `x` hacia el este, `y` hacia arriba, `z` hacia el sur.
- El bloque `(x, y, z)` ocupa el cubo `[x, x+1) × [y, y+1) × [z, z+1)`.
- **Altura del suelo `h`**: hay bloques sólidos en `y < h`. La superficie está en
  `y = h`. Una entidad "en el suelo" tiene su centro en `y = h + 0.5`.
- Las cajas se escriben `x0..x1, y0..y1, z0..z1` y son **inclusivas** en los dos
  extremos.
- Si una medida de este archivo no resulta jugable (no se alcanza un salto, una
  plataforma queda tapada), corrígela lo mínimo, anota el cambio aquí y en
  `aprendizajes.md`.

## Cambios hechos en T08

Mandan sobre las tablas de abajo hasta que T14 los reemplace. El porqué y la
solución de fondo están en [`05-correcciones-mapa.md`](05-correcciones-mapa.md).

| Elemento | Construido así |
|---|---|
| Terreno | Z0 cubre `x 1..66`, Z2 `x 140..208`, la mesa `x 244..286` |
| Voxels en línea de Z0 | De `x = 30.5` a `40.5`, sin `33.5` (muro) |
| Secretos C1 y C4 | Escalones Stone bajo el hueco para salir. C1: rebaje `y 13..14` sobre el frágil |
| Secreto C2 | Caja Stone que cierra la cueva; entrada carve `x 125, y 20..22, z 104..106` |
| Colinas del bosque | Bajan a `h = 20` en los 3 m junto a caminos y edificios |
| Camino de Z1 | Entre `(108,44)` y `(116,64)` pasa por `(103,50)` y `(103,58)` |
| Torres de Z2 | Alturas 10, 9, 12, 11, 13 y 18, en el orden de la tabla. Techo en `(152,58)`, `(186,68)`, `(198,30)` y `(156,26)` |
| Torre de lanzamiento | `x 184..186`, sube de `z = 97` a `z = 93`; cima `y = 26` en `z 90..92` |
| Torre de salto | `x 204..207`, sube de `z = 72` a `z = 68`; cima `y = 26` en `z 66..67` |
| Corrientes | La base es la cara de arriba del Vent; la cima no cambia |
| Mesa | Empieza en `z = 21`. En `z 1..20` hay vacío y un volumen de muerte: ahí termina el puente roto |
| Arena | Centro `(265, 26, 64)`. Escalones AP de 1×1×2 en fila en la cara oeste, cimas 28, 30 y 32 |
| CP5 y mirador | `(246, 26, 64)` y `(285, 26, 64)` |
| Muro este | Ventana `y 28..40, z 57..71` para ver la Aguja |

## Vista general (desde arriba)

```
z=0   ┌──────────────────────────────────────────────────────────────────┐ Basalto
      │  Z0 Cráter     │  Z1 Bosque         │  Z2 Ruinas      │ Z3 Cañón │
      │  x 4..65       │  x 66..139         │  x 140..207     │ x 208..283
      │                │      Puesto 7 ●CP1 │                 │  abismo  │ mesa
      │      ●CP0      │                    │         hangar  │ x209..243│ x244..283
z=64  │   spawn ─────► barrera ─► bosque ─► ●CP2 ─► ruinas ─► ●CP3 ●CP4 ─► pilares ─► ●CP5 jefe ─► mirador
      │                │   bifurcación norte/sur                │          │
z=127 └──────────────────────────────────────────────────────────────────┘
                                                          la Aguja: x=900, z=64 (solo se ve)
```

Mundo: `288 × 64 × 128`. Capas comunes en todo el mundo:

- `y = 0..1`: Basalt.
- Desde `y = 2` hasta `h - 5`: Stone. De `h - 4` a `h - 2`: Dirt. `h - 1`: la
  superficie de la zona.
- Paredes de Basalt en `x = 0`, `x = 287`, `z = 0`, `z = 127`, de `y = 0..40`.
  Fuera de la cuadrícula todo cuenta como sólido para colisión.

## Funciones del constructor (`levels/cap1/build_cap1.gd`)

El nivel se genera por código con estas funciones. Usa la semilla `WORLD.SEED`.

```gdscript
func fill(a: Vector3i, b: Vector3i, block: int) -> void        # caja inclusiva
func carve(a: Vector3i, b: Vector3i) -> void                   # = fill con Air
func sphere(c: Vector3, r: float, block: int) -> void          # bloques con centro a ≤ r
func heightmap(x0: int, z0: int, x1: int, z1: int, h: Callable, surface: int) -> void
func hollow_box(a: Vector3i, b: Vector3i, block: int) -> void  # solo paredes, sin techo ni piso
func tree(x: int, z: int, trunk_h: int, canopy: int, leaves: int) -> void   # canopy 3 o 5
func ruin_tower(x0: int, z0: int, size: int, y0: int, height: int, broken_top: bool) -> void
func disc(cx: float, cz: float, y: int, r: float, block: int) -> void
```

Más abajo se escriben con la forma corta de la tabla (`fill x 33..33, y 13..14,
z 58..70`); conviértela a `fill(Vector3i(33,13,58), Vector3i(33,14,70), ...)`.

El nivel se **hornea**: `tools/bake_cap1.gd` corre el constructor y guarda
`levels/cap1/cap1.voxels`. El juego carga ese archivo, no construye en vivo.

`ruin_tower`: `hollow_box` de RuinMetal. Si `broken_top`, quita cada bloque de las 3
capas de arriba con probabilidad 0.5 (con el RNG con semilla).

## Z0 — Cráter del despertar (x 4..65)

Enseña: rodar, saltar, dash, salto de pared, golpe al suelo.

| Elemento | Dónde | Cómo |
|---|---|---|
| Terreno | x 4..61, z 1..126 | Centro `(28, 64)`. `d` = distancia al centro. `h = 13` si `d < 12`; de 13 a 20 lineal entre `d = 12` y `d = 22` (redondeado); `h = 20` si `d ≥ 22`. Superficie: Sand si `d < 12`, Dirt si `d < 22`, Grass si no |
| Esferas caídas (decoración) | `(22,13,58) (34,13,60) (25,13,71) (33,13,69) (30,13,55)` | `sphere(r=1.5, RuinMetal)` con centro 0.5 bajo la superficie |
| Spawn | `(28, 13.5, 64)` | |
| CP0 | `(28, 13, 66)` | `minVoxels = 0` |
| Muro de salto | x 33..33, y 13..14, z 58..70 | RuinMetal, 2 de alto: hay que saltar |
| Zanja del dash | carve x 50..57, y 14..19, z 56..72 | 8 de ancho. Sin dash no se cruza (el salto llega a ≈ 6.6 m). En el borde norte (z 56..57) una escalera de 1 bloque por paso para volver a subir |
| Barrera del frente | fill x 62..66, y 20..29, z 1..126 | RuinMetal, cruza todo el mapa |
| Pozo de salto de pared | Pared `fill x 58..58, y 20..29, z 61..67`; tapa norte `fill x 58..61, y 20..29, z 61..61` | Hueco de 3 (x 59..61) entre la pared y la barrera. Abierto al sur. Se sube a `y = 30` |
| Cuarto del golpe | carve x 63..65, y 20..28, z 62..66 | Dentro de la barrera |
| Tapa frágil | fill x 63..65, y 29..29, z 63..65 | Fragile. Golpe al suelo desde arriba la rompe |
| Salida al bosque | carve x 66..66, y 20..22, z 63..65 | Puerta en la cara este del cuarto |
| Secreto C1 | Fragile `fill x 22..24, y 12..12, z 74..76`; cueva `carve x 21..25, y 9..11, z 73..77` | Chapa C1 + 10 voxels dentro |

Voxels sueltos (genéricos, 25 en total):

- 10 en línea de `(30, 13.5, 64)` a `(39, 13.5, 64)`, uno por metro (enseña a rodar).
- 6 junto a las esferas caídas, uno a 2 m al este de cada una (y uno extra en `(28, 13.5, 60)`).
- 4 encima del muro de salto, en `z = 62, 64, 66, 68`, `y = 15.5`.
- 5 en el fondo de la zanja, en `x = 51..55`, `z = 64`, `y = 14.5`.

Pistas en pantalla (ver `04-historia.md`): H01 al iniciar, H02 a 4 m del muro de
salto, H03 a 4 m de la zanja, H04 al entrar al pozo, H05 al llegar a `y ≥ 30`.

## Z1 — Bosque cuadriculado (x 66..139)

Enseña: minar, bastón, ruido, mapa, primeros enemigos.

| Elemento | Dónde | Cómo |
|---|---|---|
| Terreno | x 67..139 | `h = 20 + round(2 × ruidoDeValor(x/12, z/12))`, ruido en `[-1, 1]`. Superficie Grass |
| Camino | Línea por `(67,64) → (86,64) → (88,40) → (108,44) → (116,64)`. Desde ahí, **norte**: `(122,92) → (136,72) → (138,64)`; **sur**: `(124,52) → (130,36) → (136,56) → (138,64)` | 6 de ancho, superficie Dirt, `h = 20` fijo, sin árboles |
| Árboles | 70 árboles, Poisson con distancia mínima 5 | A más de 3 m del camino y de estructuras. Tronco Wood 1×1 de 4 a 7 de alto, copa de 3 o 5. El 15 % con copa de GridCube |
| Parches de la Cuadrícula | 6 discos de radio 3 a 5 | Superficie GridCube, fuera del camino |
| Puesto 7 | `hollow_box x 83..92, y 20..22, z 31..40` RuinMetal; puertas carve `x 86..88, z 40` y `x 92, z 34..36` (y 20..22) | Campamento del ejército |
| Terminal | `(87.5, 20, 35.5)` | Da el mapa y el bastón |
| CP1 | `(86, 20, 38)` | `minVoxels = 10` |
| Vetas de cristal | `(100, h, 26) (112, h, 100) (126, h, 30)` | `sphere(r=1.5, Crystal)` con centro en la superficie |
| Torre de la baliza | `ruin_tower(x0=108, z0=50, size=5, y0=20, height=14, broken_top=false)`; puerta carve `x 108, y 20..21, z 52` | Hueco interior 3×3 para saltos de pared. Arriba, plataforma `fill x 112..114, y 33..33, z 50..54` RuinMetal |
| Baliza B1 | `(113, 34, 52)` | Cuesta 10 voxels, revela Z1 en el mapa |
| Claro marcado | Centro `(96, 100)`, radio 7, sin árboles; anillo de GridCube en `r = 7` | Aquí está el Soldado élite SE1 |
| Troncos gemelos (secreto C3) | Troncos Wood `fill x 76..77, y 20..31, z 95..96` y `fill x 81..82, y 20..31, z 95..96`; copa Leaves `fill x 74..84, y 32..34, z 93..98` con hueco `carve x 78..80, y 32..34, z 95..96` | Se sube con saltos de pared entre troncos. Chapa C3 + 8 voxels encima de la copa, en `(79, 35.5, 97)` |
| Loma del secreto C2 | `sphere(131, 20, 105, r=6, Stone)` (solo la mitad de arriba importa); pared Fragile `fill x 126..126, y 20..22, z 104..106`; cueva carve `x 127..132, y 20..23, z 103..107` | Chapa C2 + 10 voxels + 2 bloques Crystal dentro |
| CP2 | `(138, 20, 64)` | `minVoxels = 15` |

Voxels sueltos en Z1 (genéricos, 45): 5 grupos de 3 sobre el camino cada 15 m
desde `x = 70`; 8 dentro del Puesto 7; 6 alrededor de cada veta de cristal (18);
4 encima de la plataforma de la baliza.

Enemigos de Z1:

| Id | Tipo | Dónde |
|---|---|---|
| S1 | Soldado | patrulla `(96,·,44) ↔ (104,·,44)` |
| S2 | Soldado | patrulla `(106,·,58) ↔ (106,·,70)` |
| S3 | Soldado | quieto en `(98,·,80)` |
| T1 | Torreta | sobre pilar RuinMetal 2×2 de 4 de alto en `(102,·,36)` |
| T2 | Torreta | sobre pilar 2×2 de 5 de alto en `(114,·,74)` |
| L1 | Ladrón | `(110,·,98)` |
| L2 | Ladrón | `(124,·,34)` |
| SE1 | Soldado élite | centro del claro marcado, suelta F1 |
| Emboscada | L3, L4, L5 salen del suelo en `(120,·,86) (123,·,90) (119,·,92)`; S4, S5 en `(126,·,88) (118,·,96)` | Se activan al entrar a la caja `x 118..126, z 84..92` (camino norte) |

Disparadores de Z1: E03 al entrar a `x ≥ 68`; E04 a 18 m de la terminal; E07 al
entrar en radio 6 de `(116, 64)`; E08 al morir el último de la emboscada.

## Z2 — Ruinas del frente (x 140..207)

Enseña: planeador, corrientes de aire, aves, la decisión de Brisa.

| Elemento | Dónde | Cómo |
|---|---|---|
| Terreno | x 140..207 | `h = 20`. Superficie Dirt (60 %) y Sand (40 %), mezclado por ruido |
| Cráteres | 12, con semilla, fuera del camino y de estructuras | `sphere(r = 3..6, Air)` con centro en `y = 21` |
| Trincheras | carve `x 144..176, y 17..19, z 47..49` y `x 150..190, y 17..19, z 79..81` | 3 de hondo, 3 de ancho |
| Torres rotas | 6 `ruin_tower(size=5, height=8..18, broken_top=true)` en `(146,26) (152,58) (170,44) (186,68) (198,30) (156,26)` | La de `(156,26)` es la más alta: `height=18`, `broken_top=false`, techo `fill x 156..160, y 37..37, z 26..30` |
| Planeadores caídos (decoración) | 4 losas RuinMetal de 5×1×3 medio enterradas | Cerca del camino |
| Hangar | `hollow_box x 164..180, y 20..29, z 84..100` RuinMetal; techo `fill x 164..180, y 30..30, z 84..100`; cara oeste abierta carve `x 164, y 20..27, z 86..98`; brecha este carve `x 180, y 20..26, z 88..96` | Adentro está Brisa |
| Brisa | `(174, 20.5, 92)` | Ver `04-historia.md` |
| Secreto C4 | Fragile `fill x 176..178, y 19..19, z 96..98`; hoyo carve `x 175..179, y 15..18, z 95..99` | Chapa C4 + 10 voxels + 4 Crystal |
| CP3 | `(182, 20, 92)` | `minVoxels = 12`. Se activa al salir por la brecha este |
| Torre de lanzamiento | Escalera RuinMetal de 1 bloque por paso de `(183, 20, 92)` a `(186, 25, 92)`, 3 de ancho | Arriba en `y = 26` |
| Cráter de práctica | carve `x 187..200, y 12..19, z 84..100` | 14 m de ancho. El fondo `y = 12` tiene escalera para volver al oeste y 6 voxels |
| Corriente U1 | `(194, 12, 92)`, radio 2.5, alto 18 | Vent 3×3 en el fondo |
| Corriente U2 | `(163, 20, 28)`, radio 2.5, alto 22 | Sube junto a la torre alta para llegar a TE1 |
| Corriente U3 | `(196, 20, 40)`, radio 2.5, alto 16 | Lleva a la torre `(198,30)` con 6 voxels de cristal arriba |
| Vetas de cristal | `(146,h,20) (176,h,40) (190,h,110) (204,h,90) (204,h,58)` | `sphere(r=1.5, Crystal)` |
| CP4 | `(206, 20, 64)` | `minVoxels = 25`. Borde del cañón |

Voxels sueltos en Z2 (genéricos, 40): 4 grupos de 4 en el camino de CP2 al hangar;
8 dentro del hangar; 6 en el fondo del cráter de práctica; 10 repartidos por las
trincheras.

Enemigos de Z2:

| Id | Tipo | Dónde |
|---|---|---|
| S6 | Soldado | patrulla `(148,·,64) ↔ (160,·,64)` |
| S7 | Soldado | quieto en `(160,·,96)` |
| T3 | Torreta | encima de la torre `(152,58)` |
| T4 | Torreta | encima de la torre `(186,68)` |
| TE1 | Torreta élite | techo de la torre alta, `(158, 38, 28)`, suelta F2 |
| A1 | Ave | ancla `(194, 28, 92)`. Se activa con la bandera `glider_unlocked` |
| A2 | Ave | ancla `(170, 30, 50)` |
| A3 | Ave | ancla `(196, 30, 60)` |

Disparadores de Z2: E10 al entrar a `x ≥ 140`; E11 a 20 m de Brisa; E14 en CP4.

## Z3 — Borde del Cañón de viento (x 208..283)

Enseña: cadena de corrientes con planeador grande. Jefe.

| Elemento | Dónde | Cómo |
|---|---|---|
| Abismo | carve `x 209..243, y 3..63, z 1..126`; piso Sand en `y = 2` | Volumen de muerte `x 209..243, y 0..6, z 1..126` |
| Torre de salto | Escalera RuinMetal en `x 204..207, z 62..66` hasta `y = 26` | |
| Pilar P1 | Stone `fill x 213..215, y 3..17, z 63..65`; Vent arriba `y = 18` | Corriente U4 de `y 18` a `36`, radio 2.5 |
| Pilar P2 | Stone `fill x 223..225, y 3..21, z 55..57`; Vent `y = 22` | U5 de `22` a `40` |
| Pilar P3 | Stone `fill x 233..235, y 3..19, z 69..71`; Vent `y = 20` | U6 de `20` a `40` |
| Ave A4 | ancla `(228, 40, 64)` | Se activa al pasar `x ≥ 216` |
| Mesa | x 244..283, `h = 26`, superficie Grass. Pared del acantilado Stone de `y 3..25` en `x = 244` | |
| CP5 | `(246, 26, 64)` | `minVoxels = 25`. Se activa al aterrizar en la mesa |
| Arena del jefe | Centro `(265, 26, 64)`. Muro Basalt de `r = 17`, `y 26..29`, con entrada al oeste `z 61..67` | Ver abajo |
| Puente roto (adelanto del capítulo 2) | Losa RuinMetal `fill x 260..264, y 25..25, z 8..32` que termina en el aire en `z = 8` | El mapa lo marca con "?" |
| Mirador | `(280, 26, 64)`, mirando al este | Disparador del final |

Arena del jefe:

- Disco interior `r ≤ 8`: Stone, apoyado en columnas Stone hasta `y = 3`.
- Anillo `8 < r ≤ 15`: una sola capa de Sand en `y = 25`, con aire debajo hasta
  `y = 3`. En la fase 3 se cae. Volumen de muerte bajo el anillo en `y < 20`.
- Pilares AP1..AP4 en `r = 11`, ángulos 45°, 135°, 225°, 315°: Stone 2×2 de
  `y = 26` a `32` (cima en `y = 33`), con columna hasta `y = 3`. Escalones de 1×1
  pegados por fuera en `y = 27, 29, 31` para subir saltando.
- Corrientes U7..U10 en `r = 13`, ángulos 0°, 90°, 180°, 270°: Vent 2×2 en
  `y = 25` sobre columna Stone, de `26` a `42`, radio 2.
- Al entrar en `r < 15` se cierra la entrada (`fill` de Basalt en el hueco) y
  empieza la pelea. Al ganar, se abre.

## Puntos de control

| Id | Posición | `minVoxels` | Se activa |
|---|---|---|---|
| CP0 | `(28, 13, 66)` | 0 | al iniciar |
| CP1 | `(86, 20, 38)` | 10 | al tocarlo |
| CP2 | `(138, 20, 64)` | 15 | al tocarlo |
| CP3 | `(182, 20, 92)` | 12 | al tocarlo |
| CP4 | `(206, 20, 64)` | 25 | al tocarlo |
| CP5 | `(246, 26, 64)` | 25 | al tocarlo |

## La Aguja (solo se ve)

Base en `(900, 0, 64)`, de 60 × 60 m, 420 m de alto. Pisos cúbicos que se
achican hacia arriba (6 pisos, cada uno 80 % del anterior), color #1d1b26 con
líneas moradas que brillan. Material sin niebla (`disable_fog = true`). La
cámara usa `far = 1500`. Debe verse desde el spawn, por encima de la barrera.

## Coleccionables del capítulo

| Tipo | Cantidad | Dónde |
|---|---|---|
| Chapas del escuadrón | 4 | C1 (Z0), C2 y C3 (Z1), C4 (Z2) |
| Fragmentos marcados | 2 | F1 (SE1), F2 (TE1) |
| Partes de Brisa | 12 voxels | Z2, hangar |
