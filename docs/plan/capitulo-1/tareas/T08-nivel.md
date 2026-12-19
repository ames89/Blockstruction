# T08 — Construir el nivel del capítulo 1

**Depende de:** T01. **Lee:** `03-mapa.md` completo; `02-valores.md` (BLOCKS, WORLD).

## Objetivo

La geometría completa del capítulo y la lista de todas sus entidades como datos.
Esta tarea no hace jugable el nivel: T09 lo conecta con el juego. Así puede
avanzar en paralelo con T03 a T07.

## Pasos

1. `src/levels/cap1/build.ts`: las funciones del constructor de `03-mapa.md` y
   `buildCap1(grid, rng)`, que arma el mundo en este orden: capas comunes,
   Z0, Z1, Z2, Z3, la arena, las paredes del borde. Cada zona en su función
   (`buildZ0`, ...). Usa solo los números de `03-mapa.md`; si necesitas uno nuevo
   (por ejemplo, la forma de un cráter), ponlo como constante al inicio del
   archivo con un comentario.
2. `src/levels/cap1/entities.ts`: arreglo tipado con todo lo que no es bloque:

   ```ts
   type Entity =
     | { kind: 'spawn'; pos: Vec3 }
     | { kind: 'checkpoint'; id: string; pos: Vec3; minVoxels: number }
     | { kind: 'voxel'; id: string; pos: Vec3; voxel: VoxelKind }
     | { kind: 'enemy'; id: string; type: 'soldier'|'thief'|'turret'|'bird';
         elite?: boolean; pos: Vec3; patrol?: [Vec3, Vec3]; group?: string;
         dormant?: boolean; drops?: string }
     | { kind: 'updraft'; id: string; base: Vec3; radius: number; height: number;
         requiresFlag?: string }
     | { kind: 'terminal' | 'beacon' | 'brisa' | 'overlook'; id: string; pos: Vec3 }
     | { kind: 'chapa'; id: string; pos: Vec3 }
     | { kind: 'trigger'; id: string; box: [Vec3, Vec3] | { center: Vec3; r: number };
         once: true; event: string }
     | { kind: 'killVolume'; box: [Vec3, Vec3] }
     | { kind: 'bossArena'; center: Vec3; radius: number };
   ```

   Ids como en `03-mapa.md` (CP0, S1, T1, U1, C1...). Los voxels sueltos con id
   `v_<zona>_<n>`. Las posiciones `y` de lo que está "en el suelo" se calculan con
   la altura real del terreno ya construido (función `groundAt(x, z)`).
3. Las pistas H01..H13 y las líneas de Eco que dependen de lugar van como
   `trigger` con `event: 'hint:H02'` o `'radio:E03'`. Las que dependen de otra
   cosa (por ejemplo E05) las dispara T09, no van aquí.
4. `src/render/landmark.ts`: la Aguja según `03-mapa.md`.
5. Escena `?scene=cap1-view`: construye el nivel, lo dibuja todo, cámara libre
   (WASD + ratón, Shift rápido), y dibuja las entidades como marcadores de colores
   con su id (checkpoint verde, enemigo rojo, voxel amarillo, corriente celeste,
   trigger caja de alambre). Tecla `G` muestra una rejilla cada 16 m.
6. Script `npm run map:png`: genera `docs/plan/capitulo-1/mapa-cap1.png`, vista
   cenital (1 px = 1 bloque, color del bloque de arriba, entidades encima). Este
   PNG sí se sube al repo para que Angel vea el nivel.

## Criterios de aceptación

- [ ] Unitaria: construir el nivel dos veces con la misma semilla da la misma
      cuadrícula (compara un hash).
- [ ] Unitaria: todas las entidades están dentro del mundo, ninguna dentro de un
      bloque sólido, y todos los ids son únicos.
- [ ] Unitaria: los ids de `03-mapa.md` (CP0..CP5, S1..S7, T1..T4, TE1, SE1,
      L1..L5, A1..A4, U1..U10, C1..C4, B1) existen.
- [ ] Unitaria: hay 25 voxels sueltos en Z0, 45 en Z1, 40 en Z2 (más los de
      secretos).
- [ ] Construir el nivel tarda menos de 1.5 s en Node.
- [ ] e2e: `?scene=cap1-view` carga sin errores; capturas desde 4 puntos fijos
      (spawn, Puesto 7, hangar, arena).
- [ ] `mapa-cap1.png` generado y subido.

## Fuera de alcance

Que el nivel se juegue (T09). Cambiar el diseño del mapa: si algo no funciona,
corrígelo lo mínimo y anótalo en `03-mapa.md`.
