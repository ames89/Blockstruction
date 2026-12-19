# T01 — Mundo de bloques, texturas, malla y colisión por trozos

**Depende de:** T00. **Lee:** `01-arquitectura.md` (Terreno de voxels);
`02-valores.md` (BLOCKS, WORLD).

## Objetivo

Una cuadrícula de 288 × 64 × 128 en trozos de 16³ que se dibuja con texturas
pixeladas, tiene colisión, y se puede cambiar bloque a bloque en tiempo real.

## Pasos

1. `src/world/blocks.gd` (pura): tabla de los 13 bloques: `id`, `name`, `solid`,
   `staff_hits`, `pound_hits` (`-1` = irrompible), `drop_kind`, `drop_min`,
   `drop_max`, `tile_top`, `tile_side`, `tile_bottom`, `emissive`.
2. `src/world/voxel_grid.gd` (pura): `get_block(p: Vector3i) -> int`,
   `set_block(p, id)`, `is_solid(p)` (fuera del mundo = sólido),
   `dirty_chunks() -> Array[Vector3i]`, `clear_dirty()`. Un cambio en el borde
   marca al vecino. `save_to(path)` y `load_from(path)` con
   `FileAccess.open_compressed(..., COMPRESSION_ZSTD)`.
3. `src/world/voxel_raycast.gd` (pura): DDA de Amanatides-Woo. Devuelve
   `{hit, block, pos: Vector3i, normal: Vector3i, dist}` o vacío.
4. `src/world/block_damage.gd` (pura): daño por bloque, se borra a los 10 s sin
   golpes. `hit(p, tool, now) -> int` (0 nada, 1 dañado, 2 roto).
5. `tools/gen_atlas.gd` (correr con `--headless --script`): genera
   `assets/atlas.png`, tiles de 16 × 16, color base de la tabla ±8 % de ruido por
   píxel con semilla, y el detalle de cada bloque (pasto con borde irregular,
   anillos en madera, grietas en Fragile, líneas en GridCube, remaches en
   RuinMetal, rejilla en Vent, facetas en Crystal) + 3 tiles de grietas. Se sube
   el PNG. Importar con filtro *Nearest* y sin mipmaps.
6. `src/world/chunk_mesher.gd` (pura): devuelve los arrays de una `ArrayMesh`
   (posición, normal, UV, color con oclusión ambiental de 4 niveles, índices).
   Solo caras con aire al lado. Bloques emisivos en una segunda superficie.
7. `src/world/chunk_collider.gd` (pura): fusión voraz de bloques sólidos en
   cajas (primero en X, luego en Z, luego en Y). Devuelve `Array[AABB]`.
8. `src/world/voxel_world.gd/.tscn`: un `MeshInstance3D` y un `StaticBody3D`
   con sus `CollisionShape3D` (`BoxShape3D`) por trozo. Material
   `StandardMaterial3D` con el atlas, `texture_filter = NEAREST`, colores de
   vértice como albedo multiplicador. Rehace como máximo 4 trozos sucios por
   cuadro, los más cercanos a la cámara primero. Carga inicial con
   `WorkerThreadPool`.
9. Escena `tests/scenes/blocks.tscn`: terreno 64 × 64 con todos los bloques en
   fila y cámara fija. Clic rompe el bloque apuntado (solo para probar).

## Criterios de aceptación

- [ ] Unitarias: `get/set` en bordes de trozo, `is_solid` fuera del mundo,
      raycast en los 6 ejes y en diagonal, daño que se borra a los 10 s,
      guardar y cargar la cuadrícula da la misma.
- [ ] Unitaria del mallado: un bloque da 6 caras; dos juntos, 10.
- [ ] Unitaria del colisionador: un trozo lleno da 1 caja; un tablero de ajedrez
      da tantas cajas como bloques.
- [ ] Integración: una esfera `RigidBody3D` soltada sobre el terreno queda
      apoyada (no lo atraviesa).
- [ ] Rehacer malla y colisión de un trozo lleno al 50 %: menos de 8 ms (mídelo
      en la prueba e imprime el tiempo).
- [ ] `tools/shot.sh res://tests/scenes/blocks.tscn tests/shots/blocks.png` se ve
      pixelado, no borroso.

## Fuera de alcance

El nivel real (T08), el jugador (T02), romper con herramientas (T06).
