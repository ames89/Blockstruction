# T04 — Bolsa de voxels, recoger, daño, puntos de control y guardado

**Depende de:** T03. **Lee:** `02-valores.md` (BAG, CHECKPOINT, PLAYER: daño,
ATTACK: invencible al atacar).

## Objetivo

Los voxels son la vida. Se recogen, se ven pegados a la esfera, se pierden con
golpes, se recuperan, y la partida se guarda en los puntos de control.

## Pasos

1. `src/core/bag.gd` (pura): `generic`, `crystal`, `brisa`, `relic`. `total()`,
   `capacity()` (99 − relic), `add(kind, n) -> int` (recorta a la capacidad,
   devuelve lo que entró), `remove(n) -> Dictionary` (orden de `LOSE_ORDER`,
   devuelve cuánto de cada tipo), `spend(n, kind)`.
2. `src/autoload/game.gd`: `GameState` con bolsa, banderas, huella, tiempo,
   punto de control actual, foto de la bolsa al guardar.
3. `src/pickups/pickup_system.gd`: pickups con `kind`, `pos`, `vel`,
   `lifetime` (`-1` = puesto en el mapa, permanente, con `id`). Física simple
   propia (gravedad, rebote contra la cuadrícula con `voxel_grid.is_solid`), sin
   cuerpos de Godot. Imán y recoger según BAG. Dibujo: un `MultiMeshInstance3D`
   por tipo, cubos de 0.3 m que giran, flotan y brillan; parpadean el último
   0.8 s.
4. Cubitos pegados: hasta 40 cubos de 0.18 m sobre la esfera (posiciones fijas
   con el RNG), tantos como voxels. Cristal se ve celeste.
5. Daño: `player.hurt(amount, from)` aplica la regla de BAG: invulnerabilidad,
   retroceso, parpadeo, `EventBus.hurt`. Con 0 voxels → `died("hit")`.
   `player_motor.gd` expone `is_attack_invulnerable() -> bool` (pura) con la
   regla "Invencible al atacar" de ATTACK; si es `true`, `hurt` no hace nada.
6. `src/gameplay/checkpoints.gd`: columna de luz; se activa a 2.5 m; guarda la
   foto. Reaparición según la regla de muerte de BAG. Caer: reaparece con
   `FALL_PENALTY` menos.
7. `src/core/save_data.gd` + `src/autoload/save_system.gd`: guarda en
   `user://save_v1.json`: versión, punto de control, foto de la bolsa,
   banderas, ids de pickups recogidos, ids de enemigos muertos, bloques
   cambiados (`[x, y, z, id]` contra el nivel horneado), celdas de mapa
   reveladas, huella, tiempo. Se guarda al activar un punto de control y al
   pausar. Con `--nosave` no lee ni escribe. Si la versión no coincide, se
   ignora.
8. `src/ui/hud.tscn`: arriba a la izquierda, ícono de cubo + `37 / 99` grande.
   Debajo, pequeño, cristal y Brisa si hay. Tiembla y se pone rojo 0.3 s al
   recibir daño. Con 0, parpadea en rojo.
9. En `movement.tscn`: un bloque de pinchos (GridCube) que hace 3 de daño, y 20
   voxels sueltos.

## Criterios de aceptación

- [ ] Unitarias de la bolsa: capacidad con Relicario, orden de pérdida, recorte.
- [ ] Unitaria: golpe de 3 con 2 voxels suelta 2 pickups que duran 3 s; golpe
      con 0 emite `died`.
- [ ] Unitaria: invencible durante el dash y 0.05 s después, y vulnerable antes
      de poder hacer otro dash.
- [ ] Unitaria: en el golpe al suelo, vulnerable en los 0.12 s quieto, e
      invencible al caer y 0.1 s después del impacto. Una caída normal a 30 m/s
      no da invencibilidad.
- [ ] Integración: `hurt` durante un dash no quita voxels ni emite `hurt`; caer
      al vacío en un dash sí mata.
- [ ] Unitaria: reaparecer da `max(foto, minVoxels)`.
- [ ] Unitaria: guardar y cargar `save_data` da el mismo estado.
- [ ] Integración: recoger 10 voxels sube la bolsa a 10; tocar los pinchos la
      baja a 7 y aparecen 3 pickups; 186 pasos después ya no están.
- [ ] Integración: activar un punto de control, recargar la escena sin
      `--nosave` y aparecer ahí con los mismos voxels.

## Fuera de alcance

Planeador, minar, enemigos.
