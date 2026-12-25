# Arquitectura

Esto es el juego final, no un prototipo. Se hace en **Godot 4.8** con
**GDScript tipado**. Lo que se escriba aquí debe durar los cuatro capítulos.

## Stack (revisado el 2026-12-19)

| Herramienta | Versión | Para qué |
|---|---|---|
| Godot | 4.8-stable (salió el 10 dic 2026) | Motor. Versión estándar, no la de .NET |
| GDScript | con tipos estáticos | Todo el código |
| Física | Jolt (la física 3D incluida en Godot) | Colisiones del jugador, enemigos y terreno |
| GUT | la última 9.x que funcione con 4.8 | Pruebas. Se copia en `addons/gut/` |
| gdtoolkit | 4.x, en un virtualenv `.venv/` (comandos en `AGENTS.md`) | `gdlint` y `gdformat` |

Nada más. Sin plugins de voxels (el terreno es propio), sin C#, sin assets
comprados. Texturas y sonidos se generan por código.

Si GUT no funciona con 4.8, prueba GdUnit4 y anótalo en `aprendizajes.md`.

### Dónde corre Godot

Se desarrolla en macOS; el CI y los agentes en la nube usan Linux. En una Mac,
Godot 4.8 se instala normal en `/Applications` y los scripts lo encuentran solos
(ver `AGENTS.md`). En Linux, `tools/get_godot.sh` lo baja a `.godot-bin/`
(ignorado por git):

```bash
curl -sL -o /tmp/g.zip https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
unzip -oq /tmp/g.zip -d .godot-bin/
```

Para capturas en Linux sin pantalla: `xvfb-run -a <godot> --rendering-driver
opengl3 --audio-driver Dummy --path . ...` (también probado). `--headless` no
dibuja. En Mac las capturas salen directo, sin xvfb.

## Plataformas y renderizado

| Plataforma | Renderizador | Notas |
|---|---|---|
| PC (Windows, Linux) | Forward+ | Teclado y ratón, mando |
| Web (GitHub Pages) | Compatibility | Teclado y ratón, mando y táctil. Sin hilos |
| Móvil (Android) | Mobile | Táctil. `rendering/renderer/rendering_method.mobile = "mobile"` |

Se publica para Windows, Linux, Android y web. macOS es solo la máquina de
desarrollo: el juego corre ahí desde Godot, pero no se exporta.

La versión web se publica sola en https://ames89.github.io/Blockstruction/ con cada
push a `main` que pasa el CI. Al cambiar gráficos o carga, ten en cuenta:

- Godot web solo usa Compatibility: la luz y los efectos se ven distinto que en PC.
- Se exporta sin hilos, porque GitHub Pages no manda las cabeceras que piden. El
  `WorkerThreadPool` funciona, pero todo corre en el hilo principal.
- En el navegador de un teléfono `OS.has_feature("mobile")` es falso. Usa
  `Platform.is_mobile()` (`src/core/platform.gd`).
- El navegador no presta fuentes del sistema: símbolos como ■ o ▶ salen como
  cuadritos. Dibújalos o usa solo letras y signos latinos.
- Mientras no exista el título (T11), la web abre `src/ui/scene_menu.tscn`, un menú
  temporal de escenas de prueba.

## Carpetas (`res://`)

```
project.godot
addons/gut/                     # copiado, no se edita
src/
  core/                         # lógica pura: RefCounted, sin nodos de escena
    cfg.gd                      # TODOS los números (ver 02-valores.md)
    types.gd                    # enums: BlockId, VoxelKind, etc.
    rng.gd                      # envoltura de RandomNumberGenerator con semilla
    bag.gd                      # bolsa de voxels y Relicario
    huella.gd
    platform.gd                 # móvil o PC, también dentro del navegador
    graphics.gd                 # aplica la calidad gráfica (T09a)
    save_data.gd                # serializar / deserializar a Dictionary
  world/
    blocks.gd                   # tabla de bloques (pura)
    voxel_grid.gd               # cuadrícula por trozos de 16³ (pura)
    voxel_raycast.gd            # DDA sobre la cuadrícula (pura)
    block_damage.gd             # daño acumulado (pura)
    chunk_mesher.gd             # ArrayMesh por trozo (pura: devuelve arrays)
    chunk_collider.gd           # cajas fusionadas por trozo (pura: devuelve AABBs)
    map_image.gd                # imagen cenital del nivel (pura, T09c)
    voxel_world.gd / .tscn      # nodo: crea MeshInstance3D y StaticBody3D por trozo
  player/
    player.gd / .tscn           # CharacterBody3D + máquina de estados
    player_motor.gd             # reglas de movimiento (pura, recibe contactos)
    glider.gd  staff.gd  forms.gd
    staff_combo.gd              # cómo se ve cada golpe de la cadena (pura, T18)
    player_view.gd              # esfera, cubitos pegados, alas, bastón
  camera/orbit_camera.gd / .tscn
  input/
    input_router.gd             # autoload: junta teclado, ratón, táctil, mando
    touch_controls.tscn
  pickups/pickup_system.gd      # pickups en MultiMeshInstance3D
  enemies/
    enemy_base.gd
    hit_stop.gd  weapon_burst.gd   # pausa y chispas al pegar
    soldier.tscn  thief.tscn  turret.tscn  bird.tscn  hopper.tscn  worm.tscn
    worm_enemy.gd               # el gusano: cabeza + voxels que la siguen (T16)
    worm_rules.gd  worm_trail.gd  # cortes y rastro (puras, T16)
    limbed_enemy.gd  limb_set.gd  severed_limb.gd  # partes que se cortan (T20, T21); limb_set es pura
    soldier_enemy.gd  soldier_body.gd  # lo propio del Soldado; body es pura
  boss/collector.tscn
  gameplay/
    noise.gd  checkpoints.gd  triggers.gd  updrafts.gd  kill_volume.gd  map_fog.gd
    barrier.gd  usable.gd
  story/brisa.tscn  chapas.gd     # Eco: ui/radio.tscn + levels/cap1/story_script.gd
  ui/                           # Control + Theme
    hud.tscn  wheel.tscn  radio.tscn  hints.tscn  map_screen.tscn  choice.tscn
    modal_screen.gd  toast.tscn  help_screen.tscn
    help_texts.gd               # textos de «Cómo jugar» (pura, T24)
    terminal.tscn  pause_menu.tscn  title.tscn  settings.tscn  end_screen.tscn
    theme.tres
  audio/sfx.gd                  # autoload: sonidos generados por código
  autoload/
    event_bus.gd                # señales globales
    game.gd                     # estado de la partida (GameState)
    save_system.gd
    debug.gd                    # consola y argumentos de línea de comandos
levels/cap1/
  build_cap1.gd                 # genera la cuadrícula (03-mapa.md)
  entities.gd                   # lista de entidades
  texts.gd                      # todos los textos del jugador (04-historia.md)
  story_script.gd               # qué evento dispara qué
  cap1.tscn                     # escena del nivel
  cap1.voxels                   # cuadrícula horneada (generada por tools/bake_cap1.gd)
assets/
  atlas.png                     # generado por tools/gen_atlas.gd
tools/
  get_web_template.sh  export_web.sh
  godot_path.sh  get_godot.sh  check.sh  test.sh  shot.sh  play.sh
  gen_atlas.gd  bake_cap1.gd  map_png.gd
tests/
  unit/                         # GUT, lógica pura, rápido
  integration/                  # GUT, escenas reales con física
  scenes/                       # escenas de prueba: movement, glide, arena, boss...
```

## Reglas de código

- **Tipos siempre.** `var speed: float = 0.0`, `func f(a: int) -> Vector3:`. En
  `project.godot`, las advertencias de GDScript `untyped_declaration`,
  `unsafe_*` e `inferred_declaration` van como error.
- **Lógica pura aparte.** Lo que está marcado "pura" no extiende `Node` (extiende
  `RefCounted` o usa funciones `static`). Así se prueba sin escena.
- **Nodos delgados.** Los nodos leen la entrada, llaman a la lógica pura y
  mueven el dibujo. Las reglas viven en la parte pura.
- **Números en `cfg.gd`.** Clases internas con constantes, con los nombres de
  `02-valores.md`:

  ```gdscript
  class_name Cfg

  class Player:
      const RADIUS: float = 0.45
      const GRAVITY: float = 26.0
  ```

  Se usa así: `Cfg.Player.GRAVITY`.
- **Aleatoriedad** solo con `src/core/rng.gd` y semilla. Nunca `randf()` global.
- **Física a 60 Hz** (`physics/common/physics_ticks_per_second = 60`). Todo el
  juego va en `_physics_process`. `_process` solo dibuja e interpola.
- **Señales globales** en `EventBus`. Lista cerrada; agrega las nuevas ahí.
- **Nombres:** archivos y nodos en `snake_case`, clases en `PascalCase`.
- **Escenas pequeñas.** Una escena por cosa (jugador, enemigo, menú). El nivel
  las instancia.

## Autoloads

| Nombre | Archivo | Qué hace |
|---|---|---|
| `EventBus` | `src/autoload/event_bus.gd` | Señales globales |
| `Game` | `src/autoload/game.gd` | `GameState` de la partida: bolsa, banderas, huella, tiempo |
| `InputRouter` | `src/input/input_router.gd` | Produce un `InputState` por paso de física |
| `SaveSystem` | `src/autoload/save_system.gd` | Guardar y cargar en `user://` |
| `Sfx` | `src/audio/sfx.gd` | Escucha `EventBus` y suena |
| `Debug` | `src/autoload/debug.gd` | Argumentos y consola |

## Señales de `EventBus`

```gdscript
signal jumped
signal dashed
signal wall_jumped
signal landed(speed: float)
signal pounded(at: Vector3)
signal block_hit(at: Vector3i, block: int)
signal block_broken(at: Vector3i, block: int, drops: int)  # drops: desde T09c
signal picked_up(kind: int)
signal hurt(amount: int)
signal died(reason: String)
signal respawned(cp: String)
signal checkpoint_reached(cp: String)
signal glide_started
signal glide_ended(reason: String)
signal attacked
signal swung
signal weapon_hit(at: Vector3, killed: bool)  # arma contra enemigo o bala, no bloque
signal weapon_broken
signal enemy_hit(id: String)
signal enemy_died(id: String, at: Vector3)
signal radio(line_id: String)
signal hint(hint_id: String)
signal story(flag: String)
signal chapter_ended
```

## Entrada

Acciones del `InputMap` (definidas en `project.godot`): `move_left`,
`move_right`, `move_forward`, `move_back`, `jump`, `dash`, `pound`, `attack`,
`interact`, `wheel`, `form_1`, `form_2`, `map`, `pause`, `respawn`,
`cam_left`, `cam_right`. Teclas y botones en T03.

`InputRouter` arma cada paso un `InputState` (`src/core/types.gd`):

```gdscript
class InputState:
    var move: Vector2          # -1..1, relativo a la cámara
    var cam_delta: Vector2     # radianes este paso
    var jump_held: bool
    var jump_pressed: bool     # solo el primer paso
    var dash_held: bool
    var dash_pressed: bool
    var attack_pressed: bool
    var pound_pressed: bool
    var interact_pressed: bool
    var wheel_held: bool
    var wheel_aim: Vector2
    var quick_form: int        # 0 nada, 1 esfera, 2 bastón
    var map_pressed: bool
    var pause_pressed: bool
    var respawn_pressed: bool
```

Las pruebas pueden inyectar un `InputState` con `InputRouter.override(state)`.

## Terreno de voxels

- `VoxelGrid`: `PackedByteArray` por trozo de 16³; solo se crean los trozos con
  algo. Fuera del mundo cuenta como sólido.
- Dibujo: un `MeshInstance3D` por trozo con `ArrayMesh`, solo caras visibles,
  UV del atlas, oclusión ambiental por vértice en el color. Bloques que brillan
  en una segunda superficie con material sin sombreado.
- Colisión: un `StaticBody3D` por trozo con `BoxShape3D` fusionadas (cajas
  grandes que cubren los bloques sólidos; algoritmo voraz por capas). Es más
  estable que una malla de triángulos a 30 m/s.
- Al romper un bloque: se rehace la malla y la colisión de ese trozo (y del
  vecino si está en el borde). Máximo 4 trozos por cuadro.
- Carga del nivel: lee `cap1.voxels` (horneado), arma los trozos en hilos con
  `WorkerThreadPool` y los agrega a la escena en el hilo principal.
- Si el mallado en GDScript es lento (más de 8 ms por trozo), anótalo en
  `aprendizajes.md`. La salida prevista es pasar solo `chunk_mesher` a una
  GDExtension en C++ en un capítulo posterior.

## Jugador

- `CharacterBody3D` con `SphereShape3D` de radio 0.5. `move_and_slide` con
  `floor_max_angle = 45°`, `floor_snap_length = 0.2`.
- Las reglas (velocidades, estados, tiempos) están en `player_motor.gd`, pura:
  recibe `InputState`, contactos (suelo, pared, techo) y `delta`, y devuelve la
  velocidad deseada y eventos. `player.gd` la aplica con `move_and_slide` y lee
  los contactos de vuelta.
- Subir escalón de 1 bloque: con `test_move` hacia arriba y adelante.
- La esfera visible gira según la distancia recorrida (la física no la hace
  rodar).

## Argumentos y depuración

Argumentos después de `--`:

```bash
godot --path . -- --cp=CP2 --seed=1 --nosave --mute --quality=low --scene=movement
```

`Debug` (activo en builds de depuración):

- F1 abre una consola: `tp x y z`, `voxels 30 5`, `unlock staff|glider`,
  `cp CP3`, `kill all`, `flag glider_unlocked true`, `fps`.
- F2 muestra colisiones, trozos y entidades.
- `Debug.run_command(text)` lo mismo desde pruebas.

## Pruebas

- **Unitarias (`tests/unit`):** todo lo puro. Rápidas.
- **Integración (`tests/integration`):** instancian escenas de `tests/scenes/` o
  `levels/cap1/cap1.tscn`, inyectan entrada con `InputRouter.override`, avanzan
  con `await wait_physics_frames(n)` y comprueban estado y señales
  (`watch_signals`).
- **Ojo:** Godot headless a veces termina con código 0 aunque algo falló.
  `tools/test.sh` revisa la salida de GUT y falla si ve `FAILED`, `ERROR` o
  `SCRIPT ERROR`.
- Comandos:

  ```bash
  tools/check.sh        # gdformat --check + gdlint + pruebas unitarias
  tools/test.sh         # unitarias + integración
  tools/shot.sh <escena> <archivo.png> [args]   # captura real (xvfb solo en Linux)
  ```

- Capturas en `tests/shots/` (ignorada por git), a 1280×720.

## Rendimiento

| Medida | Meta |
|---|---|
| FPS en PC común, calidad alta | 60 |
| FPS en móvil medio, calidad baja | 30 o más |
| Rehacer malla y colisión de un trozo | menos de 8 ms |
| Carga del capítulo | menos de 5 s en PC |
| Llamadas de dibujo | menos de 300 |

## Calidad gráfica

| | Baja | Alta |
|---|---|---|
| Escala 3D | 0.75 | 1.0 |
| Sombras | no | sí, una luz direccional |
| SSAO | no | sí |
| Niebla | 60 m | 110 m |
| MSAA | no | 2× |
| Partículas máximas | 150 | 600 |

Por defecto: baja en móvil, alta en PC. Se cambia en ajustes.

## CI

GitHub Actions (`.github/workflows/ci.yml`): en cada PR, baja Godot 4.8
headless, importa el proyecto (`--headless --import`), corre `tools/check.sh` y
`tools/test.sh`. Si pasan, exporta la versión web con `tools/export_web.sh`. En
cada push a `main` no repite las pruebas, porque el PR ya las pasó: solo exporta la
web y la publica en GitHub Pages. También se puede lanzar a mano (Actions → CI →
Run workflow), y ahí corre todo. Las exportaciones a Windows,
Linux y Android llegan en T11.

Si un PR solo toca `docs/` o archivos `.md`, `check` y `web` se saltan y GitHub los
cuenta como aprobados. Con un solo archivo de otro tipo, corre todo.
