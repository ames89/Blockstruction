# Aprendizajes

Resumen por tema. Léelo antes de empezar. Al terminar tu tarea, agrega al final
una entrada corta: `## TNN — nombre (fecha)` con lo que el plan no decía. El
detalle antiguo está en el historial de git.

## GDScript y Godot

- Nombres que chocan: `Noise` (nativa); `Bag` y `Checkpoint` (clases de `Cfg`):
  son `Cfg.NoiseLevel`, `VoxelBag`, `CheckpointNode`, `PlayerBody`. `_get` en un
  `SceneTree` choca con `Object._get`.
- Con warnings estrictos, castear un `Variant` es error: estrecha con `is` o
  asigna a una variable tipada.
- JSON convierte enteros en `float`. `SaveData` los restaura, salvo en `flags`.
- Copiar un `PackedArray` de un objeto a una local y escribirle lo copia entero
  cada vez. `PackedByteArray.find()` no tiene límite final.
- `--import` solo compila lo que se usa (`test_scripts_compile.gd` cubre el
  resto). Godot guarda los `class_name` en `.godot/`: si lo llamas directo, corre
  antes `--headless --path . --import`.
- Godot no guarda en `project.godot` los valores de fábrica.
- `top_level = true` dentro del árbol conserva la posición: pon
  `global_transform` en identidad.
- `Engine.time_scale = 0` (`HitStop`) sigue corriendo física con `delta` 0. Lo que
  deba verse en la pausa usa tiempo real (`WeaponBurst`). Una pausa más larga
  reemplaza a la activa; `HitStop.reset()` la corta.

## Pruebas y capturas

- `tools/test.sh unit` o `integration` corre solo una parte. No corras nada
  pesado a la vez: hay pruebas que miden tiempo (usan 300 pasos, porque
  `TIME_PHYSICS_PROCESS` es el peor del último segundo).
- Pruebas que guardan: cambia `SaveSystem.path`, o borran la partida real. Si no
  guardan, activa `nosave`.
- `wait_physics_frames(1)` es más de un paso. Para tiempos cortos llama al método
  directo. Tras un golpe, espera `player.staff.cooldown <= 0.0`.
- `watch_signals` repetido no reinicia el conteo: conecta una lambda.
- Ventana headless de 64 px: para táctil fija `get_tree().root.size`. El panel de
  GUT tapa el centro. Prueba botones con un toque simulado, no con
  `InputRouter.override()`.
- `--fixed-fps 60` corre la física sin esperar al reloj.
- Motor: hereda de `tests/unit/motor_test.gd`.
- `tools/shot.sh` pide ruta `res://...`, acepta `--shot-size=1080x2400` y usa
  OpenGL: con sombras sale más claro. Juzga colores con `--quality=low`.
- Mira una captura: las pruebas no ven errores de dibujo. Prueba animaciones
  también con el Soldado normal, no solo el élite.

## Mundo y rendimiento

- Mallado: ~3 ms por trozo real; el peor caso (~18 ms) no cumple los 8 ms. Si la
  carga va lenta, es candidato a GDExtension.
- `world.set_block(p, AIR)` basta; se rehacen máx. 4 trozos por cuadro.
- `BlockDamage.hit` no cambia la cuadrícula: quien llama quita el bloque.
- Los tiles de grietas (14–16) los decide `BlockDamage.crack_level`.
- `tools/gen_atlas.gd` regenera `assets/atlas.png`.

## Mapa

- Si cambias `build_cap1.gd`: corre `tools/bake_cap1.gd` y `tools/map_png.gd`.
- `tests/unit/walk_map.gd` dice a dónde se llega caminando. Reglas G1 a G5 en
  `test_cap1_rules.gd`.
- Un salto sube 1.85 m; 2 bloques solo con pared. Subir rodando pide 2 de aire.
- El golpe al suelo rompe 3×3. Las corrientes pausan el vuelo, no lo devuelven
  (25 voxels = 3.5 s). Un muro infranqueable supera la cima de las corrientes.
- `Cap1Entities.all()` lee el mapa horneado. `pos` de enemigo es el piso: suma
  `half_height()`. Corriente: suma `height / 2`; fija `radius` y `height` antes
  de `add_child`. `patrol_offset` es `b - a`.
- `dormant` despierta cuando `EventBus.story` dice su `group`. `drops` es el
  fragmento (`F1`, `F2`).
- La cámara usa `far = Cfg.Aguja.CAMERA_FAR`.

## Jugador y controles

- `InputState.move`: y es atrás. `cam_yaw = 0` mira a -Z.
- El corte y el "mantener" solo aplican al salto de suelo. El planeador se abre
  con doble salto, no con dash.
- `Input.action_press()` no manda eventos: el ataque táctil usa
  `InputRouter.queue_attack()`; la pausa se lee con `is_action_just_pressed`.
- En web no uses `InputEventScreenDrag.relative`: calcula con `position`.
- Un nodo en pausa no recibe entrada: `TouchControls` suelta todo al pausar.
- Para dp usa `Platform.unit_scale`; el dispositivo, `InputRouter.current_device()`.
- `OrbitCamera` y `TouchControls` van en cada escena jugable; `PauseMenu` después
  del jugador. `--quality` solo lo aplica `main.gd`.
- La cámara no se acerca a paredes: `voxel_cutaway.gdshaderinc` las recorta (solo
  voxels, no en sombras). El mallado guarda la cara bajo las paredes.

## Guardado y muerte

- No existe `Game.state`: usa `set_flag`, `has_flag`, `flags`, `huella`.
- Morir devuelve la bolsa y lo recogido a la foto del punto de control,
  Relicario incluido. Lo permanente: `Game.take_bag_snapshot()` y guardar.
- Reaparecer: `CheckpointNode.respawn_player(...)` y `camera.snap()`.
- Lo del bastón vive en `Game.staff_bag`; usa `Game.carried_snapshot()`.
- `bag.add(RELIC, 12)` con la bolsa llena hace desaparecer voxels.

## Enemigos y combate

- Fija la posición antes de `add_child` (`spawn_pos` se toma en `_ready`).
- Origen en el centro del cuerpo. Cada uno con `id` único (`Game.dead_enemies`);
  élites con `elite` y `fragment_id`.
- Pueden tener varias partes: mide con `contact_point(desde)` y pasa a `take_hit`
  el origen del golpe. El gusano comparte `id`; `enemy_died` lo trae al final.
- Perder partes: `LimbedEnemy`, `LimbSet`, `_parts.limbs` y `limb_scale`.
- `player.hurt()` ya respeta la invulnerabilidad.
- El bastón barre 180° y daña un bloque por golpe. `StaffCombo` es solo visual;
  `PlayerStaff.in_sweep` decide a quién pega.

## Para tareas pendientes

- T09c, T10: `Cap1Level._add_entity` ignora `beacon`, `chapa`, `overlook`,
  `boss_arena`. Escucha `story` `fragment:F1` para EF1/EF2. MAPA y USAR van en
  `HelpTexts` (`TouchControls.set_usable`). Usa `ModalScreen`.
- T10: CP5 usa `area`; crea un `BarrierBody` por `barrier`.
  `BuildCap1.arena_door` y `arena_steps` dan las celdas. El final exige
  `flags.boss_defeated`.
- T11: sonido en `EventBus.swung`, `weapon_hit`, `block_hit`,
  `glide_started`/`glide_ended`. Sacudida: `camera.shake`.
- T13: la espada llama `_weapon_impact()` y `take_hit(daño, "sword", pos)`.
  Disparos y explosión usan `contact_point`.
- T19: el nivel instancia `wheel.tscn` y `hud.tscn`.
- T12: probar con un jugador real el pozo y las corrientes.

## T15 — Una bolsa por material (2026-12-30)

- `VoxelBag.capacity(kind)` y `room(kind)`. `total()` es la vida (hasta 199).
  Genéricos, Brisa y Relicario comparten 99; el cristal tiene 100.

## T09b — Eco, terminal y Brisa (2026-12-30)

- Textos en `Cap1Texts`; reglas en `Cap1Story`. Para decir algo, emite
  `EventBus.radio` o `EventBus.hint`: no se repiten (`flags.radio_played`, `hints_shown`).
- El nivel asigna textos después del `_ready` de los hijos: una pantalla los lee al abrir.
- Algo usable: un `Usable` y conecta `used` (T09c: baliza).
- Escenas: `player.control_locked` y `camera.focus_on` / `release` (T10).
- En pruebas, `wait_seconds` se cuelga con el árbol en pausa: usa
  `get_tree().create_timer(t, true)`.
- `brisa_glide_seen`: planeó después de conocerla.
- Falta el sonido de estática de la radio (T11).
- La radio no se abre sola: `EventBus.radio` hace aparecer un `RadioSpot` (icono
  en el mapa) y solo usarlo llama a `RadioPanel.say`. En pruebas:
  `level.radio_spot(id).used.emit()`.

- Diálogos: el tiempo de lectura y las páginas salen de `src/story/reading.gd`; «Siguiente» es la acción `next` (`src/ui/next_prompt.gd`). Todo texto nuevo en pantalla debe usarlos.
- Web: `JavaScriptBridge.eval` devuelve los booleanos de JS como `int`; guárdalo en un `int`. Compararlos con un `bool` falla sin aviso en el export y solo se ve probando en el navegador.
- T28: el constructor usa un solo RNG. Lo nuevo se construye después de todo lo
  anterior y con `CORE_LAST_Z`, para no mover árboles ni cráteres ya probados.
- T28: si un script no compila, `--script tools/bake_cap1.gd` no termina solo.
  Córrelo con `timeout`.

## Rendimiento — revisión (2027-01-01)

- El juego ya va sobrado: ~60 llamadas de dibujo y carga < 0.5 s en PC. Mide antes
  de optimizar; en la nube los tiempos varían hasta un 50 %: alterna antes/después.
- No crees mallas ni materiales por golpe: compártelos (`VoxelWorld`).
- Guía usada (terceros, MIT, sobre todo 2D):
  https://github.com/dmytriyvihrov-stack/godot-optimization

## T25 — Parry y aturdimiento (2027-01-02)

- Un ataque avisado (`brain.is_attacking()`) ya no se corta con bastón ni dash;
  sí con pisotón, golpe al suelo, parry o barra llena. Sin eso no habría parry.
- Todo ataque nuevo llama `player.hurt(daño, pos, self)`. Rojo (solo esquivar,
  T10): falta un parámetro para saltarse el parry.
- El dash que pega rebota en el mismo cuadro: la ventana usa el tiempo desde que
  empezó el dash, no el estado `DASH`.
- La espada (T13) no existe: usa `STAGGER_SWORD_PARRY` y `on_parried("sword")`.
