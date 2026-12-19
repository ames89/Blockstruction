# Arquitectura

## Stack (versiones probadas el 2026-12-19)

| Paquete | Versión | Para qué |
|---|---|---|
| `three` | ^0.187.0 | Dibujo 3D |
| `typescript` | ^7.1.2 | Tipos (`strict: true`) |
| `vite` | ^8.4.4 | Servidor y build |
| `vitest` | ^5.1.2 | Pruebas unitarias |
| `@playwright/test` | ^1.66.1 | Pruebas en navegador |
| `eslint` + `typescript-eslint` | última | Lint |
| `@types/three` | la que empareje con `three` | Tipos de three |

Nada más. Sin motor de física (las colisiones son propias), sin framework de UI
(el HUD es DOM simple), sin librerías de sonido.

Si una versión falla al instalar, usa la última estable de esa librería y anótalo
en `aprendizajes.md`.

## Carpetas

```
index.html
src/
  main.ts                 # arranca todo, lee parámetros de URL
  core/                   # lógica pura. NO importa three
    config.ts             # TODOS los números (ver 02-valores.md)
    types.ts              # Vec3, BlockId, VoxelKind, InputState, etc.
    rng.ts                # PRNG con semilla (mulberry32)
    events.ts             # bus de eventos tipado
    math.ts               # vec3, clamp, lerp, aabb
    bag.ts                # bolsa de voxels y Relicario
    huella.ts             # contador oculto
    save.ts               # guardar / cargar en localStorage
  world/                  # NO importa three
    blocks.ts             # tabla de bloques
    grid.ts               # VoxelGrid por trozos de 16³
    raycast.ts            # DDA sobre la cuadrícula
    collide.ts            # esfera y cajas contra la cuadrícula
    damage.ts             # daño acumulado de bloques
  game/                   # NO importa three
    loop.ts               # paso fijo 1/60 s
    world-state.ts        # todo el estado del juego en un objeto
    player.ts             # controlador de la esfera (máquina de estados)
    glider.ts
    weapons.ts            # bastón
    forms.ts              # rueda rápida, formas desbloqueadas
    pickups.ts            # voxels sueltos, imán
    noise.ts              # ruido al minar
    checkpoints.ts
    triggers.ts           # volúmenes que disparan eventos
    updrafts.ts           # corrientes de aire
    enemies/              # base.ts, soldier.ts, thief.ts, turret.ts, bird.ts
    boss/collector.ts
    story/                # eco.ts, brisa.ts, fragments.ts, chapas.ts
    map.ts                # niebla del mapa y baliza
  render/                 # SOLO aquí se importa three
    renderer.ts           # escena, luces, niebla, calidad
    textures.ts           # atlas 16×16 generado por código
    chunk-mesher.ts       # mallas por trozo con caras ocultas eliminadas
    player-view.ts        # esfera + cubitos pegados + alas + bastón
    pickups-view.ts       # InstancedMesh
    enemies-view.ts
    fx.ts                 # partículas, destellos, sacudida de cámara
    landmark.ts           # la Aguja en el horizonte
    camera.ts
  ui/                     # DOM. Puede importar three solo si lo necesita
    hud.ts  wheel.ts  radio.ts  hints.ts  map-screen.ts
    choice.ts  menus.ts  touch.ts  end-screen.ts
  input/
    keyboard.ts  mouse.ts  touch.ts  gamepad.ts  input.ts
  audio/
    sfx.ts                # efectos sintetizados con WebAudio
  levels/cap1/
    build.ts              # genera la cuadrícula del nivel (03-mapa.md)
    entities.ts           # lista de entidades con coordenadas
    texts.ts              # todos los textos del jugador (04-historia.md)
    script.ts             # qué evento dispara qué
  debug/
    hooks.ts              # window.__game
tests/
  unit/                   # vitest, corre en Node
  e2e/                    # playwright
```

## Reglas de dependencia

```
core ← world ← game ← (render, ui, audio) ← main
input → produce InputState → game lo consume
levels/cap1 usa core, world y game
```

`game` nunca llama a `render`. `render` lee el estado de `game` cada cuadro.
Los efectos (sonido, partículas) se piden por el bus de eventos.

## Bucle de juego

- Simulación a paso fijo `DT = 1/60` s, con acumulador. Máximo 5 pasos por
  cuadro; si hay más, se descartan (evita la espiral de la muerte).
- El dibujo interpola entre el estado anterior y el actual.
- `requestAnimationFrame` solo dibuja. Toda la lógica pasa por `step(input)`.
- Pausa: el bucle deja de llamar a `step`, pero sigue dibujando.
- Cámara lenta de la rueda rápida: `step` recibe `dt * TIME_SCALE`.

## Tipos clave (`src/core/types.ts`)

```ts
export interface Vec3 { x: number; y: number; z: number }

export const enum BlockId {
  Air = 0, Grass = 1, Dirt = 2, Stone = 3, Wood = 4, Leaves = 5,
  Crystal = 6, RuinMetal = 7, Basalt = 8, Fragile = 9, Vent = 10,
  GridCube = 11, Sand = 12,
}

export type VoxelKind = 'generic' | 'crystal' | 'brisa';

export interface InputState {
  moveX: number; moveZ: number;      // -1..1, relativo a la cámara
  camYawDelta: number; camPitchDelta: number;
  jumpHeld: boolean; jumpPressed: boolean;
  dashHeld: boolean; dashPressed: boolean;
  attackPressed: boolean;
  poundPressed: boolean;
  interactPressed: boolean;
  wheelHeld: boolean; wheelAim: { x: number; y: number }; // -1..1
  quickForm: 0 | 1 | 2;              // 0 nada, 1 esfera, 2 bastón
  mapPressed: boolean; pausePressed: boolean; respawnPressed: boolean;
}
```

`*Pressed` es verdadero solo en el primer paso en que se presiona.

## Estado del juego

Todo el estado vive en un solo objeto `WorldState` (`src/game/world-state.ts`):
jugador, bolsa, enemigos, pickups, banderas de historia, mapa, huella, tiempo.
Debe poder serializarse a JSON (sin clases con ciclos). Así el guardado y las
pruebas son fáciles.

## Bus de eventos (`src/core/events.ts`)

Lista cerrada de eventos. Agrega los nuevos aquí.

```ts
type GameEvent =
  | { t: 'jump' } | { t: 'dash' } | { t: 'wallJump' } | { t: 'land'; speed: number }
  | { t: 'pound'; at: Vec3 } | { t: 'blockHit'; at: Vec3; block: BlockId }
  | { t: 'blockBreak'; at: Vec3; block: BlockId }
  | { t: 'pickup'; kind: VoxelKind } | { t: 'hurt'; amount: number }
  | { t: 'death' } | { t: 'respawn'; cp: string } | { t: 'checkpoint'; cp: string }
  | { t: 'glideStart' } | { t: 'glideEnd'; reason: string }
  | { t: 'attack' } | { t: 'weaponBreak' }
  | { t: 'enemyHit'; id: string } | { t: 'enemyDie'; id: string; at: Vec3 }
  | { t: 'radio'; line: string } | { t: 'hint'; id: string }
  | { t: 'story'; flag: string } | { t: 'chapterEnd' };
```

## Ganchos de depuración (`window.__game`)

Activos con `?debug=1` o en `npm run dev`. Las pruebas e2e los usan.

```ts
window.__game = {
  ready: boolean,                 // true cuando el nivel cargó
  state(): WorldState,            // copia profunda
  step(frames: number, input?: Partial<InputState>): void, // pausa el bucle real y avanza
  resume(): void,
  teleport(x: number, y: number, z: number): void,
  setVoxels(generic: number, crystal?: number): void,
  unlock(form: 'staff' | 'glider'): void,
  gotoCheckpoint(id: string): void,
  events: GameEvent[],            // últimos 200 eventos
  fps(): number,
}
```

Parámetros de URL: `?debug=1`, `?cp=CP2` (empezar en ese punto de control),
`?seed=1`, `?quality=low|high`, `?nosave=1` (no leer ni escribir guardado),
`?mute=1`.

## Pruebas

- **Unitarias (`tests/unit`, vitest, Node):** todo lo de `core`, `world` y `game`.
  Para el movimiento, crea una cuadrícula pequeña en la prueba, simula N pasos
  con entradas fijas y compara posiciones con los valores de `02-valores.md`,
  con tolerancia de ±5 %.
- **Navegador (`tests/e2e`, Playwright):** abre `/?debug=1&nosave=1&mute=1`,
  espera `__game.ready`, usa `step()` para avanzar. Cada prueba falla si hay
  errores en la consola.
- `npm run check` = `tsc --noEmit && eslint . && vitest run`.
- `npm run e2e` = `vite build && playwright test --trace off` contra `vite preview`.
- Capturas para revisión humana: `deviceScaleFactor: 2`, en `tests/e2e/shots/`
  (ignorada por git).

## Rendimiento

| Medida | Meta |
|---|---|
| FPS en portátil común, calidad alta | 60 |
| FPS en móvil medio, calidad baja | 30 o más |
| Llamadas de dibujo | menos de 150 |
| Rehacer la malla de un trozo | menos de 4 ms |
| Carga inicial hasta `ready` | menos de 3 s en escritorio |
| Peso del build (gzip) | menos de 1 MB |

## Calidad gráfica

| | Baja | Alta |
|---|---|---|
| `pixelRatio` | 1 | `min(devicePixelRatio, 2)` |
| Sombras | no | sí, una luz direccional, mapa 2048 |
| Niebla | 60 m | 110 m |
| Antialias | no | sí |
| Partículas máximas | 150 | 600 |

Por defecto: baja en táctil, alta en escritorio. Cambia en ajustes.

## Publicación

GitHub Actions: en cada PR corre `check` y `e2e`. En cada push a `main`
construye y publica `dist/` en GitHub Pages. `vite.config.ts` usa
`base: '/Blockstruction/'`.
