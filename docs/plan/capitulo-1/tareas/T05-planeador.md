# T05 — Planeador y corrientes de aire

**Depende de:** T04. **Lee:** `02-valores.md` (GLIDER, UPDRAFT).

## Objetivo

El planeador del prototipo 1, con tamaños según los voxels, peso del cristal y
de Brisa, y corrientes de aire.

## Pasos

1. `src/player/glider.gd` (pura): estado `GLIDE` del motor con las reglas de
   GLIDER. Solo si `flags.glider_unlocked` (en escenas de prueba, desbloqueado).
2. Duración, tamaño, giro y efecto de corrientes según las fórmulas y la tabla.
   El tamaño se fija al abrir las alas.
3. Salidas: salto, dash, suelo, pared de frente, pared de lado (pasa a `WALL_SLIDE`),
   daño, fin del tiempo, golpe al suelo. `EventBus.glide_ended(razón)`.
4. `src/gameplay/updrafts.gd`: `Area3D` con `CylinderShape3D`. Dentro y
   planeando: sube según UPDRAFT y el tiempo se pausa. Dentro sin planear:
   gravedad × 0.3. Partículas `GPUParticles3D` que suben (30 en alta, 10 en
   baja).
5. `player_view.gd`: al planear, la esfera se aplana (escala y 0.35) y los
   cubitos forman una lámina con alas (hasta 40 cubos, escala según tamaño).
   Celestes con cristal; azul claro con borde dorado con Brisa. Transición de
   0.15 s.
6. HUD: un círculo pequeño junto a la esfera, solo al planear, que se llena al
   gastarse el tiempo (lleno = se cierran las alas) y se pone ámbar dentro de una
   corriente. Aparece tras `PIE_DELAY`. Sin barra fija.
7. Escena `tests/scenes/glide.tscn`: torre de 6, huecos de 14, 20 y 31 m, una
   corriente.

## Criterios de aceptación

- [ ] Unitarias: desde 6 m de alto, con 8, 20 y 40 genéricos, distancia ≈ 19, 31
      y 52 m (prototipo 1, ±8 %).
- [ ] Unitaria: 10 genéricos + 5 cristal duran 3 s (efectivos 20).
- [ ] Unitaria: pared de frente termina el planeo; de lado pasa a `WALL_SLIDE` y
      permite salto de pared.
- [ ] Unitaria: con 25 voxels la corriente sube más que con 10.
- [ ] Integración: en `glide.tscn`, doble salto con 20 voxels emite
      `glide_started` y cruza el hueco de 14 m.
- [ ] Captura con las alas abiertas.

## Fuera de alcance

Aves (T07), Brisa (T09).
