# T09c — Fragmentos, chapas, inventario, huella, mapa y baliza

**Depende de:** T09b. **Lee:** `04-historia.md` (Eco cambia de tema, Fragmentos,
Chapas, Huella); `03-mapa.md` (coleccionables); `02-valores.md` (MAP).

## Objetivo

Explorar deja algo: coleccionables que se guardan, un inventario y un mapa que se
llena.

## Pasos

1. **Nombre en pantalla.** `src/ui/toast.tscn`: texto al centro 2 s, con cola.
2. **Fragmentos.** Escucha `story("fragment:F1")`: agrega `F1` a
   `flags.fragments`, muestra **Fragmento marcado** y emite EF1 (EF2 con F2).
   - Al `FragmentPickup` actual, un cubo liso, le falta el símbolo del Consejo:
     círculo con un arco horizontal dentro, dibujado por código.
   - **R3:** al cargar el nivel, si el élite está en `Game.dead_enemies` y su
     fragmento no está en `flags.fragments`, crea el fragmento donde nace el élite.
3. **Chapas.** `src/story/chapas.gd`: al recoger emite `story("chapa:C1")`, la
   agrega a `flags.chapas` y muestra su nombre. Una chapa recogida no se instancia.
4. **Pausa con Inventario.** Chapas, fragmentos, Relicario y **Preguntar a Eco**
   (EF1 → EF2 → EF3 en ciclo; estas sí se repiten, no pasan por `radio_played`).
   Usa `modal_screen.gd`. Si T11 aún no hizo la pausa, haz una mínima con esta
   pestaña; T11 la amplía. Al abrirla se sigue guardando la partida
   (`SaveSystem.save_on_pause`).
5. **Huella (R10).** `src/core/huella.gd` (pura) con las reglas de
   `04-historia.md`. `Game.huella` (entero) guarda `taken`; `returned` llega en el
   capítulo 2.
   - `block_broken` pasa a `block_broken(at, block, drops: int)`, con los voxels que
     salieron. Cambia `event_bus.gd`, `player.gd` y las pruebas que lo usen.
   - Suma +12 cuando la decisión de Brisa es `"use"`, antes del guardado de T09b.
6. **Niebla del mapa.** `src/gameplay/map_fog.gd` (pura): celdas de `Cfg.Map.CELL`
   reveladas a `REVEAL_RADIUS`. Busca en un `Dictionary` y escribe filas `[x, z]` en
   `Game.revealed_cells`, que ya se guarda. Se revela desde el inicio, aunque la
   pantalla no se pueda abrir hasta usar la terminal.
7. **Pantalla del mapa.** `src/ui/map_screen.tscn` (acción `map`):
   - Vista cenital como `mapa-cap1.png`. Mueve los colores y el sombreado de
     `tools/map_png.gd` a `src/world/map_image.gd` (pura) y úsalo en los dos.
     Crea la imagen base una sola vez: en web todo corre en un hilo.
   - Marcas: la esfera como flecha, puntos de control, baliza, Brisa si
     `brisa_met` y aún no hay decisión, vetas en celdas reveladas
     (`BuildCap1.FOREST_VEINS` y `RUIN_VEINS`) y "?" en el puente roto
     (`BuildCap1.BRIDGE_X`), también solo si está revelado.
8. **Baliza B1.** Usa `usable.gd`. Cuesta `Cfg.Map.BEACON_COST`; el bastón armado
   se desarma antes de contar. Si no alcanza, muestra «Faltan N» y no cobra. Revela
   las celdas de Z1 (x 66..139), marca `beacon_b1` y no se puede pagar dos veces.
   Funciona aunque la terminal no se haya usado; el mapa se ve después.

## Criterios de aceptación

- [ ] Integración: matar a SE1 suelta F1; recogerlo agrega `F1` a
      `flags.fragments` y emite EF1.
- [ ] Integración: matar a SE1, guardar sin recoger F1 y cargar: F1 está en el
      nivel. Recogido, no vuelve a salir.
- [ ] Integración: recoger C1 a C4 las guarda y las muestra en el inventario.
- [ ] Unitaria: la huella suma los voxels que suelta el terreno y no cuenta los de
      enemigos ni los sueltos. Integración: "Usar" suma +12; "Guardar", 0.
- [ ] Integración: activar la baliza con 10 voxels revela todas las celdas de Z1 y
      deja 0; con 9 no cambia nada.
- [ ] Integración: sin la terminal, `map` no abre nada. Las celdas reveladas
      siguen ahí tras guardar y cargar.
- [ ] `tools/map_png.gd` sigue generando el mismo `mapa-cap1.png`.
- [ ] Se llega de CP0 a CP5 **sin consola**, con toda la historia y controles
      reales. Documenta el recorrido en el PR.

## Fuera de alcance

El jefe y el final (T10). Título y ajustes (T11).
