# Blockstruction

Juego 3D de plataformas y exploración con voxels. Una esfera recoge voxels y los
usa como vida, munición y material para transformarse. Hecho en Godot 4.8 con
GDScript; se publica para Windows, Linux, Android y web.

**Jugar en el navegador:** https://ames89.github.io/Blockstruction/ (se actualiza con
cada push a `main` que pasa las pruebas).

## Abrirlo

1. Instala [Godot 4.8](https://godotengine.org/download) estándar (no .NET). En
   macOS, en `/Applications`. En Linux también sirve `tools/get_godot.sh`.
2. En Godot: Importar → `project.godot`. O desde la terminal: `tools/play.sh`.

## Comandos

Una vez por copia del repo, instala el formateador y el linter:

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install "gdtoolkit==4.*"
```

```bash
tools/check.sh                               # formato + lint + pruebas unitarias
tools/test.sh                                # unitarias + integración
tools/test.sh unit                           # solo una parte
tools/shot.sh res://levels/cap1/cap1.tscn tests/shots/cap1.png   # captura
tools/play.sh -- --fps --quality=low         # jugar con argumentos
tools/export_web.sh                          # versión web en export/web/
```

La primera vez, `tools/export_web.sh` baja 1.3 GB de plantillas de Godot y guarda solo
la de web. Para probar el resultado: `python3 -m http.server -d export/web` y abre
http://localhost:8000.

En una build de depuración, F1 abre la consola (`help` lista los comandos).

## Contribuir

Lee [`AGENTS.md`](AGENTS.md) y el [plan de construcción](docs/plan/README.md).
