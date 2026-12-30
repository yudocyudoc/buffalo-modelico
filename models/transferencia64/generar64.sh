#!/usr/bin/env bash
# SDSC es exclusivamente el mundo externo. No importa funciones del simulador al investigador.
set -euo pipefail
W=$(realpath -m "$1"); mkdir -p "$W"
rev=49ad843eb1aaacb8ca28b7ef7ac3e12532cb8a48
if [ ! -d "$W/sdsc/.git" ]; then
  git init -q "$W/sdsc"
  git -C "$W/sdsc" fetch -q --depth 1 https://github.com/yudocyudoc/SDSC.git "$rev"
  git -C "$W/sdsc" checkout --detach FETCH_HEAD
fi
test "$(git -C "$W/sdsc" rev-parse HEAD)" = "$rev"
cd "$W/sdsc"
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
  out="$W/publico/$caso"
  if [ -f "$out/PREFIJO_OK" ]; then (cd "$out" && sha256sum -c PREFIJO_OK); continue; fi
  mkdir -p "$out"
  # Generar el mundo original y luego extender SOLO la fecha fin; misma semilla y calentamiento.
  python -m sdsc.generar "casos/$caso.json"
  mkdir -p "$W/original/$caso"
  cp datos/"$caso"/{pos,canales,comandas,salon,conteo,turnos,muestra}.csv "$W/original/$caso/"
  sed -E 's/("fin"[[:space:]]*:[[:space:]]*)"2024-12-31"/\1"2025-12-31"/' "casos/$caso.json" > "$W/extendido-$caso.json"
  grep -Eq '"fin"[[:space:]]*:[[:space:]]*"2025-12-31"' "$W/extendido-$caso.json"
  python -m sdsc.generar "$W/extendido-$caso.json"
  for tabla in pos canales comandas salon conteo turnos muestra; do
    col=1; [ "$tabla" != pos ] || col=2; [ "$tabla" != comandas ] || col=3
    awk -F, -v c="$col" 'NR==1 || $c ~ /^2024-/' "datos/$caso/$tabla.csv" > "$W/prefijo.csv"
    cmp -s "$W/original/$caso/$tabla.csv" "$W/prefijo.csv" || { echo "ERROR prefijo $caso/$tabla"; exit 1; }
    cp "datos/$caso/$tabla.csv" "$out/"
  done
  (cd "$out" && sha256sum *.csv > PREFIJO_OK)
  echo "PREFIJO64_OK $caso (7 fuentes)"
  rm -rf "$W/original/$caso" "datos/$caso" "verdad/$caso" "$W/extendido-$caso.json"
done
rm -f "$W/prefijo.csv"
