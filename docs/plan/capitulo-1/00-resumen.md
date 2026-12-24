# Capítulo 1 — Sobrevivir

## Qué es el capítulo

La esfera despierta en un cráter, cruza el bosque cuadriculado, encuentra a
Brisa en las ruinas del frente, aprende a planear, cruza el borde del Cañón de
viento y vence al primer jefe. Termina mirando la Aguja en el horizonte.

Duración objetivo: 25 a 40 minutos la primera vez.

Pregunta que el capítulo debe responder: **¿es divertido moverse, minar y
pelear con voxels como vida y munición?**

## Incluido

| Sistema | Detalle |
|---|---|
| Movimiento | Rodar, salto (con pequeña variación), dash aéreo, salto de pared (versión ajustada), deslizar por pared, golpe al suelo |
| Voxels | Genéricos y de cristal. Contador = vida. Golpe = sueltas voxels que puedes recuperar. Capacidad 99 |
| Terreno | Mundo de bloques por trozos (chunks). Bloques blandos, duros, cristal, frágiles, indestructibles. Se rompen con golpe al suelo y bastón |
| Ruido | Minar hace ruido y atrae enemigos |
| Formas | Esfera, planeador (con corrientes de aire y tamaños), y armas: bastón, pistola, espada, escopeta y bazuca |
| Rueda rápida | Elegir esfera o un arma desbloqueada |
| Combate | Armas, dash, pisotón, golpe al suelo. Botín efímero de 3 s. Rematar con bastón o espada da más |
| Enemigos | Soldado, Ladrón, Torreta, Ave, Saltarín, Gusano, y versiones élite de Soldado y Torreta |
| Jefe | El Colector, al final del capítulo |
| Historia | Eco por radio (subtítulos), Brisa (usar o guardar sus partes), Relicario, 2 fragmentos con el símbolo del Consejo, 4 chapas secretas, contador oculto de huella |
| Mapa | Terminal que da el mapa, se llena al explorar, una baliza |
| Guardado | Puntos de control con guardado en `user://` |
| Plataformas | PC (teclado y ratón, mando), móvil (táctil) y web |
| Menús | Título, pausa, ajustes, pantalla de fin de capítulo |
| Gráficos | Cubos con texturas pixeladas de 16×16 generadas por código. Calidad baja y alta |
| Sonido | Efectos generados por código. Sin música |

## Fuera de alcance (capítulos siguientes)

Taller, carro, bote, tanque, taladro, avión, voxels de metal, madera y goma,
lanzar voxels como puente, restaurar zonas, el Vacío como mecánica, mapas falsos, modos contrarreloj, arena y retos, voces
grabadas, música, consolas.

## Motor y stack

**Godot 4.8 con GDScript.** Esto es el juego final, no un prototipo: el código
del capítulo 1 es la base de los cuatro capítulos. Detalles en
[`01-arquitectura.md`](01-arquitectura.md).

El documento de diseño todavía dice "prototipo en Three.js y después Godot".
Eso ya no aplica: **manda este plan**.

## Tareas y orden

| Tarea | Nombre | Depende de |
|---|---|---|
| [T00](tareas/T00-base.md) | Base del repo, bucle de juego y CI | — |
| [T01](tareas/T01-mundo-voxel.md) | Mundo de bloques, texturas y dibujo por trozos | T00 |
| [T02](tareas/T02-movimiento.md) | Controlador de la esfera y colisiones | T00 |
| [T03](tareas/T03-camara-controles.md) | Cámara, controles y esfera visible | T01, T02 |
| [T04](tareas/T04-voxels-vida.md) | Bolsa de voxels, recoger, daño, puntos de control, guardado | T03 |
| [T05](tareas/T05-planeador.md) | Planeador y corrientes de aire | T04 |
| [T06](tareas/T06-minar-baston.md) | Romper terreno, bastón, rueda rápida, ruido | T04 |
| [T07](tareas/T07-enemigos.md) | Enemigos, combate y botín | T06 |
| [T08](tareas/T08-nivel.md) | Construir el nivel del capítulo 1 | T01 |
| [T09a](tareas/T09a-nivel-jugable.md) | Nivel jugable: entidades, guardado, muerte y consola | T05, T07, T08 |
| [T15](tareas/T15-bolsa-por-material.md) | Una bolsa por material: genéricos y cristal | T09a |
| [T09b](tareas/T09b-historia.md) | Historia: Eco, pistas, terminal y Brisa | T09a, T15 |
| [T09c](tareas/T09c-coleccionables-mapa.md) | Fragmentos, chapas, inventario, huella, mapa y baliza | T09b |
| [T10](tareas/T10-jefe.md) | Jefe: el Colector y final del capítulo | T09c |
| [T11](tareas/T11-menus-sonido.md) | Menús, ajustes, sonido y exportar | T04 |
| [T13](tareas/T13-armas.md) | Espada, pistola, escopeta y bazuca | T07 |
| [T19](tareas/T19-colocar-armas.md) | Colocar las armas en el nivel | T09c, T13 |
| [T16](tareas/T16-saltarin-gusano.md) | Saltarín y gusano divisible | T07, T09a |
| [T12](tareas/T12-revision.md) | Revisión: jugar, ajustar y aprender | todas |

Se pueden trabajar en paralelo: T01 y T02; T08 junto con T03 a T07; T11 junto
con T05 a T10. T13 va después de T07 y T19 después de T13; las dos antes de T12.
[T14](tareas/T14-correcciones-mapa.md) corrige el mapa: va después de T08 y
conviene antes de T09 y T10.

## Decisiones tomadas en este plan (propuestas, se pueden cambiar)

Estas no estaban en el diseño. Están marcadas como propuesta. Si Angel cambia
alguna, actualiza este archivo y el archivo de valores.

1. Terreno de voxels propio (malla y colisión por trozos) en vez de GridMap o
   un plugin. GridMap no aguanta un mundo de 304 × 64 × 128 que se rompe, y los
   plugins de voxels de Godot piden compilar el motor.
2. Enemigo nuevo: **Soldado de la Cuadrícula**, cuerpo a cuerpo con un bastón de
   voxels. La historia dice que los soldados usan armas de voxels como las tuyas.
3. Jefe del capítulo: **el Colector**, con tres núcleos de cristal.
4. Las partes de Brisa son 12 voxels especiales. Usarlas da el planeador
   "Alas de Brisa" (más duración). Guardarlas ocupa 12 de capacidad en el
   Relicario, y al final del capítulo ella completa su frase.
5. Los élites son versiones oscuras del Soldado y la Torreta con el símbolo
   del Consejo. Cada uno suelta un fragmento.
6. Para no quedar atascado, cada punto de control asegura un mínimo de voxels al
   reaparecer.
7. Builds de Windows, Linux y Android desde CI (T11). La versión web también es
   oficial y se publica en GitHub Pages desde CI.
8. La esfera sube sola escalones de 1 bloque al rodar. Los obstáculos de 2 o más
   piden salto. Sin esto, el terreno de cubos frenaría la esfera en cada paso.
9. "Cuesta abajo gana velocidad" no aplica en el capítulo 1: el terreno de cubos
   no tiene pendientes. Se retoma si se agregan rampas.
