# T25 — Parry y barra de aturdimiento

**Depende de:** T07, T17. **Lee:** `02-valores.md` (PARRY, ATTACK, ENEMIES).

## Objetivo

Pelear premia leer al enemigo. Un parry a tiempo evita el daño y llena la barra
de aturdimiento. Llena, el enemigo queda vendido.

## Reglas

- **Con arma:** el mismo botón de golpear, pulsado hasta `PARRY_WINDOW` antes de
  que llegue el golpe. Sin botón nuevo. Hoy el bastón; la espada (T13) usa lo
  mismo con su propio valor.
- **Fallar:** pulsar antes de tiempo, con un aviso de ataque ya activo a tu
  alcance, bloquea el parry `PARRY_WHIFF_LOCK`, para que aporrear no sirva. Los
  golpes normales, sin aviso, no bloquean nada. El golpe sale igual.
- **Con dash:** el ataque tiene que chocar en los primeros `DASH_PARRY_WINDOW`
  del dash. Después, el dash solo esquiva, como hoy.
- Un parry no quita vida, no gasta voxels ni desgasta el arma. Corta el ataque.
- **Destello blanco:** se puede bloquear. **Rojo:** solo esquivar. El aviso
  empieza antes de que abra la ventana.
- Bloqueables: golpe y caída del Soldado, salto del Saltarín, contacto del
  Gusano y del Ladrón (no roba), picada del Ave, balas de Torreta.
- Las balas: el bastón las destruye como hoy; la espada las devuelve (T13). El
  parry a una bala no llena la barra de quien la disparó; la bala devuelta sí,
  al pegarle.
- **Barra:** encima del enemigo, visible solo si tiene algo. La llenan parry y
  golpes; baja sola. Llena: aturdido `STAGGER_TIME`, daño × `STAGGER_DAMAGE_MULT`.
  Al terminar vuelve a 0.
- Matarlo aturdido da botín × `STAGGER_LOOT_MULT`. No se suma con el remate: vale
  el mayor.

## Pasos

1. Sección PARRY de `02-valores.md` en `cfg.gd`.
2. Lógica pura: `src/enemies/parry_rules.gd` y `stagger_meter.gd`, con pruebas.
3. Enganchar en los enemigos, el bastón y el dash. Reusar pausa y chispas de T17.
4. Barra sobre el enemigo, destello blanco y sonido propio.
5. Instrucción en «Cómo jugar» (`help_texts.gd`), solo cuando ya se tiene la
   habilidad (dash siempre; bastón al tenerlo).

## Criterios de aceptación

- [ ] Unitaria: parry dentro de la ventana no quita vida; fuera, sí.
- [ ] Unitaria: aporrear el botón no da parry durante el bloqueo.
- [ ] Unitaria: con bastón, un enemigo común se aturde con 2 parry y un élite con 3.
- [ ] Unitaria: aturdido recibe el doble; la barra baja sola tras la espera.
- [ ] Integración: parry al Soldado con bastón y con dash.
- [ ] Integración: parry al Ladrón no pierde voxels.
- [ ] Captura de la barra y del destello.

## Fuera de alcance

Mejoras (T26), armas nuevas (T13), jefe (T10).
