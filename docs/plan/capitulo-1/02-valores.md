# Valores del capítulo 1

Unidades: metros, segundos, radianes. 1 bloque = 1 m. La esfera mide 0.9 m de
diámetro. Cada tabla es una clase interna de `src/core/cfg.gd`: la tabla
`PLAYER` es `class Player`, `GLIDER` es `class Glider`, y así. Las constantes
llevan el mismo nombre. Los valores marcados **(prototipo 1)** ya se probaron;
los demás son propuesta y se ajustan en T12.

Ejemplo:

```gdscript
class_name Cfg

class Player:
    const RADIUS: float = 0.45
    const GRAVITY: float = 26.0
    # ...
```

Uso: `Cfg.Player.GRAVITY`. Valores con dos números (por ejemplo `SHAKE_POUND`)
se escriben como dos constantes: `SHAKE_POUND_TIME` y `SHAKE_POUND_AMOUNT`.
Grados se guardan en radianes con `deg_to_rad()`.

## PLAYER — movimiento

| Constante | Valor | Nota |
|---|---|---|
| `RADIUS` | 0.45 | esfera de 0.9 m de diámetro |
| `GRAVITY` | 26 | m/s² (prototipo 1) |
| `MAX_FALL_SPEED` | 30 | m/s |
| `ROLL_SPEED` | 8.5 | m/s (prototipo 1) |
| `GROUND_ACCEL` | 12 | por segundo: `v += (target - v) * min(1, ACCEL*dt)` (prototipo 1) |
| `AIR_ACCEL` | 3.5 | (prototipo 1) |
| `AIR_ACCEL_NO_INPUT` | 0.4 | conserva inercia (prototipo 1) |
| `STEP_UP_HEIGHT` | 1.0 | sube sola un escalón de 1 bloque al rodar (como el autosalto de Minecraft). Obstáculos de 2 o más piden salto |
| `STEP_UP_MIN_SPEED` | 1.5 | m/s mínimos hacia el escalón |
| `STEP_UP_TIME` | 0.08 | s que tarda en subirlo (se ve suave) |
| `STEP_UP_HEADROOM` | 2.0 | m de aire sobre el escalón para poder subirlo |
| `JUMP_SPEED` | 9.2 | m/s (prototipo 1) |
| `JUMP_HOLD_TIME` | 0.22 | s que dura el efecto de mantener |
| `JUMP_HOLD_GRAVITY_SCALE` | 0.85 | gravedad mientras se mantiene y sube |
| `JUMP_CUT_SCALE` | 0.93 | al soltar antes de `JUMP_CUT_WINDOW`, `vy *= JUMP_CUT_SCALE` |
| `JUMP_CUT_WINDOW` | 0.08 | s |
| `COYOTE_TIME` | 0.10 | (prototipo 1) |
| `JUMP_BUFFER` | 0.14 | (prototipo 1) |
| `DASH_SPEED` | 21 | (prototipo 1) |
| `DASH_TIME` | 0.16 | vy = 0 durante el dash (prototipo 1) |
| `DASH_COOLDOWN` | 0.4 | (prototipo 1) |
| `DASH_EXIT_KEEP` | 0.55 | velocidad que conserva al salir (prototipo 1) |
| `DASH_BUFFER` | 0.12 | (prototipo 1) |
| `DASH_DIR_MIN_SPEED` | 0.5 | m/s; más lento y sin entrada, el dash va hacia la cámara |
| `AIR_DASHES` | 1 | se recarga en suelo o salto de pared (prototipo 1) |
| `DASH_CAMERA_FREEZE` | 0.05 | s que la cámara deja de seguir al hacer dash |
| `WALL_JUMP_H` | 10.4 | m/s horizontal. Prototipo 1 usaba 7; se sentía corto. T02: con 10.0 se separaba 3.8 m |
| `WALL_JUMP_V` | 10.8 | m/s vertical. Prototipo 1 usaba 9.2 (+17 %) |
| `WALL_JUMP_WINDOW` | 0.14 | s tras tocar pared (prototipo 1) |
| `WALL_JUMP_LOCK` | 0.15 | s con control reducido tras rebotar |
| `WALL_JUMP_LOCK_ACCEL` | 0.5 | aceleración aérea durante el bloqueo |
| `WALL_SAME_REGRAB` | 0.25 | s sin poder pegarse a la misma pared |
| `WALL_SAME_DOT` | 0.9 | dos normales con producto punto mayor son la misma pared |
| `WALL_SLIDE_MAX_FALL` | 3.5 | (prototipo 1) |
| `WALL_MIN_NORMAL_H` | 0.7 | componente horizontal mínima de la normal para contar como pared |
| `FLOOR_SNAP` | 0.2 | m (de `01-arquitectura.md`) |
| `FLOOR_MAX_ANGLE` | 45 | grados (de `01-arquitectura.md`) |
| `POUND_HANG` | 0.12 | s quieto en el aire antes de caer |
| `POUND_SPEED` | 30 | m/s hacia abajo, sin control horizontal |
| `POUND_BOUNCE` | 4 | m/s hacia arriba al aterrizar |
| `POUND_RADIUS` | 2.0 | daño a enemigos alrededor del impacto |
| `POUND_COOLDOWN` | 0.3 | |
| `STOMP_MIN_FALL` | 4 | m/s de caída para pisar a un enemigo |
| `STOMP_BOUNCE` | 9 | m/s |
| `KILL_Y` | 0 | por debajo vuelve al punto de control |
| `FALL_PENALTY` | 5 | voxels que pierde al caer al vacío |
| `HURT_INVULN` | 1.0 | s invulnerable tras un golpe |
| `DASH_INVULN_EXTRA` | 0.05 | s invulnerable después de terminar el dash |
| `POUND_INVULN_EXTRA` | 0.1 | s invulnerable después del impacto del golpe al suelo |
| `HURT_KNOCKBACK_H` | 6 | m/s |
| `HURT_KNOCKBACK_V` | 4 | m/s |
| `HURT_LOCK_TIME` | 0.25 | s sin control de movimiento tras recibir un golpe |

El basalto (pared negra de los límites) y las barreras invisibles no permiten wall jump ni deslizarse.

Alturas esperadas (las prueba T02): salto soltado en el primer paso ≈ 1.4 m,
salto sin efecto de mantener ≈ 1.63 m (prototipo 1), salto mantenido completo
≈ 1.85 m (+15 %). Dash ≈ 3.4 m. Salto de pared sube ≈ 2.2 m y se separa ≈ 4 m de
la pared al llegar a la cima (prototipo 1: ≈ 2.5 m). Si los
números de la tabla no dan esas alturas, ajusta `JUMP_HOLD_GRAVITY_SCALE`,
`JUMP_CUT_SCALE` y `WALL_JUMP_*` hasta que las den, y anota los valores finales.

## CAMERA

| Constante | Valor | Nota |
|---|---|---|
| `DISTANCE` | 9 | (prototipo 1) |
| `FOV` | 60 | grados (prototipo 1) |
| `DISTANCE_PORTRAIT` | 10.5 | pantalla vertical (prototipo 1) |
| `FOV_PORTRAIT` | 72 | (prototipo 1) |
| `PITCH_MIN` / `PITCH_MAX` | -0.5 / 1.2 | negativo mira hacia arriba (≈29°; el borde superior de la pantalla llega a ≈59°) |
| `LOOK_UP_DROP` / `LOOK_UP_FOCUS_MIN` | 1.0 / -0.2 m | al mirar arriba la cámara desciende, para que la esfera y la mira sigan en pantalla |
| `PITCH_ORBIT_MIN` | 0.05 | por debajo de esto la cámara no baja más: solo inclina la vista, para no meterse en el suelo |
| `PITCH_START` | 0.38 | (prototipo 1) |
| `LOOK_OFFSET_Y` | 0.8 | (prototipo 1) |
| `MOUSE_SENS` | 0.005 | rad/px (prototipo 1) |
| `TOUCH_SENS` | 0.008 | rad/px (prototipo 1) |
| `KEY_ROTATE_SPEED` | 2 | rad/s con Q / E (prototipo 1) |
| `GAMEPAD_ROTATE_SPEED` | 3 | rad/s |
| `FOLLOW_LERP` | 12 | por segundo |
| `SHAKE_POUND` | 0.15 s, 0.25 m | |
| `SHAKE_HURT` | 0.2 s, 0.2 m | |
| `SHAKE_STAFF` | 0.08 s, 0.08 m (T06) | sacudida breve al golpear con bastón |
| `SHAKE_BOSS_SLAM` | 0.4 s, 0.5 m | |
| `COLLISION_RADIUS` | 0.3 | m, esfera que mide el cuarto y sujeta el punto de mira |
| `ROOM_SMALL_WIDTH` | 8 m | un cuarto es pequeño si es más angosto que esto en los dos ejes |
| `ROOM_DISTANCE` | 7 m | distancia en cuartos pequeños |
| `DISTANCE_LERP` | 3 | por segundo, al acercarse o alejarse |
| `CUTAWAY_RADIUS` | 2 m | hueco en lo que tapa al personaje (medido a su altura; fijo en pantalla) |
| `CUTAWAY_SOFT_EDGE` | 0.4 | fracción del radio que se desvanece |
| `CUTAWAY_MIN_ALPHA` | 0.15 | lo que queda visible de un bloque en el centro del hueco |
| `CUTAWAY_FADE_SPEED` | 10 m/s | el hueco solo se abre si algo tapa al personaje; así de rápido abre y cierra |
| `CUTAWAY_PROBE` | 0.8 | en radios del personaje: hasta dónde se revisa si algo lo tapa |
| `CUTAWAY_FACE_MARGIN` | 0.2 m | una cara no se corta si el personaje está de su lado visible (pared al lado) |

## TOUCH — controles táctiles

Medidas en dp en el teléfono (píxeles en un PC horizontal con `--touch`).

| Constante | Valor | Nota |
|---|---|---|
| `STICK_RADIUS` / `STICK_KNOB_RADIUS` | 55 / 24 | (prototipo 1) |
| `STICK_ZONE` | 0.45 | fracción izquierda donde nace el joystick |
| `LOOK_ZONE` | 0.5 | desde esta fracción, arrastrar gira la cámara |
| `JUMP_SIZE` / `DASH_SIZE` | 92 / 72 | (prototipo 1) |
| `ATTACK_SIZE` / `POUND_SIZE` / `INTERACT_SIZE` | 72 / 60 / 64 | GOLPE, ABAJO, USAR |
| `MENU_SIZE` | 56 | MAPA, FORMA, pausa |
| `MARGIN` / `GAP` | 24 / 14 | |
| `IDLE_ALPHA` / `PRESSED_ALPHA` | 0.3 / 0.65 | |
| `FONT_SIZE` | 14 | |
| `PORTRAIT_REFERENCE` | 400 | en vertical sin teléfono, el lado corto vale esto |
| `ANDROID_BASE_DPI` | 160 | dp de Android |

## MENU — pausa e instrucciones

Mismas unidades que TOUCH, pero nunca más pequeñas que las del lienzo de 1280×720.

| Constante | Valor | Nota |
|---|---|---|
| `LAYER` | 20 | encima del HUD y de los controles táctiles |
| `FONT_SIZE` / `TITLE_SIZE` | 15 / 24 | |
| `BUTTON_HEIGHT` / `BUTTON_WIDTH` / `CLOSE_WIDTH` | 48 / 240 / 110 | «Cerrar» es más angosto |
| `PANEL_WIDTH` | 820 | ancho máximo de las instrucciones |
| `KEY_WIDTH` | 104 | columna con el nombre del botón o la tecla |
| `TWO_COLUMNS_WIDTH` | 600 | desde este ancho, las instrucciones van en dos columnas |
| `MARGIN` / `PADDING` / `GAP` / `COLUMN_GAP` / `BORDER` | 10 / 14 / 10 / 24 / 2 | |
| `BACKDROP_COLOR` / `PANEL_COLOR` | negro alfa 0.55 / `(0.12, 0.14, 0.2)` | |
| `ACCENT_COLOR` | `#f2a93b` | títulos, bordes y nombres de botones |

## GAMEPAD y VIEW

| Constante | Valor | Nota |
|---|---|---|
| `Gamepad.STICK_DEADZONE` | 0.2 | eje vertical del stick derecho |
| `View.COLOR_A` / `COLOR_B` | `#f2a93b` / `#fff1d0` | dos tonos de la esfera |
| `View.TEXTURE_SIZE` | 32 | px |
| `View.SHADOW_RADIUS` / `SHADOW_ALPHA` | 0.55 / 0.5 | sombra de contacto |
| `View.SHADOW_MAX_DROP` | 20 | m; más alto no hay sombra |
| `View.SHADOW_LIFT` | 0.02 | m sobre el suelo |
| `View.ATTACHED_CUBE_SIZE` / `ATTACHED_CUBE_OFFSET` | 0.18 / 0.06 | m, cubitos pegados: lado y separación de la esfera (T04) |
| `View.HURT_BLINK_RATE` | 16 | cambios por segundo del parpadeo tras un golpe (T04) |
| `View.CUBES_SEED_OFFSET` | 300 | semilla de los cubitos = `World.SEED` + 300 (T04) |
| `View.STAFF_LENGTH` / `STAFF_CUBE_GAP` / `SMEAR_*` | 0.96 × `LENGTH_SCALE` m / se calcula / ver `cfg.gd` | largo del bastón con 4 cubos y separación entre ellos; estela del golpe: color, opacidad 0.55, borde 0.18 m, desvanecido 0.14 s, 24 segmentos. Al golpear, los cubos se estiran hasta `REACH` |
| `View.STAFF_START` / `STAFF_REST_ANGLE` | 0.8 m / 1.2 rad | en reposo el bastón va a la derecha para que la esfera no lo tape (T06) |

Rostro de Bolo (`Cfg.View`):

| Constante | Valor | Nota |
|---|---|---|
| `FACE_LIFT` | 1.012 | radio de la cara sobre la esfera |
| `FACE_CLEAR_DOT` | 0.55 | los cubos pegados frente a la cara no se dibujan |

## BAG — voxels

| Constante | Valor | Nota |
|---|---|---|
| `CAPACITY` | 99 | genéricos + Brisa + Relicario |
| `CRYSTAL_CAPACITY` | 100 | cristal; el Relicario no lo reduce (T15) |
| `START_GENERIC` | 0 | |
| `MAGNET_RADIUS` | 3.2 | (prototipo 1) |
| `PICKUP_RADIUS` | 1.0 | (prototipo 1) |
| `MAGNET_ACCEL` | 40 | m/s², velocidad máxima 14 m/s; siempre directo al jugador, sin velocidad de lado |
| `ATTACHED_CUBES_MAX` | 40 | cubitos pegados a la esfera (prototipo 1) |
| `LOOT_LIFETIME` | 3.0 | s, botín de enemigos (parpadea el último 0.8 s) |
| `DROP_LIFETIME` | 3.0 | s, voxels que sueltas al recibir un golpe |
| `DROP_PICKUP_DELAY` | 0.5 | s antes de que el imán o el jugador recojan un voxel soltado (T04) |
| `MINED_LIFETIME` | 8.0 | s, voxels de bloques rotos |
| `SCATTER_SPEED` | 4 a 6 | m/s al soltarse (velocidad total) |
| `SCATTER_SPREAD` | 0.7 | velocidad de lado por cada unidad hacia arriba (T04) |
| `SEED_OFFSET` | 200 | semilla de la dispersión = `World.SEED` + 200 (T04) |
| `PICKUP_SIZE` | 0.3 | m, lado del cubo |
| `PICKUP_BOB_HEIGHT` / `PICKUP_BOB_SPEED` | 0.12 / 3 | m y rad/s al flotar (T04) |
| `PICKUP_SPIN_SPEED` | 2 | rad/s (T04) |
| `PICKUP_BOUNCE` | 0.4 | parte de la velocidad que queda al rebotar (T04) |
| `PICKUP_REST_SPEED` | 1.5 | m/s; si cae más lento, deja de rebotar (T04) |
| `PICKUP_FRICTION` | 8 | 1/s, freno en el suelo (T04) |
| `PICKUP_BLINK_RATE` | 12 | cambios por segundo al parpadear (T04) |
| `GENERIC_COLOR` / `CRYSTAL_COLOR` | `#f2a93b` / `#7fd8ff` | (T04) |
| `BRISA_COLOR` / `RELIC_COLOR` | `#7fffd4` / `#ffe066` | (T04) |
| `LOSE_ORDER` | genérico, luego cristal, luego Brisa | el Relicario nunca se pierde |

Regla del Relicario: sus voxels siempre entran. Si la bolsa está llena, desplazan
genéricos y luego Brisa hasta respetar la capacidad. Nunca cristal.

Regla de daño: al recibir un golpe de N, pierdes `min(N, voxels)` y se sueltan
como pickups. Si tenías 0 voxels al recibir el golpe, mueres.

Regla de muerte: reapareces en el último punto de control con
`max(voxelsAlGuardar, cp.minVoxels)`. Los enemigos vivos de la zona vuelven a su
inicio con vida completa. Los enemigos muertos siguen muertos. Los bloques rotos
siguen rotos.

## GLIDER — planeador

| Constante | Valor | Nota |
|---|---|---|
| `MIN_VOXELS` | 8 | (prototipo 1) |
| `FLIGHT_COST` | 4 | voxels que se gastan al terminar cada vuelo (orden `LOSE_ORDER`); no al reaparecer |
| `SPEED` | 10.5 | m/s constante (prototipo 1) |
| `DURATION_BASE` | 1 | s (prototipo 1) |
| `DURATION_PER_VOXEL` | 0.1 | s por voxel efectivo (prototipo 1) |
| `DURATION_MAX` | 7 | s (prototipo 1) |
| `DURATION_MAX_BRISA` | 8 | s con Alas de Brisa |
| `CRYSTAL_WEIGHT` | 2 | un voxel de cristal cuenta doble para la duración |
| `BRISA_WEIGHT` | 2 | igual para voxels de Brisa usados |
| `LIFT_START` | 0.6 | m/s hacia arriba al abrir (prototipo 1) |
| `SINK_ACCEL` | 5 | m/s² (prototipo 1) |
| `SINK_MAX` | 1.6 | m/s (prototipo 1) |
| `WINGS_CUBES_MAX` | 40 | (prototipo 1) |
| `HEAD_ON_NORMAL` | 0.7 | normal contra la dirección > 0.7 termina el planeo; ≤ 0.7 pasa a `WALL_SLIDE` |
| `MEDIUM_MIN_VOXELS` / `LARGE_MIN_VOXELS` | 15 / 25 | umbrales de tamaño (voxels totales) |
| `SMALL_WING_SCALE` / `MEDIUM_WING_SCALE` / `LARGE_WING_SCALE` | 0.6 / 0.8 / 1.0 | escala de alas |
| `SMALL_TURN_SPEED` / `MEDIUM_TURN_SPEED` / `LARGE_TURN_SPEED` | 1.2 / 2.4 / 2.8 | rad/s |
| `SMALL_UPDRAFT_SCALE` / `MEDIUM_UPDRAFT_SCALE` / `LARGE_UPDRAFT_SCALE` | 0.4 / 0.75 / 1.0 | efecto de corrientes |
| `AIR_GLIDES` | 1 | veces que se abren las alas sin tocar suelo ni saltar de pared |
| `FLATTEN_Y` | 0.35 | escala vertical de la esfera al planear |
| `TRANSITION_TIME` | 0.15 | s de transición al abrir/cerrar alas |
| `WING_SPAN_BASE` / `WING_SPAN_STEP` / `WING_ROW_STEP` | 0.55 / 0.18 / 0.18 | m, disposición de cubitos en alas. Los pasos y el tamaño del cubito se multiplican por la escala de alas |
| `WING_COLS` | 5 | cubitos por fila en cada ala |
| `BRISA_WING_COLOR` / `BRISA_EDGE_COLOR` | `#8ce6ff` / `#ffd640` | alas con Brisa (azul claro + borde dorado) |

Voxels efectivos = genéricos + 2 × cristal (+ 2 × Brisa si se usaron).
Duración = `min(max, 1 + 0.1 × efectivos)`.

Tamaños (por voxels totales, sin pesos):

| Voxels | Tamaño | Giro (rad/s) | Efecto de corrientes |
|---|---|---|---|
| 8 a 14 | Pequeño, 0.6× alas | 1.2 | 0.4× |
| 15 a 24 | Mediano, 0.8× alas | 2.4 | 0.75× |
| 25 o más | Grande, 1.0× alas | 2.8 | 1.0× |

Activación: **doble salto**. Saltar otra vez en el aire con 8 o más voxels abre
las alas hacia donde apunta el jugador (entrada → movimiento → cámara). El dash
no las abre: queda libre para moverse rápido y atacar.

- Se abren una vez por salto (`AIR_GLIDES`); se recarga en el suelo y con salto
  de pared, igual que el dash aéreo. Así no se planea sin fin.
- El salto normal, el coyote, el salto de pared y el búfer de salto van primero:
  si la esfera va a tocar suelo dentro de `JUMP_BUFFER`, salta al aterrizar en
  vez de abrir las alas.

Se suelta con salto, con dash (si queda dash aéreo: cierra las alas y sale
disparada), con golpe al suelo, al tocar suelo, al chocar de frente con una pared
(normal contra la dirección > 0.7), al recibir daño o al acabarse el tiempo. Si
toca la pared de lado (≤ 0.7), se suelta y queda en estado de pared, así puede
encadenar un salto de pared.

## UPDRAFT — corrientes de aire

| Constante | Valor | Nota |
|---|---|---|
| `GLIDE_ACCEL` | 14 | m/s² hacia arriba mientras planea dentro |
| `GLIDE_MAX_UP` | 6 | m/s hacia arriba (× efecto del tamaño) |
| `PAUSE_TIMER` | true | el tiempo de planeo no baja dentro de la corriente |
| `SPHERE_GRAVITY_SCALE` | 0.3 | la esfera sin planear cae más lento dentro |
| `PARTICLES_HIGH` / `PARTICLES_LOW` | 30 / 10 | partículas que suben |
| `PARTICLE_LIFETIME` | 1.2 | s |
| `PARTICLE_SPEED_MIN` / `PARTICLE_SPEED_MAX` | 3.0 / 5.0 | m/s hacia arriba |
| `PARTICLE_SIZE` / `PARTICLE_STRETCH` | 0.12 / 2.5 | m de ancho / alto = ancho × 2.5 |
| `PARTICLE_COLOR` | `#d9f2ff` (alpha 0.75) | color de partículas |

Cada corriente es un cilindro con `radius` y `height` que da `03-mapa.md`.
Se ve como partículas que suben.

## BLOCKS — tabla de bloques

| Id | Nombre | Sólido | Golpes bastón | Golpes al suelo | Suelta | Color base |
|---|---|---|---|---|---|---|
| 0 | Air | no | — | — | — | — |
| 1 | Grass | sí | 1 | 1 | 1–2 genérico | #5c9e3c arriba, tierra a los lados |
| 2 | Dirt | sí | 1 | 1 | 1–2 genérico | #7a5232 |
| 3 | Stone | sí | 3 | 3 | 1 genérico | #8a8d91 |
| 4 | Wood | sí | 2 | 2 | 2 genérico | #8b6a3e, anillos arriba |
| 5 | Leaves | sí | 1 | 1 | 1 genérico | #3f7d32 en cubos |
| 6 | Crystal | sí | 4 | 5 | 2–3 cristal | #7fd8ff, brilla un poco |
| 7 | RuinMetal | sí | ∞ | ∞ | — | #5b5f66 con remaches |
| 8 | Basalt | sí | ∞ | ∞ | — | #2b2b33, límite del mundo |
| 9 | Fragile | sí | 1 | 1 | 1 genérico | piedra con grietas |
| 10 | Vent | sí | ∞ | ∞ | — | rejilla metálica oscura |
| 11 | GridCube | sí | 2 | 2 | 2 genérico | #6b4fa3 con líneas de cuadrícula, brilla |
| 12 | Sand | sí | 1 | 1 | 1 genérico | #cdb67a |

En `cfg.gd` (`Cfg.Blocks`) la tabla son arreglos paralelos indexados por id:
`SOLID`, `STAFF_HITS`, `POUND_HITS`, `DROP_KIND`, `DROP_MIN`, `DROP_MAX`,
`BASE_COLOR`, y (agregados en T01) `COUNT`, `NAMES`, `EMISSIVE` (Crystal y
GridCube) y `TILE_TOP`, `TILE_SIDE`, `TILE_BOTTOM` (índices en el atlas).
`src/world/blocks.gd` (`BlockDefs`) los junta en una `Def` por bloque.

| Constante visual | Valor |
|---|---|
| `Blocks.SPARK_TIME` / `SPARK_SIZE` / `SPARK_COLOR` | 0.15 s / 0.12 m / `#ffcc4d` (T06) |

El golpe al suelo rompe el bloque bajo la esfera y sus 8 vecinos de la misma
capa (3×3). El bastón rompe un bloque a la vez. El daño acumulado de un bloque
se borra si pasan `BLOCK_DAMAGE_RESET = 10` s sin golpes. Un bloque dañado
muestra grietas (3 niveles).

## NOISE — ruido

En `cfg.gd` la clase es `Cfg.NoiseLevel`: Godot ya tiene una clase nativa `Noise`.

| Constante | Valor |
|---|---|
| `PER_STAFF_HIT` | 1.5 |
| `PER_POUND` | 3 |
| `PER_BLOCK_BREAK` | 0.5 |
| `MAX` | 10 |
| `DECAY` | 1 por segundo |
| `ALERT_RADIUS_BASE` | 8 m |
| `ALERT_RADIUS_PER_NOISE` | 2 m |

Cada paso, los enemigos en reposo dentro de `8 + 2 × ruido` del jugador pasan a
alerta y van hacia donde se hizo el último ruido. El HUD muestra un ícono de
oreja con 3 barras (ruido > 0, > 3.5, > 7).

## STAFF — bastón

| Constante | Valor | Nota |
|---|---|---|
| `ARM_COST` | 4 | voxels que salen de la bolsa al armarlo (diseño) |
| `LOCK_MESSAGE_TIME` | 1 | s que se muestra «Faltan N» si no alcanza la bolsa |
| `HITS_PER_VOXEL` | 4 | pierde 1 voxel del bastón cada 4 impactos: 16 en total (antes 2; Angel sintió que se gastaba muy rápido) |
| `DAMAGE` | 1 | |
| `LENGTH_SCALE` | 1.1 | escala el bastón que se ve y el alcance del golpe (`REACH` y `BLOCK_RAY`) |
| `REACH` | 2.3 × `LENGTH_SCALE` = 2.53 | m desde el centro de la esfera (antes 1.7; se sentía corto, T06) |
| `ARC` | 180° | barrido horizontal de izquierda a derecha respecto a la cámara, en el plano XZ; pega a todos los enemigos y balas que cubre |
| `ARC_MARGIN` | 0.001 rad | tolerancia para que los lados exactos cuenten |
| `SWEEP_RAYS` | 9 | rayos por lado para hallar un bloque a la altura de la esfera si al frente no hay ninguno; cada golpe daña un solo bloque |
| `BLOCK_RAY` | 2.3 × `LENGTH_SCALE` = 2.53 | m (antes 2.2); rayo desde el centro hacia donde mira la cámara (inclinación limitada a ±45°) |
| `AIM_HEIGHT` / `AIM_LIFT` | 0.35 m / 0.25 rad | el rayo sale un poco arriba del centro y sube respecto a la cámara, para que la esfera no tape el golpe (T06) |
| `ACTIVE_TIME` | 0.12 | s |
| `COMBO_SWINGS` / `COMBO_RESET` | 3 / 0.7 s | golpes de la cadena y pausa sin golpear que la reinicia (T18) |
| `COMBO_TILT` | 45° | el segundo golpe se inclina a un lado al azar y el tercero al otro: se cruzan a 90° |
| `COMBO_LOW_ANGLE` / `COMBO_LIFT` | 35° / 0.45 m | hasta dónde baja un golpe inclinado y cuánto sube su eje, para no hundirse en el suelo |
| `COMBO_SEED_OFFSET` | 500 | semilla del lado = `World.SEED` + 500 |
| `COOLDOWN` | 0.32 | s entre golpes |
| `FINISHER_LOOT_MULT` | 1.5 | si el golpe que mata es del bastón, botín × 1.5 redondeado arriba |

Un golpe es un solo impacto aunque dé a varios enemigos. La estela sale en
cada golpe, acierte o no. Solo los impactos cuentan para el desgaste; golpear el aire no cuesta. Un golpe
que da a un enemigo no rompe bloque. Al desarmar (rueda → esfera), los voxels
que queden en el bastón vuelven a la bolsa. El desgaste y el `COOLDOWN` no se
reinician al desarmar. Los voxels del bastón cuentan como tuyos al guardar y en
las reglas de muerte. Al llegar a 0, se rompe; armarlo de
nuevo cuesta otra vez 4.

## WEAPONS — espada, pistola, escopeta y bazuca (T13)

Valores de partida: T12 los ajusta jugando. Las cuatro armas se arman como el
bastón: `ARM_COST` voxels salen de la bolsa y viven en `Game.staff_bag` (el
arma que llevas; solo una a la vez). Se pierden como el bastón al morir y se
guardan en `carried_snapshot()`.

| Arma | Cuesta armar | Gasto | Daño | Alcance | Espera | Ruido |
|---|---|---|---|---|---|---|
| Espada | 6 | 1 voxel cada 3 impactos | 2 | 2.6 m, arco 140° | 0.40 s | 1.5 |
| Pistola | 8 | 1 voxel por disparo | 1 | 40 m | 0.25 s | 2 |
| Escopeta | 9 | 3 voxels por disparo | 1 por perdigón, 6 perdigones | 14 m | 0.90 s | 3 |
| Bazuca | 15 | 5 voxels por cohete | 3 en explosión | 60 m | 1.50 s | 6 |

| Constante (`Cfg.Weapons`) | Valor | Nota |
|---|---|---|
| `SWORD_ARM_COST` / `SWORD_HITS_PER_VOXEL` | 6 / 3 | 18 impactos por espada |
| `SWORD_DAMAGE` / `SWORD_REACH` / `SWORD_ARC` / `SWORD_COOLDOWN` | 2 / 2.6 / 140° / 0.40 | el arco y el alcance se miden como en el bastón. No mina bloques |
| `PISTOL_ARM_COST` / `PISTOL_SHOT_COST` / `PISTOL_COOLDOWN` | 8 / 1 / 0.25 | 8 disparos por carga |
| `PISTOL_SPEED` / `PISTOL_RANGE` / `PISTOL_DAMAGE` | 40 m/s / 40 m / 1 | |
| `SHOTGUN_ARM_COST` / `SHOTGUN_SHOT_COST` / `SHOTGUN_COOLDOWN` | 9 / 3 / 0.90 | 3 disparos por carga |
| `SHOTGUN_PELLETS` / `SHOTGUN_SPREAD` / `SHOTGUN_RANGE` / `SHOTGUN_SPEED` | 6 / 8° / 14 m / 30 m/s | `SPREAD` es el medio ángulo del cono |
| `BAZOOKA_ARM_COST` / `BAZOOKA_SHOT_COST` / `BAZOOKA_COOLDOWN` | 15 / 5 / 1.50 | 3 cohetes por carga |
| `BAZOOKA_SPEED` / `BAZOOKA_RANGE` / `BAZOOKA_LIFETIME` | 18 m/s / 60 m / 3.4 s | el cohete no cae |
| `BAZOOKA_RADIUS` / `BAZOOKA_DAMAGE` / `BAZOOKA_SELF_DAMAGE` / `BAZOOKA_SELF_RADIUS` | 3.5 m / 3 / 2 / 2.0 m | daño plano dentro del radio. El jugador lo recibe solo a menos de 2 m y respeta la invencibilidad |
| `BAZOOKA_BLOCK_HITS` | 1 golpe al suelo | cada bloque rompible en el radio recibe un golpe de `POUND`; los irrompibles solo chispa |
| `SHOT_RADIUS` | 0.12 m | radio del proyectil en el barrido contra enemigos |
| `MAX_SHOTS_ALIVE` | 32 | tope de proyectiles a la vez; si se pasa, desaparece el más viejo |
| `AIM_RANGE` | 60 m | hasta dónde se busca el punto de mira (rayo del centro de la cámara) |
| `RANGED_LOOT_MULT` | 1.0 | solo el cuerpo a cuerpo (`staff`, `sword`) paga `FINISHER_LOOT_MULT` |
| `FLASH_TIME` / `FLASH_SIZE` / `RECOIL` | 0.06 s / 0.35 m / 0.08 s | destello en la boca y retroceso visual de la vista |

Ruido (`Cfg.NoiseLevel`): `PER_SWORD_HIT` 1.5, `PER_PISTOL_SHOT` 2, `PER_SHOTGUN_SHOT`
3, `PER_BAZOOKA_SHOT` 6, `PER_EXPLOSION` 2 (además, en el punto de impacto).

Desbloqueo: banderas `sword_unlocked`, `pistol_unlocked`, `shotgun_unlocked`,
`bazooka_unlocked`. Dónde se consigue cada una: «Armas del
capítulo» en `03-mapa.md` (las coloca T19).

Reglas comunes:

- Solo una arma armada a la vez. Armar otra desarma la actual y devuelve sus
  voxels.
- Si el arma de fuego se queda sin voxels suficientes para un disparo, no
  dispara, muestra «Faltan N» 1 s (como el bastón) y, si queda en 0, se rompe
  (`weapon_broken`, 4 cubos decorativos). La espada se rompe en 0 como el bastón.
- Los disparos salen del jugador hacia el punto de mira (rayo del centro de la
  cámara, inclinación limitada como en el bastón), no desde la cámara.
- Un proyectil se destruye al tocar un bloque, un enemigo o su fin de vida. Un
  disparo del jugador destruye las balas de Torreta que cruza.
- Las armas de fuego no minan bloques, salvo la bazuca (`BAZOOKA_BLOCK_HITS`).
- La bazuca no daña el piso ni los pilares de la arena del jefe (ver `03-mapa.md`, T19).

## ATTACK — ataques sin arma

| Ataque | Daño | Nota |
|---|---|---|
| Dash contra enemigo | 1 | rebota hacia atrás a 6 m/s y recarga el dash aéreo (no la espera `DASH_COOLDOWN`) |
| Pisotón | 1 | caer sobre un enemigo a más de 4 m/s |
| Golpe al suelo | 2 | en radio de 2 m |

El ataque se detecta por el **estado** del jugador (`DASH`, `POUND`), nunca por
la velocidad: el dash va a 21 m/s y una caída larga también llega a 30 m/s.

Invencible al atacar (no recibe daño, retroceso ni robo):

- **Dash:** todo el estado `DASH` y `DASH_INVULN_EXTRA` después, también si
  termina antes por rebotar en un enemigo. Sirve para esquivar.
- **Golpe al suelo:** desde que empieza a caer hasta `POUND_INVULN_EXTRA` después
  del impacto. Durante `POUND_HANG` sigue vulnerable.
- **Pisotón:** no da invencibilidad.
- Caer al vacío (`KILL_Y`) mata siempre.

No usa el parpadeo de `HURT_INVULN`. Si coinciden, vale la que termine después.

Sensación de golpe: `HITSTOP = 0.05` s (la simulación se congela), destello
blanco del enemigo de 0.08 s.

Golpe con arma en mano (T17: bastón hoy, espada desde T13). Solo contra enemigos y
balas, no al minar:

| Constante | Valor | Nota |
|---|---|---|
| `WEAPON_HITSTOP` / `FINISHER_HITSTOP` | 0.09 / 0.14 | s reales de pausa; la segunda si el golpe mata. Si coinciden varias pausas, vale la más larga |
| `Staff.SWING_HOLD_MAX` | 0.8 | fracción máxima del barrido donde se congela el bastón |
| `HitBurst.COUNT_HIGH` / `COUNT_LOW` | 16 / 10 | chispas por golpe, calidad alta y baja |
| `HitBurst.FINISHER_MULT` | 1.75 | más chispas y destello más grande si mata |
| `HitBurst.LIFETIME` | 0.35 | s reales: las chispas vuelan durante la pausa |
| `HitBurst.MAX_STEP` | 0.034 | s que avanza como máximo un cuadro, para que un tirón no se coma las chispas |
| `HitBurst.SPEED_MIN` / `SPEED_MAX` / `DRAG` / `GRAVITY` | 7 / 15 / 7 / 9 | m/s, m/s, 1/s, m/s² |
| `HitBurst.BACK_BIAS` / `UP_BIAS` | 0.4 / 0.35 | cuánto salen hacia el jugador y hacia arriba, para que el enemigo no las tape |
| `HitBurst.SIZE` / `STRETCH` | 0.2 m / 3 | lado de la chispa y su largo inicial, en lados |
| `HitBurst.FLASH_SIZE` / `FLASH_TIME` | 0.5 m / 0.1 s | cubo que destella en el centro |
| `HitBurst.SURFACE_OFFSET` | 0.4 | m desde el centro del enemigo hacia ti |
| `HitBurst.SEED_OFFSET` | 400 | semilla = `World.SEED` + 400 |
| `HitBurst.FLASH_COLOR` / `COLORS` | `#fffad9` / `#ffffff`, `#ffe659`, `#ff8026` | |

Agregado en T07:

| Constante | Valor | Nota |
|---|---|---|
| `STOMP_MIN_SPEED` | 4.0 | m/s de caída mínima para el pisotón |
| `STOMP_BOUNCE` | 8.0 | m/s hacia arriba al pisar un enemigo |
| `CONTACT_REACH` | 2.0 | m entre centros para que un dash o un pisotón peguen. Más corto (1.4) fallaba: el Soldado se detiene a 1.8 m y el dash termina a ~1.4 m |
| `POUND_HEIGHT_TOLERANCE` | 2.0 | m arriba o abajo de los pies que alcanza el golpe al suelo |

El dash y el pisotón se revisan con la posición **después** de mover. El dash que
pega rebota (`DASH_REBOUND`), recarga el dash aéreo y la espera, y conserva la
invencibilidad de `DASH_INVULN_EXTRA`. El golpe al suelo no necesita arma.

## PARRY — parry y aturdimiento (T25)

Valores de partida, para probar.

| Constante (`Cfg.Parry`) | Valor | Nota |
|---|---|---|
| `PARRY_WINDOW` | 0.2 s | antes del impacto, con arma |
| `PARRY_WHIFF_LOCK` | 0.5 s | tras pulsar antes de tiempo con un aviso activo |
| `DASH_PARRY_WINDOW` | 0.08 s | inicio del dash |
| `STAGGER_MAX` / `STAGGER_MAX_ELITE` / `STAGGER_MAX_BOSS` | 100 / 150 / 250 | |
| `STAGGER_SWORD_PARRY` / `STAGGER_STAFF_PARRY` / `STAGGER_DASH_PARRY` / `STAGGER_HIT` | 60 / 50 / 25 / 10 | lo que llena cada cosa |
| `STAGGER_DECAY_DELAY` / `STAGGER_DECAY` | 3 s / 15 por s | |
| `STAGGER_TIME` / `STAGGER_DAMAGE_MULT` / `STAGGER_LOOT_MULT` | 2.5 s / 2 / 1.5 | |
| `THREAT_RANGE` | 6 m | un aviso a esta distancia hace contar la pulsación temprana |
| `PARRY_STUN` | 0.6 s | el atacante retrocede |
| `THIEF_WARN_DISTANCE` | 3 m | el Ladrón brilla antes de tocar |

## ENEMIES

| Enemigo | Vida | Velocidad | Daño | Botín | Detección |
|---|---|---|---|---|---|
| Soldado | 3 | 2.5 patrulla, 5.5 persecución | 3 | 5 | 14 m, cono de 120°, línea de vista |
| Ladrón | 2 | 7 hacia ti, 9 huyendo | roba 5 | 4 + lo robado | 10 m, sin cono |
| Torreta | 4 | fija, gira 3 rad/s | 3 por bala | 5 | 20 m, línea de vista |
| Ave | 2 | 6 patrulla, 16 en picada | 3 y te saca del planeador | 4 | 18 m, solo si estás en el aire > 0.6 s o planeando |
| Saltarín | 2 | saltos de hasta 5 m | 2 | 4 | 14 m, línea de vista |
| Gusano | 8 (1 por voxel) | 3 entero, hasta 5 con 2 voxels | 1 por cada 3 voxels (3 entero) | 1 por voxel | 14 m, línea de vista |
| Soldado élite | 6 | igual | 4 | 10 + fragmento | igual |
| Torreta élite | 8 | igual | 4 por bala | 10 + fragmento | igual |

Detalles:

- **Soldado:** patrulla entre dos puntos. Al verte persigue. A menos de 1.8 m
  carga 0.45 s (brilla), golpea 0.15 s con arco de 90° y alcance 1.6 m, espera
  1.2 s. Al recibir daño se aturde 0.3 s. Pierde el rastro si no te ve en 4 s
  y vuelve a patrullar. Un arma en mano le corta la extremidad más cercana a ti,
  una por punto de daño: sin piernas va más lento y sin brazos pega menos (T20).
- **Ladrón:** está medio enterrado hasta que te acercas a 10 m. Corre hacia ti.
  Al tocarte roba `min(5, voxels)` y huye. Si no lo matas en 6 s, se entierra y
  lo robado se pierde.
- **Torreta:** sobre pilares. Aviso de 0.4 s (brilla) y dispara cada 1.8 s una
  bala de voxel a 14 m/s, radio 0.25, dura 3 s. El bastón destruye las balas.
- **Ave:** vuela en círculo de 8 m de radio, 8 m sobre su ancla. Chilla 0.5 s y
  se lanza en picada hacia tu posición prevista a 0.3 s. Luego sube y espera
  2.5 s.
- **Saltarín:** solo se mueve saltando. Se agacha 0.35 s (brilla), salta 2.2 m de
  alto hacia ti y descansa 0.6 s. Hace daño en el aire, una vez por salto, y rebota.
  Sube escalones de 2 bloques. Sin nadie cerca da saltitos alrededor de su origen.
- **Gusano:** 8 voxels que siguen el camino de la cabeza. Cada punto de daño rompe
  el voxel más cercano al golpe. Donde se rompe, se parte: cada pedazo de 2 o más
  voxels es un gusano nuevo; uno de 1 voxel muere. Al de 2, cualquier golpe lo mata.
  Serpentea hacia ti; a 3.5 m levanta la cabeza 0.5 s (brilla), embiste 0.35 s y
  descansa 0.9 s. Solo la cabeza hace daño. Trepa paredes de hasta 3 m. Cuenta como
  muerto cuando no queda ningún pedazo; al reaparecer tú, vuelve entero.
- **Élite:** mismo comportamiento, avisos 20 % más cortos, cuerpo gris oscuro
  con el símbolo del Consejo (un círculo con un arco horizontal dentro) en una
  cara. El élite tiene 1.25× el tamaño.

Todos los enemigos están hechos de cubos (`GridCube` morado) y estallan en voxels
al morir.

Agregado en T07 (el origen del nodo es el **centro** del cuerpo; el Ave no choca con
el mundo, su máscara es 0 y vuela moviendo `global_position`):

| Constante | Valor | Nota |
|---|---|---|
| `CUBE_SIZE` | 0.25 | m, lado de los cubos de los modelos |
| `BODY_RADIUS` | 0.45 | m, radio de la cápsula de los enemigos de suelo |
| `SOLDIER_HEIGHT` / `THIEF_HEIGHT` / `TURRET_HEIGHT` / `BIRD_HEIGHT` | 2.0 / 0.75 / 1.0 / 0.5 | m, alto del cuerpo (cubos del plan: piernas 2 + torso 4 + cabeza 2 = 8 cubos) |
| `TURN_SPEED` | 10 | rad/s al girar hacia donde camina |
| `PATROL_LENGTH` / `PATROL_ARRIVE` / `ALERT_ARRIVE` | 6 / 0.5 / 1.0 | m. Sin `patrol_offset` el Soldado hace guardia quieto |
| `THIEF_TOUCH_RADIUS` | 1.1 | m entre centros para robar |
| `TURRET_AIM_TOLERANCE` / `TURRET_MUZZLE` | 0.3 rad / 1.6 m | no dispara hasta apuntar; la bala sale a 1.6 m del centro |
| `BIRD_HIT_RADIUS` | 1.0 | m, la picada pega a esa distancia |
| `BIRD_DIVE_MAX_TIME` / `BIRD_ARRIVE_DIST` | 1.5 s / 0.6 m | una picada que falla termina en 1.5 s |
| `BIRD_HOVER_TIME` | 0.2 s | tras la picada (pegue o falle) se queda quieto donde atacó antes de subir, para poder golpearlo |
| `BIRD_CIRCLE_PULL` | 2.0 | 1/s, atracción al círculo; el Ave va por la tangente y se corrige al radio y la altura. El nodo se coloca en el ancla y el Ave empieza ya arriba |
| `LOS_EYE_HEIGHT` | 0.4 | m sobre el centro, de donde sale el rayo de visión |
| `FRAGMENT_RADIUS` / `FRAGMENT_SIZE` / `FRAGMENT_COLOR` | 0.8 / 0.45 / `#ff59e6` | el fragmento, sin tiempo de vida |
| `FLASH_GLOW` / `TELEGRAPH_GLOW` | 3.0 / 1.5 | brillo al recibir daño / al avisar un ataque |
| `BURY_SPEED` / `BURY_DEPTH` | 6 / 0.6 | 1/s, velocidad con que el Ladrón se hunde; fracción de su alto que se hunde |
| `TURRET_MUZZLE_HEIGHT` | 0.4 | m sobre el centro, de donde sale la bala |
| `ELITE_COLOR` | `#292933` | gris oscuro del élite |
| `BULLET_SIZE` / `BULLET_COLOR` | 0.3 / `#ff9926` | cubo de la bala |
| `DEATH_HEIGHT` | 0.3 | m sobre el centro de donde estalla el botín |
| `WING_FLAP_SPEED` / `WING_FLAP_ANGLE` | 14 rad/s / 0.6 rad | aleteo del Ave |

Agregado en T16:

| Constante | Valor | Nota |
|---|---|---|
| `HOPPER_HP` / `HOPPER_DAMAGE` / `HOPPER_LOOT` | 2 / 2 / 4 | |
| `HOPPER_SIGHT` / `HOPPER_LOSE_SIGHT_TIME` | 14 m / 4 s | |
| `HOPPER_HEIGHT` | 0.75 | m, alto del cuerpo |
| `HOPPER_LEAP_HEIGHT` / `HOPPER_LEAP_RANGE` | 2.2 / 5 | m |
| `HOPPER_CROUCH` / `HOPPER_REST` / `HOPPER_IDLE_REST` | 0.35 / 0.6 / 1.6 | s |
| `HOPPER_IDLE_RADIUS` / `HOPPER_HIT_RADIUS` | 1.5 / 1.1 | m |
| `HOPPER_MIN_AIR_TIME` | 0.1 | s antes de que el suelo cuente como aterrizaje |
| `HOPPER_SQUASH` / `HOPPER_STRETCH` / `HOPPER_SCALE_SPEED` | 0.65 / 1.2 / 6 | escala del alto al agacharse y en el aire; 1/s |
| `WORM_LENGTH` / `WORM_MIN_LENGTH` | 8 / 2 | voxels |
| `WORM_SEGMENT` / `WORM_SPACING` | 0.55 / 0.6 | m, lado del voxel y distancia entre centros |
| `WORM_SPEED` / `WORM_SMALL_SPEED` / `WORM_CRAWL_SCALE` | 3 / 5 / 0.5 | m/s entero y con 2 voxels; fracción en reposo |
| `WORM_VOXELS_PER_DAMAGE` | 3 | hacia arriba: 8 → 3, 4 → 2, 2 → 1 |
| `WORM_SIGHT` / `WORM_LOSE_SIGHT_TIME` / `WORM_CRAWL_RADIUS` | 14 m / 4 s / 2.5 m | |
| `WORM_WEAVE_ANGLE` / `WORM_WEAVE_SPEED` | 0.7 rad / 4 rad/s | serpenteo |
| `WORM_LUNGE_RANGE` / `WORM_REAR_TIME` | 3.5 m / 0.5 s | aviso antes de embestir |
| `WORM_LUNGE_TIME` / `WORM_LUNGE_SPEED` / `WORM_REST` | 0.35 s / 10 m/s / 0.9 s | |
| `WORM_HIT_RADIUS` | 1.0 | m desde la cabeza |
| `WORM_CLIMB_SPEED` / `WORM_CLIMB_MAX` | 3 m/s / 3 m | |
| `WORM_SPLIT_STUN` | 0.5 | s que tarda en reaccionar tras un corte |
| `WORM_TRAIL_STEP` | 0.1 | m entre puntos del rastro |
| `WORM_WAVE_HEIGHT` / `WORM_WAVE_SPEED` / `WORM_WAVE_STEP` | 0.18 m / 8 rad/s / 1.1 rad | onda del lomo |
| `WORM_REAR_HEIGHT` / `WORM_REAR_VOXELS` | 0.6 m / 3 | cuánto y cuántos voxels se levantan |
| `WORM_STRIPE_COLOR` / `EYE_COLOR` | `#b880f2` / `#ffd959` | voxels alternos; ojos de los dos |

Agregado en T20 (extremidades del Soldado):

| Constante | Valor | Nota |
|---|---|---|
| `SOLDIER_LIMP_SCALE` / `SOLDIER_CRAWL_SCALE` | 0.55 / 0.25 | fracción de su velocidad con una pierna y sin ninguna |
| `SOLDIER_ONE_HAND_LOSS` / `SOLDIER_UNARMED_DAMAGE` | 1 / 1 | daño que pierde sin el brazo libre; daño sin el brazo del arma |
| `LIMP_LEAN` / `LIMP_HEIGHT` / `LIMP_SPEED` | 0.15 rad / 0.12 m / 9 rad/s | cojera |
| `LIMB_FALL_SPEED` / `LIMB_LEAN_SPEED` | 4 m/s / 1.5 rad/s | qué tan rápido cae o se inclina el cuerpo |
| `LIMB_PUSH` / `LIMB_LIFT` / `LIMB_SPIN` | 3.5 m/s / 4 m/s / 8 rad/s | cómo sale volando el pedazo |
| `LIMB_LIFETIME` / `LIMB_SHRINK_TIME` | 4 / 0.5 | s que se ve el pedazo; s que tarda en encogerse al final |

Agregado en T22 (ataque del Soldado sin piernas o sin el brazo del arma; solo visual, el golpe no cambia):

| Constante | Valor | Nota |
|---|---|---|
| `BUTT_WINDUP` | 0.3 rad | se echa atrás durante el aviso |
| `BUTT_ANGLE` / `BUTT_FALL_ANGLE` | 0.8 rad / 90° | cuánto cae hacia adelante con piernas; sin piernas cae de cara |
| `BUTT_FALL_SPEED` / `BUTT_RISE_SPEED` | 13 / 2.5 rad/s | caída y levantada |
| `BUTT_RISE_TIME` | 0.8 s | antes de terminar el descanso, cuando empieza a levantarse |

Agregado en T23 (golpe del Soldado; solo visual). Cada pose es (brazos hacia adelante,
giro del bastón en la mano), en rad:

| Constante | Valor | Nota |
|---|---|---|
| `SWING_WINDUP` | (2.6, -2.1) | aviso: brazos arriba |
| `SWING_HIT` | (0.9, -3.05) | golpe: bastón abajo, donde está la esfera |
| `SWING_FALL` | (3.4, -3.4) | sin piernas: brazos estirados al caer |
| `SWING_SPEED` / `SWING_REST_SPEED` | 16 / 5 rad/s | golpe y vuelta a su lugar |

Agregado en T21. Fracción que conserva cada enemigo **sin ninguna** parte; con algunas,
queda en proporción:

| Constante | Valor | Nota |
|---|---|---|
| `THIEF_NO_HANDS_SCALE` | 0.2 | de lo que roba: 5 entero, 3 con una mano, 1 sin manos |
| `TURRET_NO_BARREL_SCALE` | 0.4 | de la velocidad de la bala; el cañón son 3 cubos: 0.8, 0.6, 0.4 |
| `BIRD_NO_WINGS_SCALE` | 0.3 | de su velocidad; 0.65 con un ala |
| `HOPPER_NO_LEGS_SCALE` | 0.2 | del alcance y el alto del salto; 0.6 con una pata |

El aturdimiento al recibir daño es `SOLDIER_STUN` (0.3 s) para todos. El Ladrón
enterrado no recibe daño. Si se entierra de nuevo, **conserva** lo robado (se suelta
si luego lo matas). Un élite suelta además un fragmento (`FragmentPickup`), que al
recogerse emite `story("fragment:F1")` (o el `fragment_id` del nodo).

## BOSS — el Colector

| Constante | Valor |
|---|---|
| `SIZE` | 7 × 10 × 7 voxels |
| `TURN_SPEED` | 0.8 rad/s |
| `CORE_HP` | 6 cada núcleo, 3 núcleos |
| `CORE_HIT_DROP` | 2 voxels genéricos por golpe |
| `SLAM_TELEGRAPH` | 1.0 s |
| `SLAM_DAMAGE` | 8 si te aplasta (radio 3 m frente a él) |
| `WAVE_SPEED` | 10 m/s, alto 0.8 m, hasta 16 m |
| `WAVE_DAMAGE` | 5 |
| `BURST_COUNT` | 5 balas en abanico de 60° |
| `BURST_INTERVAL` | 3 s (fases 2 y 3) |
| `BURST_DAMAGE` | 3 |
| `MAX_BIRDS` | 2 vivas (fase 2) |
| `CRUMBLE_TIME` | 3 s para que caiga el anillo exterior (fase 3) |
| `DEATH_LOOT` | 40 genéricos + 15 cristal, duran 6 s |

## CHECKPOINT

| Constante | Valor |
|---|---|
| `RADIUS` | 2.5 m (columna de luz) |
| `minVoxels` | por punto, en `03-mapa.md` |
| `STAFF_FROM` / `MAP_FROM` / `GLIDER_FROM` | 2 / 2 / 3: número de punto desde el que `--cp` y `cp` dan el desbloqueo (T09a) |
| `SPAWN_LIFT` | 0.5 m de aire bajo la esfera al reaparecer (T04) |
| `PILLAR_HEIGHT` / `PILLAR_RADIUS` | 6 m / 0.45 m (T04) |
| `IDLE_COLOR` / `ACTIVE_COLOR` | celeste con alfa 0.25 / dorado con alfa 0.4 (T04) |

Guarda cada vez que el jugador entra al radio. Reaparecer ahí no cuenta como
entrar. Al pausar se guarda la bolsa actual, no la foto, para que coincida con
los pickups ya recogidos.

Al morir por un golpe, los voxels del mapa recogidos desde la última foto vuelven a
su lugar, igual que la bolsa vuelve a la foto (T09a). Al caer no: ahí la bolsa se
conserva.

## HUD (agregado en T04)

| Constante | Valor |
|---|---|
| `HURT_FLASH_TIME` | 0.3 s en rojo y temblando |
| `HURT_SHAKE_PX` | 8 px |
| `MOBILE_SCALE` | 1.6, agranda los textos de arriba a la izquierda en celular |
| `NOISE_BAR_SIZE` / `NOISE_BAR_GAP` / `NOISE_LINE_WIDTH` | 12 / 4 / 1.5 px, oreja y barras de ruido |
| `CROSSHAIR_RADIUS` / `CROSSHAIR_TICK` / `CROSSHAIR_WIDTH` | 7 / 5 / 2 px, mira del bastón (T06) |
| `CROSSHAIR_TARGET_COLOR` / `CROSSHAIR_IDLE_COLOR` | dorado si el golpe alcanza algo / blanco con alfa 0.55 si no |
| `EMPTY_BLINK_RATE` | 4 cambios por segundo con 0 voxels |
| `NORMAL_COLOR` / `HURT_COLOR` | blanco / rojo `(1, 0.25, 0.25)` |
| `PIE_COLOR` / `PIE_UPDRAFT_COLOR` | celeste `(0.5, 0.85, 1)` / ámbar `(1, 0.65, 0.15)` |
| `PIE_DELAY` | 0.3 s planeando antes de mostrar el círculo, para que no parpadee en planeos muy cortos |
| `PIE_RADIUS` / `PIE_BORDER` / `PIE_SEGMENTS` | 16 px / 3 px / 48 (círculo del tiempo de vuelo) |
| `PIE_OFFSET` | `(56, -48)` px desde la esfera en pantalla |
| `PIE_BACK_COLOR` | azul oscuro `(0.08, 0.1, 0.16)`, alpha 0.65 |
| `SEED_OFFSET` | 400 (semilla del temblor = `World.SEED` + 400) |

`Hud.SHOW_COORDS` = `true`: muestra `X Y Z` (bloque del jugador) arriba a la izquierda. Ayuda de desarrollo; apagar antes de publicar.

## MAP

| Constante | Valor |
|---|---|
| `CELL` | 4 m por celda |
| `REVEAL_RADIUS` | 12 m |
| `BEACON_COST` | 10 voxels |

## WHEEL — rueda rápida

| Constante | Valor |
|---|---|
| `TIME_SCALE` | 0.25 mientras está abierta |
| `DEADZONE` | 0.35 |
| `IDLE_COLOR` / `SELECTED_COLOR` / `DISABLED_COLOR` | blanco / `(1, 0.85, 0.3)` / gris `(0.47, 0.47, 0.47)` (T06) |

Soltar sin apuntar (dentro de `DEADZONE`) deja la forma que ya tenías. En táctil
se apunta arrastrando desde FORMA.

## WORLD

| Constante | Valor |
|---|---|
| `CHUNK` | 16 |
| `SIZE_X`, `SIZE_Y`, `SIZE_Z` | 304, 64, 192 (eran 288 en `x`: T14 dio espacio a la arena; eran 128 en `z`: franja sur opcional) |
| `SEED` | 1 |

## ATLAS, MESHER y STREAMING (agregados en T01)

| Constante | Valor |
|---|---|
| `Atlas.TILE_SIZE` | 16 px |
| `Atlas.COLUMNS`, `Atlas.ROWS` | 8, 3 (atlas de 128 × 48) |
| `Atlas.TILE_COUNT` | 17: 14 de bloques (0–13) + 3 de grietas (14–16) |
| `Atlas.CRACK_FIRST_TILE`, `Atlas.CRACK_LEVELS` | 14, 3 |
| `Atlas.NOISE_AMOUNT` | 0.08 (±8 % de brillo por píxel) |
| `Atlas.SEED_OFFSET` | 100 (semilla del atlas = `World.SEED` + 100) |
| `Atlas.UV_INSET` | 0.001 (evita que un tile sangre en el vecino) |
| `Atlas.CRACK_OVERLAY_SIZE` / `CRACK_OVERLAY_ALPHA` | 1.005 / 0.9 (capa visual de grietas) |
| `Mesher.AO_LEVELS` | 1.0, 0.85, 0.7, 0.55 (oclusión ambiental, 4 niveles) |
| `Streaming.MAX_DIRTY_PER_FRAME` | 4 trozos |
| `Streaming.BUILD_BUDGET_MS` | 8 ms por trozo |

Tiles: 0 grass_top, 1 grass_side, 2 dirt, 3 stone, 4 wood_top, 5 wood_side,
6 leaves, 7 crystal, 8 ruin_metal, 9 basalt, 10 fragile, 11 vent, 12 grid_cube,
13 sand, 14–16 grietas nivel 1–3.

## AGUJA (agregado en T08)

| Constante | Valor |
|---|---|
| `POSITION` | `(900, 0, 64)`, base del centro |
| `WIDTH` / `HEIGHT` | 60 / 420 m |
| `FLOORS` / `SHRINK` | 6 pisos / cada uno 0.8 del anterior, en ancho y en alto |
| `COLOR` / `LINE_COLOR` | `#1d1b26` / `#a06bff` |
| `LINE_WIDTH` / `LINES_PER_FACE` | 1.6 m / 3 líneas verticales por cara, más un anillo en la base de cada piso |
| `CAMERA_FAR` | 1500 m, `far` de toda cámara que deba verla |

## QUALITY — calidad gráfica

Los números de la tabla "Calidad gráfica" de `01-arquitectura.md`.

| Constante | Baja (`LOW_`) | Alta (`HIGH_`) |
|---|---|---|
| `SCALE_3D` | 0.75 | 1.0 |
| `FOG_DISTANCE` | 60 m | 110 m |
| `MAX_PARTICLES` | 150 | 600 |

## STORY — historia (T09b)

| Constante | Valor | Nota |
|---|---|---|
| `TYPE_SPEED` | 40 | caracteres por segundo (radio y terminal) |
| `READ_TIME_PER_CHAR` | 0.07 | s mínimos de lectura por letra (radio, burbujas, pistas) |
| `RADIO_HOLD` | 2.5 | s mínimos que queda una página ya escrita |
| `RADIO_SPOT_RADIUS` / `RADIO_SPOT_HEIGHT` | 2.5 / 1.2 | m; alcance y altura del icono de radio |
| `RADIO_SPOT_SIZE` / `RADIO_SPOT_SPIN` | 0.45 m / 1.5 rad/s | icono de radio |
| `PAGE_CHARS` | 80 | letras por página; lo más largo se parte |
| `HINT_TIME` / `HINT_MIN_TIME` | 6 / 1.5 | s; hacer la acción no quita la pista antes del mínimo |
| `INTRO_DELAY` | 2 | s antes de E01 |
| `USE_RADIUS` | 2 | m para usar la terminal |
| `BRISA_RADIUS` / `BRISA_RETURN_RADIUS` | 3 / 6 | m |
| `BRISA_PARTS` | 12 | voxels que deja (y huella si se usan) |
| `BUBBLE_TIME` / `BREAK_TIME` | 3 / 2 | s; mínimo de cada burbuja, separación |
| `FOCUS_TIME` / `FOCUS_DISTANCE` | 1 / 5 | cámara en la escena de Brisa |

Las medidas y colores de la radio, las pistas, la terminal y Brisa son propios y
están en `Cfg.Story`.
