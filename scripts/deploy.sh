#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
    echo "Uso: $0 <IP_DEL_ROKU> <CONTRASENA_DEV_ROKU>"
    echo "Ejemplo: $0 192.168.1.45 mi_clave_roku"
    exit 1
fi

ROKU_IP="$1"
ROKU_PASS="$2"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZIP_FILE="$ROOT_DIR/dist/DWxtream.zip"

if [[ ! -f "$ZIP_FILE" ]]; then
    echo "Generando $ZIP_FILE..."
    bash "$ROOT_DIR/scripts/package.sh"
fi

echo "Volviendo al Home de Roku ($ROKU_IP)..."
curl -s -d '' "http://${ROKU_IP}:8060/keypress/Home" >/dev/null || true

echo "Subiendo DWxtream.zip a http://${ROKU_IP}/plugin_install ..."
RESPONSE=$(curl --silent --show-error --anyauth -u "rokudev:${ROKU_PASS}" \
    -F "mysubmit=Install" \
    -F "archive=@${ZIP_FILE}" \
    "http://${ROKU_IP}/plugin_install")

if echo "$RESPONSE" | grep -qi "Install Success\|Identical to previous version"; then
    echo "Instalacion exitosa en Roku (${ROKU_IP}). La app DWxtream deberia abrirse automaticamente."
else
    echo "Respuesta del Roku:"
    echo "$RESPONSE" | grep -iE "color=|Install|Error|Fail" | head -n 10 || true
    exit 1
fi
