# T03 — Cámara, controles y esfera visible

**Depende de:** T01, T02. **Lee:** `02-valores.md` (CAMERA); `01-arquitectura.md`
(Entrada).

## Objetivo

La esfera se juega en una escena de prueba con teclado y ratón, táctil y mando.

## Pasos

1. Acciones del `InputMap` (ya existen desde T00; revisa que estén así):

   | Acción | Teclado y ratón | Mando (estándar) |
   |---|---|---|
   | Rodar | WASD o flechas | stick izquierdo |
   | Girar cámara | mover ratón (captura al hacer clic) o Q / E | stick derecho |
   | `jump` | Espacio | A |
   | `dash` | Shift, J o K | B |
   | `pound` | C o Ctrl | gatillo derecho |
   | `attack` | clic izquierdo o L | X |
   | `interact` | F | Y |
   | `wheel` (mantener) | Tab | LB |
   | `form_1` / `form_2` | 1 / 2 | — |
   | `map` | M | Select |
   | `pause` | Esc o P | Start |
   | `respawn` | R | — |

2. `src/input/input_router.gd`: arma un `InputState` por paso de física.
   `*_pressed` dura un solo paso. El movimiento se pasa a relativo a la cámara.
   `override(state)` para pruebas.
3. `src/input/touch_controls.tscn` (solo si `DisplayServer.is_touchscreen_available()`):
   - Joystick flotante en el 45 % izquierdo, radio 55 px (prototipo 1).
   - Arrastrar en la mitad derecha gira la cámara.
   - Abajo a la derecha: SALTO 92 px, DASH 72 px a su izquierda (prototipo 1),
     GOLPE 72 px encima de SALTO, ABAJO 60 px encima de DASH (solo en el aire),
     USAR 64 px (solo cerca de algo usable).
   - Arriba a la derecha: MAPA, FORMA, pausa.
   - Semitransparentes, se iluminan al tocar, multitáctil.
   - Para probar en PC: argumento `--touch`.
4. `src/camera/orbit_camera.gd/.tscn`: órbita con los valores de CAMERA,
   versión vertical si el alto es mayor que el ancho, se acerca si un bloque tapa
   la vista (`SpringArm3D` o raycast contra la capa del terreno), se congela
   0.05 s en el dash, sacudidas por señal.
5. `src/player/player_view.gd`: esfera `MeshInstance3D` con textura de dos tonos
   (para que se vea rodar), gira según la distancia recorrida. Sombra de
   contacto (`Decal` o disco oscuro), también en calidad baja.
6. Escena `tests/scenes/movement.tscn`: terreno de voxels (T01) con escalones de
   1, 2 y 3, un pozo de 3 de ancho, una zanja de 8 y una tapa Fragile. Se puede
   abrir con `-- --scene=movement`.

## Criterios de aceptación

- [ ] Integración: con `override` de `move = (1, 0)` 60 pasos, la esfera avanza
      más de 6 m en la dirección de la cámara.
- [ ] Integración: un `jump_pressed` en un paso produce `EventBus.jumped`.
- [ ] Integración: con `--touch`, los botones táctiles existen y un toque simulado
      (`InputEventScreenTouch`) en SALTO hace saltar.
- [ ] La cámara no atraviesa paredes en el pozo (integración: distancia de la
      cámara < `DISTANCE` dentro del pozo).
- [ ] Capturas `movement_pc.png` (1280×720) y `movement_phone.png` (1080×2400 con
      `--touch`).

## Fuera de alcance

HUD, voxels (T04). Rueda de formas (T06). Mapa (T09).
