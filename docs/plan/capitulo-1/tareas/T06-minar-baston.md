# T06 — Romper terreno, bastón, rueda rápida y ruido

**Depende de:** T04. **Lee:** `02-valores.md` (BLOCKS, STAFF, NOISE, WHEEL, ATTACK).

## Objetivo

El mundo es una fuente de voxels. El golpe al suelo mina gratis pero hace ruido;
el bastón mina y pelea, pero se gasta.

## Pasos

1. Golpe al suelo (de T02) ahora daña la capa 3×3 bajo el punto de impacto con
   `damage.hit(..., 'pound')`. Bloques rotos → aire, sueltan su `drop` como
   pickups con `MINED_LIFETIME`, evento `blockBreak`. Bloques irrompibles: solo
   chispa y sonido metálico.
2. `src/game/weapons.ts` — bastón:
   - Armar: saca `ARM_COST` de la bolsa (si no alcanza, el HUD muestra "Faltan
     N" 1 s y no se arma).
   - Golpe: `attackPressed` con `COOLDOWN`. Primero busca enemigos en el arco y el
     alcance (por ahora, una interfaz `Hittable[]` vacía; T07 la llena). Si no
     hay, raycast `BLOCK_RAY` y daña el primer bloque rompible.
   - Desgaste según `HITS_PER_VOXEL`. Al llegar a 0: evento `weaponBreak`, se
     deshace en 4 cubos que caen (decoración, no se recogen).
   - Desarmar devuelve los voxels que queden.
   - Solo si `flags.staffUnlocked`.
3. `src/game/forms.ts` y `src/ui/wheel.ts` — rueda rápida:
   - Mantener Tab / FORMA / LB: rueda con 3 casillas: Esfera, Bastón, Planeador.
     El Planeador se ve pero no se elige: texto "salto + dash". Las formas sin
     desbloquear no aparecen.
   - Tiempo a `TIME_SCALE` mientras está abierta. Elegir con el ratón, el
     joystick o el stick (zona muerta `DEADZONE`). Soltar elige.
   - Si no alcanzan los voxels, la casilla se ve apagada con "faltan N".
   - Teclas 1 y 2 eligen sin abrir la rueda.
4. Vista del bastón: 4 cubos en línea (menos cuando se gasta) junto a la esfera;
   barrido de 0.12 s. Sacudida pequeña al pegar.
5. Grietas: bloques dañados muestran el tile de grieta según `golpes/total`.
6. `src/game/noise.ts`: valor de ruido según NOISE. Evento para T07 con la
   posición del último ruido. Ícono de oreja en el HUD (3 barras).

## Criterios de aceptación

- [ ] Unitaria: golpe al suelo sobre Grass 3×3 rompe 9 bloques y suelta 9 a 18
      genéricos con la semilla fija (comprueba el número exacto).
- [ ] Unitaria: Crystal necesita 4 golpes de bastón y 5 de golpe al suelo.
- [ ] Unitaria: bastón de 4 voxels da exactamente 8 impactos y se rompe; golpear
      el aire no gasta.
- [ ] Unitaria: desarmar con 3 voxels en el bastón devuelve 3 a la bolsa.
- [ ] Unitaria: el ruido sube con golpes y baja 1 por segundo.
- [ ] e2e: con la rueda abierta, 60 pasos del juego avanzan como 15.
- [ ] e2e: romper la tapa Fragile de `?scene=movement` con golpe al suelo deja
      caer a la esfera al cuarto de abajo.

## Fuera de alcance

Espada, taller, lanzar voxels.
