# Consumo mensual de Fastly

Scripts en Bash para consultar el **consumo mensual de requests y ancho de banda**
de servicios de CDN en [Fastly](https://www.fastly.com/), usando el CLI oficial de
Fastly y la [Historical Stats API](https://www.fastly.com/documentation/reference/api/metrics-stats/historical-stats).

Incluye dos utilidades:

| Script | Qué hace |
| --- | --- |
| `consumo-mensual.sh` | Consumo de **un** servicio en un mes dado. |
| `consumo-mensual-todos.sh` | Recorre **todos** los servicios de la cuenta y exporta un CSV con requests y ancho de banda. |

## Requisitos

- **[Fastly CLI](https://www.fastly.com/documentation/reference/cli/)** instalado y autenticado.
  - Instalación en macOS: `brew install fastly/tap/fastly`
  - Autenticación: `fastly auth login` (o define la variable `FASTLY_API_TOKEN`).
- **[jq](https://jqlang.github.io/jq/)** para procesar el JSON de la API.
  - Instalación en macOS: `brew install jq`
- Utilidades estándar de Unix: `bash`, `awk`, `date`.

> **Nota:** Los scripts **no contienen ningún token**. Toman las credenciales que
> ya tienes configuradas en el CLI de Fastly (`fastly auth`) o de la variable de
> entorno `FASTLY_API_TOKEN`. Nunca escribas tu token dentro de estos archivos.

## Uso

### Un solo servicio

```bash
./consumo-mensual.sh <SERVICE_ID> [YYYY-MM]
```

Ejemplos:

```bash
./consumo-mensual.sh j7A6BKuxBI8eVewWIvDC47            # mes actual
./consumo-mensual.sh j7A6BKuxBI8eVewWIvDC47 2026-06    # junio de 2026
```

### Todos los servicios (exporta CSV)

```bash
./consumo-mensual-todos.sh [YYYY-MM] [archivo.csv]
```

Ejemplos:

```bash
./consumo-mensual-todos.sh                       # mes actual -> consumo-YYYY-MM.csv
./consumo-mensual-todos.sh 2026-06               # junio de 2026
./consumo-mensual-todos.sh 2026-06 reporte.csv   # salida a un archivo específico
```

El CSV generado tiene las columnas:

```
servicio,service_id,tipo,mes,requests,bandwidth_gb
```

## ¿Cómo funciona?

Ambos scripts consultan el endpoint de estadísticas históricas de Fastly:

```
GET /stats/service/{service_id}
```

a través del comando `fastly stats historical`, pidiendo los datos con resolución
diaria (`--by=day`) dentro del rango del mes solicitado y sumando los campos
`requests` y `bandwidth` (bytes, convertidos a GB en base 1e9).

## Compatibilidad de fechas

Los scripts usan la sintaxis de `date` de **macOS/BSD** (`date -j -v+1m`). Si los
ejecutas en **Linux**, sustituye la línea que calcula `TO` por:

```bash
TO=$(date -d "${MONTH}-01 +1 month" +%Y-%m-%dT%H:%M:%SZ)
```

## Software de terceros

Este proyecto es solo un conjunto de scripts que orquestan herramientas de
software libre; no incluye ni redistribuye su código. Las herramientas que utiliza
se distribuyen bajo las siguientes licencias:

| Software | Licencia | Proyecto |
| --- | --- | --- |
| Fastly CLI | Apache License 2.0 | <https://github.com/fastly/cli> |
| jq | Licencia MIT (permisiva) | <https://github.com/jqlang/jq> |

Cada herramienta conserva su propia licencia y derechos de autor; consulta sus
repositorios para los términos completos.

## Licencia

Este proyecto se publica bajo la **Licencia MIT**. Consulta el archivo
[`LICENSE`](./LICENSE) para el texto completo.
