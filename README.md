# Blockstruction

Juego 3D de plataformas y exploración con voxels. Una esfera recoge voxels y los
usa como vida, munición y material para transformarse. Hecho en Godot 4.8 con
GDScript; se publica para Windows, Linux y Android.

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
tools/shot.sh res://src/main.tscn tests/shots/main.png   # captura
tools/play.sh -- --fps --quality=low         # jugar con argumentos
```

En una build de depuración, F1 abre la consola (`help` lista los comandos).

## Contribuir

Lee [`AGENTS.md`](AGENTS.md) y el [plan de construcción](docs/plan/README.md).
