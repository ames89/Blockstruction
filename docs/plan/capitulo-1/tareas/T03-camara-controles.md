# T03 — Cámara, controles y esfera visible

**Depende de:** T01, T02. **Lee:** `02-valores.md` (CAMERA); `01-arquitectura.md`
(InputState).

## Objetivo

Se puede jugar la esfera en una escena de prueba con teclado y ratón, con
pantalla táctil y con mando.

## Pasos

1. `src/input/keyboard.ts`, `mouse.ts`, `touch.ts`, `gamepad.ts` → `input.ts`
   junta todo en un `InputState` por paso. `*Pressed` dura un solo paso aunque el
   cuadro dibuje varios pasos.
2. Teclado y ratón:

   | Acción | Tecla |
   |---|---|
   | Rodar | WASD o flechas |
   | Saltar | Espacio |
   | Dash / planeador | Shift, J o K |
   | Golpe al suelo | C o Ctrl |
   | Golpear (bastón) | clic izquierdo o L |
   | Usar | F |
   | Rueda de formas | mantener Tab |
   | Forma rápida | 1 esfera, 2 bastón |
   | Mapa | M |
   | Pausa | Esc o P |
   | Volver al punto de control | R |
   | Girar cámara | arrastrar ratón (con *pointer lock* al hacer clic) o Q / E |

3. Táctil (`src/ui/touch.ts`, solo si hay pantalla táctil):
   - Joystick flotante en el 45 % izquierdo, radio 55 px (prototipo 1).
   - Arrastrar en la mitad derecha gira la cámara.
   - Botones abajo a la derecha: SALTO 92 px, DASH 72 px a su izquierda
     (prototipo 1), GOLPE 72 px encima de SALTO, ABAJO 60 px encima de DASH
     (solo visible en el aire), USAR 64 px (solo visible cerca de algo usable).
   - Arriba a la derecha: MAPA, FORMA, pausa. Botón de pantalla completa.
   - Botones semitransparentes, se iluminan al tocarlos. Multitáctil.
4. Mando (API Gamepad, mapeo estándar): stick izq. rodar, stick der. cámara,
   A saltar, B dash, X golpear, gatillo der. golpe al suelo, Y usar, LB rueda,
   Select mapa, Start pausa.
5. `src/render/camera.ts`: órbita en tercera persona con los valores de CAMERA,
   pantalla vertical, se acerca si un bloque tapa la vista (raycast desde la
   esfera), congelamiento corto al hacer dash, sacudidas por evento.
6. `src/render/player-view.ts`: esfera con textura (dos tonos, para ver que
   rueda), rota según la distancia recorrida. Sombra de contacto (un disco oscuro
   en el suelo, también en calidad baja).
7. Escena de prueba `?scene=movement`: piso, escalones de 1, 2 y 3, pozo de 3 de
   ancho, zanja de 8, una tapa Fragile (solo visual por ahora).

## Criterios de aceptación

- [ ] e2e escritorio: en `?scene=movement&debug=1`, mantener `KeyD` 1 s mueve la
      esfera más de 6 m en la dirección de la cámara.
- [ ] e2e móvil (Pixel 7): los botones táctiles se ven y un toque en SALTO hace
      saltar (evento `jump`).
- [ ] La cámara no atraviesa paredes en el pozo.
- [ ] Un salto entre cuadros de dibujo no se pierde (prueba con `step`).
- [ ] Captura `tests/e2e/shots/movement.png` en escritorio y móvil.

## Fuera de alcance

HUD, voxels (T04). Rueda de formas (T06). Mapa (T09).
