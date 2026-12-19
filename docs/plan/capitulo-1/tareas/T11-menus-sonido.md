# T11 — Menús, ajustes y sonido

**Depende de:** T04. Se puede hacer en paralelo con T05 a T10.

## Objetivo

El juego se ve terminado: título, pausa, ajustes y efectos de sonido.

## Pasos

1. Título: "BLOCKSTRUCTION" con letras hechas de cubos (DOM/CSS o canvas), fondo
   con el cráter de Z0 y la Aguja a lo lejos (cámara girando lento). Botones:
   **Continuar** (si hay guardado), **Nueva partida** (pide confirmar si hay
   guardado), **Ajustes**.
2. Pausa (Esc/P/botón): **Seguir**, **Inventario** (de T09), **Mapa**,
   **Ajustes**, **Volver al punto de control**, **Salir al título**.
3. Ajustes (se guardan en `blockstruction.settings.v1`): calidad (baja/alta),
   sensibilidad de cámara (0.5× a 2×), invertir eje Y, volumen de efectos (0 a
   100), tamaño de botones táctiles (80 % a 130 %), mostrar FPS.
4. `src/audio/sfx.ts`: WebAudio sin archivos. Un sintetizador simple
   (oscilador + envolvente + ruido + filtro) y estos efectos, cada uno con su
   receta en el código: salto, dash, salto de pared, aterrizaje (según velocidad),
   golpe al suelo, romper bloque (según tipo: tierra sordo, cristal agudo, metal
   chispa), recoger voxel (tono que sube si recoges varios seguidos), recibir
   daño, morir, punto de control, abrir alas, viento al planear (ruido filtrado
   en bucle), golpe de bastón, bastón roto, golpe a enemigo, enemigo muere,
   disparo de torreta, chillido del ave, estática de radio, golpe sísmico.
   Escucha el bus de eventos. Se activa con el primer toque o tecla (regla de
   los navegadores).
5. Ambiente: viento suave en bucle en exteriores; nada más (sin música).
6. Pantalla de carga mínima mientras se construye el nivel.

## Criterios de aceptación

- [ ] e2e: Nueva partida → juego; Esc → pausa; Salir al título → título; Continuar
      vuelve al último punto de control.
- [ ] e2e: cambiar calidad a baja cambia `pixelRatio` a 1 sin recargar.
- [ ] Con `?mute=1` no se crea el `AudioContext`.
- [ ] Ningún efecto pasa de 0.5 s salvo el viento y el golpe sísmico.
- [ ] Menús usables con teclado, ratón, táctil y mando.

## Fuera de alcance

Música, voces, idiomas además del español.
