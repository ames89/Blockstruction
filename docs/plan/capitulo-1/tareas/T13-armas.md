# T13 — Espada, pistola, escopeta y bazuca

**Depende de:** T07. **Lee:** `02-valores.md` (WEAPONS, STAFF, ATTACK, NOISE,
WHEEL, ENEMIES), `T06-minar-baston.md` y `T07-enemigos.md`.

## Objetivo

Cuatro armas nuevas que, como el bastón, se arman con voxels y se gastan. Las
cuerpo a cuerpo pagan más botín; las de fuego te dejan pelear de lejos, pero
cada disparo cuesta voxels. Nada de esto cambia cómo juega el bastón.

## Decisión pendiente (pregúntala antes de empezar)

El resumen dejaba estas armas para el capítulo 2, y el nivel (`03-mapa.md`) no
tiene dónde conseguirlas. Esta tarea **no coloca** las armas en el mapa: se
desbloquean con la consola (`unlock sword|pistol|shotgun|bazooka`) y en la arena.
Pide a Angel que diga dónde se obtienen (un cofre, un enemigo élite, el taller
del capítulo 2) y escríbelo en `03-mapa.md` y en `04-historia.md`; eso sería una
tarea aparte.

## Pasos

1. **Valores.** Crea `Cfg.Weapons` con los nombres y valores de la sección WEAPONS
   de `02-valores.md`, y los ruidos nuevos en `Cfg.NoiseLevel`. Si cambias un
   valor, cambia también `02-valores.md` y dilo en el PR.
2. **Lógica pura** en `src/player/weapon.gd` (`PlayerWeapon`, no extiende `Node`):
   - Tipo (`SWORD`, `PISTOL`, `SHOTGUN`, `BAZOOKA`), voxels cargados, espera.
   - `can_fire()`, `register_use()` que gasta según el arma (la espada, como el
     bastón: cuenta impactos; las de fuego, `SHOT_COST` por disparo) y devuelve
     si se rompió.
   - Armar cuesta `ARM_COST`; si no alcanza, `missing(available)` para el
     «Faltan N». Desarmar devuelve lo que quede.
   - No toques `staff.gd` ni sus pruebas. Si conviene unificar, hazlo en el mismo
     PR con las pruebas de T06 en verde.
3. **Formas y rueda** (`forms.gd`, `wheel.tscn`): agrega las cuatro formas al
   enum. La rueda pasa de 3 a hasta 7 casillas en círculo (Esfera, Bastón,
   Espada, Pistola, Escopeta, Bazuca y Planeador, que sigue sin elegirse). La
   selección por apuntado pasa a sectores por ángulo con la misma zona muerta.
   Teclas 1 a 6 eligen sin abrir la rueda (amplía `quick_form` en
   `InputState`); en táctil, la rueda ya existe. Solo aparecen las formas con su
   bandera. Si no alcanzan los voxels, la casilla se ve apagada con «faltan N».
4. **Espada** (`player.gd`): igual que el bastón, pero con `SWORD_*`. Busca
   enemigos y balas de Torreta en el arco; no mina bloques (si no hay objetivo
   no gasta ni hace ruido). Daña con `take_hit(SWORD_DAMAGE, "sword")` y, si pegó,
   llama a `_weapon_impact()` (pausa y chispas de T17, igual que el bastón), con el combo
   de T18 (`StaffCombo`). Vista:
   hoja de cubos con barrido en arco.
5. **Punto de mira.** Rayo desde el centro de la cámara hasta `AIM_RANGE` (con la
   inclinación limitada de T06) contra bloques y `hittable`. Los disparos salen de
   la esfera hacia ese punto, para que la cámara no desvíe el tiro. La mira del
   HUD (`crosshair.gd`) la reutiliza: dorada si apunta a algo.
6. **Proyectiles** en `src/weapons/` (nodos delgados; el cálculo, puro):
   - `shot_sweep.gd` (pura): intersección segmento–esfera contra enemigos y
     `voxel_raycast` contra bloques en cada paso. Así no atraviesa nada a 40 m/s
     y funciona también con el Ave, que no tiene colisión.
   - `player_shot.gd`: bala de la pistola y perdigones de la escopeta. Daña con
     `take_hit(daño, "pistol")` o `"shotgun"`. Perdigones: `SHOTGUN_PELLETS` en un
     cono de `SHOTGUN_SPREAD`, con `src/core/rng.gd` y semilla (nunca `randf()`).
   - `rocket.gd`: cohete recto, sin gravedad. Al tocar bloque, enemigo o acabar la
     vida, llama a `explosion_rules.gd` (pura): enemigos dentro de
     `BAZOOKA_RADIUS` reciben `BAZOOKA_DAMAGE` (`"bazooka"`), bloques rompibles
     reciben `BAZOOKA_BLOCK_HITS` golpes de `POUND`, y el jugador a menos de
     `BAZOOKA_SELF_RADIUS` recibe `BAZOOKA_SELF_DAMAGE` vía `player.hurt` (respeta
     invencibilidad).
   - Nada hace daño al jugador salvo la explosión de la bazuca. Un disparo del
     jugador destruye las balas de Torreta que cruza.
   - Tope `MAX_SHOTS_ALIVE`.
7. **Botín.** Amplía `CombatRules.loot_count`: `staff` y `sword` pagan
   `FINISHER_LOOT_MULT`; `pistol`, `shotgun` y `bazooka`, `RANGED_LOOT_MULT`.
   Amplía `damage_of` y las fuentes de `take_hit`. Un enemigo muerto por una
   explosión suelta su botín como cualquier otro.
8. **Ruido y señales.** Cada uso suma su ruido a `Game.noise`; la explosión suma
   `PER_EXPLOSION` en el punto de impacto. Agrega a `EventBus` (lista cerrada,
   en `01-arquitectura.md` también): `weapon_changed(kind: String)` y
   `exploded(at: Vector3, radius: float)`. `attacked` se emite en cada uso.
9. **HUD.** Junto al contador de voxels, los voxels que lleva el arma («Arma: N»
   o ícono) mientras está armada, y parpadeo cuando queda un disparo. Destello en
   la boca (`FLASH_TIME`) y retroceso visual (`RECOIL`).
10. **Guardado y muerte.** Lo que lleva el arma ya cuenta en
    `Game.carried_snapshot()`. Verifica que reaparecer con cualquier arma armada
    no duplique ni pierda voxels (como en T06).
11. **Depuración y arena.** `Debug.run_command("unlock sword|pistol|shotgun|bazooka")`
    y `unlock weapons` (las cuatro). En `tests/scenes/arena.tscn`, el argumento
    `--unlock=weapons` las desbloquea y se agrega un blanco fijo (cubo con 99 de
    vida que no muere) a 5, 15 y 40 m para probar alcance y dispersión.

## Criterios de aceptación

- [ ] Unitaria: espada de 6 voxels da exactamente 18 impactos y se rompe; golpear
      el aire no gasta.
- [ ] Unitaria: pistola cargada con 8 da exactamente 8 disparos; con 0 no dispara
      y `missing()` dice cuántos faltan.
- [ ] Unitaria: escopeta cargada con 9 da exactamente 3 disparos de 6 perdigones.
- [ ] Unitaria: bazuca cargada con 15 da exactamente 3 cohetes.
- [ ] Unitaria: desarmar cualquier arma con N voxels devuelve N a la bolsa.
- [ ] Unitaria: `loot_count` de un Soldado muerto por `sword` = 8; por `pistol`,
      `shotgun` o `bazooka` = 5; con 5 robados por un Ladrón se suman encima.
- [ ] Unitaria: con la semilla fija, los 6 perdigones a 2 m caen todos dentro del
      radio de un Soldado (mínimo 3 aciertan) y a 14 m aciertan 2 o menos
      (comprueba el número exacto de la semilla).
- [ ] Unitaria: `shot_sweep` no atraviesa una pared de 1 bloque a 40 m/s y sí toca
      a un enemigo sin colisión (Ave).
- [ ] Unitaria: explosión de radio 3.5: un Soldado a 3.4 m recibe 3 y uno a 3.6 m
      no recibe nada; el jugador a 1.9 m recibe 2 y a 2.1 m no.
- [ ] Integración: la espada mata a un Soldado con 2 impactos y suelta 8 voxels.
- [ ] Integración: la pistola mata a un Soldado con 3 disparos desde 15 m con la
      mira sobre él, y gasta 3 voxels.
- [ ] Integración: la escopeta mata a un Soldado de un disparo a 2 m y no lo mata
      a 14 m.
- [ ] Integración: la bazuca mata a un Soldado y a un Ladrón a menos de 3.5 m del
      impacto con un cohete, rompe un bloque de Stone (3 golpes de `POUND`: tres
      cohetes) y suelta voxels al romper uno rompible; un Basalt solo recibe
      chispa.
- [ ] Integración: un disparo de pistola destruye una bala de Torreta que cruza.
- [ ] Integración: con el jugador dentro del dash, la explosión de su propio
      cohete no le quita voxels.
- [ ] Integración: armar la pistola estando armada la espada devuelve los voxels de
      la espada y carga los de la pistola.
- [ ] Integración: reaparecer con la bazuca armada deja `bolsa + arma` igual que
      antes de morir, sin duplicar voxels.
- [ ] La rueda muestra solo las armas desbloqueadas y las teclas 1 a 6 eligen.
- [ ] 20 enemigos y 10 proyectiles a la vez a 60 FPS en PC (mídelo en macOS y
      anótalo en el PR).

## Fuera de alcance

Dónde se consiguen las armas en el nivel (ver «Decisión pendiente»), el taller,
mejoras de armas, munición de otros tipos que no sea voxel, apuntar con mira de
cerca, recarga animada, sonidos finales (T11 conecta `attacked`, `exploded` y
`weapon_changed`), y el jefe (T10).
