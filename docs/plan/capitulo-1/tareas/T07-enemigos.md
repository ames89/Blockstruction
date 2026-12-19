# T07 — Enemigos, combate y botín

**Depende de:** T06. **Lee:** `02-valores.md` (ENEMIES, ATTACK, BAG: botín, NOISE).

## Objetivo

Cuatro enemigos y dos élites que pelean con voxels. Pelear de cerca paga.

## Pasos

1. `src/game/enemies/base.ts`: `Enemy { id, type, elite, pos, vel, hp, state,
   spawn, alertTarget }`. Colisión con la cuadrícula como caja (o esfera para el
   Ave, que no choca con el mundo). Línea de vista con `raycast`. Implementa
   `Hittable` para el bastón. Estado `stagger` y destello blanco al recibir daño.
   Al morir: evento `enemyDie`, estalla en `loot` pickups con `LOOT_LIFETIME`
   (× `FINISHER_LOOT_MULT` si el último golpe fue del bastón).
2. Un archivo por tipo: `soldier.ts`, `thief.ts`, `turret.ts`, `bird.ts`, con las
   máquinas de estados descritas en ENEMIES. Los élites son el mismo archivo con
   `elite: true` (vida, daño, botín y avisos según la tabla).
3. Ataques del jugador contra enemigos: bastón (de T06), dash (1 daño, rebote,
   recarga el dash), pisotón, golpe al suelo (radio 2). `HITSTOP` en cada golpe.
4. El ruido de T06 alerta a los enemigos en reposo.
5. Balas de la Torreta: entidades simples; el bastón las destruye; las paredes
   también.
6. El Ave saca al jugador del planeo al pegarle.
7. Ladrón: lo robado se guarda en el ladrón; si muere, lo suelta además de su
   botín.
8. `src/render/enemies-view.ts`: modelos hechos de cubos (no archivos):
   - Soldado: torso 3×4×2 cubos de 0.25 m, cabeza 2×2×2, bastón de 4 cubos.
   - Ladrón: bola baja y ancha de cubos, con "manos" largas.
   - Torreta: base 3×1×3, cañón 1×1×3 que gira.
   - Ave: cuerpo 2×1×3 y alas de 4 cubos que aletean.
   - Élite: gris oscuro, escala 1.25, el símbolo del Consejo en una cara.
   - Aviso de ataque: brillan en blanco.
9. Pickups de fragmento (sin tiempo de vida) que suelta cada élite. El evento
   `story` con `flag: 'fragment:F1'` lo maneja T09.
10. Escena `?scene=arena`: un enemigo de cada tipo, con `?enemy=soldier` etc.
    para uno solo.

## Criterios de aceptación

- [ ] Unitarias por tipo: detecta al jugador dentro del rango y no fuera; no ve a
      través de una pared; ataca a la distancia indicada; muere con la vida dada.
- [ ] Unitaria: matar con el bastón suelta ceil(5 × 1.5) = 8 del Soldado; con dash,
      5.
- [ ] Unitaria: el botín desaparece a los 3 s.
- [ ] Unitaria: el Ladrón roba 5, huye, y a los 6 s se entierra con lo robado.
- [ ] Unitaria: un golpe al suelo cerca de un Soldado en reposo lo alerta.
- [ ] e2e: en `?scene=arena&enemy=soldier`, 3 golpes de bastón lo matan y aparecen
      8 pickups.
- [ ] 20 enemigos a la vez se mantienen a 60 FPS en escritorio (mide con `fps()`).

## Fuera de alcance

El jefe (T10). Colocar enemigos en el nivel (T08 pone las posiciones, T09 los carga).
