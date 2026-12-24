# T19 — Colocar las armas en el nivel

**Depende de:** T09c, T13. **Lee:** `03-mapa.md` («Armas del capítulo» y la arena del
jefe); `04-historia.md` («Armas encontradas»); `02-valores.md` (WEAPONS).

## Objetivo

Cada arma se consigue jugando, sin consola. El jugador tiene con qué defenderse
desde el principio del bosque.

## Pasos

1. **Datos.** En `levels/cap1/entities.gd`, un tipo `weapon` (`id`, `pos`, `weapon`)
   para la pistola y la escopeta. SE1 y TE1 llevan además `weapon`: `sword` y
   `bazooka`. Agrega el tipo a la tabla de entidades de `01-arquitectura.md`.
2. **Recoger.** `src/pickups/weapon_pickup.gd`: el arma hecha de cubos, gira y flota.
   No choca con nada y no tiene tiempo de vida. En la pistola y la escopeta va sobre
   una caja abierta, también sin colisión, para no estorbar a S1 ni en la trinchera.
   Al tocarla: activa su bandera, muestra el nombre y encola su pista (H14 a H17).
   No arma nada sola ni gasta voxels.
3. **Élites.** Al morir sueltan el arma junto al fragmento, a 1 m uno del otro.
4. **Guardado.** Con la bandera activa, el arma no se crea. Si el élite está en
   `Game.dead_enemies` y falta su bandera, el arma aparece donde nace el élite, a 1 m
   del fragmento (T09c) para que no se solapen.
5. **Arena.** Una explosión no daña los bloques con `r ≤ 17` desde el centro de la
   arena (piso, pilares y escalones); solo sueltan chispa. `explosion_rules.gd` recibe la
   zona protegida como dato: la regla es pura y no conoce el nivel.

## Criterios de aceptación

- [ ] Unitaria: la pistola y la escopeta están sobre suelo sólido, en aire libre y
      fuera de los cráteres; la pistola queda a menos de 25 m de la terminal.
- [ ] Integración: tocar cada arma activa solo su bandera y no cambia los voxels.
- [ ] Integración: matar a SE1 suelta la espada y F1; matar a TE1 suelta la bazuca y
      F2. Las dos cosas se pueden recoger.
- [ ] Integración: matar a SE1, guardar sin recoger la espada y cargar: la espada
      está en el nivel. Recogida, no vuelve a salir.
- [ ] Integración: un cohete en el disco, otro en el anillo y otro en un pilar de la
      arena no rompen ningún bloque; fuera de la arena, el mismo cohete sí rompe Sand.
- [ ] Integración: de CP1 a la pistola se llega con el bastón y los voxels del Puesto
      7, sin consola.

## Fuera de alcance

Cómo funcionan las armas (T13), el jefe (T10), el taller y mejoras.
