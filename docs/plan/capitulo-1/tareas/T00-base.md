# T00 — Base del repo, bucle de juego y CI

**Depende de:** nada. **Lee:** `01-arquitectura.md` completo.

## Objetivo

Un proyecto Vite + TypeScript que abre una página con un cielo, un piso plano de
prueba y un contador de FPS en modo depuración. Con pruebas y CI funcionando.

## Pasos

1. `npm init`, instala las dependencias de `01-arquitectura.md`. `package.json`
   con `"type": "module"` y los scripts `dev`, `build`, `preview`, `check`, `e2e`.
2. `tsconfig.json`: `strict`, `noUncheckedIndexedAccess`, `target: ES2022`,
   `moduleResolution: bundler`.
3. `eslint.config.js` con `typescript-eslint` recomendado y una regla
   `no-restricted-imports` que prohíba importar `three` desde `src/core`,
   `src/world` y `src/game`.
4. `vite.config.ts` con `base: '/Blockstruction/'`.
5. Crea las carpetas de `01-arquitectura.md` con un `index.ts` vacío donde haga falta.
6. `src/core/config.ts`: copia **todas** las tablas de `02-valores.md` como
   objetos `as const`. Esto se hace ahora, una vez, para que las demás tareas no
   lo tengan que hacer.
7. `src/core/rng.ts` (mulberry32 con `next()`, `range(a, b)`, `int(a, b)`),
   `src/core/math.ts`, `src/core/events.ts` (con la lista de eventos de la
   arquitectura), `src/core/types.ts`.
8. `src/game/loop.ts`: paso fijo con acumulador, máximo 5 pasos, `pause()`,
   `resume()`, `timeScale`. Probado en unitarias con un reloj falso.
9. `src/render/renderer.ts`: escena con cielo degradado (#9fc4e8 arriba a
   #e8d9c0 en el horizonte), luz ambiental + direccional, niebla según calidad,
   un plano gris de 64 × 64 para probar. Se adapta al tamaño de la ventana.
10. `src/debug/hooks.ts`: `window.__game` con `ready`, `step`, `resume`, `events`,
    `fps`. El resto de funciones existen pero lanzan `not implemented`.
11. `src/main.ts`: lee los parámetros de URL de la arquitectura.
12. `index.html`: canvas a pantalla completa, `<div id="ui">` encima, meta
    viewport para móvil (`user-scalable=no`), sin márgenes, fondo negro.
13. `.github/workflows/ci.yml`: en PR y push corre `npm ci`, `npm run check`,
    `npx playwright install --with-deps chromium`, `npm run e2e`.
14. `.github/workflows/pages.yml`: en push a `main`, `npm ci && npm run build` y
    publica `dist/` con `actions/deploy-pages`.
15. `.gitignore`: `node_modules`, `dist`, `tests/e2e/shots`, `test-results`,
    `playwright-report`.
16. `playwright.config.ts`: un proyecto Chromium escritorio (1280×720) y uno
    móvil (`devices['Pixel 7']`). `webServer` con `vite preview --port 4173`.

## Criterios de aceptación

- [ ] `npm run check` pasa con al menos una prueba del bucle (5 pasos máximo,
      acumulador correcto, `timeScale` aplicado).
- [ ] `npm run e2e` abre la página, espera `__game.ready === true`, comprueba que
      no hay errores en consola y que `__game.step(60)` avanza 60 pasos.
- [ ] Importar `three` desde `src/core` hace fallar el lint (pruébalo y quítalo).
- [ ] `config.ts` tiene todas las constantes de `02-valores.md`.
- [ ] El README del repo explica en 10 líneas qué es y cómo correrlo.

## Fuera de alcance

Mundo de bloques, jugador, controles. Solo el esqueleto.

## Nota para Angel

Para que GitHub Pages funcione, hay que activarlo una vez en
Settings → Pages → Source: GitHub Actions.
