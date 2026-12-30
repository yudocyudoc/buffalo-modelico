#!/usr/bin/env bash
# SDSC es el mundo externo; solo se solicita una fuente administrativa/operativa adicional.
set -euo pipefail
TRANS=$(realpath "$1"); BASE=$(realpath -m "$2"); W=$(realpath -m "$3")
bash "$TRANS/generar64.sh" "$BASE"
mkdir -p "$W/publico"
cd "$BASE/sdsc"
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 out="$W/publico/$caso"; mkdir -p "$out"
 if [ -f "$out/OBS_M01_OK" ]; then (cd "$out" && sha256sum -c OBS_M01_OK); continue; fi
 # Preservar exactamente la agenda anterior de muestras y banqueta.
 jq '.fin="2025-12-31" | .barrio as $b | .barrio.agenda=[
 {tabla:"banqueta",inicio:"2024-01-01",fin:"2025-12-31",desde:0,hasta:24},
 {tabla:"muestra",inicio:"2024-01-01",fin:"2025-12-31",desde:$b.desde,hasta:$b.hasta},
 {tabla:"observacion",inicio:"2024-01-01",fin:"2024-01-31",desde:7,hasta:20},
 {tabla:"observacion",inicio:"2025-01-01",fin:"2025-01-31",desde:7,hasta:20}]' "casos/$caso.json" > "$W/$caso.json"
 python -m sdsc.generar "$W/$caso.json"
 for tabla in pos canales comandas salon conteo turnos muestra; do
   cmp -s "datos/$caso/$tabla.csv" "$BASE/publico/$caso/$tabla.csv" || { echo "ERROR medicion altera $caso/$tabla"; exit 1; }
   cp "datos/$caso/$tabla.csv" "$out/"
 done
 for tabla in sensor observacion; do cp "datos/$caso/$tabla.csv" "$out/"; done
 test "$(wc -l < "$out/observacion.csv")" -gt 1
 (cd "$out" && sha256sum *.csv > OBS_M01_OK)
 echo "MEDICION_M01_OK $caso: 7 fuentes preservadas"
 rm -rf "datos/$caso" "verdad/$caso" "$W/$caso.json"
done
