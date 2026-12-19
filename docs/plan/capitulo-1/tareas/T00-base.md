# T00 — Base del proyecto Godot, herramientas y CI

**Depende de:** nada. **Lee:** `01-arquitectura.md` completo.

## Objetivo

Un proyecto Godot 4.8 que abre una escena con cielo, un piso de prueba y FPS en
pantalla, con pruebas, lint y CI funcionando.

Se desarrolla en **macOS**; el CI corre en Linux. El juego se exporta a
**Android, Linux y Windows** (no a macOS). Los builds se hacen en T11; aquí solo
se deja el proyecto listo para ellos.

## Pasos

1. `tools/godot_path.sh`: función que devuelve la ruta de Godot en el orden de
   `AGENTS.md` (`$GODOT`, `godot` en el PATH, `/Applications/Godot.app/...` en
   macOS, `.godot-bin/`). Si no encuentra nada, imprime cómo instalarlo y sale
   con error. Todos los demás scripts la usan.
   `tools/get_godot.sh`: solo Linux. Baja Godot 4.8-stable a `.godot-bin/`
   (comando en `01-arquitectura.md`). En macOS imprime "Instala Godot 4.8 en
   /Applications" y sale. Si ya existe, no hace nada.
   Los scripts usan `bash` y funcionan en macOS (bash 3.2 y BSD `sed`: nada de
   `sed -i` sin sufijo, nada de `readarray`).
2. `project.godot` (créalo con el editor headless o a mano):
   - Nombre "Blockstruction", escena principal `res://src/main.tscn`.
   - `physics/common/physics_ticks_per_second = 60`.
   - Física 3D: Jolt.
   - Renderizador Forward+, y `rendering_method.mobile = "mobile"`.
   - `rendering/textures/vram_compression/import_etc2_astc = true` (Android) e
     `import_s3tc_bptc = true` (Windows y Linux), para que los `.import` sirvan
     en las tres plataformas.
   - Ventana 1280×720, estirado `canvas_items`, aspecto `expand`.
   - Advertencias de GDScript `untyped_declaration`, `inferred_declaration`,
     `unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`,
     `unsafe_call_argument` como **error**.
   - El `InputMap` completo de T03 (se define aquí para no tocar
     `project.godot` en cada tarea).
   - Autoloads de `01-arquitectura.md` (archivos con lo mínimo).
3. Copia GUT 9.x en `addons/gut/` y actívalo.
4. Crea las carpetas de `01-arquitectura.md`.
5. `src/core/cfg.gd`: copia **todas** las tablas de `02-valores.md` como clases
   internas con constantes tipadas. Esto se hace ahora, una vez.
6. `src/core/types.gd` (enums `BlockId`, `VoxelKind`, clase `InputState`),
   `src/core/rng.gd`, `src/autoload/event_bus.gd` (todas las señales de la
   arquitectura).
7. `src/main.tscn`: `WorldEnvironment` con cielo procedural (arriba #9fc4e8,
   horizonte #e8d9c0), niebla según calidad, `DirectionalLight3D`, un piso
   `CSGBox3D` gris de 64 × 1 × 64 y una cámara. Un `Label` con FPS si `--fps` o
   en depuración.
8. `src/autoload/debug.gd`: lee argumentos (`OS.get_cmdline_user_args()`) de la
   arquitectura; consola F1 con `run_command()`. Por ahora solo `fps` y `help`.
9. `tools/check.sh`: `gdformat --check src levels tools tests` + `gdlint src
   levels tools tests` + pruebas unitarias con GUT.
10. `tools/test.sh`: importa (`--headless --import`), corre `tests/unit` y
    `tests/integration` con
    `--headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/<dir> -gexit`, y
    falla si la salida tiene `FAILED`, `ERROR` o `SCRIPT ERROR`.
11. `tools/shot.sh <escena> <png> [args]`: abre la escena con
    `--rendering-driver opengl3 --audio-driver Dummy`, espera 30 cuadros y guarda
    la imagen del viewport (usa `tools/shot_runner.gd`). En Linux sin pantalla
    usa `xvfb-run -a`; en macOS corre directo y abre una ventana un momento.
11b. `tools/play.sh [-- args]`: abre el juego con los argumentos dados.
12. `.gitignore`: `.godot/`, `.godot-bin/`, `.venv/`, `tests/shots/`, `*.import`
    **no** (los `.import` sí se suben), `export/`.
13. `.github/workflows/ci.yml`: Ubuntu, Python con `gdtoolkit==4.*`,
    `tools/get_godot.sh`, `tools/check.sh`, `tools/test.sh`. Es la prueba de
    que los scripts también corren en Linux.
14. `README.md` del repo: qué es, cómo abrirlo en Godot 4.8, comandos.

## Criterios de aceptación

- [ ] `tools/check.sh` y `tools/test.sh` pasan con una prueba de `rng.gd`
      (misma semilla → misma secuencia) y una de integración que carga
      `main.tscn` y avanza 60 cuadros de física.
- [ ] Una prueba que falle a propósito hace fallar `tools/test.sh` (pruébalo y
      quítala).
- [ ] Una variable sin tipo en `src/` da error al importar (pruébalo y quítala).
- [ ] `cfg.gd` tiene todas las constantes de `02-valores.md`.
- [ ] `tools/shot.sh res://src/main.tscn tests/shots/main.png` produce una imagen
      con el cielo y el piso.
- [ ] El CI (Linux) pasa en el PR.
- [ ] Los scripts funcionan en macOS con Godot en `/Applications` (si no puedes
      probarlo, revisa que no usen nada exclusivo de Linux y dilo en el PR).

## Fuera de alcance

Terreno, jugador, controles, `export_presets.cfg` y builds (T11). Solo el
esqueleto.
