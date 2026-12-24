# T20 — Soldado destructible

**Depende de:** T07, T17. **Lee:** `02-valores.md` (ENEMIES).

## Objetivo

Cortar pedazos de un enemigo y que eso le cueste (pedido de Angel, 2026-12-24).
Primera versión, solo con el Soldado y su élite. Si gusta, se extiende a los demás.

## Reglas

1. Solo cortan las armas en mano (`staff` y `sword`). Dash, pisotón y golpe al
   suelo hacen daño, pero no cortan.
2. Cada punto de daño que no mata corta la extremidad más cercana al jugador: desde
   el suelo, una pierna; en el aire, un brazo.
3. Sin una pierna cojea. Sin las dos, se arrastra.
4. Sin el brazo libre pega 1 menos. Sin el brazo del arma pega 1.
5. La vida y el botín no cambian. Los pedazos son solo visuales.
6. Al reaparecer el jugador, el Soldado vuelve entero.

## Criterios de aceptación

- [x] Unitaria: qué se corta desde el suelo y desde el aire; velocidad y daño.
- [x] Integración: el bastón corta y el dash no; los pedazos se limpian solos.
- [x] Integración: un golpe de 2 de daño corta dos extremidades.
- [x] Integración: al reaparecer vuelve entero.

## Fuera de alcance

Los demás enemigos, la espada misma (T13) y sonidos (T11).
