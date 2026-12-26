#!/usr/bin/env bash
#  Ejecutable para regenerar el proyecto de Vivado
#  Autor: Alejandro Martínez Salgado
#  Fecha de creación: 02.12.2026

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$ROOT/build"
ROOT_TCL="$ROOT/scripts"
VIVADO="/tools/Xilinx/Vivado/2024.2/bin/vivado"

# Equivalente a "choice": repite hasta que se pulse una tecla válida
choice() {
    local opciones="$1" tecla
    printf '%s' "$2"
    while true; do
        read -r -s -n 1 tecla || exit 1
        tecla="${tecla^^}"
        [[ -n "$tecla" && "$opciones" == *"$tecla"* ]] && break
    done
    echo "$tecla"
    REPLY="$tecla"
}

##################################################
## Crear el proyecto si no existe
##################################################
REGEN_PRJ=1
if [[ -d "$BUILD" ]]; then
    choice YN "La carpeta build ya existe. ¿Regenerar el proyecto? [Y/N]: "
    if [[ "$REPLY" == "N" ]]; then
        REGEN_PRJ=0
        echo "Se conserva la carpeta build."
    else
        REGEN_PRJ=1
        rm -rf "$BUILD"
        echo "Carpeta build borrada."
    fi
fi

##################################################
## Seleccionar tipo de proyecto
##################################################
BUILD_DEBUG=false
echo
echo "1. Implementación"
echo "2. Depuración"
choice 12 "Seleccione una opción [1-2]: "
if [[ "$REPLY" == "2" ]]; then BUILD_DEBUG=true; fi

##################################################
## Generar output files
##################################################
echo
choice YN "¿Generar bitstream? [Y/N]: "
if [[ "$REPLY" == "N" ]]; then GEN_BIN=0; else GEN_BIN=1; fi

mkdir -p "$BUILD"

##################################################
## Secuencia de generación
##################################################

# Generar el script maestro que decide qué .tcl ejecutar
cat > "$BUILD/run_all.tcl" << EOF
set root "$ROOT_TCL/.."
set regen_prj $REGEN_PRJ
set build_debug "$BUILD_DEBUG"
set gen_bin $GEN_BIN

# Ejecuta un script pasandole un parametro por argv
proc source_args {file args} {
    global argv argc
    set argv \$args
    set argc [llength \$args]
    uplevel #0 [list source \$file]
}

# 1. Crear el proyecto indicado
if {\$regen_prj} {
    source_args "$ROOT_TCL/create_project.tcl" \$build_debug
} else {
    # Abrir el proyecto
    open_project [lindex [glob ./*/*.xpr] 0]
}

# 2. Generar bitstream si se ha pedido
if {\$gen_bin} {
    source_args "$ROOT_TCL/gen_output_files.tcl" \$build_debug
}
# 3. Cerrar diseño, proyecto y salir
close_design
close_project
exit
EOF

# Ejecutar Vivado en modo batch desde la carpeta build
cd "$BUILD" || exit 1
if ! "$VIVADO" -mode batch -source run_all.tcl; then
    echo "ERROR: la ejecución de Vivado ha fallado."
    exit 1
fi

echo "Proceso terminado. Proyecto en \"$BUILD\""