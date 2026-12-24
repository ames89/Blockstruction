# T17 — Pausa y chispas al golpear

**Depende de:** T07. **Lee:** `02-valores.md` (ATTACK).

## Objetivo

Que pegar con un arma en mano se sienta fuerte (pedido de Angel, 2026-12-24).

## Pasos

1. Al pegar a un enemigo o una bala con el bastón, el juego se congela
   `WEAPON_HITSTOP`; si el golpe mata, `FINISHER_HITSTOP`.
2. El bastón se congela tocando al enemigo, no al inicio del barrido.
3. En el punto del golpe salen un destello y chispas de voxel (`WeaponBurst`), en
   tiempo real para que se muevan durante la pausa.
4. La espada (T13) usa lo mismo con `_weapon_impact()`.

## Criterios de aceptación

- [x] Unitaria: la pausa es más larga si el golpe mata.
- [x] Integración: pegar con el bastón congela el juego y crea chispas; el tiempo
      vuelve solo.
- [x] Integración: golpear el aire no congela ni crea chispas.
- [x] Integración: una pausa más larga reemplaza a la corta, y no al revés.

## Fuera de alcance

Sonido (T11) y la espada misma (T13). Minar bloques no pausa.
