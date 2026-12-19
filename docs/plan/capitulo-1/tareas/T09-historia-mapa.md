# T09 — Nivel jugable: Eco, Brisa, fragmentos, huella, mapa y baliza

**Depende de:** T05, T07, T08. **Lee:** `04-historia.md` completo; `03-mapa.md`
(entidades); `02-valores.md` (MAP).

## Objetivo

El capítulo 1 se juega de CP0 a CP5 con toda la historia. El jefe queda para T10
(su arena existe pero está vacía y abierta).

## Pasos

1. `src/levels/cap1/index.ts`: `loadCap1(state)` construye el nivel, crea todas
   las entidades de `entities.ts` con los sistemas de T04 a T07, y aplica el
   guardado (pickups recogidos, enemigos muertos, bloques cambiados, banderas).
   Esta pasa a ser la escena por defecto (`/` sin `?scene`).
2. `src/game/triggers.ts`: cajas y esferas `once`; disparan `hint:*`, `radio:*`
   y `story:*`. Los grupos `dormant` (la emboscada) despiertan con su trigger.
3. `src/levels/cap1/texts.ts`: todos los textos de `04-historia.md` con sus ids.
4. `src/levels/cap1/script.ts`: las reglas de la historia como funciones que
   escuchan eventos. Ejemplo: `on('story', f => f === 'terminalClosed')` →
   `flags.mapUnlocked = flags.staffUnlocked = true; radio('E05');
   hints(['H07','H08','H09'])`.
5. `src/ui/radio.ts`: subtítulos de Eco con cola, letra por letra, según
   `04-historia.md`. Las líneas tocadas se guardan en `flags.radioPlayed`.
6. `src/ui/hints.ts`: pistas, versión PC o táctil según el dispositivo.
7. Terminal: interacción con F/USAR a menos de 2 m, pantalla de terminal
   (`src/ui/terminal.ts`) con el texto exacto.
8. Brisa: `src/game/story/brisa.ts` con la secuencia de 9 pasos de
   `04-historia.md`. Burbujas de texto en 3D (DOM proyectado). `src/ui/choice.ts`
   para Usar / Guardar. Vista: esfera azul claro con cubos morados que flotan.
9. Fragmentos y chapas: recoger, mostrar el nombre 2 s, guardar, EF1/EF2.
10. Pausa con pestaña Inventario (chapas, fragmentos, Relicario) y "Preguntar a
    Eco" (EF1 → EF2 → EF3 en ciclo). Si T11 aún no hizo el menú de pausa, haz uno
    mínimo con esta pestaña; T11 lo amplía.
11. `src/core/huella.ts`: reglas de `04-historia.md`.
12. `src/game/map.ts` y `src/ui/map-screen.ts`: celdas de 4 m reveladas a 12 m;
    pantalla con vista cenital (colores de bloque como en `mapa-cap1.png`), la
    esfera como flecha, checkpoints, Brisa (si ya la viste), vetas de cristal
    vistas, la baliza, y "?" en el puente roto. Baliza B1: cuesta 10, revela toda
    Z1. Sin mapa hasta usar la terminal.
13. Volúmenes de muerte y reaparición conectados.

## Criterios de aceptación

- [ ] e2e "recorrido": una prueba que, con `teleport` y `step`, pasa por cada
      punto de control en orden y comprueba que cada trigger de lugar disparó su
      evento (`radio:E03`, `hint:H05`, etc.).
- [ ] e2e: usar la terminal desbloquea mapa y bastón y suenan E05, H07, H08, H09.
- [ ] e2e: la secuencia de Brisa completa con "Usar" deja 12 `brisa` en la bolsa y
      huella +12; con "Guardar", capacidad 87.
- [ ] e2e: matar a SE1 suelta F1; recogerlo agrega `F1` a `flags.fragments` y
      suena EF1.
- [ ] e2e: la emboscada despierta al entrar a la caja; E08 suena al matar al último.
- [ ] e2e: activar la baliza con 10 voxels revela todas las celdas de Z1.
- [ ] Un humano (o la prueba) puede llegar de CP0 a CP5 sin quedar atascado:
      documenta en el PR el recorrido probado.

## Fuera de alcance

El jefe y el final (T10). Menú de título y ajustes (T11).
