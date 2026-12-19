# T07 — Enemigos, combate y botín

**Depende de:** T06. **Lee:** `02-valores.md` (ENEMIES, ATTACK, BAG: botín, NOISE).

## Objetivo

Cuatro enemigos y dos élites que pelean con voxels. Pelear de cerca paga.

## Pasos

1. `src/enemies/enemy_base.gd`: `CharacterBody3D` (el Ave es `Node3D` sin
   colisión con el mundo). Campos: `id`, `type`, `elite`, `hp`, `state`,
   `spawn_pos`, `alert_target`. Está en el grupo `hittable` con
   `take_hit(damage: int, source: String)`. Línea de vista con `voxel_raycast`.
   Aturdido y destello blanco al recibir daño. Al morir:
   `EventBus.enemy_died`, estalla en botín con `LOOT_LIFETIME`
   (× `FINISHER_LOOT_MULT` si el último golpe fue `"staff"`).
2. La máquina de estados de cada tipo en un script puro
   (`soldier_brain.gd`, `thief_brain.gd`, `turret_brain.gd`, `bird_brain.gd`) con
   las reglas de ENEMIES. El nodo solo aplica movimiento y animación. Los élites
   usan el mismo script con `elite = true`.
3. Ataques del jugador: bastón (T06), dash (1, rebote, recarga el dash aéreo),
   pisotón, golpe al suelo (radio 2). Dash y golpe al suelo se detectan por el
   estado del jugador, no por la velocidad, y no necesitan arma. Todo daño y robo
   al jugador respeta la invencibilidad de T04. Cada dash golpea una sola vez a
   cada enemigo. `HITSTOP`: `Engine.time_scale = 0` durante 0.05 s
   reales.
4. El ruido de T06 alerta a los enemigos en reposo.
5. Balas de Torreta: `Area3D` pequeñas. El bastón y las paredes las destruyen.
6. El Ave saca al jugador del planeo al pegarle.
7. Ladrón: guarda lo robado; si muere, lo suelta además de su botín.
8. Modelos hechos de cubos en escenas (`MeshInstance3D` con `BoxMesh` o un
   `MultiMesh`), sin archivos externos:
   - Soldado: torso 3×4×2 cubos de 0.25 m, cabeza 2×2×2, bastón de 4 cubos.
   - Ladrón: bola baja y ancha de cubos, con "manos" largas.
   - Torreta: base 3×1×3, cañón 1×1×3 que gira.
   - Ave: cuerpo 2×1×3 y alas de 4 cubos que aletean.
   - Élite: gris oscuro, escala 1.25, el símbolo del Consejo (círculo con un
     arco horizontal dentro) en una cara (`Decal` o textura).
   - Aviso de ataque: brillan en blanco.
9. Los élites también sueltan un **fragmento** (pickup sin tiempo de vida). Al
   recogerlo: `EventBus.story.emit("fragment:F1")`. T09 hace el resto.
10. Escena `tests/scenes/arena.tscn` con un enemigo de cada tipo;
    `-- --scene=arena --enemy=soldier` para uno solo.

## Criterios de aceptación

- [ ] Unitarias por cerebro: detecta dentro del rango y no fuera; ataca a la
      distancia indicada; tiempos de aviso y espera.
- [ ] Integración: no ve a través de una pared.
- [ ] Unitaria: matar con bastón suelta ceil(5 × 1.5) = 8 del Soldado; con dash, 5.
- [ ] Unitaria: el botín desaparece a los 3 s.
- [ ] Unitaria: el Ladrón roba 5, huye y a los 6 s se entierra con lo robado.
- [ ] Integración: sin arma, un dash contra un Soldado le quita 1 y un golpe al
      suelo a menos de 2 m le quita 2, sin que el jugador reciba daño.
- [ ] Integración: una bala de Torreta no daña al jugador durante el dash; el
      Ladrón tampoco le roba.
- [ ] Integración: un golpe al suelo cerca de un Soldado en reposo lo alerta.
- [ ] Integración: en `arena.tscn` con solo el Soldado, 3 golpes de bastón lo
      matan y aparecen 8 pickups.
- [ ] 20 enemigos a la vez a 60 FPS en PC (mídelo en macOS y anótalo; en la nube
      sin GPU puede dar menos, dilo en el PR).

## Fuera de alcance

El jefe (T10). Colocar enemigos en el nivel (T08 pone las posiciones, T09 los
carga).
