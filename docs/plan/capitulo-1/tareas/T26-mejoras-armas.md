# T26 — Mejoras de armas con voxels raros

**Depende de:** T13, T19, T25.

## Objetivo

Los élites sueltan voxels raros. En una terminal se gastan para subir un arma
hasta nivel 3: más daño, ventana de parry más amplia o menos desgaste.

## Reglas

- Morir devuelve al punto de control. Niveles, voxels raros ganados y armas
  desbloqueadas no se pierden (se guardan).
- Los voxels raros no son vida ni munición: van aparte de la bolsa.
- Se guardan al recogerlos, sin esperar a un punto de control, junto con la
  marca del élite muerto. Así morir no los pierde ni los duplica.
- El jefe también suelta, para capítulos siguientes.

## Pasos

1. Propón en `02-valores.md` cuántos voxels raros da cada élite, el costo de cada
   nivel y el efecto. Dilo en el PR.
2. Lógica pura con pruebas, guardado y menú en la terminal.

## Criterios de aceptación

- [ ] Unitaria: subir de nivel gasta lo justo y no pasa de 3.
- [ ] Unitaria: morir y cargar conserva niveles y voxels raros.
- [ ] Integración: matar un élite, mejorar en la terminal y ver el efecto.
