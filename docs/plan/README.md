# Plan de construcción

El juego se construye por capítulos. Cada capítulo es un acto de la historia y
se juega de principio a fin cuando está terminado.

| Capítulo | Acto | Estado |
|---|---|---|
| 1 | Sobrevivir (bosque cuadriculado, ruinas del frente) | Plan listo |
| 2 | Restaurar (aldeas de los Rodantes, ciudad de cúpulas) | Se planea con lo aprendido en el 1 |
| 3 | La verdad (laboratorios exteriores de la Aguja) | — |
| 4 | El núcleo (interior de la Aguja) | — |

## Archivos

- [`estado.md`](estado.md): qué tarea está libre, en curso o hecha.
- [`aprendizajes.md`](aprendizajes.md): lo que cada agente aprendió. Se lee antes
  de cada tarea y se usa para planear el capítulo siguiente.
- `capitulo-1/`
  - [`00-resumen.md`](capitulo-1/00-resumen.md): qué incluye el capítulo, qué no, y el orden de tareas.
  - [`01-arquitectura.md`](capitulo-1/01-arquitectura.md): stack, carpetas, interfaces, pruebas.
  - [`02-valores.md`](capitulo-1/02-valores.md): todos los números del juego.
  - [`03-mapa.md`](capitulo-1/03-mapa.md): el nivel, con coordenadas.
  - [`04-historia.md`](capitulo-1/04-historia.md): textos, disparadores y decisiones.
  - [`05-correcciones-mapa.md`](capitulo-1/05-correcciones-mapa.md): reglas G1 a G5 del mapa.
  - `tareas/`: un archivo por tarea sin terminar, con criterios de aceptación. Las ya hechas se borraron (quedan en git). T09 se divide en T09a, T09b y T09c.

## Cómo iteramos

1. Los agentes hacen las tareas del capítulo en el orden de `estado.md`.
2. Cada agente anota en `aprendizajes.md` lo que le costó, lo que el plan no
   decía y lo que cambiaría.
3. La última tarea del capítulo (T12) es una revisión: juega el capítulo,
   ajusta números y escribe un resumen de aprendizajes.
4. Con ese resumen se escribe `capitulo-2/` con la misma estructura. Lo que ya
   existe se reutiliza; el plan nuevo solo describe lo que cambia o se agrega.
