# T04 — Bolsa de voxels, recoger, daño, puntos de control y guardado

**Depende de:** T03. **Lee:** `02-valores.md` (BAG, CHECKPOINT, PLAYER: daño).

## Objetivo

Los voxels son la vida. Se recogen, se ven pegados a la esfera, se pierden con
golpes, se recuperan, y la partida se guarda en los puntos de control.

## Pasos

1. `src/core/bag.ts`: `{ generic, crystal, brisa, relic }`. `total()`,
   `capacity()` (99 − relic), `add(kind, n)` (recorta a la capacidad, devuelve lo
   que entró), `remove(n)` (en el orden de `LOSE_ORDER`, devuelve por tipo),
   `spend(n, kind?)`.
2. `src/game/pickups.ts`: pickups con `kind`, `pos`, `vel`, `lifetime | null`
   (null = puesto en el mapa, permanente, con `id` para el guardado). Física
   simple con gravedad y rebote en la cuadrícula. Imán y recoger según BAG.
3. `src/render/pickups-view.ts`: un `InstancedMesh` por tipo, cubos de 0.3 m que
   giran y flotan. Brillan (emisivo). Parpadean el último 0.8 s.
4. Cubitos pegados: hasta 40 cubos de 0.18 m sobre la superficie de la esfera
   (posiciones fijas con el RNG), tantos como voxels (cristal se ve celeste).
5. Daño: `hurt(amount, from)` aplica la regla de BAG, invulnerabilidad,
   retroceso, parpadeo y evento `hurt`. Si tenía 0 → `death`.
6. `src/game/checkpoints.ts`: columna de luz (ver), se activa al entrar a 2.5 m.
   Guarda una foto de la bolsa. Reaparición según la regla de muerte de BAG.
   Caer al vacío: reaparece con `FALL_PENALTY` menos.
7. `src/core/save.ts`: clave `blockstruction.save.v1`. Guarda: punto de control,
   bolsa al guardar, banderas, pickups recogidos (ids), enemigos muertos (ids),
   bloques cambiados (lista de `[x,y,z,id]` contra el nivel original), mapa
   revelado, huella, tiempo jugado. Se guarda al activar un punto de control y al
   salir a pausa. Con `?nosave=1` no lee ni escribe. Versión en el JSON; si no
   coincide, se ignora.
8. HUD (`src/ui/hud.ts`): arriba a la izquierda, ícono de cubo + `37 / 99`
   (número grande). Debajo, en pequeño, cristal y Brisa si hay. Se agita y se
   pone rojo 0.3 s al recibir daño. Con 0 voxels, el número parpadea en rojo.
9. Obstáculo de prueba para el daño en `?scene=movement`: un bloque de pinchos
   (GridCube) que hace 3 de daño al tocarlo.

## Criterios de aceptación

- [ ] Unitarias de la bolsa: capacidad con Relicario, orden de pérdida, recorte.
- [ ] Unitaria: golpe de 3 con 2 voxels suelta 2 pickups que duran 3 s; golpe con
      0 voxels emite `death`.
- [ ] Unitaria: reaparecer da `max(foto, minVoxels)`.
- [ ] e2e: recoger 10 voxels sube el HUD a 10; tocar los pinchos lo baja a 7 y
      aparecen 3 pickups; esperar 3.1 s (con `step`) y desaparecen.
- [ ] e2e: activar un punto de control, recargar la página sin `nosave` y aparecer
      ahí con los mismos voxels.

## Fuera de alcance

Planeador, minar, enemigos.
