# T15 — Una bolsa por material (genéricos y cristal)

**Depende de:** T09a. **Va antes de:** T09b. **Lee:** `02-valores.md` (BAG, HUD).

## Objetivo

Con 99 genéricos ya no se puede recoger cristal, porque todo comparte un límite.
Cada material pasa a tener el suyo. Se empieza con genéricos y cristal; metal,
madera y goma llegan con los vehículos, en capítulos siguientes.

## Reglas (decisión de Angel, 2026-12-23)

- **Genéricos:** límite de 99. Las partes de Brisa y el Relicario siguen ocupando
  lugar aquí, así que guardar a Brisa todavía baja el límite a 87.
- **Cristal:** límite propio de 100, lo que pide el avión en el diseño. El
  Relicario no lo reduce.
- **El cristal es valioso: es la última protección.** Sigue contando como vida y
  munición, pero solo se gasta cuando ya no quedan genéricos. `LOSE_ORDER` no
  cambia: genérico, cristal, Brisa. Vale igual para golpes, robos, caídas y para
  armar el bastón.
- Se muere al recibir un golpe con 0 voxels en total, como ahora.

## Pasos

1. **Valores.** En `Cfg.Bag`, `CAPACITY` (99) pasa a ser el límite de genéricos,
   Brisa y Relicario, y se agrega `CRYSTAL_CAPACITY` = 100. Actualiza la sección BAG
   de `02-valores.md`, también la regla del Relicario, y la fila Voxels de
   `00-resumen.md`.
2. **`src/core/bag.gd`** (pura):
   - `capacity(kind)` y `room(kind)` reemplazan a `capacity()`. Agregar un material
     se hace en un solo lugar.
   - `add` recorta según el espacio de ese material.
   - `total()` sigue sumando genéricos, cristal y Brisa: es la vida.
   - **Ojo:** al entrar al Relicario, lo que sobra sale de los genéricos y luego de
     Brisa, **nunca del cristal**: quitar cristal ya no hace lugar. Hoy `add` usa
     `remove()`, que sí lo quitaría.
3. **`src/pickups/pickup_system.gd`:** el imán y la recogida preguntan por
   `room(kind)`. Con los genéricos llenos, el cristal se atrae y los genéricos no.
4. **HUD:** `N / 99` cuenta genéricos y Brisa, sin cristal, y el límite baja con el
   Relicario. El cristal se muestra aparte como `Cristal: N / 100`, solo si hay. El
   parpadeo de 0 voxels sigue usando `total()`.
5. **Consola:** `voxels N [cristal]` muestra las dos cuentas.
6. **Revisa sin cambiar la regla:** `Game.carried_snapshot()`, desarmar el bastón,
   `min_voxels` y el planeador. El guardado no cambia de formato: una partida
   anterior debe cargar igual.

## Criterios de aceptación

- [ ] Unitaria: con 99 genéricos entran 100 cristales; el 101 no.
- [ ] Unitaria: con 100 cristales y 0 genéricos entran 99 genéricos.
- [ ] Unitaria: con 5 genéricos y 10 cristales, perder 3 quita 3 genéricos; perder
      otros 4 quita 2 genéricos y 2 cristales.
- [ ] Unitaria: con 99 genéricos y 50 cristales, guardar 12 en el Relicario deja 87
      genéricos y 50 cristales.
- [ ] Integración: con 99 genéricos, un cristal del mapa se recoge y un genérico se
      queda en su lugar.
- [ ] Integración: con 0 genéricos y cristal, un golpe quita cristal y no mata; con
      0 de todo, mata.
- [ ] Integración: armar el bastón gasta primero los genéricos, y desarmarlo
      devuelve cada material a su bolsa.
- [ ] Integración: guardar y cargar con 99 genéricos y 100 cristales conserva ambos.
- [ ] Captura del HUD con los dos materiales en el PR.

## Para probar en T12

La vida máxima pasa de 99 a 199 voxels. En la práctica depende de cuánto cristal hay
en el nivel: si el capítulo queda muy fácil, baja `CRYSTAL_CAPACITY` o el cristal del
mapa.

## Fuera de alcance

Metal, madera, goma, vehículos y taller. Que el jugador elija qué material gastar.
