# T09a — Nivel jugable: entidades, guardado, muerte y consola

**Depende de:** T05, T07, T08. **Lee:** `03-mapa.md` (entidades y puntos de
control); `02-valores.md` (BAG, regla de muerte; CHECKPOINT; QUALITY; AGUJA);
las notas para T09 de `aprendizajes.md`.

## Objetivo

El capítulo 1 se recorre de CP0 a CP5 con enemigos, voxels, corrientes, muerte y
guardado. Todavía sin textos: los triggers ya emiten sus señales. La arena existe
sin jefe, con la entrada oeste abierta y la puerta este cerrada (T10 la abre).

## Pasos

1. **Escena.** `levels/cap1/cap1.tscn` + `cap1.gd` con: `VoxelWorld`, jugador,
   `OrbitCamera` (`far = Cfg.Aguja.CAMERA_FAR`), `PickupSystem` (asigna `grid` y
   `target`), `hud.tscn`, `wheel.tscn`, `touch_controls.tscn`, cielo y sol como en
   `main.tscn`, y `aguja.tscn`.
2. **Orden de carga.** (a) guardado, si hay (`SaveSystem.load_game()` y
   `Game.apply_save_data`); si no, `Game.reset()`; (b) cuadrícula de
   `cap1.voxels`; (c) `Game.changed_blocks` sobre la cuadrícula; (d) `build_all()`;
   (e) entidades de `Cap1Entities.all()`, no de la cuadrícula ya cambiada; (f)
   `CheckpointNode.respawn_player(jugador, spawn)` y `camera.snap()`.
3. **Entidades.** Una función por `kind`:
   - Enemigo: fija `type`, `elite`, `id`, `fragment_id` (de `drops`),
     `patrol_offset` (`b - a`) y la posición **antes** de `add_child`. A los de
     suelo súmales `half_height()`; a las aves no.
   - Corriente: centro en `base + Vector3.UP * height / 2`.
   - `checkpoint.area` va a `CheckpointNode.area`. Cada `barrier` crea un
     `BarrierBody` (`src/gameplay/barrier.gd`, ya existe).
   - `terminal`, `beacon`, `brisa`, `chapa`, `overlook` y `boss_arena`: ignóralas
     aquí. Las usan T09b, T09c y T10.
4. **Triggers.** `src/gameplay/triggers.gd`: `Area3D` con caja o esfera, se
   dispara una vez por carga del nivel. Separa `event` en `tipo:valor` y emite
   `EventBus.hint`, `radio` o `story`. No se guarda que ya se disparó: así la
   emboscada vuelve a despertar al cargar. Que un texto no se repita lo cuida T09b.
5. **Enemigos dormidos (R7).** Un enemigo `dormant` no se instancia hasta que
   despierta: cuando `EventBus.story` dice su `group`. Si `group` es una bandera
   ya activa al cargar (`glider_unlocked`, para A1), se instancia de una vez.
   Una vez despierto, sigue despierto aunque mueras.
6. **Emboscada.** Cuando mueren L3, L4, L5, S4 y S5 (todos en
   `Game.dead_enemies`), marca `ambush_done` y emite `story("ambush_done")`, una
   sola vez por partida.
7. **Muerte (R8, R9).**
   - `src/gameplay/kill_volume.gd`: `Area3D` que llama a `PlayerBody.fall()`.
     `fall()` es pública y sale de `_check_fall()`, que pasa a usarla: respeta el
     estado `DEAD`, termina el planeo y emite `died("fall")`.
   - El nivel escucha `died` y la acción `respawn`, reaparece con
     `CheckpointNode.respawn_player` (la razón va vacía si es manual) y llama a
     `camera.snap()`.
   - `EnemyBase.reset_to_spawn()`: posición, vida, cerebro y velocidad como al
     empezar (el Ladrón pierde lo robado). Se llama en todos los vivos cuando
     `died` tiene razón `"hit"` o `"fall"`, no al reaparecer a mano.
8. **Consola (R6).** En `Debug.run_command`: `tp x y z`, `cp CP3`, `kill all` y
   `flag nombre true|false`, como dice `01-arquitectura.md`. Actualiza
   `HELP_TEXT`. `--cp=CP3` empieza en ese punto, con al menos sus `min_voxels`,
   `staff_unlocked` y `map_unlocked` desde CP2, y `glider_unlocked` desde CP3.
   Con `--cp` no se carga el guardado ni se escribe en él.
9. **Escena inicial (R4).** `run/main_scene` pasa a ser `cap1.tscn`.
   - `--scene=` pasa de `main.gd` al autoload `Debug`, para que funcione con
     cualquier escena inicial.
   - La calidad gráfica pasa a una función estática reutilizable en
     `src/core/graphics.gd` (entorno, sol, viewport), que usa `cap1.gd` y luego T11.
   - Borra `src/main.*`, cambia `test_main.gd` para que abra `cap1.tscn`, y cambia
     el ejemplo de captura del `README.md`.
   - En web sigue abriendo `scene_menu.tscn` hasta T11: agrega ahí un primer botón
     **Capítulo 1** que abra `cap1.tscn`, con el foco inicial.
10. **Prueba de rendimiento (R16).** En `test_enemies.gd`, compara la **mediana**
    de los pasos, no el promedio, para que un pico de la máquina no la haga
    fallar. No subas el límite de 12 ms. Agrega la misma medida en `cap1.tscn`,
    con todos los enemigos despiertos.

## Criterios de aceptación

- [ ] Integración "recorrido" (R13): con `tp` pasa por cada punto de control en
      orden, y luego por el centro de **cada** `trigger` de `Cap1Entities.all()`;
      cada uno emite su señal con su valor.
- [ ] Integración: `tp` a cada volumen de muerte emite `died("fall")` una sola vez
      y el jugador reaparece en su punto de control.
- [ ] Integración: tras morir por un golpe, un Soldado herido vuelve a su inicio
      con vida completa, y uno muerto sigue muerto.
- [ ] Integración: la emboscada no existe antes de entrar a la caja, despierta al
      entrar y emite `ambush_done` al morir el último.
- [ ] Integración: al cargar con `glider_unlocked`, A1 ya está; sin la bandera, no.
- [ ] Integración: guardar y volver a cargar conserva pickups recogidos, enemigos
      muertos, bloques rotos y punto de control.
- [ ] Unitarias: los comandos nuevos, también con argumentos malos.
- [ ] `tools/play.sh -- --cp=CP3` y `-- --scene=movement` funcionan.
- [ ] La versión web entra al nivel desde el menú.
- [ ] La mediana del paso de física en `cap1.tscn` es menor de 12 ms en Mac.
- [ ] Se llega de CP0 a CP5 con controles reales sin quedar atascado (para
      desbloquear bastón y planeador usa la consola). Documenta el recorrido en el PR.

## Fuera de alcance

Textos, terminal y Brisa (T09b). Coleccionables y mapa (T09c). Jefe (T10).
