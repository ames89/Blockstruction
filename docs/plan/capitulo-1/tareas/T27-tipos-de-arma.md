# T27 — Tipos de arma en zonas opcionales

**Depende de:** T13, T25, T26. **Bloqueada:** empieza con el capítulo 2.

## Objetivo

Más armas cuerpo a cuerpo, balanceadas. Cada una reparte 10 puntos (1 a 4 por
rasgo): ninguna gana en todo. Pistola, escopeta y bazuca no cambian.

| Arma | Daño | Velocidad | Alcance | Aturdimiento |
|---|---|---|---|---|
| Espada corta (la de T13) | 2 | 4 | 2 | 2 |
| Espada larga | 3 | 2 | 3 | 2 |
| Katana | 3 | 3 | 3 | 1 |
| Mandoble | 4 | 1 | 3 | 2 |
| Lanza (estocada estrecha) | 2 | 3 | 4 | 1 |
| Martillo | 3 | 1 | 2 | 4 |

## Reparto por capítulo

Las de más alcance llegan después, para que el inicio no sea muy fácil. El
lugar exacto se decide al planear cada capítulo.

| Capítulo | Armas nuevas |
|---|---|
| 1 | Espada corta (T13 y T19) |
| 2 | Martillo y katana |
| 3 | Espada larga y mandoble |
| 4 | Lanza |

## Pasos

1. Propón en `02-valores.md` qué vale cada punto (daño, espera, alcance, barra)
   y el costo en voxels. Dilo en el PR.
2. Lógica pura con pruebas, vista, rueda de armas y mejoras de T26.

## Criterios de aceptación

- [ ] Unitaria: cada arma suma 10 puntos.
- [ ] Integración: cada arma se consigue, se arma y hace parry.
