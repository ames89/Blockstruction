# T02 — Controlador de la esfera y colisiones

**Depende de:** T00. **Lee:** `02-valores.md` (PLAYER); `01-arquitectura.md`.

## Objetivo

La esfera se mueve con los números del prototipo 1, más las mejoras del diseño
(salto con variación, salto de pared más largo, golpe al suelo, subir escalones
de 1 bloque). Todo en `src/game` y `src/world`, probado en Node.

Esta tarea puede empezar sin T01: usa una cuadrícula mínima propia en las pruebas
que cumpla la misma interfaz (`isSolid`).

## Pasos

1. `src/world/collide.ts`:
   - `sphereVsGrid(grid, pos, radius) → contactos[]`: revisa los bloques del AABB
     de la esfera, punto más cercano de cada caja, normal y penetración.
   - `moveSphere(grid, pos, vel, radius, dt)`: sub-pasos de máx. 0.25 m cada uno;
     en cada uno mueve, resuelve penetraciones (hasta 4 iteraciones) y quita la
     componente de la velocidad contra la normal. Devuelve `{ grounded,
     groundNormal, wallNormal, ceiling }`. Suelo = normal con `y > 0.7`. Pared =
     componente horizontal ≥ `WALL_MIN_NORMAL_H`.
   - Subir escalón: si está en el suelo, se mueve hacia un bloque de 1 de alto con
     aire encima (2 bloques libres), a más de `STEP_UP_MIN_SPEED`, súbelo en
     `STEP_UP_TIME`.
2. `src/game/player.ts`: máquina de estados `ground | air | dash | wallSlide |
   pound | glide | hurt | dead`. `glide` queda como estado vacío para T05.
   Implementa exactamente las reglas de PLAYER: coyote, búfer de salto, salto
   con mantener y con corte, dash con búfer, recarga en suelo y en salto de
   pared, salto de pared con bloqueo y sin volver a pegarse a la misma pared,
   deslizar por pared, golpe al suelo con espera, caída y rebote.
3. El dash sigue la dirección del input relativa a la cámara; sin input, la del
   movimiento; quieto, la de la cámara (prototipo 1).
4. Emite eventos `jump`, `dash`, `wallJump`, `land`, `pound`.
5. Por debajo de `KILL_Y` o dentro de un volumen de muerte: emite `death` con
   razón `fall` (T04 hace la reaparición).

## Pruebas unitarias (obligatorias)

Arma una cuadrícula de prueba en cada test. Tolerancia ±5 %.

- [ ] Rodar en plano 2 s llega a 8.5 m/s.
- [ ] Salto soltado en el primer paso: altura ≈ 1.4 m. Mantenido: ≈ 1.85 m.
- [ ] Coyote: saltar 0.09 s después de dejar el borde funciona; 0.12 s no.
- [ ] Búfer: presionar salto 0.13 s antes de aterrizar salta al aterrizar.
- [ ] Dash recorre ≈ 3.4 m y deja `vy = 0` mientras dura.
- [ ] Solo 1 dash en el aire; se recarga al tocar suelo y con salto de pared.
- [ ] Salto de pared: sube ≈ 2.2 m y se separa ≈ 4 m.
- [ ] Pozo de 3 de ancho y 10 de alto: con saltos de pared alternados se llega
      arriba en menos de 8 saltos (simula la entrada).
- [ ] Deslizar por pared no cae a más de 3.5 m/s.
- [ ] Sube solo un escalón de 1; no sube uno de 2.
- [ ] Golpe al suelo: queda quieto 0.12 s, cae a 30 m/s, rebota a 4 m/s.
- [ ] Nunca atraviesa una pared de 1 bloque yendo a 30 m/s (prueba en 6 direcciones).
- [ ] Mismo input y semilla dan exactamente la misma posición tras 600 pasos.

## Fuera de alcance

Cámara, controles reales, dibujo (T03). Planeador (T05). Daño (T04).
