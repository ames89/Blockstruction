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

## T01 — Mundo de bloques (2026-12-18)
- Qué me costó: el mallado en GDScript. La primera versión tardaba 13 ms por un
  trozo a medio llenar. Quedó en ~3 ms (terreno a medio llenar, con vecinos) y
  ~18 ms en el peor caso (50 % de bloques sueltos al azar), así que **el peor
  caso no cumple los 8 ms**; el terreno real sí. Lo que más ayudó:
  - Copiar el trozo con un borde de 1 bloque (18³) y leer vecinos por índice, no
    con `grid.is_solid()` por cara.
  - Todo en un solo bucle con tablas precalculadas (`ChunkMesher.prepare()`) y
    arreglos locales. Una función por cara costaba 2× más.
  - Saltar filas enterradas con `PackedByteArray.find(0)` (nativo).
  - Ojo: asignar un `PackedArray` de un objeto a una variable local y escribirle
    lo copia entero en cada escritura (copy-on-write).
- Qué no decía el plan:
  - Un `RigidBody3D` dormido no nota que el suelo desaparece. La prueba usa
    `can_sleep = false`. Para el jugador (`CharacterBody3D`) no aplica.
  - Un cambio en una esquina del trozo marca hasta 8 trozos sucios (la oclusión
    ambiental lee diagonales), no solo el vecino de la cara.
  - Los números de los tiles, el ruido del atlas y la oclusión ambiental no
    estaban en `02-valores.md`: los agregué (`Cfg.Atlas`, `Cfg.Mesher`,
    `Cfg.Streaming`).
  - `BlockDamage.hit` no cambia la cuadrícula: devuelve `BROKEN` y quien llama
    quita el bloque (T06 necesita el id antes para soltar voxels).
  - `PackedByteArray.find()` no tiene límite final; compara el índice devuelto.
  - `_get` en un script que extiende `SceneTree` choca con `Object._get`.
- Qué cambié del plan (archivo y por qué): `02-valores.md`, sección de BLOCKS y
  nueva sección ATLAS/MESHER/STREAMING, porque todo número vive en `cfg.gd`.
- Consejo para el siguiente:
  - Si T08 ve lenta la carga, el mallado es el candidato a GDExtension (ver
    `01-arquitectura.md`). `VoxelWorld.build_all()` ya usa `WorkerThreadPool`.
  - `VoxelWorld._physics_process` rehace máx. 4 trozos sucios por cuadro; para
    romper bloques solo llama `world.set_block(p, AIR)`.
  - `tools/gen_atlas.gd` regenera `assets/atlas.png`:
    `godot --headless --script tools/gen_atlas.gd`.
  - Los 3 tiles de grietas (14–16) están en el atlas pero todavía nadie los
    dibuja sobre el bloque; T06 decide cómo (`BlockDamage.crack_level`).


## T02 — Movimiento (2026-12-19)
- Qué me costó: las alturas del plan salen con integración exacta. El motor
  devuelve como velocidad vertical del paso el promedio entre la vieja y la
  nueva; con Euler semi-implícito el salto queda ~5 % más bajo. Para subir un
  escalón, la esfera tiene que avanzar hasta quedar sobre el borde (`RADIUS`);
  si queda más atrás, el piso tiene más de 45° y resbala.
- Qué no decía el plan:
  - El nodo se llama `PlayerBody` porque `Player` choca con `Cfg.Player`.
  - `InputState.move`: x es derecha, **y es atrás** (como `Input.get_vector`).
    `cam_yaw = 0` mira hacia -Z.
  - El corte y el "mantener" solo aplican al salto de suelo, no al de pared.
  - La espera del dash cuenta desde que empieza. En el dash no se salta (el
    salto queda en el búfer). El golpe al suelo solo sale en el aire o
    deslizando por pared, no durante un dash.
  - `InputRouter.override()` ya existe y entrega cada `*_pressed` una sola vez.
    T03 agrega los dispositivos reales en `read()`.
- Qué cambié del plan (archivo y por qué): `02-valores.md`: `WALL_JUMP_H` 10.0 →
  10.4 y constantes nuevas `STEP_UP_HEADROOM`, `DASH_DIR_MIN_SPEED`,
  `WALL_SAME_DOT`, `FLOOR_SNAP`, `FLOOR_MAX_ANGLE`.
- Consejo para el siguiente:
  - T03 solo tiene que escribir `player.cam_yaw` y dibujar; `player.tscn` no
    tiene malla todavía. `motor.state` y las señales de `EventBus` dan lo demás.
  - T04: para reaparecer, `motor.reset()` y mover el nodo. `HURT` y `GLIDE`
    existen en el enum pero no hacen nada.
  - Las pruebas del motor heredan de `tests/unit/motor_test.gd`.

## T03 — Cámara y controles (2026-12-19)
- Qué me costó: la ventana headless mide 64 px y los controles táctiles salen
  gigantes; las pruebas de táctil fijan `get_tree().root.size` a 1280×720. En un
  pozo de 3, `MIN_DISTANCE` mete la cámara en la pared: en ese caso la cámara
  sube (más inclinación) en vez de atravesarla.
- Qué no decía el plan:
  - El router está en `src/input/input_router.gd`. Los botones táctiles usan
    `Input.action_press`, así que un botón nuevo solo necesita su acción.
  - El clic ataca solo con el ratón ya capturado (el primer clic captura, y los
    clics emulados desde el táctil no atacan).
  - `OrbitCamera` y `TouchControls` se ponen en cada escena jugable; la cámara
    busca al jugador por el grupo `PlayerBody.GROUP` y lee `last_input`.
  - Falta: nada cambia a calidad baja en `movement.tscn` (`--quality` solo lo
    aplica `main.gd`).
- Qué cambié del plan (archivo y por qué): `02-valores.md`: constantes de
  colisión de cámara y tablas TOUCH, GAMEPAD y VIEW. `tools/shot_runner.gd`
  acepta `--shot-size=1080x2400`.
- Consejo para el siguiente:
  - T04: reaparecer es `player.respawn_at(p)` y `camera.snap()`.
  - T09/T11: USAR se muestra con `TouchControls.set_usable(true)`. La sacudida
    del jefe es `camera.shake(...)`.

## T04 — Voxels y vida (2026-12-19)
- Qué me costó:
  - En Godot 4.8 estricto, `Bag` y `Checkpoint` chocan con las clases internas
    `Cfg.Bag` y `Cfg.Checkpoint`; quedaron como `VoxelBag` y `CheckpointNode`.
  - Los casteos de `Variant` (`int(v)`, `as Dictionary`, `assert_eq(dict.get(...))`)
    son error con los warnings activos; hay que estrechar con `is` o asignar a
    una variable tipada.
  - Sin espera al soltar voxels, `PickupSystem` los re-recogía en el mismo
    cuadro del golpe (`DROP_PICKUP_DELAY = 0.5`).
- Qué no decía el plan: no especificaba demora de recogida en voxels soltados ni
  colores de Brisa/Relicario (`Cfg.Bag.BRISA_COLOR`, `RELIC_COLOR`), ni tamaños
  y tiempos de pilar/HUD (`Cfg.Checkpoint`, `Cfg.Hud`, `Cfg.View`).
- Qué cambié del plan (archivo y por qué): `src/core/cfg.gd` y `02-valores.md`:
  `DROP_PICKUP_DELAY` y constantes visuales de pickups, cubitos, checkpoint y
  HUD.
- Consejo para el siguiente:
  - `SaveSystem` no toca el archivo con `--nosave`. Las pruebas que guardan deben
    cambiar `SaveSystem.path` a un archivo propio: si no, borran la partida real.
    Las que abren `movement.tscn` sin guardar deben activar `nosave`.
  - JSON convierte los enteros en `float`. `SaveData` los restaura en bloques y
    celdas, pero no dentro de `flags`.
  - T09: reaparecer es `CheckpointNode.respawn_player(player, inicio, razon)` y
    `camera.snap()`. Al cargar, llámalo sin razón después de `apply_save_data`.
  - T09: `bag.add(RELIC, 12)` desplaza voxels si la bolsa está llena; hoy
    desaparecen, no se sueltan como pickups.
  - T11: `SaveSystem` ya guarda al pulsar `pause` si hay punto de control.
  - T05/T06/T07: `player.hurt(amount, from)` ya respeta
    `motor.is_attack_invulnerable()` y `player.is_hurt_invulnerable()`.

## T05 — Planeador y corrientes (2026-12-19)
- Qué me costó:
  - Las distancias del plan (19, 31 y 52 m) son solo el tramo con alas abiertas.
    Con 40 voxels el planeo baja ~7.5 m: desde 6 m solo se llega a 52 m si antes
    se salta (6 + 1.85 m). La prueba salta y abre las alas arriba.
  - Escalar una malla que rueda la aplana en su eje local, no en el vertical. La
    esfera cuelga de un nodo `Squash` que no gira.
- Qué no decía el plan:
  - El planeador se abre con doble salto, no con dash (decisión del usuario): el
    dash queda para moverse rápido y atacar. `Contacts.floor_soon` evita que un
    salto presionado justo antes de aterrizar abra las alas.
  - Caer al vacío o reaparecer planeando emite `glide_ended("respawn")`. Las
    razones están en `PlayerGlider.EndReason`.
  - Con el golpe al suelo en espera, el botón no cierra las alas.
  - El tiempo de vuelo se ve en un círculo junto a la esfera (`GlideTimer`), no en
    una barra bajo el contador (decisión del usuario).
- Qué cambié del plan (archivo y por qué): `02-valores.md`: constantes de alas,
  partículas y círculo, porque todo número vive en `cfg.gd`; activación por doble
  salto, también en `04-historia.md` (B02, H10), T05 y T06.
- Consejo para el siguiente:
  - T08: `UpdraftArea` está centrada en su nodo. `03-mapa.md` da la base:
    ponla en `base + Vector3.UP * height / 2` y fija `radius` y `height` antes
    de agregarla al árbol.
  - T11: `glide_started` y `glide_ended` siempre van en pareja; sirven para el
    bucle de viento.

## T06 — Minar y bastón (2026-12-19)
- Qué me costó: preservar los tipos de voxel al armar y desarmar el bastón; el
  desgaste consume primero los tipos en el orden de pérdida de la bolsa.
- Qué no decía el plan: el feedback de bloques irrompibles sale por
  `EventBus.block_hit`; T11 puede conectar ahí el sonido metálico.
- Qué cambié del plan (archivo y por qué): `02-valores.md` incorpora la duración
  y tamaño del destello, el tiempo del aviso de voxels faltantes, la sacudida al
  pegar y ajustes visuales de grietas y bastón; todos viven en `Cfg`.
- Consejo para el siguiente: `Game.noise.last_position` guarda el origen del
  sonido más reciente y los enemigos pueden buscarse en el grupo `hittable`.
- Revisión: lo que lleva el bastón vive en `Game.staff_bag`; guardados y puntos
  de control usan `Game.carried_snapshot()`. Quien aplique reglas de muerte debe
  desarmar antes (`CheckpointNode.respawn_player` ya lo hace).
- T09: el nivel debe instanciar `src/ui/wheel.tscn` y `hud.tscn`; hoy solo están
  en las escenas de prueba.

## T07 — Enemigos, combate y botín (2026-12-20)
- Qué me costó:
  - Un enemigo toma su punto de origen (`spawn_pos`, ancla del Ave, ruta del
    Soldado) en `_ready`: hay que fijar su posición **antes** de `add_child`. Si no,
    el Soldado patrulla hacia el origen del mundo. T09 debe hacer lo mismo al
    cargar el nivel.
  - El dash que pega se revisa con la posición después de `move_and_slide`: el
    Soldado se detiene a 1.8 m y el dash terminaba a ~1.4 m sin tocarlo.
    `CONTACT_REACH` quedó en 2.0 m.
  - `wait_physics_frames(1)` en GUT equivale a más de un paso de física; los
    tiempos cortos (un dash dura ~3 cuadros de prueba) no se pueden contar fino.
    Para reglas de invencibilidad llama al método directo (`player.steal`).
- Qué no decía el plan:
  - Origen en el centro del cuerpo, no en los pies: al colocar un enemigo suma
    `half_height()`. El Ave es un `CharacterBody3D` sin colisión (máscara 0), no un
    `Node3D`, para usar la misma base.
  - Los modelos se arman por código (`EnemyModel`, un `MultiMesh` por bloque de
    cubos) y las escenas `soldier.tscn` etc. solo fijan el tipo.
  - El Ladrón enterrado es inmune; al enterrarse de nuevo conserva lo robado.
  - El pisotón rebota al jugador (`STOMP_BOUNCE`); el plan no lo decía.
  - El bastón ahora llama `take_hit(daño, "staff")`; las balas son `hittable` y
    el bastón las destruye con el mismo método.
- Qué cambié del plan (archivo y por qué): `02-valores.md`: constantes nuevas de
  ATTACK y ENEMIES (todo número vive en `cfg.gd`); `SOLDIER_HEIGHT` = 2.0 (piernas
  de 2 cubos que el plan no daba).
- Consejo para el siguiente:
  - T08/T09: coloca enemigos con `EnemyBase` (escenas `src/enemies/*.tscn`),
    `id` único (se guarda en `Game.dead_enemies`) y `patrol_offset` para patrullar.
    Los élites llevan `elite = true` y `fragment_id` (`F1` o `F2`).
  - T09: escucha `EventBus.story` con `fragment:F1` para el nombre «Fragmento
    marcado» y la línea EF1/EF2.
  - T11: `HitStop` congela `Engine.time_scale`; `HitStop.reset()` lo restaura si
    una prueba o un menú lo interrumpe.
  - `tools/shot.sh` pide la ruta completa: `res://tests/scenes/arena.tscn`.

## T08 — Nivel del capítulo 1 (2026-12-21)
- Qué me costó: `03-mapa.md` tenía 15 fallos (elementos encimados, saltos
  imposibles, atajos). T14 los corrigió; el registro está en
  `05-correcciones-mapa.md`.
- Qué no decía el plan:
  - Un escalón de 2 bloques solo se sube si hay pared en que apoyarse. Un bloque
    flotante 2 más arriba no se alcanza (el salto sube 1.85 m).
  - Para subir rodando hacen falta 2 bloques de aire sobre el escalón.
  - Lo aleatorio del constructor falla con `push_error` si no cabe todo.
- Qué cambié del plan (archivo y por qué): `02-valores.md`: tabla AGUJA.
  `VoxelGrid.fill_box` escribe por trozo (hornear tarda ~1 s) y hay
  `VoxelGrid.ground_at(x, z, from_y)`. `docs/.gdignore` evita que Godot importe
  las imágenes del plan.
- Consejo para el siguiente:
  - Si cambias `build_cap1.gd`: corre `tools/bake_cap1.gd` y `tools/map_png.gd`.
    Una prueba falla si `cap1.voxels` no coincide con el constructor.
  - T09: usa `Cap1Entities.all()`. Lee el archivo horneado, así que las alturas no
    cambian con bloques rotos en la partida. `pos` de un enemigo de suelo es el
    piso: suma `half_height()`. La base de una corriente es el piso: suma
    `height / 2`. `patrol` es `[a, b]`; `patrol_offset` es `b - a`.
  - T09: un enemigo `dormant` despierta cuando `EventBus.story` dice el nombre de
    su `group` (`ambush`, `bird_a4`, `glider_unlocked`). `drops` es el id del
    fragmento (`F1`, `F2`).
  - T09: no hay trigger para lo que depende de algo más que el lugar: H01, H11,
    H12, E01, E05, E06, E08, E12, E16 y E17.
  - La cámara necesita `far = Cfg.Aguja.CAMERA_FAR` para ver la Aguja.
  - Godot con `--fixed-fps 60` corre las pruebas de física sin esperar al reloj:
    las rutas del nivel pasan de decenas de segundos a 2 s.

## T14 — Correcciones de fondo del mapa (2026-12-21)
- Qué me costó: arreglar un fallo destapaba otro. Al probar el cañón de verdad, las
  alas no alcanzaban (F16); al techar las torres, las torretas no veían (F17).
- Qué no decía el plan:
  - Con 25 voxels se vuela 3.5 s. Las corrientes pausan el tiempo, no lo devuelven.
  - El golpe al suelo rompe 3×3: un hueco más grande se abre por partes.
  - Un muro que no se debe pasar tiene que superar la cima de las corrientes
    cercanas, no solo el salto.
- Qué cambié del plan (archivo y por qué): `Cfg.World.SIZE_X` 288 → 304 (también en
  `02-valores.md`), para separar CP5, la arena y el mirador. `03-mapa.md` tiene ya las
  medidas finales.
- Consejo para el siguiente:
  - `tests/unit/walk_map.gd` (`WalkMap`) dice a dónde se llega caminando. Úsalo si
    cambias el mapa; las reglas G1 a G5 están en `test_cap1_rules.gd`.
  - T09: usa `area` en CP5 y crea un `BarrierBody` por cada `barrier`.
  - T10: `BuildCap1.arena_door(este)` y `BuildCap1.arena_steps(ángulo)` dan las celdas.

## T06 — Barrido del bastón con estela (2026-12-21)
- Qué no decía el plan: el bastón ahora barre 180° (pedido del usuario), pega a
  todos los `hittable` del arco y daña como máximo un bloque por golpe.
- `EventBus.swung` sale en cada golpe (para animación y, en T11, sonido);
  `attacked` sigue saliendo solo cuando pega.

## Versión web en GitHub Pages (2026-12-23)
- Qué no decía el plan: decía "sin versión web"; ahora es plataforma oficial (decisión
  del usuario). Los detalles están en `01-arquitectura.md`.
- Un golpe congela el juego (`HitStop`) y también el enfriamiento del bastón. En una
  prueba con varios golpes, espera a `player.staff.cooldown <= 0.0`, no un número fijo
  de cuadros.

## Revisión del plan de T09 (2026-12-23)
- Qué cambié del plan: T09 se dividió en T09a, T09b y T09c. Los 16 fallos encontrados
  están en `T09-historia-mapa.md`, cada uno con la tarea que lo corrige.
- `Game.state` no existe: usa `Game.set_flag`, `Game.has_flag` (solo booleanos),
  `Game.flags` y `Game.huella`.
- Morir por un golpe devuelve la bolsa a la foto del punto de control, Relicario
  incluido. Lo que se gane para siempre necesita `Game.take_bag_snapshot()` y guardar.
- Consejo para el siguiente: no corras `tools/test.sh` a la vez que otra cosa pesada;
  la prueba de 20 enemigos mide tiempo y puede fallar (T09a la hace más estable).

## T09a — Nivel jugable (2026-12-23)
- Qué me costó: `Performance.TIME_PHYSICS_PROCESS` no es el tiempo del último paso,
  sino el peor de más o menos el último segundo. La mediana de 60 muestras salía de
  dos valores y un tirón de la máquina la hacía fallar (13 y 31 ms frente a ~4 ms).
  Las dos pruebas de rendimiento muestrean ahora 300 pasos.
- Qué no decía el plan:
  - Un enemigo muerto en la partida guardada corría un paso de física sin cerebro y
    daba error. Ahora queda `dead` antes de liberarse.
  - `watch_signals` repetido no reinicia el conteo; para contar por vuelta, conecta
    una lambda.
  - `unlock glider` y `flag` de la consola no emiten `story`: A1 aparece al volver a
    cargar el nivel o con `--cp=CP3`, no al instante.
  - Al morir por un golpe la bolsa vuelve a la foto del punto de control, y los voxels
    del mapa recogidos después también vuelven a su lugar (decisión del usuario).
    `Game.take_bag_snapshot()` guarda las dos cosas: la bolsa y lo recogido.
  - Con la consola abierta, `InputRouter.read()` da una entrada vacía. Antes, escribir
    una "r" reaparecía al jugador.
- Consejo para el siguiente:
  - T09b: `flag`/`unlock` aparte, el evento `story("glider_unlocked")` es el que
    despierta a A1. `ambush_done` puede salir diferido al cargar.
  - T09b/T09c/T10: `Cap1Level._add_entity` ignora `terminal`, `beacon`, `brisa`,
    `chapa`, `overlook` y `boss_arena`; agrega ahí cada una.

## T16 — Saltarín y gusano (2026-12-24)
- Qué me costó: `top_level = true` dentro del árbol conserva la posición global: hay
  que poner `global_transform` en identidad después. Las pruebas pasaban y el gusano se
  dibujaba en otro lado; lo mostró una captura.
- Qué no decía el plan:
  - Un enemigo puede tener varias partes. Mide el alcance con
    `enemy.contact_point(desde)`, no con `global_position`, y pasa a `take_hit` el
    tercer argumento (de dónde viene el golpe).
  - Los pedazos de un gusano comparten `id` y `family`. `enemy_died` sale por cada
    pedazo, pero con el `id` solo en el último.
- Consejo para el siguiente:
  - T13: los disparos y la explosión deben usar `contact_point` y pasar el punto de
    impacto a `take_hit`, para que el gusano se parta donde pegó la bala.

## T17 — Pausa y chispas al golpear (2026-12-24)
- Qué me costó: la pausa ya existía (0.05 s), pero casi no se notaba. Además
  congelaba el bastón al inicio del barrido, lejos del enemigo. Ahora el barrido
  avanza hasta el objetivo antes de congelarse.
- Qué no decía el plan:
  - Con `Engine.time_scale = 0` los pasos de física siguen corriendo, con `delta` 0.
    Todo efecto que deba verse en la pausa necesita tiempo real (`WeaponBurst`).
  - `HitStop.trigger(tree, segundos)`: una pausa más larga reemplaza a la activa; una
    igual o más corta se ignora.
- Consejo para el siguiente:
  - T13: la espada solo tiene que llamar `_weapon_impact()` tras un `take_hit` que pegó.
  - T11: `EventBus.weapon_hit(at, killed)` sirve para el sonido del impacto.

## T18 — Combo de tres golpes (2026-12-24)
- Qué no decía el plan: un barrido de 180° inclinado 45° se mete en el suelo. Los
  golpes inclinados bajan solo hasta 35° pasada la mira y giran 0.45 m más arriba.
- Consejo para el siguiente: `StaffCombo` es solo visual; `PlayerStaff.in_sweep` sigue
  decidiendo a quién pega. T13 puede reutilizarlo con la espada.

## T20 — Soldado destructible (2026-12-24)
- Qué no decía el plan:
  - El Soldado no tenía brazos: se agregaron. El bastón va en el brazo derecho.
  - Sin piernas solo baja el modelo; la cápsula de colisión no cambia.
- Consejo para el siguiente:
  - T13: la espada corta sola si llama `take_hit(daño, "sword", posición_del_jugador)`.
  - Para otro enemigo: una clase pura como `SoldierBody` y `_parts.limbs` en el modelo.

## T21 — Los demás enemigos pierden partes (2026-12-24)
- Qué no decía el plan: el Ladrón, el Ave y el Saltarín tienen 2 de vida, así que con el
  bastón pierden una sola parte antes de morir.
- Consejo para el siguiente: un enemigo nuevo que pierda partes usa `LimbedEnemy`: agrega
  sus lugares en `LimbSet`, llena `_parts.limbs` en `EnemyModel` y lee `limb_scale` en su
  cerebro.

## T22 — Ataque del Soldado sin brazos (2026-12-24)
- Qué me costó: girar el modelo por su centro lo hunde en el suelo. Gira sobre su borde
  delantero (`SoldierBody.tip`).

## Arreglo — La arena no corría tras un `git pull` (2026-12-24)
- Qué pasó: Godot guarda la lista de `class_name` en `.godot/` y al jugar no la
  actualiza. Con clases nuevas sale "Could not find type" y no aparecen enemigos.
- Ahora `tools/play.sh` y `tools/shot.sh` importan solos si algo cambió. Si llamas a
  Godot directo, corre antes `--headless --path . --import`.

## T23 — Animar el golpe del Soldado (2026-12-24)
- Qué no decía el plan: probar una animación solo con el élite engaña. El Soldado normal
  tiene 3 de vida y pierde como máximo 2 partes; revisa también ese caso.

## Arreglo — GOLPE no hacía nada en el teléfono (2026-12-24)
- Qué pasó: `Input.action_press()` no manda eventos, así que `_input()` no lo ve. El
  ataque se lee por evento y el botón táctil nunca llegaba. Ahora el botón llama a
  `InputRouter.queue_attack()`.
- Prueba los botones táctiles con un toque simulado, no solo con `InputRouter.override()`.

## T24 — Pausa e instrucciones (2026-12-25)
- Qué me costó: un nodo en pausa no recibe entrada, así que un dedo levantado durante la
  pausa quedaba apretado. `TouchControls` suelta todo con `NOTIFICATION_PAUSED`.
- Qué no decía el plan:
  - El botón táctil no manda eventos: la pausa se lee con `is_action_just_pressed`.
  - Para medidas en dp usa `Platform.unit_scale(viewport)`. `InputRouter.current_device()`
    dice qué controles mostrar.
  - El panel de GUT tapa el centro de la pantalla: ahí un toque simulado no llega a un botón.
- Consejo para el siguiente:
  - T09b, T09c y T11: `ModalScreen` ya existe. `PauseMenu` va después del jugador en la escena.
  - T09c y T09b: al hacer que MAPA y USAR funcionen, agrégalos a `HelpTexts`.

## Táctil: la cámara saltaba con dos dedos (2026-12-25)
- En web (Godot 4.8), `InputEventScreenDrag.relative` puede medirse contra otro dedo.
  La cámara calcula el arrastre con `position`. No uses `relative` en controles táctiles.

## Cámara con paredes transparentes

- La cámara ya no se acerca al chocar. Los bloques entre ella y el personaje se
  descartan con un patrón de puntos (`src/world/voxel_cutaway.gdshaderinc`).
  Solo afecta a la malla de voxels y nada por debajo de los pies.
- El mallado guarda la cara superior bajo las paredes (`_is_wall_base`); sin
  ella se veía un agujero en el piso.
- En el pase de sombras no se descarta (`IN_SHADOW_PASS`): la cámara es el sol.
