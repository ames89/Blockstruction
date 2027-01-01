# T10 — Jefe: el Colector y final del capítulo

**Depende de:** T09c. **Lee:** `02-valores.md` (BOSS); `03-mapa.md` (arena);
`04-historia.md` (final).

## Objetivo

Una pelea de tres fases que usa todo lo aprendido: salto, pared, golpe al suelo,
bastón y planeador con corrientes. Después, el final del capítulo.

## El Colector

Gigante de 7 × 10 × 7 cubos de GridCube con líneas que brillan. Está en el centro
de la arena y gira hacia el jugador a 0.8 rad/s (se le puede rodear). Tiene 3
núcleos de cristal que brillan; solo se le hace daño en los núcleos.

| Núcleo | Dónde | Cómo se alcanza |
|---|---|---|
| N1 | Espalda, a 2 m del suelo | Rodearlo mientras carga el golpe sísmico |
| N2 | Hombro izquierdo, a 7 m | Desde la cima de un pilar AP, salto + dash |
| N3 | Cabeza, a 11 m | Planeando desde una corriente U7..U10 |

| Fase | Empieza | Ataques |
|---|---|---|
| 1 | Al entrar | Golpe sísmico cada 4 s: levanta el brazo 1 s, golpea; aplasta en 3 m al frente (8) y lanza una onda (5) que se esquiva saltando |
| 2 | N1 roto | Lo anterior + ráfaga de 5 balas cada 3 s + llama 2 Aves (máximo 2 vivas) |
| 3 | N2 roto | Lo anterior + el anillo de arena se cae en 3 s (avisa temblando). Quedan el disco del centro, los pilares y las corrientes. Baja la cabeza 1 s después de cada golpe sísmico (ventana para N3) |

- Cada golpe a un núcleo suelta 2 genéricos (el ciclo de DOOM: atacar da vida).
- Al romper un núcleo: se tambalea 2 s, suelta 6 de cristal, cambia de fase.
- Al romper N3: se desarma en 2 s (los cubos caen y rebotan), suelta
  `DEATH_LOOT`, `flags.boss_defeated = true`, suena E16, se abre la arena.
- Barra de vida arriba al centro: "EL COLECTOR", 3 segmentos.
- Si mueres: reapareces en CP5 y el jefe vuelve a la fase 1 con todos sus núcleos.
  El anillo de arena se reconstruye.

## Parry y aturdimiento (T25)

Las balas se bloquean (destello blanco). El golpe sísmico y la onda no (rojo).
El jefe se aturde con 5 parry de bastón; aturdido, baja y expone el núcleo que
toca en esa fase.

## Pasos

1. `src/boss/collector.tscn` + `collector_brain.gd` (pura) con la máquina de
   fases y ataques.
2. Vista hecha de cubos, con animación por partes (brazo, cabeza).
3. Trigger de la arena: cierra la entrada, E15, empieza. Las celdas de las puertas
   las da `BuildCap1.arena_door(este)`: al empezar se llena la oeste con Basalt; al
   ganar se vacían las dos. El anillo que cae son los bloques Sand de `y = 25`.
4. Final (solo con `flags.boss_defeated`): mirador, cámara hacia la Aguja, E17, línea de Brisa si aplica, fundido
   y pantalla de fin (`src/ui/end_screen.tscn`) con las estadísticas de
   `04-historia.md`.
5. `-- --scene=boss`: empieza en CP5 con 40 voxels, bastón y planeador.

## Criterios de aceptación

- [ ] Unitarias: cambio de fase al romper N1 y N2; el anillo se cae solo en fase 3;
      el jefe no recibe daño fuera de los núcleos.
- [ ] Unitaria: morir reinicia al jefe y el anillo.
- [ ] Integración: con `tp` a cada núcleo y golpes de bastón, se vence al jefe y
      aparece la pantalla de fin con los números correctos.
- [ ] Integración: N3 es alcanzable: desde la corriente U7 con 25 voxels se llega a 11 m.
- [ ] La pelea dura entre 3 y 6 minutos para un jugador nuevo (estímalo jugando en
      T12; aquí solo anótalo).

## Fuera de alcance

Música, cinemáticas largas.
