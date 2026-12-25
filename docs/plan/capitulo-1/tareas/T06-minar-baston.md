# T06 — Romper terreno, bastón, rueda rápida y ruido

**Depende de:** T04. **Lee:** `02-valores.md` (BLOCKS, STAFF, NOISE, WHEEL, ATTACK).

## Objetivo

El mundo es una fuente de voxels. El golpe al suelo mina gratis pero hace ruido;
el bastón mina y pelea, pero se gasta.

## Pasos

1. Golpe al suelo (de T02) ahora daña la capa 3×3 bajo el punto de impacto con
   `block_damage.hit(..., "pound", ...)`. Bloques rotos → aire, sueltan su drop
   como pickups con `MINED_LIFETIME`, `EventBus.block_broken`. Irrompibles: solo
   chispa y sonido metálico.
2. `src/player/staff.gd` (pura) — bastón:
   - Armar: saca `ARM_COST` de la bolsa (si no alcanza, el HUD muestra "Faltan
     N" 1 s y no se arma).
   - Golpe: `attack_pressed` con `COOLDOWN`. Primero busca enemigos en el arco y
     el alcance (por ahora, el grupo `hittable` vacío; T07 lo llena). Si no
     hay, `voxel_raycast` a `BLOCK_RAY` y daña el primer bloque rompible.
   - Si el bastón no está armado, el primer golpe solo lo arma; el siguiente pega.
   - Desgaste según `HITS_PER_VOXEL`. Al llegar a 0: `EventBus.weapon_broken`, se
     deshace en 4 cubos que caen (decoración, no se recogen).
   - Desarmar devuelve los voxels que queden.
   - Solo si `flags.staff_unlocked`.
3. `src/player/forms.gd` y `src/ui/wheel.tscn` — rueda rápida:
   - Mantener Tab / FORMA / LB: rueda con 3 casillas: Esfera, Bastón, Planeador.
     El Planeador se ve pero no se elige: texto "doble salto". Las formas sin
     desbloquear no aparecen.
   - `Engine.time_scale = TIME_SCALE` mientras está abierta (la UI de la rueda usa
     tiempo real). Elegir con el ratón, el
     joystick o el stick (zona muerta `DEADZONE`). Soltar elige.
   - Si no alcanzan los voxels, la casilla se ve apagada con "faltan N".
   - Teclas 1 y 2 eligen sin abrir la rueda.
4. Vista del bastón: 4 cubos en línea (menos cuando se gasta) junto a la esfera;
   barrido de 0.12 s. Sacudida pequeña al pegar.
5. Grietas: bloques dañados muestran el tile de grieta según `golpes/total`.
6. `src/gameplay/noise.gd`: valor de ruido según NOISE. Guarda la posición del
   último ruido para T07. Ícono de oreja en el HUD (3 barras).

## Criterios de aceptación

- [ ] Unitaria: golpe al suelo sobre Grass 3×3 rompe 9 bloques y suelta 9 a 18
      genéricos con la semilla fija (comprueba el número exacto).
- [ ] Unitaria: Crystal necesita 4 golpes de bastón y 5 de golpe al suelo.
- [ ] Unitaria: bastón de 4 voxels da exactamente 16 impactos y se rompe; golpear
      el aire no gasta.
- [ ] Unitaria: desarmar con 3 voxels en el bastón devuelve 3 a la bolsa.
- [ ] Unitaria: el ruido sube con golpes y baja 1 por segundo.
- [ ] Integración: con la rueda abierta, `Engine.time_scale` es 0.25 y vuelve a 1
      al soltar.
- [ ] Integración: romper la tapa Fragile de `movement.tscn` con golpe al suelo
      deja caer a la esfera al cuarto de abajo.

## Fuera de alcance

Espada, taller, lanzar voxels.
