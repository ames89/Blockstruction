# T24 — Pausa e instrucciones

**Depende de:** T03. **Lee:** `02-valores.md` (MENU).

## Objetivo

Que el botón de pausa funcione y que haya una pantalla que explique cómo jugar
(pedido de Angel, 2026-12-25). Adelanta una parte de T11.

## Pasos

1. `src/ui/modal_screen.gd`: base de las pantallas que tapan el juego. Al abrir pausa
   el árbol, muestra el ratón y pone el foco; al cerrar lo deshace.
2. `src/ui/pause_menu.tscn`: **Seguir** y **Cómo jugar**. Se abre con `pause`.
3. `src/ui/help_screen.tscn`: controles del dispositivo en uso (táctil, teclado o
   mando). Se abre desde la pausa y desde el menú web. Textos en
   `src/ui/help_texts.gd`.

## Criterios de aceptación

- [x] Integración: tocar «II» detiene el juego y «Seguir» lo reanuda.
- [x] Integración: pausar suelta todos los dedos.
- [x] Integración: cerrar las instrucciones vuelve a la pausa.
- [x] Integración: las instrucciones caben en la pantalla, vertical y horizontal.

## Fuera de alcance

Ajustes, volver al punto de control, salir al título y sonido (T11).
