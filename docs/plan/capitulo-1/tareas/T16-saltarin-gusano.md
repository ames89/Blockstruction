# T16 — Saltarín y gusano divisible

**Depende de:** T07, T09a. **Lee:** `02-valores.md` (ENEMIES), `03-mapa.md` (Z1, Z2).

## Objetivo

Dos enemigos que no se deslizan por el suelo (pedido de Angel, 2026-12-24).

## Reglas

1. **Saltarín:** se mueve solo a saltos, como un sapo. Avisa agachándose.
2. **Gusano:** hecho de voxels destructibles. Donde se rompe, se parte en gusanos
   más pequeños. El mínimo es 2 voxels: si a uno de 2 le rompen un voxel, muere.

## Criterios de aceptación

- [x] Unitaria: el Saltarín no se mueve en el suelo; el salto cae sobre el jugador o a 5 m.
- [x] Unitaria: un gusano de 8 cortado en el voxel 4 da gusanos de 3 y 4; un pedazo
      de 1 no vive; el de 2 muere con cualquier golpe.
- [x] Integración: el Saltarín y el Gusano suben un desnivel de 2 bloques y hacen daño.
- [x] Integración: el gusano entra en `Game.dead_enemies` solo al morir su último pedazo.
- [x] Integración: al reaparecer el jugador hay un solo gusano, entero.
- [x] Integración: se puede golpear la cola aunque la cabeza esté lejos.

## Fuera de alcance

Versiones élite, sonidos (T11).
