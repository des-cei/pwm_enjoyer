#!/bin/bash
set -e

# USER : -------------------------------------
# 1. Crear a mano BASE_DIR
# 2. Copiar en BASE_DIR/inputs
#   - lab_script.sh
#   - u-boot-xlnx_xilinx-v2022.1_pynq-z1.patch
#   - El .xsa
#   - El .bin
# 3. Definir rutas
PLATF_NAME="lab5_hw"
BASE_DIR_UBU="/home/user/Desktop/lab5"
BASE_DIR_WSL="/home/ajmsalgado/TFM/lab5"
VITIS_WS_DIR_UBU="/home/user/Desktop/lab5/WS"
VITIS_WS_DIR_WSL="/mnt/c/Users/ajmsalgado/SynologyDrive/Universidad/TFM/pwm_enjoyer/vitis/ws"
FILE_XSA="pwm_enjoyer_bd_wrapper.xsa"
FILE_BIT="pwm_enjoyer_bd_wrapper.bit"
# 4. Guardar y ejectuar este script desde BASE_DIR
#   >> bash lab_script.sh
# * ------------------------------------------
VITIS_WS_WIN="C:${VITIS_WS_DIR_WSL:6}"

# Seleccionar SO
echo "Accesos a Linux:"
echo "[1] Ubuntu"
echo "[2] WSL"
echo ""
sistema=0
while [ $sistema -lt 1 -o $sistema -gt 2 ]
do
    read -p "Selecciona el acceso a Linux actual: " sistema
    echo ""
    if [ $sistema -lt 1 -o $sistema -gt 2 ]
    then
        echo "Selección no válida."
    fi
done

if [ $sistema -eq 1 ]
then
    BASE_DIR=$BASE_DIR_UBU
    VITIS_WS=$VITIS_WS_DIR_UBU
else
    BASE_DIR=$BASE_DIR_WSL
    VITIS_WS=$VITIS_WS_DIR_WSL
    echo "Asegurarse de que $FILE_XSA está en $VITIS_WS_WIN/../bin"
fi

# 1.0 Create files
echo ""
echo "#############################################"
echo "1.0 Create files"
echo "#############################################" 
cd "$BASE_DIR"
mkdir -p "$BASE_DIR/Design/vivado"
mkdir -p "$BASE_DIR/SD"
mkdir -p "$BASE_DIR/WS"
mkdir -p "$BASE_DIR/dts"
if [ -f "$BASE_DIR/inputs/$FILE_XSA" ]
then
    cp "$BASE_DIR/inputs/$FILE_XSA" "$BASE_DIR/Design/vivado"
    cp "$BASE_DIR/inputs/$FILE_BIT" "$BASE_DIR/Design/vivado"
    echo "Done."
elif [ ! -f "$BASE_DIR/Design/vivado/$FILE_XSA" ]
then
    echo "Falta $FILE_XSA o $FILE_BIT."
    exit
else
    echo "Done."
fi

# 1.1 Downloading/Copying the needed files
echo ""
echo "#############################################"
echo "1.1 Downloading/Copying the needed files"
echo "#############################################" 
cp "$BASE_DIR/inputs/u-boot-xlnx_xilinx-v2022.1_pynq-z1_mod.patch" "$BASE_DIR/u-boot-xlnx_xilinx-v2022.1_pynq-z1_mod.patch"
if [ -d "$BASE_DIR/linux-xlnx" ] && [ "$(ls -A "$BASE_DIR/linux-xlnx")" ]
then
    echo "$BASE_DIR/linux-xlnx ya existe."
else
    git clone https://github.com/xilinx/linux-xlnx.git      # Linux kernel
    cd linux-xlnx && git checkout xilinx-v2022.2 && cd ..   # Checkout fixed version (Linux kernel)
fi
if [ -d "$BASE_DIR/u-boot-xlnx" ] && [ "$(ls -A "$BASE_DIR/u-boot-xlnx")" ]
then
    echo "$BASE_DIR/u-boot-xlnx ya existe."
else
    git clone https://github.com/xilinx/u-boot-xlnx.git     # U-Boot Second Stage BootLoader (SSBL)
    # cd u-boot-xlnx && git checkout xilinx-v2022.2 && git apply ../u-boot-xlnx_xilinx-v2022.1_pynq-z1.patch && cd .. # Checkout fixed version and apply custom patch (U-Boot)
    cd u-boot-xlnx && git checkout xilinx-v2024.2 && git apply ../u-boot-xlnx_xilinx-v2022.1_pynq-z1_mod.patch && cd .. # Checkout fixed version and apply custom patch (U-Boot)
fi
echo "Done."

# 1.2 Prepare the environment
echo ""
echo "#############################################"
echo "1.2 Prepare the environment"
echo "#############################################" 
export CROSS_COMPILE=arm-linux-gnueabihf-
if [ $sistema -eq 1 ]
then
    source /tools/Xilinx/Vivado/2024.2/settings64.sh
fi
echo "Done."

# 1.3 Create the Basic Vivado Project
echo ""
echo "#############################################"
echo "1.3 Create the Basic Vivado Project"
echo "#############################################" 
# [...]
echo "$FILE_XSA y $FILE_BIT generados anteriormente."
cp "$BASE_DIR/Design/vivado/$FILE_BIT" "$BASE_DIR/SD"
echo "Done."

# 1.4 Create the FSBL with the VITIS IDE
echo ""
echo "#############################################"
echo "1.4 Create the FSBL with the VITIS IDE"
echo "#############################################" 
echo ">> Abrir Vitis y el Workspace $VITIS_WS."
echo ">> Generar un proyecto de plataforma llamado '$PLATF_NAME', con el $FILE_XSA y en Linux."
read -p ">> Cuando se haya hecho el build de la plataforma, pulsar ENTER para continuar..."
cp "$VITIS_WS/$PLATF_NAME/zynq_fsbl/build/fsbl.elf" "$BASE_DIR/SD"
if [ -f "$BASE_DIR/SD/fsbl.elf" ]
then
    echo "fsbl.elf copiado en $BASE_DIR/SD."
    echo "Done."
else
    echo "Error al copiar el fsbl.elf en $BASE_DIR/SD."
    exit
fi

# 1.5 Build the U-Boot
echo ""
echo "#############################################"
echo "1.5 Build the U-Boot"
echo "#############################################" 
cd u-boot-xlnx
export DEVICE_TREE=zynq-pynq-z1                 # Set device tree configuration for U-Boot
export PATH="$BASE_DIR/u-boot-xlnx/tools":$PATH # Add U-Boot tools to path to generate later the Linux Kernel Image
make xilinx_zynq_virt_defconfig
make -j $(nproc)
cp u-boot.elf "$BASE_DIR/SD"
cd ..
if [ -f "$BASE_DIR/SD/u-boot.elf" ]
then
    echo "u-boot.elf copiado en $BASE_DIR/SD."
    echo "Done."
else
    echo "Error al copiar el u-boot.elf en $BASE_DIR/SD."
    exit
fi

# 1.6 Build device tree blob
echo ""
echo "#############################################"
echo "1.6 Build device tree blob"
echo "#############################################" 
# APLICAR LOS CAMBIOS DEL PATCH
echo ">> Abrir Vitis y el Workspace $VITIS_WS."
echo ">> Abrir una consola XSCT."
echo ">> Escribir: createdts -hw "$BASE_DIR/Design/vivado/$FILE_XSA" -out DT -platform-name mydevice -git-branch xlnx_rel_v2024.2 -compile"
read -p ">> Cuando haya finalizado, pulsar ENTER para continuar..."
cp "$BASE_DIR/dts/mydevice/ps7_cortexa9_0/device_tree_domain/bsp/system.dtb" "$BASE_DIR/SD"
if [ -f "$BASE_DIR/SD/system.dtb" ]
then
    echo "system.dtb copiado en $BASE_DIR/SD."
    echo "Done."
else
    echo "Error al copiar el system.dtb en $BASE_DIR/SD."
    exit
fi

# 1.7 Build Linux kernel
echo ""
echo "#############################################"
echo "1.7 Build Linux kernel"
echo "#############################################"
export ARCH=arm
cd linux-xlnx
make xilinx_zynq_defconfig
# make menuconfig # Review current kernel config
make UIMAGE_LOADADDR=0x8000 uImage -j $(nproc)
cp "$BASE_DIR/linux-xlnx/arch/arm/boot/uImage" "$BASE_DIR/SD/"
cd ..
# ERROR
if [ -f "$BASE_DIR/SD/uImage" ]
then
    echo "uImage copiado en $BASE_DIR/SD."
    echo "Done."
else
    echo "Error al copiar el uImage en $BASE_DIR/SD."
    exit
fi

# 1.8 Create the boot image
echo ""
echo "#############################################"
echo "1.8 Create the boot image"
echo "#############################################"
echo ">> Abrir Vitis y el Workspace $VITIS_WS."
echo ">> Pestaña Vitis > Create Boot Image > Zynq."
echo ">> Seleccionar: Create a new BIF file."
if [ $sistema -eq 1 ]
then
    echo ">> Seleccionar: Output BIF File Path: $BASE_DIR/SD/lab5.bif"
else
    echo ">> Seleccionar: Output BIF File Path: $VITIS_WS_WIN/../lab5.bif"
    cp "$VITIS_WS_WIN/../lab5.bif" "$BASE_DIR/SD"
fi


