# T08 — Construir el nivel del capítulo 1

**Depende de:** T01. **Lee:** `03-mapa.md` completo; `02-valores.md` (BLOCKS, WORLD).

## Objetivo

La geometría completa del capítulo (horneada) y la lista de todas sus entidades
como datos. Esta tarea no hace jugable el nivel: T09 lo conecta. Así avanza en
paralelo con T03 a T07.

## Pasos

1. `levels/cap1/build_cap1.gd` (pura): las funciones del constructor de
   `03-mapa.md` y `build(grid: VoxelGrid, rng: Rng)`, que arma: capas comunes,
   Z0, Z1, Z2, Z3, la arena y las paredes del borde, cada zona en su función
   (`_build_z0`, ...). Usa solo los números de `03-mapa.md`; si necesitas uno
   nuevo (por ejemplo, la forma de un cráter), ponlo como constante al inicio
   del archivo con un comentario.
2. `tools/bake_cap1.gd`: corre el constructor y guarda
   `levels/cap1/cap1.voxels`. Se sube al repo. Si el constructor cambia, se
   vuelve a hornear en el mismo PR.
3. `levels/cap1/entities.gd` (pura): `static func all() -> Array[Dictionary]`.
   Cada entidad tiene `kind` y sus campos:

   | `kind` | Campos |
   |---|---|
   | `spawn` | `pos` |
   | `checkpoint` | `id`, `pos`, `min_voxels`, `area` (`AABB`; vacía = radio normal) |
   | `voxel` | `id`, `pos`, `voxel` (`generic`, `crystal`) |
   | `enemy` | `id`, `type` (`soldier`, `thief`, `turret`, `bird`), `elite`, `pos`, `patrol` (`[a, b]` o vacío), `group`, `dormant`, `drops` |
   | `updraft` | `id`, `base`, `radius`, `height`, `requires_flag` |
   | `terminal`, `beacon`, `brisa`, `overlook` | `id`, `pos` |
   | `chapa` | `id`, `pos` |
   | `trigger` | `id`, `box` (`AABB`) o `center` + `r`, `event` |
   | `kill_volume` | `box` |
   | `barrier` | `id`, `box`: pared invisible (T14) |
   | `boss_arena` | `center`, `radius` |

   Ids como en `03-mapa.md` (CP0, S1, T1, U1, C1...). Voxels sueltos
   `v_<zona>_<n>`. La `y` de lo que está "en el suelo" sale de
   `ground_at(x, z)` sobre la cuadrícula ya construida.
4. Pistas y líneas de Eco que dependen de lugar van como `trigger` con
   `event = "hint:H02"` o `"radio:E03"`. Las que dependen de otra cosa (E05, por
   ejemplo) las dispara T09.
5. `levels/cap1/aguja.tscn`: la Aguja según `03-mapa.md`.
6. Escena `tests/scenes/cap1_view.tscn`: carga `cap1.voxels`, dibuja todo, cámara
   libre (WASD + ratón, Shift rápido), entidades como marcadores de color con su
   id en `Label3D` (checkpoint verde, enemigo rojo, voxel amarillo, corriente
   celeste, trigger caja de alambre). `G` muestra una rejilla cada 16 m.
7. `tools/map_png.gd`: genera `docs/plan/capitulo-1/mapa-cap1.png` (vista
   cenital, 1 px = 1 bloque, color del bloque de arriba, entidades encima). Se
   sube al repo para que Angel vea el nivel.

## Criterios de aceptación

- [x] Unitaria: hornear dos veces da el mismo archivo (compara hash).
- [x] Unitaria: todas las entidades dentro del mundo, ninguna dentro de un bloque
      sólido, ids únicos.
- [x] Unitaria: existen CP0..CP5, S1..S7, T1..T4, TE1, SE1, L1..L5, A1..A4,
      U1..U10, C1..C4, B1.
- [x] Unitaria: 25 voxels sueltos en Z0, 45 en Z1, 40 en Z2 (más los de secretos).
- [x] Hornear tarda menos de 20 s; cargar `cap1.voxels` y armar los trozos,
      menos de 5 s.
- [x] Capturas desde 4 puntos fijos de `cap1_view.tscn` (spawn, Puesto 7, hangar,
      arena).
- [x] `mapa-cap1.png` generado y subido.

## Fuera de alcance

Que el nivel se juegue (T09). Cambiar el diseño del mapa: si algo no funciona,
corrígelo lo mínimo y anótalo en `03-mapa.md`.
