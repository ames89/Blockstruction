# T09 — Nivel jugable e historia (dividida)

Esta tarea era demasiado grande y se dividió en tres. Hazlas en orden, un PR por
cada una. Donde otro documento dice "T09", se refiere a estas tres.

| Tarea | Qué deja listo |
|---|---|
| [T09a](T09a-nivel-jugable.md) | El nivel se juega de CP0 a CP5: entidades, guardado, muerte, triggers y consola |
| [T09b](T09b-historia.md) | Eco, pistas, terminal y Brisa |
| [T09c](T09c-coleccionables-mapa.md) | Fragmentos, chapas, inventario, huella, mapa y baliza |

La revisión del 2026-12-23 comparó el plan con el código de T01 a T08 y T14.
Cada fallo quedó asignado a una tarea:

| # | Fallo | Se corrige en |
|---|---|---|
| R1 | Las partes de Brisa (usadas o guardadas) se pierden al morir antes del siguiente punto de control | T09b |
| R2 | Con la bolsa casi llena no entran los 12 voxels de Brisa | T09b |
| R3 | Un fragmento sin recoger se pierde al salir y cargar | T09c |
| R4 | Cambiar la escena inicial rompe `--scene` y `--quality`; la web no llega al nivel | T09a |
| R5 | El plan usaba `Game.state`, que no existe | Corregido en el plan |
| R6 | Faltan `tp`, `cp`, `kill`, `flag` y `--cp` | T09a |
| R7 | `EnemyBase` no tiene enemigos dormidos | T09a |
| R8 | Los enemigos vivos no vuelven a su inicio cuando mueres | T09a |
| R9 | Los volúmenes de muerte no tienen cómo matar al jugador | T09a |
| R10 | `block_broken` no dice cuántos voxels salieron | T09c |
| R11 | Las pantallas no liberan el ratón; no se puede bloquear al jugador ni mover la cámara | T09b |
| R12 | El plan no pedía HUD, rueda, táctil, luz ni la Aguja en el nivel | T09a |
| R13 | La prueba del recorrido no pasaba por todos los triggers | T09a |
| R14 | H07 pedía golpear antes de enseñar a armar el bastón | Orden corregido en el plan; T09b |
| R15 | El plan decía que la arena está abierta, y la puerta este empieza cerrada | Corregido en el plan |
| R16 | La prueba de 20 enemigos falla a veces si la máquina está cargada | T09a |
