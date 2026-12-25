#!/bin/bash
# Compara el modelo entregado con variantes sin turnos o sin fase de asignacion.
# Uso: METRICFF=/ruta/metric-ff ./ejecutar_pruebas.sh   (LIMITE en segundos por problema, 60 por defecto)
cd "$(dirname "$0")"; mkdir -p trazas
METRICFF=${METRICFF:-metric-ff}; LIMITE=${LIMITE:-60}
for p in *-problema*.pddl; do
  n=$(basename "$p" .pddl); o=""
  if grep -q ":metric" "$p"; then case $n in ext2*) o="-O -g 1 -h 3";; *) o="-O -g 1 -h 2";; esac; fi
  timeout "$LIMITE" "$METRICFF" $o -o "${n%-problema*}.pddl" -f "$p" > "trazas/$n.txt" 2>&1
  python3 ../valida.py "$p" "trazas/$n.txt"
done
