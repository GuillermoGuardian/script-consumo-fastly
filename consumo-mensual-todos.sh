#!/usr/bin/env bash
#
# Consumo mensual de requests y ancho de banda de TODOS los servicios Fastly.
# Usa el CLI de Fastly (token ya configurado en `fastly auth` o FASTLY_API_TOKEN).
# Genera un CSV: servicio,service_id,tipo,mes,requests,bandwidth_gb
#
# Uso:
#   ./consumo-mensual-todos.sh [YYYY-MM] [archivo.csv]
#
# Ejemplos:
#   ./consumo-mensual-todos.sh                       # mes actual -> consumo-YYYY-MM.csv
#   ./consumo-mensual-todos.sh 2026-06               # junio 2026
#   ./consumo-mensual-todos.sh 2026-06 reporte.csv   # salida a reporte.csv

set -euo pipefail

MONTH="${1:-$(date +%Y-%m)}"                 # mes por defecto: actual (YYYY-MM)
OUT="${2:-consumo-${MONTH}.csv}"             # CSV de salida

# Rango [from, to) — sintaxis de `date` para macOS/BSD.
# En Linux: TO=$(date -d "${MONTH}-01 +1 month" +%Y-%m-%dT%H:%M:%SZ)
FROM="${MONTH}-01T00:00:00Z"
TO=$(date -j -v+1m -f "%Y-%m-%d %H:%M:%S" "${MONTH}-01 00:00:00" +%Y-%m-%dT%H:%M:%SZ)

echo "Periodo: ${FROM} -> ${TO}"
echo "Salida : ${OUT}"
echo ""

# Cabecera del CSV.
echo "servicio,service_id,tipo,mes,requests,bandwidth_gb" > "${OUT}"

TOTAL_REQ=0
TOTAL_BW=0     # en bytes

# Recorremos cada servicio (Name<TAB>ServiceID<TAB>Type).
while IFS=$'\t' read -r NAME SID TYPE; do
  # Una sola llamada trae requests + bandwidth (bytes) por día; sumamos ambos.
  read -r REQ BW < <(fastly stats historical \
          --service-id="${SID}" \
          --from="${FROM}" \
          --to="${TO}" \
          --by=day \
          --json 2>/dev/null \
        | jq -s -r '"\(map(.requests) | add // 0) \(map(.bandwidth) | add // 0)"' 2>/dev/null || echo "0 0")
  REQ="${REQ:-0}"; BW="${BW:-0}"

  # Bytes -> GB (base 1e9) con 3 decimales.
  GB=$(awk -v b="${BW}" 'BEGIN { printf "%.3f", b/1e9 }')

  # Escapamos el nombre entre comillas por si trae comas.
  printf '"%s",%s,%s,%s,%s,%s\n' "${NAME}" "${SID}" "${TYPE}" "${MONTH}" "${REQ}" "${GB}" >> "${OUT}"
  printf '  %-45s %12d req  %10s GB\n' "${NAME}" "${REQ}" "${GB}"

  TOTAL_REQ=$(( TOTAL_REQ + REQ ))
  TOTAL_BW=$(( TOTAL_BW + BW ))
done < <(fastly service list --json | jq -r '.[] | [.Name, .ServiceID, .Type] | @tsv')

TOTAL_GB=$(awk -v b="${TOTAL_BW}" 'BEGIN { printf "%.3f", b/1e9 }')

echo ""
printf 'TOTAL de la cuenta (%s): %'"'"'d requests  |  %s GB\n' "${MONTH}" "${TOTAL_REQ}" "${TOTAL_GB}"
echo "CSV generado: ${OUT}"
