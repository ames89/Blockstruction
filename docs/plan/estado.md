# Estado de las tareas

Estados: `pendiente`, `en curso (rama)`, `hecha (PR)`, `bloqueada (motivo)`.
Cambia solo la fila de tu tarea.

## Capítulo 1

| Tarea | Estado | Depende de | Notas |
|---|---|---|---|
| T00 Base del repo | hecha (#4) | — | |
| T01 Mundo de bloques | hecha (#5) | T00 | |
| T02 Movimiento | hecha (cap1/T02-movimiento) | T00 | |
| T03 Cámara y controles | en curso (cap1/T03-camara-controles) | T01, T02 | |
| T04 Voxels y vida | pendiente | T03 | |
| T05 Planeador | pendiente | T04 | |
| T06 Minar y bastón | pendiente | T04 | |
| T07 Enemigos | pendiente | T06 | |
| T08 Nivel | pendiente | T01 | |
| T09 Nivel jugable e historia | pendiente | T05, T07, T08 | |
| T10 Jefe y final | pendiente | T09 | |
| T11 Menús, sonido y exportar | pendiente | T04 | |
| T12 Revisión | pendiente | todas | |
