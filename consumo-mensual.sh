#!/usr/bin/env bash
#
# Consumo mensual de requests de un servicio Fastly (CDN).
# Usa el CLI de Fastly (toma el token ya configurado en `fastly auth`
# o la variable de entorno FASTLY_API_TOKEN).
#
# Uso:
#   ./consumo-mensual.sh <SERVICE_ID> [YYYY-MM]
#
# Ejemplos:
#   ./consumo-mensual.sh j7A6BKuxBI8eVewWIvDC47            # mes actual
#   ./consumo-mensual.sh j7A6BKuxBI8eVewWIvDC47 2026-06   # junio 2026

set -euo pipefail

SERVICE_ID="${1:?Falta el SERVICE_ID. Uso: $0 <SERVICE_ID> [YYYY-MM]}"
MONTH="${2:-$(date +%Y-%m)}"        # por defecto, mes actual (YYYY-MM)

# Primer día del mes y primer día del mes siguiente (rango [from, to)).
# En macOS/BSD `date` usa -v; ajusta si corres en Linux (ver nota abajo).
FROM="${MONTH}-01T00:00:00Z"
TO=$(date -j -v+1m -f "%Y-%m-%d %H:%M:%S" "${MONTH}-01 00:00:00" +%Y-%m-%dT%H:%M:%SZ)

echo "Servicio : ${SERVICE_ID}"
echo "Periodo  : ${FROM}  ->  ${TO}"

# Pedimos el campo 'requests' con resolución diaria y sumamos.
TOTAL=$(fastly stats historical \
          --service-id="${SERVICE_ID}" \
          --field=requests \
          --from="${FROM}" \
          --to="${TO}" \
          --by=day \
          --json \
        | jq -s 'map(.requests) | add // 0')

printf "Total requests del mes: %'d\n" "${TOTAL}"
