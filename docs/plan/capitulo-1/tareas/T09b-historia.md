# T09b — Historia: Eco, pistas, terminal y Brisa

**Depende de:** T09a, T15. **Lee:** `04-historia.md` completo; `02-valores.md` (BAG,
GLIDER); la sección web de `01-arquitectura.md` (fuentes).

## Objetivo

La historia del capítulo se cuenta sola de CP0 a CP5: radio, pistas, terminal y
la decisión de Brisa.

## Pasos

1. `levels/cap1/texts.gd`: los textos de `04-historia.md`, con sus ids y tal cual.
2. **Reglas** en `levels/cap1/story_script.gd`, escuchando `EventBus`. Las banderas
   se leen y escriben así (no existe `Game.state`):

   ```gdscript
   func _on_story(flag: String) -> void:
       if flag == "terminal_closed":
           Game.set_flag("map_unlocked")
           Game.set_flag("staff_unlocked")
           EventBus.radio.emit("E05")
           _queue_hints(["H08", "H07", "H09"])
   ```

   `Game.has_flag` solo sirve para booleanos. Lee `brisa_choice` y las listas con
   `Game.flags.get(...)`; al cargar de JSON las listas llegan como `Array` sin tipo.
3. **Lo que no tiene trigger de lugar:**

   | Id | Cómo se detecta |
   |---|---|
   | E01, H01 | 2 s después de empezar / al empezar una partida nueva |
   | E05, H08, H07, H09 | `story("terminal_closed")` |
   | E06 | `Game.noise.value > Cfg.NoiseLevel.BAR_3` (7), revisado cada paso |
   | E08 | `story("ambush_done")` |
   | H10 | `story("glider_unlocked")` |
   | H11 | estado `GLIDE` y `player.motor.is_in_updraft()` |
   | H12 | `checkpoint_reached("CP4")` con menos de 25 voxels (`Game.carried_snapshot()`) |

   E16 y E17 son de T10.
4. `src/ui/radio.tscn`: subtítulos con cola, letra por letra. Las líneas dichas se
   guardan en `flags.radio_played` y no se repiten. El ícono de onda se dibuja por
   código: en web no hay fuentes del sistema.
5. `src/ui/hints.tscn`: versión táctil si `InputRouter.touch_active`, si no la de
   PC. Las mostradas se guardan en `flags.hints_shown`. H08 va antes que H07 (R14):
   sin armar el bastón, el clic no hace nada.
6. **Pantallas (R11).** `src/ui/modal_screen.gd` (ya existe, T24), base de terminal, elección, mapa
   y pausa. Al abrir: pausa el árbol, muestra el ratón, bloquea los clics hacia el
   juego y pone el foco en el primer botón. Al cerrar: quita la pausa, vuelve a
   capturar el ratón (si no es táctil) y descarta la entrada acumulada con un
   `InputRouter.read()`.
7. **Usar.** `src/gameplay/usable.gd`: punto con radio y señal `used`. El más
   cercano al jugador activa `TouchControls.set_usable(true)` y responde a
   `interact`. Lo usan la terminal (2 m) y, en T09c, la baliza.
8. **Terminal.** `src/ui/terminal.tscn` con el texto exacto. Al cerrarla la primera
   vez emite `story("terminal_closed")`. Si se usa otra vez, solo muestra el texto.
9. **Escenas con cámara (R11).** `PlayerBody.control_locked`: mientras es `true`
   usa un `InputState` vacío (sigue llamando a `InputRouter.read()` para vaciarlo) y
   no recibe daño ni robos. `OrbitCamera.focus_on(punto, segundos)` y `release()`.
   T10 los reutiliza en el mirador.
10. **Brisa.** `src/story/brisa.tscn` con los 9 pasos de `04-historia.md`. Burbujas
    con `Label3D` (billboard). Esfera azul claro con cubos morados que flotan. El
    paso en que va se deduce de las banderas (`brisa_met`, `brisa_glide_seen`,
    `brisa_choice`), así se retoma al cargar. Con la decisión tomada, Brisa ya no
    aparece. Al desbloquear el planeador emite `story("glider_unlocked")`, que
    despierta a A1.
11. **La decisión** (`src/ui/choice.tscn`), en este orden:
    1. Desarma el bastón, para que sus voxels cuenten.
    2. Hace lugar (R2): quita los genéricos que sobren para que entren los 12 (el
       cristal tiene su propio límite desde T15 y no se toca), y los suelta alrededor con `PickupSystem.scatter`.
       Aplica igual para Usar y Guardar.
    3. Agrega 12 `BRISA` o 12 `RELIC` y guarda `brisa_choice` (`"use"` o `"keep"`).
    4. Llama a `Game.take_bag_snapshot()` y `SaveSystem.save_game()` (R1), para que
       morir no borre las partes.

## Criterios de aceptación

- [ ] Integración: cerrar la terminal desbloquea mapa y bastón y emite E05, H08,
      H07 y H09, en ese orden.
- [ ] Integración: "Usar" deja 12 `brisa` en la bolsa; "Guardar", 12 en el
      Relicario y capacidad 87.
- [ ] Integración: lo mismo empezando con 99 genéricos, y con el bastón armado. Lo
      desplazado aparece como pickups.
- [ ] Integración: decidir y morir por un golpe antes de otro punto de control
      conserva las 12 partes, con cada opción. También al guardar y cargar.
- [ ] Integración: guardar y cargar entre los pasos 3 y 4 de Brisa retoma ahí.
- [ ] Integración: al desbloquear el planeador despierta A1.
- [ ] Integración: E08 suena al vencer la emboscada. Ninguna línea ni pista se
      repite después de guardar y cargar.
- [ ] Integración: en cada pantalla el ratón queda visible y al cerrar vuelve a
      como estaba; cerrar con clic no golpea.
- [ ] Unitaria: cada id que emiten los triggers y `story_script.gd` existe en
      `texts.gd`.
- [ ] Terminal y elección se usan con teclado, mando y táctil.
- [ ] Captura del hangar con Brisa y de la terminal en el PR.

## Fuera de alcance

Fragmentos, chapas, huella y mapa (T09c). E16, E17 y la línea final (T10).
