# T02 — Movimiento de la esfera

**Depende de:** T00. **Lee:** `02-valores.md` (PLAYER); `01-arquitectura.md`
(Jugador, Entrada).

## Objetivo

La esfera se mueve con los números del prototipo 1 más las mejoras del diseño
(salto con variación, salto de pared más largo, golpe al suelo, subir escalones
de 1 bloque).

Puede empezar sin T01: las escenas de prueba usan `CSGBox3D` con colisión.

## Pasos

1. `src/player/player_motor.gd` (pura): estados `GROUND, AIR, DASH, WALL_SLIDE,
   POUND, GLIDE, HURT, DEAD`. `GLIDE` queda vacío para T05. Entrada:
   `InputState`, `delta`, contactos (`on_floor`, `floor_normal`, `wall_normal`,
   `on_ceiling`), `cam_yaw`. Salida: velocidad deseada y lista de eventos.
   Implementa las reglas de PLAYER: coyote, búfer de salto, salto con mantener y
   corte, dash con búfer y dirección (input → movimiento → cámara), un dash
   aéreo que se recarga en suelo y con salto de pared, salto de pared con
   bloqueo y sin volver a la misma pared, deslizar por pared, golpe al suelo con
   espera, rebote, caída máxima.
2. `src/player/player.gd/.tscn`: `CharacterBody3D` + `SphereShape3D` (0.5).
   Cada paso: pide `InputState` a `InputRouter`, llama al motor, aplica con
   `move_and_slide`, junta los contactos (`get_slide_collision`) para el
   siguiente paso. Pared = normal con componente horizontal ≥
   `WALL_MIN_NORMAL_H`. Emite las señales de `EventBus`.
3. Subir escalón: si está en el suelo y empuja contra un bloque de 1 de alto con
   2 de aire encima, a más de `STEP_UP_MIN_SPEED`, súbelo en `STEP_UP_TIME`
   (usa `test_move`).
4. Por debajo de `KILL_Y`: `EventBus.died.emit("fall")` (T04 reaparece).
5. Escenas de prueba en `tests/scenes/`: `flat.tscn` (piso), `steps.tscn`
   (escalones de 1, 2 y 3), `shaft.tscn` (pozo de 3 de ancho y 10 de alto),
   `gap.tscn` (zanja de 8), `walls.tscn` (paredes en 6 direcciones).

## Pruebas (obligatorias)

Unitarias del motor (sin física, contactos simulados) e integración (escenas
reales). Tolerancia ±5 %.

- [ ] Rodar en plano 2 s llega a 8.5 m/s.
- [ ] Salto soltado en el primer paso ≈ 1.4 m; mantenido ≈ 1.85 m.
- [ ] Coyote: saltar 0.09 s después del borde funciona; 0.12 s no.
- [ ] Búfer: salto presionado 0.13 s antes de aterrizar salta al aterrizar.
- [ ] Dash ≈ 3.4 m con `vy = 0` mientras dura.
- [ ] Un dash en el aire; se recarga en suelo y con salto de pared.
- [ ] Salto de pared: sube ≈ 2.2 m, se separa ≈ 4 m.
- [ ] Integración `shaft.tscn`: con saltos de pared alternados llega arriba en
      menos de 8 saltos.
- [ ] Deslizar por pared no pasa de 3.5 m/s.
- [ ] Integración `steps.tscn`: sube solo el de 1; el de 2 no.
- [ ] Golpe al suelo: 0.12 s quieto, cae a 30 m/s, rebota a 4 m/s.
- [ ] Integración `walls.tscn`: a 30 m/s nunca atraviesa una pared de 1 bloque.

## Fuera de alcance

Cámara, controles reales, dibujo (T03). Planeador (T05). Daño (T04).
