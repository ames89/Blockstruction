# Guía para agentes — Blockstruction

Lee este archivo completo antes de tocar código. Es corto a propósito.

## Qué es esto

Blockstruction es un juego 3D de plataformas y exploración con voxels. Una esfera
recoge voxels y los usa como vida, munición y material para transformarse.

- Diseño (fuente de verdad del juego): https://claude.ai/artifact/AqRqWAhxW4gSifbT8ee4eC
- Historia: https://claude.ai/artifact/NMqFkjtGradeFWEE1hTEDe
- Plan de construcción: [`docs/plan/README.md`](docs/plan/README.md)

No necesitas leer los dos documentos de arriba para hacer una tarea. El plan ya
copió todo lo necesario. Úsalos solo si el plan no responde tu duda.

## Cómo trabajar una tarea

1. Abre [`docs/plan/estado.md`](docs/plan/estado.md). Toma la primera tarea en
   estado `pendiente` cuyas dependencias estén en `hecha`. Si otro agente ya la
   marcó `en curso`, toma otra.
2. Lee, en este orden:
   - el archivo de tu tarea en `docs/plan/capitulo-1/tareas/`;
   - [`docs/plan/capitulo-1/01-arquitectura.md`](docs/plan/capitulo-1/01-arquitectura.md);
   - las secciones de `02-valores.md`, `03-mapa.md` o `04-historia.md` que tu tarea cite;
   - [`docs/plan/aprendizajes.md`](docs/plan/aprendizajes.md).
3. Crea una rama `cap1/TNN-nombre-corto` (ejemplo: `cap1/T02-movimiento`).
4. Marca la tarea `en curso` en `estado.md` en tu primer commit.
5. Implementa **solo** lo que pide la tarea. Si crees que falta algo, no lo
   inventes: anótalo en `aprendizajes.md` y sigue.
6. Corre `npm run check` y `npm run e2e`. Las dos deben pasar.
7. Marca la tarea `hecha` en `estado.md`, agrega lo aprendido a
   `aprendizajes.md` y abre un PR con la plantilla de abajo.

## Reglas fijas

- **Idioma:** código, nombres de archivos y comentarios en inglés. Textos que ve
  el jugador, documentos y PRs en español.
- **Números:** todo valor ajustable vive en `src/core/config.ts`, con el nombre y
  el valor que da `docs/plan/capitulo-1/02-valores.md`. Nunca pongas un número
  mágico en otro archivo. Si cambias un valor, cambia también `02-valores.md` y
  dilo en el PR.
- **Textos del jugador:** viven en `src/levels/cap1/texts.ts`. Copia los textos
  de `04-historia.md` tal cual.
- **Lógica separada del dibujo:** nada en `src/core/` ni `src/game/` importa
  `three`. Solo `src/render/` y `src/ui/` dibujan. Así la lógica se prueba en
  Node y se puede pasar a Godot después.
- **Simulación determinista:** paso fijo de 1/60 s. Aleatoriedad solo con
  `src/core/rng.ts` (con semilla). Nunca `Math.random()` en lógica.
- **Dependencias:** solo las de `01-arquitectura.md`. Para agregar otra, justifícala
  en el PR.
- **No rompas el juego:** `main` siempre debe cargar y ser jugable.
- **No desactives ni saltes pruebas** para que pasen.
- **Tamaño de PR:** una tarea por PR. Si una tarea te queda grande, divídela en
  subtareas `TNNa`, `TNNb` en `estado.md` y haz la primera.

## Comandos

```bash
npm install          # instalar
npm run dev          # servidor local (http://localhost:5173)
npm run check        # tipos + lint + pruebas unitarias
npm run e2e          # pruebas de navegador (Playwright)
npm run build        # build de producción en dist/
```

En la nube de Claude Code, Chromium ya está instalado. No corras
`playwright install`. Pasa `--trace off` a Playwright salvo que depures.

## Plantilla de PR

```
## Tarea
TNN — nombre (enlace al archivo de la tarea)

## Qué hice
- ...

## Valores que cambié (si alguno)
- NOMBRE: antes → después, por qué

## Cómo probarlo
- npm run dev, abrir ?debug=1&cp=CP1, hacer ...

## Criterios de aceptación
- [x] cada criterio de la tarea, marcado
```
