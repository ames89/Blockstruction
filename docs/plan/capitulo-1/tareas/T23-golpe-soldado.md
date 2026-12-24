# T23 — Animar el golpe del Soldado

**Depende de:** T22. **Lee:** `02-valores.md` (ENEMIES).

## Objetivo

Que el ataque del Soldado se vea. Pedido de Angel (2026-12-24): solo se ponía blanco, y
el Soldado normal no caía hacia adelante como el élite.

## Reglas

1. En el aviso sube los brazos y el bastón; en el golpe los baja sobre el jugador; en
   el descanso vuelve a su lugar.
2. Sin piernas cae de cara aunque conserve el bastón, con los brazos estirados. Así el
   Soldado normal también lo hace: con 3 de vida moría antes de perder el brazo del arma.
3. Es solo visual: daño, alcance y tiempos no cambian.

## Criterios de aceptación

- [x] Unitaria: pose pedida en aviso, golpe y descanso.
- [x] Integración: el bastón llega adelante y abajo al golpear, sin hundirse en el suelo.
- [x] Integración: un Soldado normal sin piernas cae de cara.

## Fuera de alcance

Animar la caminata y los sonidos (T11).
