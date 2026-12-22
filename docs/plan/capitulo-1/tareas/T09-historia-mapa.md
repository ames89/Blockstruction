# T09 — Nivel jugable: Eco, Brisa, fragmentos, huella, mapa y baliza

**Depende de:** T05, T07, T08. **Lee:** `04-historia.md` completo; `03-mapa.md`
(entidades); `02-valores.md` (MAP).

## Objetivo

El capítulo 1 se juega de CP0 a CP5 con toda la historia. El jefe queda para T10
(la arena existe, vacía y abierta).

## Pasos

1. `levels/cap1/cap1.tscn` + `cap1.gd`: carga `cap1.voxels`, instancia todas las
   entidades de `entities.gd` con las escenas de T04 a T07, y aplica el guardado
   (pickups recogidos, enemigos muertos, bloques cambiados, banderas). Pasa a ser
   la escena que abre el juego (hasta que T11 ponga el título).
2. `src/gameplay/triggers.gd`: `Area3D` de una vez; emiten `hint`, `radio` o
   `story` según `event`. Los grupos `dormant` (la emboscada) despiertan con su
   trigger.
3. `levels/cap1/texts.gd`: todos los textos de `04-historia.md` con sus ids.
4. `levels/cap1/story_script.gd`: las reglas de la historia, escuchando
   `EventBus`. Ejemplo:

   ```gdscript
   func _on_story(flag: String) -> void:
       if flag == "terminal_closed":
           Game.state.flags.map_unlocked = true
           Game.state.flags.staff_unlocked = true
           EventBus.radio.emit("E05")
           _queue_hints(["H07", "H08", "H09"])
   ```

5. `src/ui/radio.tscn`: subtítulos de Eco con cola, letra por letra, según
   `04-historia.md`. Las líneas dichas se guardan en `flags.radio_played`.
6. `src/ui/hints.tscn`: pistas en versión PC o táctil según el dispositivo.
7. Terminal: `interact` a menos de 2 m, `src/ui/terminal.tscn` con el texto exacto.
8. Brisa: `src/story/brisa.tscn` con la secuencia de 9 pasos de
   `04-historia.md`. Burbujas con `Label3D` (billboard). `src/ui/choice.tscn`
   para Usar / Guardar. Vista: esfera azul claro con cubos morados que flotan.
9. Fragmentos y chapas: recoger, mostrar el nombre 2 s, guardar, EF1/EF2.
10. Pausa con pestaña Inventario (chapas, fragmentos, Relicario) y "Preguntar a
    Eco" (EF1 → EF2 → EF3 en ciclo). Si T11 aún no hizo la pausa, haz una mínima
    con esta pestaña; T11 la amplía.
11. `src/core/huella.gd`: reglas de `04-historia.md`.
12. `src/gameplay/map_fog.gd` + `src/ui/map_screen.tscn`: celdas de 4 m
    reveladas a 12 m. Pantalla con vista cenital (una `Image` con los colores de
    bloque, como `mapa-cap1.png`, tapada donde no se ha revelado), la esfera como
    flecha, checkpoints, Brisa (si ya la viste), vetas de cristal vistas, la
    baliza, y "?" en el puente roto. Baliza B1: cuesta 10, revela toda Z1. Sin
    mapa hasta usar la terminal.
13. Volúmenes de muerte y reaparición conectados.
14. `checkpoint.area` va a `CheckpointNode.area`, y cada `barrier` crea un
    `BarrierBody` (`src/gameplay/barrier.gd`).

## Criterios de aceptación

- [ ] Integración "recorrido": con `Debug.run_command("tp ...")` y
      `wait_physics_frames`, pasa por cada punto de control en orden y comprueba
      que cada trigger de lugar emitió su señal (`radio` E03, `hint` H05, etc.).
- [ ] Integración: usar la terminal desbloquea mapa y bastón y emite E05, H07,
      H08, H09.
- [ ] Integración: Brisa con "Usar" deja 12 `brisa` en la bolsa y huella +12;
      con "Guardar", capacidad 87.
- [ ] Integración: matar a SE1 suelta F1; recogerlo agrega `F1` a
      `flags.fragments` y emite EF1.
- [ ] Integración: la emboscada despierta al entrar a la caja; E08 al matar al
      último.
- [ ] Integración: activar la baliza con 10 voxels revela todas las celdas de Z1.
- [ ] Se puede llegar de CP0 a CP5 sin quedar atascado jugando con controles
      reales (con xvfb o en tu máquina). Documenta en el PR el recorrido probado.

## Fuera de alcance

El jefe y el final (T10). Título y ajustes (T11).
