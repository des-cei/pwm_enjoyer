#!/usr/bin/env bash
set -eo pipefail

VITIS_WIN="${VITIS_WIN:-C:\Xilinx\Vitis\2024.2}"      # ruta de Windows
CMD=/mnt/c/Windows/System32/cmd.exe
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ejecuta una herramienta de Vitis (Windows) en la carpeta del script
vitis_win() {
    (cd "$SCRIPT_DIR" && "$CMD" /c call "$VITIS_WIN\\settings64.bat" '&&' "$@" < /dev/null)
}

rm -rf "$SCRIPT_DIR/ws"      # ¡borra el workspace anterior!
vitis_win vitis -s build_ws.py

# Abrir la GUI
vitis_win vitis -w ws