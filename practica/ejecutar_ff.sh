#!/bin/bash
# Resuelve todos los problemas con Fast Forward / Metric-FF y guarda las trazas.
# Uso: FF=/ruta/ff METRICFF=/ruta/metric-ff OPT="-O" ./ejecutar_ff.sh
# OPT: opciones de optimizacion de vuestra version (ejecutad Metric-FF sin argumentos para verlas)
# PESOS: pesos de la busqueda g + 3h en la ext2 (por defecto Metric-FF usa g + 5h, que mira menos el coste)
cd "$(dirname "$0")"; mkdir -p trazas
FF=${FF:-ff}; METRICFF=${METRICFF:-metric-ff}; OPT=${OPT--O}; LIMITE=${LIMITE:-300}; PESOS=${PESOS--g 1 -h 3}
for d in basico ext1 ext2 ext3; do for p in $d/problema*.pddl; do
  n=$(basename "$p" .pddl); bin=$METRICFF; o=""
  [ $d = basico ] && bin=$FF
  grep -q ":metric" "$p" && o=$OPT
  [ $d = ext2 ] && [ -n "$o" ] && o="$o $PESOS"
  echo "== $d/$n"
  timeout "$LIMITE" "$bin" $o -o $d/dominio.pddl -f "$p" > "trazas/$d-$n.txt" 2>&1
  grep -q "found legal plan" "trazas/$d-$n.txt" && echo "   plan encontrado" || echo "   SIN PLAN: mirad trazas/$d-$n.txt"
done; done
