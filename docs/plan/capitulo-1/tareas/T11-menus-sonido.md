# T11 — Menús, ajustes, sonido y exportar

**Depende de:** T04. Se puede hacer en paralelo con T05 a T10.

## Objetivo

El juego se ve terminado: título, pausa, ajustes, efectos de sonido y builds
para PC y Android.

## Pasos

1. `src/ui/title.tscn`: "BLOCKSTRUCTION" con letras hechas de cubos (3D o
   `Control`), fondo con el cráter de Z0 y la Aguja (cámara girando lento).
   Botones: **Continuar** (si hay guardado), **Nueva partida** (pide confirmar si
   hay guardado), **Ajustes**, **Salir** (solo en PC). Pasa a ser la escena
   principal, también en web: borra `src/ui/scene_menu.*`, su prueba y
   `run/main_scene.web` de `project.godot`. En web tampoco hay **Salir**.
2. `src/ui/pause_menu.tscn` (Esc / P / Start / botón): **Seguir**,
   **Inventario** (de T09c), **Mapa**, **Ajustes**, **Volver al punto de
   control**, **Salir al título**. Pausa con `get_tree().paused`. Ya existe con
   **Seguir** y **Cómo jugar** (T24): agrega lo que falta.
3. `src/ui/settings.tscn` (se guarda en `user://settings.cfg` con `ConfigFile`):
   calidad (baja / alta, ver `01-arquitectura.md`), sensibilidad de cámara (0.5×
   a 2×), invertir eje Y, volumen de efectos (0 a 100), tamaño de botones
   táctiles (80 % a 130 %), mostrar FPS, pantalla completa (PC).
4. `src/ui/theme.tres`: un tema para todos los menús (fuente por defecto de
   Godot, botones con bordes de 2 px, colores del juego).
5. `src/audio/sfx.gd`: sonidos sin archivos. Al iniciar genera cada efecto como
   `AudioStreamWAV` (PCM 16 bits, 22050 Hz) con un sintetizador simple
   (oscilador + envolvente + ruido + filtro). Una receta por efecto en el código:
   salto, dash, salto de pared, aterrizaje (según velocidad), golpe al suelo,
   romper bloque (tierra sordo, cristal agudo, metal chispa), recoger voxel (tono
   que sube si recoges varios seguidos), daño, morir, punto de control, abrir
   alas, viento al planear (bucle), golpe de bastón, bastón roto, golpe a
   enemigo, enemigo muere, disparo de torreta, chillido del ave, estática de
   radio, golpe sísmico. Escucha `EventBus`. Bus de audio "SFX" con volumen de
   ajustes. Con `--mute`, volumen 0.
6. Ambiente: viento suave en bucle en exteriores. Sin música.
7. Pantalla de carga mientras se arman los trozos.
8. `export_presets.cfg` (ya tiene Web): agrega Windows, Linux y Android (arm64). Íconos simples
   generados (cubo con esfera).
9. `.github/workflows/export.yml`: al crear un tag `v*` (o a mano con
   `workflow_dispatch`), baja Godot y las plantillas de exportación 4.8,
   exporta las tres y sube los archivos como artefactos del workflow. Android
   en modo debug (sin firma de tienda).

## Criterios de aceptación

- [ ] Integración: Nueva partida → nivel; `pause` → menú; Salir al título →
      título; Continuar vuelve al último punto de control.
- [ ] Integración: cambiar calidad a baja apaga sombras sin reiniciar.
- [ ] Ningún efecto pasa de 0.5 s salvo el viento y el golpe sísmico.
- [ ] Menús usables con teclado, ratón, táctil y mando (foco visible).
- [ ] La versión web abre el título y se puede jugar.
- [ ] El workflow de exportar corre a mano y produce los tres archivos.

## Fuera de alcance

Música, voces, otros idiomas, consolas, firma para tiendas.

## Nota para Angel

Para publicar en Google Play o la App Store hace falta firmar las builds con
tus cuentas. Eso queda para más adelante.
