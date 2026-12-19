# T05 — Planeador y corrientes de aire

**Depende de:** T04. **Lee:** `02-valores.md` (GLIDER, UPDRAFT).

## Objetivo

El planeador del prototipo 1, con tamaños según los voxels, peso del cristal y
de Brisa, y corrientes de aire.

## Pasos

1. `src/game/glider.ts`: estado `glide` del jugador con las reglas de GLIDER.
   Solo funciona si `flags.gliderUnlocked` (en `?scene=` de prueba, desbloqueado).
2. Duración, tamaño, giro y efecto de corrientes según las fórmulas y la tabla.
   El tamaño se calcula al abrir las alas y no cambia durante el planeo.
3. Salidas del planeo: salto, suelo, pared de frente, pared de lado (pasa a
   `wallSlide`), daño, fin del tiempo, golpe al suelo. Evento `glideEnd` con la
   razón.
4. `src/game/updrafts.ts`: cilindros. Dentro, planeando: sube según UPDRAFT y el
   tiempo se pausa. Dentro, sin planear: gravedad × 0.3.
5. `src/render/player-view.ts`: al planear, la esfera se aplana (escala y 0.35)
   y los cubitos forman una lámina con alas (hasta 40 cubos, escala según el
   tamaño). Celestes si hay cristal; azul claro con borde dorado si hay Brisa.
   Animación de 0.15 s al abrir y cerrar.
6. HUD: barra horizontal bajo el contador con los segundos de vuelo; se vacía al
   planear y se pone ámbar dentro de una corriente.
7. Partículas de las corrientes (puntos blancos que suben, 30 por corriente en
   calidad alta, 10 en baja).
8. Escena `?scene=glide`: torre de 6, huecos de 14, 20 y 31 m, una corriente.

## Criterios de aceptación

- [ ] Unitarias: distancia de planeo desde 6 m de alto con 8, 20 y 40 genéricos ≈
      19, 31 y 52 m (prototipo 1, ±8 %).
- [ ] Unitaria: 10 genéricos + 5 cristal duran 3 s (efectivos 20).
- [ ] Unitaria: chocar de frente con una pared termina el planeo; de lado pasa a
      `wallSlide` y permite salto de pared.
- [ ] Unitaria: con 25 voxels una corriente sube más que con 10.
- [ ] e2e: en `?scene=glide`, salto + dash con 20 voxels abre las alas (evento
      `glideStart`) y cruza el hueco de 14 m.
- [ ] Captura con las alas abiertas.

## Fuera de alcance

Aves (T07), Brisa (T09).
