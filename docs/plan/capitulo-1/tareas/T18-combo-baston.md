# T18 — Combo de tres golpes

**Depende de:** T17. **Lee:** `02-valores.md` (STAFF).

## Objetivo

Que golpear seguido se vea como un combo (pedido de Angel, 2026-12-24).

## Pasos

1. Primer golpe horizontal. Segundo inclinado 45° a un lado al azar. Tercero
   inclinado al otro lado: cruza al segundo a 90°. Luego vuelve al primero.
2. Tras `COMBO_RESET` sin golpear, vuelve al primero.
3. El combo solo cambia lo que se ve: alcance, daño y espera siguen igual.
4. El bastón dura el doble: `HITS_PER_VOXEL` 2 → 4 (pedido de Angel).

## Criterios de aceptación

- [x] Unitaria: horizontal, inclinado y perpendicular, y vuelta a empezar.
- [x] Unitaria: tras una pausa vuelve al primero.
- [x] Unitaria: el lado del segundo golpe varía.
- [x] Integración: en cada golpe el bastón se congela sobre el enemigo.

## Fuera de alcance

Daño extra al tercer golpe y sonidos distintos por golpe (T11).
