# Guía para agentes — Blockstruction

Lee este archivo completo antes de tocar código. Es corto a propósito.

## Qué es esto

Blockstruction es un juego 3D de plataformas y exploración con voxels. Una esfera
recoge voxels y los usa como vida, munición y material para transformarse.

Es el juego final, hecho en **Godot 4.8 con GDScript**. No es un prototipo.

- Diseño (fuente de verdad del juego): https://claude.ai/artifact/AqRqWAhxW4gSifbT8ee4eC
- Historia: https://claude.ai/artifact/NMqFkjtGradeFWEE1hTEDe
- Plan de construcción: [`docs/plan/README.md`](docs/plan/README.md)

No necesitas leer los dos documentos de arriba para hacer una tarea. El plan ya
copió todo lo necesario. Úsalos solo si el plan no responde tu duda. Si el
diseño y el plan dicen cosas distintas, manda el plan (por ejemplo, el diseño
todavía habla de un prototipo en Three.js: eso ya no aplica).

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
6. Corre `tools/check.sh` y `tools/test.sh`. Los dos deben pasar.
7. Marca la tarea `hecha` en `estado.md`, agrega lo aprendido a
   `aprendizajes.md` y abre un PR con la plantilla de abajo.

## Reglas fijas

- **Idioma:** código, nombres de archivos y comentarios en inglés. Textos que ve
  el jugador, documentos y PRs en español.
- **GDScript tipado siempre.** Sin variables ni funciones sin tipo.
- **Números:** todo valor ajustable vive en `src/core/cfg.gd`, con el nombre y
  el valor que da `docs/plan/capitulo-1/02-valores.md`. Nunca pongas un número
  mágico en otro archivo. Si cambias un valor, cambia también `02-valores.md` y
  dilo en el PR.
- **Textos del jugador:** viven en `levels/cap1/texts.gd`. Copia los textos de
  `04-historia.md` tal cual.
- **Lógica pura aparte:** las reglas del juego van en scripts que no extienden
  `Node` (marcados "pura" en la arquitectura). Los nodos solo leen entrada,
  llaman a esa lógica y dibujan. Así se prueba rápido.
- **Física a 60 Hz.** La lógica va en `_physics_process`. Aleatoriedad solo con
  `src/core/rng.gd` (con semilla). Nunca `randf()` global.
- **Dependencias:** solo las de `01-arquitectura.md`. Para agregar otra, justifícala
  en el PR.
- **No edites `addons/gut/`.**
- **No rompas el juego:** `main` siempre debe abrir y ser jugable.
- **No desactives ni saltes pruebas** para que pasen.
- **Tamaño de PR:** una tarea por PR. Si una tarea te queda grande, divídela en
  subtareas `TNNa`, `TNNb` en `estado.md` y haz la primera.

## Antes de empezar: ¿ya existe `tools/`?

La carpeta `tools/` y los scripts de abajo **todavía no existen** al inicio. Los
crea la tarea T00. Si `tools/` no está, tu tarea es T00: hazla primero.

## Dónde corre Godot

Los scripts de `tools/` buscan Godot en este orden y usan el primero que
encuentren:

1. La variable `GODOT` (ruta al ejecutable).
2. `godot` en el `PATH`.
3. En macOS: `/Applications/Godot.app/Contents/MacOS/Godot`.
4. `.godot-bin/Godot_v4.8-stable_linux.x86_64` (lo baja `tools/get_godot.sh`).

| Dónde trabajas | Qué hacer una vez |
|---|---|
| Mac (Intel o Apple Silicon) | Instala Godot 4.8 estándar (no .NET) en `/Applications`. Crea el virtualenv (abajo). No uses `get_godot.sh` |
| Linux o la nube de Claude Code | `tools/get_godot.sh` y crea el virtualenv (abajo) |
| Windows | Usa WSL y sigue la fila de Linux, o define `GODOT` |

`gdtoolkit` (`gdlint` y `gdformat`) va en un virtualenv del repo, una vez por
copia. No uses `pip3` fuera del virtualenv: macOS lo bloquea.

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install "gdtoolkit==4.*"
```

Antes de la primera prueba en una copia nueva del repo, importa el proyecto una
vez: `tools/test.sh` lo hace solo.
`tools/play.sh` y `tools/shot.sh` también lo hacen, solo si algo cambió desde la
última vez (por ejemplo, tras un `git pull`).

## Comandos (existen desde T00)

```bash
tools/check.sh           # formato + lint + pruebas unitarias
tools/test.sh            # unitarias + integración
tools/shot.sh <escena> <salida.png> [args]   # captura real
tools/play.sh -- --cp=CP1                    # jugar desde un punto de control
tools/export_web.sh                          # versión web en export/web/
```

En cada terminal nueva, corre `source .venv/bin/activate` antes de
`tools/check.sh`, para que encuentre `gdlint` y `gdformat`.

En Mac, `tools/shot.sh` abre una ventana un momento y saca la captura. En Linux
sin pantalla usa `xvfb-run`.

`tools/test.sh` falla si la salida de GUT tiene `FAILED`, `ERROR` o
`SCRIPT ERROR`, porque Godot headless a veces termina con código 0 aunque algo
falló. No confíes solo en el código de salida.

También puedes abrir el proyecto en el editor de Godot (Importar →
`project.godot`) para mirar escenas. Los agentes no necesitan el editor.

## Plantilla de PR

```
## Tarea
TNN — nombre (enlace al archivo de la tarea)

## Qué hice
- ...

## Valores que cambié (si alguno)
- NOMBRE: antes → después, por qué

## Cómo probarlo
- correr con `-- --cp=CP1`, hacer ...

## Criterios de aceptación
- [x] cada criterio de la tarea, marcado
```
