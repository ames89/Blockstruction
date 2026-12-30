# Reglas del mapa

Vienen de los fallos corregidos en T14 (detalle en el historial de git). Las
medidas finales están en [`03-mapa.md`](03-mapa.md).

## Reglas generales

Están en `tests/unit/test_cap1_rules.gd`, para que un cambio futuro del mapa no
repita estos fallos.

| Regla | Qué comprueba |
|---|---|
| G1 | Toda columna de `x 1..SIZE_X-2, z 1..126` tiene suelo a la altura de su zona o está sobre un volumen de muerte |
| G2 | Ningún edificio toca un camino, salvo en sus puertas |
| G3 | De toda cueva o zanja se sale: hay un recorrido con pasos de 1 bloque y 2 de aire encima |
| G4 | Todo punto de control tiene 3×3 bloques de suelo plano y 2 de aire, fuera de todo trigger de pelea |
| G5 | Lo obligatorio no se rodea: sin la zanja, el pozo o la arena, no hay camino a pie entre los dos lados |

G5 se prueba con una búsqueda en anchura sobre la cuadrícula: celdas donde cabe la
esfera, pasos de 1 bloque hacia arriba y cualquier caída.
