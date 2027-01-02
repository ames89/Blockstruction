# Estado de las tareas

Estados: `pendiente`, `en curso (rama)`, `hecha (PR)`, `bloqueada (motivo)`.
Cambia solo la fila de tu tarea.

## Capítulo 1: pendientes

| Tarea | Estado | Depende de | Notas |
|---|---|---|---|
| T09c Coleccionables, huella y mapa | pendiente | T09b | |
| T10 Jefe y final | pendiente | T09c, T25 | Parry y aturdimiento: ver `T10-jefe.md`. |
| T11 Menús, sonido y exportar | pendiente | T04 | |
| T13 Armas (espada, pistola, escopeta, bazuca) | pendiente | T07 | Antes de T12 |
| T19 Colocar las armas en el nivel | pendiente | T09c, T13 | Lugares decididos con Angel. Antes de T12 |
| T26 Mejoras de armas | pendiente | T13, T19, T25 | Pedido de Angel. Antes de T12. |
| T12 Revisión | pendiente | todas | |
| T27 Armas mejores en zonas opcionales | bloqueada (empieza con el capítulo 2) | T13, T25, T26 | Pedido de Angel. |

## Capítulo 1: hechas

| Tarea | Estado | Depende de | Notas |
|---|---|---|---|
| T00 Base del repo | hecha (#4) | — | |
| T01 Mundo de bloques | hecha (#5) | T00 | |
| T02 Movimiento | hecha (cap1/T02-movimiento) | T00 | |
| T03 Cámara y controles | hecha (#7) | T01, T02 | |
| T04 Voxels y vida | hecha (#9) | T03 | |
| T05 Planeador | hecha (cap1/T05-planeador) | T04 | Las unitarias e integración de planeo pasan; captura no disponible en este entorno. |
| T06 Minar y bastón | hecha (cap1/T06-minar-baston) | T04 | Tests oficiales: 120 unitarias y 43 de integración pasan. |
| T07 Enemigos | hecha (cap1/T07-enemigos) | T06 | 20 enemigos a 120 FPS en Mac (calidad baja). Paso de física 4.4 ms en headless. |
| T08 Nivel | hecha (cap1/T08-nivel) | T01 | Fallos del mapa corregidos en T14. |
| T09a Nivel jugable | hecha (#13) | T05, T07, T08 | T09 se dividió en tres; ver el historial de git. |
| T09b Historia: Eco, terminal y Brisa | hecha (claude/project-thread-vmys6c) | T09a, T15 | |
| T14 Correcciones de fondo del mapa | hecha (cap1/T14-correcciones-mapa) | T08 | Medidas finales en `03-mapa.md`. |
| T15 Una bolsa por material | hecha (claude/project-thread-vmys6c) | T09a | Va antes de T09b, que usa las reglas de la bolsa. |
| T16 Saltarín y gusano | hecha (claude/project-thread-hvjhoz) | T07, T09a | Pedido de Angel: enemigos que no se deslizan. |
| T17 Pausa y chispas al golpear | hecha (claude/project-thread-utds1j) | T07 | Pedido de Angel. La espada (T13) lo reutiliza. |
| T18 Combo de tres golpes | hecha (claude/project-thread-utds1j) | T17 | Pedido de Angel. Incluye bastón el doble de resistente. |
| T20 Soldado destructible | hecha (claude/project-thread-kdoep3) | T07, T17 | Pedido de Angel. Primera versión, solo el Soldado. |
| T21 Los demás enemigos pierden partes | hecha (claude/project-thread-kdoep3) | T20 | Ladrón, Torreta, Ave y Saltarín. |
| T22 Ataque del Soldado sin brazos | hecha (claude/project-thread-kdoep3) | T20 | Pedido de Angel: cae hacia adelante, estilo Caballero Negro. |
| T23 Animar el golpe del Soldado | hecha (claude/project-thread-kdoep3) | T22 | Pedido de Angel. |
| T24 Pausa e instrucciones | hecha (claude/project-thread-l1i9mt) | T03 | Pedido de Angel. Adelanta parte de T11. |
| T28 Franja sur opcional | hecha (#48) | T09b | Pedido de Angel: foso de práctica y reto de planeo. |
| T25 Parry y barra de aturdimiento | hecha (claude/project-thread-rkmzf6) | T07, T17 | Pedido de Angel. |
