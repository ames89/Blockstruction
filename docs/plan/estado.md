# Estado de las tareas

Estados: `pendiente`, `en curso (rama)`, `hecha (PR)`, `bloqueada (motivo)`.
Cambia solo la fila de tu tarea.

## Capítulo 1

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
| T08 Nivel | hecha (cap1/T08-nivel) | T01 | Fallos del mapa con arreglo provisional: ver T14. |
| T09 Nivel jugable e historia | pendiente | T05, T07, T08 | |
| T10 Jefe y final | pendiente | T09 | |
| T11 Menús, sonido y exportar | pendiente | T04 | |
| T13 Armas (espada, pistola, escopeta, bazuca) | pendiente | T07 | Antes de T12 |
| T14 Correcciones de fondo del mapa | pendiente | T08 | Conviene antes de T09 y T10. Ver `05-correcciones-mapa.md` |
| T12 Revisión | pendiente | todas | |
