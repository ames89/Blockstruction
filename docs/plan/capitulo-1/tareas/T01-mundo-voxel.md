# T01 — Mundo de bloques, texturas y dibujo por trozos

**Depende de:** T00. **Lee:** `01-arquitectura.md`; `02-valores.md` (BLOCKS, WORLD).

## Objetivo

Una cuadrícula de bloques de 288 × 64 × 128 dividida en trozos de 16³, que se
dibuja con texturas pixeladas y se puede cambiar bloque por bloque en tiempo real.

## Pasos

1. `src/world/blocks.ts`: tabla con los 13 bloques de `02-valores.md`: `id`,
   `name`, `solid`, `staffHits`, `poundHits` (`Infinity` = irrompible),
   `drop: { kind, min, max } | null`, `tiles: { top, side, bottom }` (índices del
   atlas), `emissive` (0..1).
2. `src/world/grid.ts`: clase `VoxelGrid` con `Uint8Array` por trozo (solo se
   crean los trozos que tienen algo). Métodos: `get(x,y,z)`, `set(x,y,z,id)`,
   `isSolid(x,y,z)` (fuera del mundo = sólido), `dirtyChunks(): Set<string>`,
   `clearDirty()`. Cambiar un bloque en el borde de un trozo marca también al
   vecino.
3. `src/world/raycast.ts`: DDA de Amanatides-Woo. `raycast(grid, origin, dir,
   maxDist) → { hit, block, x, y, z, normal, dist } | null`.
4. `src/world/damage.ts`: `Map` de daño por bloque, con reseteo a los 10 s.
   `hit(x,y,z, tool: 'staff'|'pound', now) → 'none' | 'damaged' | 'broken'`.
5. `src/render/textures.ts`: atlas de 16 × 16 px por tile en un `CanvasTexture`,
   `NearestFilter`, sin mipmaps. Genera cada tile por código con el RNG: color
   base de la tabla, ±8 % de ruido por píxel, y el detalle de cada bloque (pasto
   con borde irregular arriba, anillos en la madera, grietas en Fragile, líneas
   de cuadrícula en GridCube, remaches en RuinMetal, rejilla en Vent, facetas en
   Crystal). Agrega 3 tiles de grietas para el daño.
6. `src/render/chunk-mesher.ts`: una malla por trozo. Solo caras visibles (la
   cara se dibuja si el vecino es aire). UV del atlas. Oclusión ambiental por
   vértice (las 3 vecinas de cada esquina, 4 niveles) en un atributo de color.
   `BufferGeometry` con índices `Uint32Array`. Los bloques con `emissive > 0`
   van en una segunda malla del trozo con `MeshBasicMaterial`.
7. Cada cuadro, rehaz como máximo 4 trozos sucios (los más cercanos a la cámara
   primero).
8. Una escena de prueba en `?scene=blocks`: un terreno de 64 × 64 con todos los
   bloques en fila, y al hacer clic se rompe el bloque apuntado (solo para probar).

## Criterios de aceptación

- [ ] Unitarias: `get/set` en bordes de trozo, `isSolid` fuera del mundo,
      raycast contra un bloque a 5 m en los 6 ejes y en diagonal, daño que se
      resetea a los 10 s.
- [ ] Unitaria del mallado: un solo bloque da 6 caras; dos bloques juntos dan 10.
- [ ] Rehacer un trozo lleno al 50 % tarda menos de 4 ms (medido en la prueba
      e2e con `performance.now()`).
- [ ] e2e: `?scene=blocks&debug=1` carga sin errores y guarda una captura en
      `tests/e2e/shots/blocks.png`.
- [ ] Las texturas se ven pixeladas, no borrosas.

## Fuera de alcance

El nivel real (T08), colisiones (T02), romper con herramientas (T06).
