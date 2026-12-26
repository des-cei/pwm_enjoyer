@REM  Ejecutable para regenerar el proyecto de Vivado
@REM  Autor: Alejandro Martínez Salgado
@REM  Fecha de creación: 02.12.2026

@echo off
setlocal
chcp 65001 >nul

set "ROOT=%~dp0"
set "BUILD=%ROOT%build"
set "ROOT_TCL=%ROOT%scripts"
set "VIVADO=C:\Xilinx\Vivado\2024.2\bin\vivado.bat"

REM ##################################################
REM ## Crear el proyecto si no existe
REM ##################################################
set "REGEN_PRJ=1"
if exist "%BUILD%" (
    choice /c YN /n /m "La carpeta build ya existe. ¿Regenerar el proyecto? [Y/N]: "
    if errorlevel 2 (
        set "REGEN_PRJ=0"
        echo Se conserva la carpeta build.
    ) else (
        set "REGEN_PRJ=1"
        rmdir /s /q "%BUILD%"
        echo Carpeta build borrada.
    )
)

REM ##################################################
REM ## Seleccionar tipo de proyecto
REM ##################################################
set "BUILD_DEBUG=false"
echo.
echo 1. Implementación
echo 2. Depuración
choice /c 12 /n /m "Seleccione una opción [1-2]: "
if errorlevel 2 (set "BUILD_DEBUG=true")

REM ##################################################
REM ## Generar output files
REM ##################################################
echo.
choice /c YN /n /m "¿Generar bitstream? [Y/N]: "
if errorlevel 2 (set "GEN_BIN=0") else (set "GEN_BIN=1")

if not exist "%BUILD%" mkdir "%BUILD%"

REM ##################################################
REM ## Secuencia de generación
REM ##################################################

REM Ruta con barras normales (Tcl interpreta "\" como escape)
set "SCRIPTS_TCL=%ROOT_TCL:\=/%"

REM Generar el script maestro que decide qué .tcl ejecutar
(
echo set root "%SCRIPTS_TCL%/.."
echo set regen_prj %REGEN_PRJ%
echo set build_debug "%BUILD_DEBUG%"
echo set gen_bin %GEN_BIN%
echo.
echo # Ejecuta un script pasandole un parametro por argv
echo proc source_args {file args} {
echo     global argv argc
echo     set argv $args
echo     set argc [llength $args]
echo     uplevel #0 [list source $file]
echo }
echo.
echo # 1. Crear el proyecto indicado
echo if {$regen_prj} {
echo     source_args "%SCRIPTS_TCL%/create_project.tcl" $build_debug
echo } else {
echo     # Abrir el proyecto
echo     open_project [lindex [glob ./*/*.xpr] 0]
echo }
echo.
echo # 2. Generar bitstream si se ha pedido
echo if {$gen_bin} {
echo     source_args "%SCRIPTS_TCL%/gen_output_files.tcl" $build_debug
echo }
echo # 3. Cerrar diseño, proyecto y salir
echo close_design
echo close_project
echo exit
) > "%BUILD%\run_all.tcl"

REM Ejecutar Vivado en modo batch desde la carpeta build
cd /d "%BUILD%"
call "%VIVADO%" -mode batch -source run_all.tcl
if errorlevel 1 (
    echo ERROR: la ejecución de Vivado ha fallado.
    exit /b 1
)

echo Proceso terminado. Proyecto en "%BUILD%"
endlocal