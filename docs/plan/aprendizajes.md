# Aprendizajes

Cada agente agrega una entrada al terminar su tarea. Corto y concreto. Lee las
entradas anteriores antes de empezar.

Formato:

```
## TNN — nombre (fecha)
- Qué me costó:
- Qué no decía el plan:
- Qué cambié del plan (archivo y por qué):
- Consejo para el siguiente:
```

---

<!-- Las entradas van debajo de esta línea, la más nueva al final. -->

## T00 — Base del repo (2026-12-18)
- Qué me costó: `Noise` es una clase nativa de Godot y una clase interna no
  puede llamarse igual. Los números de NOISE están en `Cfg.NoiseLevel`.
- Qué no decía el plan:
  - `--import` solo compila los scripts que algo usa (autoloads, `class_name`,
    escenas). Un script suelto con una variable sin tipo no da error al
    importar. `tests/unit/test_scripts_compile.gd` carga todos los scripts de
    `src/`, `levels/` y `tools/` para cubrir ese hueco.
  - GUT termina con código 0 si no encuentra pruebas. `tools/test.sh` exige ver
    "All tests passed".
  - Al guardar `project.godot`, Godot omite los valores iguales al de fábrica.
    Por eso no aparecen 60 Hz, Forward+ ni `rendering_method.mobile`.
  - El plan no da color para Vent: `Cfg.Blocks.BASE_COLOR` usa `#3a3d42`.
    Fragile usa el color de Stone. T01 puede ajustarlos.
- Qué cambié del plan (archivo y por qué): `02-valores.md`, nota de
  `NoiseLevel` y tabla QUALITY con los números de calidad gráfica que ya estaban
  en `01-arquitectura.md`, porque todo número vive en `cfg.gd`.
- Consejo para el siguiente:
  - El `Label` de FPS y la consola los crea el autoload `Debug`, no `main.tscn`,
    así salen en cualquier escena. `Debug` ya lee todos los argumentos
    (`Debug.get_arg("cp")`, `Debug.has_arg("nosave")`), pero solo `--fps` y
    `--quality` hacen algo; cada tarea conecta los suyos.
  - `tools/test.sh unit` o `tools/test.sh integration` corre solo una parte.
  - `tools/shot.sh` usa OpenGL (Compatibility). Ahí una luz con sombras se suma
    en otra pasada y todo sale más claro que en el juego (Forward+). No ajustes
    luces ni colores mirando esas capturas con sombras; con `--quality=low` (sin
    sombras) el tono se parece mucho más al real.
