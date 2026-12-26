#!/usr/bin/env bash
# Script para lanzar en WSL y ejecutar un autotest de cocotb un número N de veces seguido.
# Se guarda un log de las salidas
# Uso: ./repetir_run_autotest.sh

# Número de ejecuciones
N=20
# Módulo a ejecutar
MODULO="pwm_top"
# Comando
COMANDO="python3 run_autotest.py ${MODULO}"
# Carpeta de logs
DIR_LOGS="./autotest/logs"
# Detención en el primer fallo
PARAR_EN_FALLO=false


mkdir -p "$DIR_LOGS"

# Carpeta con marca de tiempo + última palabra del comando
TS=$(date +%Y%m%d_%H%M%S)
DIR_RUN="$DIR_LOGS/${TS}_${MODULO}"
mkdir -p "$DIR_RUN"

RESUMEN="$DIR_RUN/resumen.txt"
fallos=0
ejecuciones_fallidas=()

echo "Comando : $COMANDO"   | tee "$RESUMEN"
echo "Repeticiones: $N"     | tee -a "$RESUMEN"
echo "Logs en : $DIR_RUN"   | tee -a "$RESUMEN"
echo "----------------------------------------" | tee -a "$RESUMEN"

for ((i = 1; i <= N; i++)); do
    LOG="$DIR_RUN/run_${i}.log"

    # tee muestra la salida por pantalla y la guarda en el log
    bash -c "$COMANDO" 2>&1 | tee "$LOG"
    codigo=${PIPESTATUS[0]}

    if [ "$codigo" -eq 0 ]; then
        echo "[$i/$N] OK    (seed $i)" | tee -a "$RESUMEN"
    else
        echo "[$i/$N] FALLO (seed $i, código $codigo) -> $LOG" | tee -a "$RESUMEN"
        ((fallos++))
        ejecuciones_fallidas+=("$i")
        if [ "$PARAR_EN_FALLO" = true ]; then
            echo "Detenido en el primer fallo." | tee -a "$RESUMEN"
            break
        fi
    fi
    echo " "
done

echo " "
echo "----------------------------------------" | tee -a "$RESUMEN"
echo "Correctas: $((N - fallos)) | Fallidas: $fallos" | tee -a "$RESUMEN"
if [ "$fallos" -gt 0 ]; then
    echo "Ejecuciones fallidas: ${ejecuciones_fallidas[*]}" | tee -a "$RESUMEN"
fi

[ "$fallos" -eq 0 ]