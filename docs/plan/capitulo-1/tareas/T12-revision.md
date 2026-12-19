# T12 — Revisión: jugar, ajustar y aprender

**Depende de:** todas.

## Objetivo

Jugar el capítulo completo, ajustar los números y dejar escrito lo aprendido para
planear el capítulo 2.

## Pasos

1. Juega de principio a fin dos veces: una en PC (1280×720) y una con
   `--touch` en pantalla vertical (1080×2400). Puedes usar la consola (`tp`) para
   las partes lentas, pero cada sección se cruza al menos una vez con controles
   reales. Si puedes, prueba también la build de Android en un teléfono.
2. Anota en una tabla, por sección: tiempo, muertes, voxels al llegar a cada
   punto de control, y si hubo algún atasco.
3. Ajusta los valores marcados como propuesta que no funcionen. Cambia
   `02-valores.md` y `cfg.gd` juntos. No toques los del prototipo 1 salvo que
   sea claramente necesario.
4. Mide el rendimiento con las metas de `01-arquitectura.md`. Si algo no llega,
   arréglalo o anótalo.
5. Escribe en `aprendizajes.md` la sección **Resumen del capítulo 1** con:
   - Qué salió bien del plan (para repetirlo).
   - Qué faltaba en el plan (para incluirlo en el capítulo 2).
   - Qué tareas fueron demasiado grandes o pequeñas.
   - Valores cambiados y por qué.
   - Riesgos para el capítulo 2 (carro, bote, espada, pistola, Rodantes, restaurar).
   - Preguntas para Angel.
6. Capturas de cada zona con `tools/shot.sh` (`tests/shots/`, no se suben) para
   el PR. Si puedes grabar, usa `--write-movie` de Godot.

## Criterios de aceptación

- [ ] El capítulo se completa de CP0 a la pantalla de fin en PC y con `--touch`.
- [ ] Sin errores en consola en todo el recorrido.
- [ ] `aprendizajes.md` tiene el resumen completo.
- [ ] El PR incluye capturas de las 4 zonas y del jefe.
