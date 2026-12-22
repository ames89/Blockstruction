# T14 — Correcciones de fondo del mapa

**Depende de:** T08. **Conviene antes de:** T09 y T10.
**Lee:** [`05-correcciones-mapa.md`](../05-correcciones-mapa.md) completo;
`03-mapa.md` completo.

## Objetivo

Cambiar los parches de T08 por la solución adecuada de cada fallo (F1 a F17) y
dejar pruebas que impidan que se repitan.

## Pasos

Se hizo entera en una rama (`cap1/T14-correcciones-mapa`), en este orden:

| Subtarea | Fallos |
|---|---|
| T14a | F1, F2, F7, F8: mesa, arena, mirador y puente |
| T14b | F6: pilares de la arena |
| T14c | F3, F13 y C1 de F10: inicio del nivel |
| T14d | F4, F5: rampas de despegue |
| T14e | F9, C2 y C4 de F10, F11, F12, F14, F15 y las reglas G1 a G5 |

En cada una:

1. Escribe primero la prueba de "Se comprueba con" y mira que falle.
2. Cambia `levels/cap1/build_cap1.gd` y `levels/cap1/entities.gd`.
3. Corre `tools/bake_cap1.gd` y luego `tools/map_png.gd`. Sube los dos archivos.
4. Actualiza las tablas de `03-mapa.md` y quita la fila que ya no aplique de
   "Cambios hechos en T08".
5. Si cambias `SIZE_X`, cambia también `02-valores.md`.

## Criterios de aceptación

- [x] Cada fallo F1 a F17 tiene su comprobación en verde.
- [x] Reglas G1 a G5 en `tests/unit/test_cap1_rules.gd`.
- [x] `test_cap1_build`, `test_cap1_entities` y `test_cap1_routes` siguen pasando,
      con las coordenadas nuevas.
- [x] Hornear menos de 20 s; cargar y armar menos de 5 s.
- [x] `cap1.voxels` y `mapa-cap1.png` regenerados.
- [x] Capturas de los 4 puntos de `cap1_view.tscn` más el mirador.

## Fuera de alcance

La pelea (T10) y conectar el nivel (T09). Agregar zonas o enemigos nuevos.
