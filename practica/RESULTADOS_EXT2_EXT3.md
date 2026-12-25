# Extensiones 2 y 3: datos comprobados

Planes generados con el Metric-FF del repositorio y comprobados con `valida.py`.
Los óptimos son exactos (`pareto.py`, fuerza bruta). Pérdida = Σ(3 − prioridad); mov. = combustible gastado.

## Extensión 2

| Escenario | Sin minimizar | Minimizando | Óptimo |
|---|---|---|---|
| 1 | 10 | 8 | 8 |
| 2 | 27 | 16 | 14 |
| 3 (nuevo) | 16 | 13 | 12 |

## Extensión 3 (pérdida / mov.)

| Escenario | Solo prioridad | Pesos 10:1 | Pesos 1:10 | Óptimo 10:1 | Óptimo 1:10 |
|---|---|---|---|---|---|
| 1 | 3 / 15 | 3 / 15 | 7 / 8 | 3 / 15 | 7 / 8 |
| 2 | 3 / 35 | 3 / 21 | 3 / 21 | 3 / 16 | 4 / 14 |
| 3 (nuevo) | 4 / 22 | 4 / 19 | 6 / 12 | 3 / 17 | 6 / 12 |

Mejores compromisos posibles (pérdida, mov.):
- Escenario 1: (3,15) (4,13) (5,11) (6,9) (7,8)
- Escenario 2: (3,16) (4,14)
- Escenario 3: (3,17) (4,15) (5,13) (6,12)

## Turnos entre rovers (límite de 60 s)

| Problema | Con turnos | Sin turnos |
|---|---|---|
| Ext. 2, esc. 1, minimizando | 8 mov., 172 estados | 8 mov., 448 estados |
| Ext. 2, esc. 2, minimizando, g + 3h | 16 mov., 0,1 s | sin plan en 60 s |
| Ext. 2, esc. 2, minimizando, g + 5h | 22 mov., 0,02 s | 21 mov., 18 s |
| Ext. 2, esc. 1, sin minimizar | 10 mov. | 8 mov. |
| Ext. 2, esc. 2, sin minimizar | 27 mov. | 22 mov. |
| Ext. 3, esc. 2, solo prioridad | 3 / 35 | sin plan |

## Fase de asignación (pérdida / mov.)

| Problema | Con `asignar` | Prioridad cobrada en `entregar` |
|---|---|---|
| Esc. 1, solo prioridad | 3 / 15 | 8 / 15 |
| Esc. 1, pesos 10:1 | 3 / 15 | 8 / 15 |
| Esc. 1, pesos 1:10 | 7 / 8 | 7 / 8 |
| Esc. 2, solo prioridad | 3 / 35 | 4 / 36 |
| Esc. 2, pesos 10:1 | 3 / 21 | 4 / 26 |

Con g + 2h, salvo la columna `asignar` del escenario 2 con pesos 10:1, que es con g + 7h, como hace `ejecutar_ff.sh`.

## Combustible insuficiente
Escenario 1 con 3 unidades por rover: Metric-FF responde que no hay plan; no hace entregas parciales.

## Cómo repetirlo
- Escenario 3: `python3 genera.py 8 8 2 7 3`
- Validar: `python3 valida.py ext3/problema1-prio.pddl trazas/ext3-problema1-prio.txt`
- Óptimos: `python3 pareto.py ext3/problema1-prio.pddl` (necesita gcc)
- Variantes: `METRICFF=/ruta/ff pruebas/ejecutar_pruebas.sh`
