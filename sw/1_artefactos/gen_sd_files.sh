#!/usr/bin/env bash
#
# gen_sd_files.sh  (colocar en sw/1_artefactos)
# Genera u-boot.elf, fsbl.elf, pl.dtsi, boot.bin y zynq-pynq-z1.dtb
#
# Uso:  ./gen_sd_files.sh
#       Se ejecuta desde WSL y usa el Vitis instalado en Windows.
#       VITIS_WIN='D:\Xilinx\Vitis\2024.2' ./gen_sd_files.sh

set -eo pipefail

VITIS_WIN="${VITIS_WIN:-C:\Xilinx\Vitis\2024.2}"      # ruta de Windows
CMD=/mnt/c/Windows/System32/cmd.exe

ART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$ART_DIR/../../bin"
# Carpeta temporal junto al script (el proyecto debe estar en un disco de Windows)
BUILD_DIR="$ART_DIR/strela_sd_build"
SD_DIR="$ART_DIR/copiar_en_sd"

XSA="$BIN_DIR/pwm_enjoyer_bd_wrapper.xsa"
# El .bit puede llamarse de cualquier forma, pero solo puede haber uno en bin/
shopt -s nullglob
bits=("$BIN_DIR"/*.bit)
shopt -u nullglob
BITSTREAM="${bits[0]:-$BIN_DIR/<nombre>.bit}"
IMG="$ART_DIR/noble-pynq_strela_260217.img"
UBOOT_IMG="$ART_DIR/u-boot.img"
DTS="$ART_DIR/zynq-pynq-z1.dts"

info()  { echo -e "\n\033[1;34m==> $*\033[0m"; }
error() { echo -e "\033[1;31mERROR: $*\033[0m" >&2; }
die()   { error "$*"; exit 1; }
trap 'error "fallo en la línea $LINENO: $BASH_COMMAND"' ERR

# ------------------------------------------------------------------- Menú
limpiar() {
    info "Limpiando ficheros generados"
    cd "$ART_DIR"
    # Devuelve el .dts a su contenido original
    if [[ -f "$DTS.orig" ]]; then
        mv -f "$DTS.orig" "$DTS"
        echo "  $(basename "$DTS") restaurado"
    fi
    rm -rf -- "$BUILD_DIR" "$SD_DIR" _build
    rm -f -- u-boot-nodtb.bin u-boot.dtb u-boot.bin u-boot.o u-boot.elf \
             fsbl.elf pl.dtsi boot.bin zynq-pynq-z1.dtb
    echo "  Contenido actual:"
    ls -A
}

echo "1) Limpiar"
echo "2) Generar artefactos"
read -rp "Elige una opción [1-2]: " opcion
case "$opcion" in
    1) limpiar; exit 0 ;;
    2) ;;
    *) die "opción no válida: $opcion" ;;
esac

# ---------------------------------------------------------------- 1. Ficheros
info "1/7 Comprobando ficheros de entrada"
missing=0
for f in "$BITSTREAM" "$XSA" "$IMG" "$UBOOT_IMG" "$DTS"; do
    if [[ -f "$f" ]]; then
        echo "  OK     $f"
    else
        error "falta el fichero $f"
        missing=1
    fi
done
(( missing == 0 )) || die "faltan ficheros de entrada."
(( ${#bits[@]} == 1 )) || die "hay varios .bit en $BIN_DIR, deja solo uno."

# ------------------------------------------------------------- Dependencias
ensure_pkg() {
    if dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"; then
        echo "  $1 ya instalado"
    else
        echo "  Instalando $1..."
        sudo apt-get install -y "$1"
    fi
}
info "Comprobando paquetes"
ensure_pkg u-boot-tools              # dumpimage
ensure_pkg binutils-arm-linux-gnueabihf
ensure_pkg device-tree-compiler
ensure_pkg python3

# -------------------------------------------------------------- 2. u-boot.elf
info "2/7 Generando u-boot.elf"
cd "$ART_DIR"
dumpimage -T flat_dt -p 0 -o u-boot-nodtb.bin u-boot.img
dumpimage -T flat_dt -p 1 -o u-boot.dtb u-boot.img
cat u-boot-nodtb.bin u-boot.dtb > u-boot.bin
arm-linux-gnueabihf-objcopy -I binary -O elf32-littlearm -B arm \
    --rename-section .data=.text,alloc,load,code,contents u-boot.bin u-boot.o
arm-linux-gnueabihf-ld -Ttext=0x04000000 -e 0x04000000 u-boot.o -o u-boot.elf

# ------------------------------------------------- 3. Plataforma con Vitis
info "3/7 Creando la plataforma Linux con Vitis 2024.2"
[[ -x "$CMD" ]] || die "no se puede ejecutar cmd.exe (¿estás en WSL?)."
[[ -f "$(wslpath -u "$VITIS_WIN")/settings64.bat" ]] \
    || die "no existe $VITIS_WIN\\settings64.bat (define VITIS_WIN)."

# Ejecuta una herramienta de Vitis (Windows) dentro de BUILD_DIR
vitis_win() {
    (cd "$BUILD_DIR" && "$CMD" /c call "$VITIS_WIN\\settings64.bat" '&&' "$@" < /dev/null)
}

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/ws"
cp "$XSA" "$BUILD_DIR/project.xsa"
rm -f fsbl.elf pl.dtsi boot.bin

cat > "$BUILD_DIR/create_platform.py" << 'EOF'
import os
import sys
import vitis

client = vitis.create_client()
try:
    client.set_workspace(path=os.path.abspath("ws"))
    platform = client.create_platform_component(
        name="pynq_platform",
        hw_design=os.path.abspath("project.xsa"),
        os="linux",
        cpu="ps7_cortexa9",
        domain_name="linux_a9",
        generate_dtb=True,
    )
    platform.build()
except Exception as exc:
    print(f"ERROR en Vitis: {exc}")
    sys.exit(1)
finally:
    vitis.dispose()
EOF

vitis_win vitis -s create_platform.py

extract() {   # extract <nombre>: copia a 1_artefactos el fichero generado
    local found
    found="$(find "$BUILD_DIR/ws" -type f -name "$1" | sort | head -n 1)"
    [[ -n "$found" ]] || die "Vitis no ha generado $1 (revisa $BUILD_DIR/ws)."
    cp "$found" "$ART_DIR/$1"
    echo "  $1 <- $found"
}
extract fsbl.elf
extract pl.dtsi

# ---------------------------------------------------------------- 4. boot.bin
info "4/7 Generando boot.bin"

cp "$BITSTREAM" "$BUILD_DIR/project.bit"
cp fsbl.elf u-boot.elf "$BUILD_DIR/"
cat > "$BUILD_DIR/boot.bif" << 'EOF'
the_ROM_image:
{
    [bootloader] fsbl.elf
    project.bit
    u-boot.elf
}
EOF
vitis_win bootgen -arch zynq -image boot.bif -o boot.bin -w on
cp "$BUILD_DIR/boot.bin" "$ART_DIR/boot.bin"

# ------------------------------------------------------------ 5. Device tree
info "5/7 Copiando PWM_ENJOYER_AXI de pl.dtsi a zynq-pynq-z1.dts"
[[ -f "$DTS.orig" ]] || cp "$DTS" "$DTS.orig"

python3 - "$ART_DIR/pl.dtsi" "$DTS" << 'EOF'
import re
import sys
import textwrap

NODE = re.compile(
    r"^[ \t]*(?:[\w-]+:\s*)*PWM_ENJOYER_AXI[\w-]*(?:@[0-9a-fA-F]+)?\s*\{",
    re.M | re.I)
AMBA = re.compile(r"(?<![\w-])&?amba_pl(?:@[0-9a-fA-F]+)?\s*\{")

def mask(text):
    """Oculta comentarios y cadenas (misma longitud) para contar llaves."""
    return re.sub(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/',
                  lambda m: re.sub(r"[^\n]", " ", m.group()), text, flags=re.S)

def closing(masked, start):
    depth = 0
    for i in range(masked.index("{", start), len(masked)):
        depth += {"{": 1, "}": -1}.get(masked[i], 0)
        if depth == 0:
            return i
    sys.exit("ERROR: llaves desbalanceadas")

def nodes_in_amba(text):
    """Devuelve (posición del cierre de amba_pl, [(inicio, fin) de cada nodo])."""
    m = mask(text)
    first_end, spans = None, []
    for amba in AMBA.finditer(m):
        end = closing(m, amba.start())
        first_end = end if first_end is None else first_end
        for node in NODE.finditer(m, amba.end(), end):
            stop = closing(m, node.start()) + 1
            stop = m.index(";", stop) + 1
            spans.append((node.start(), stop))
    return first_end, spans

src = open(sys.argv[1]).read()
dst = open(sys.argv[2]).read()

_, found = nodes_in_amba(src)
if not found:
    sys.exit("ERROR: no se encuentra PWM_ENJOYER_AXI dentro de amba_pl en pl.dtsi")

nodes = []
for a, b in found:
    node = textwrap.dedent(src[a:b].expandtabs(8)).strip()
    node, n = re.subn(r"\bcompatible\s*=[^;]*;",
                      'compatible = "generic-uio";', node)
    if n == 0:
        node = node.replace("{", '{\n        compatible = "generic-uio";', 1)
    nodes.append(node)

# Si ya estaba (ejecución anterior), se sustituye
_, old = nodes_in_amba(dst)
for a, b in reversed(old):
    dst = dst[:a].rstrip(" \t\n") + "\n" + dst[b:].lstrip("\n")

end, _ = nodes_in_amba(dst)
if end is None:
    sys.exit("ERROR: el .dts no tiene ningún nodo amba_pl")

line = dst.rfind("\n", 0, end) + 1
block = "".join(textwrap.indent(n, "\t\t") + "\n" for n in nodes)
open(sys.argv[2], "w").write(dst[:line] + block + dst[line:])
print(f"  {len(nodes)} nodo(s) copiado(s):")
print(block)
EOF

# -------------------------------------------------------------------- 6. DTB
info "6/7 Compilando zynq-pynq-z1.dtb"
dtc -I dts -O dtb -@ -o zynq-pynq-z1.dtb "$DTS"

# --------------------------------------------------------------- 7. Copia SD
info "7/7 Preparando copiar_en_sd"
mkdir -p "$SD_DIR"
cp boot.bin zynq-pynq-z1.dtb "$SD_DIR/"
ls -lh "$SD_DIR"

info "Terminado. Copia el contenido de $SD_DIR en la SD."