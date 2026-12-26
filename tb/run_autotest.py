#!/usr/bin/env python3
"""
Uso: python3 run_autotest.py <modulo>
Ejecuta <modulo>_runner_cocotb.py, y extrae el <modulo>.vcd
"""

import shutil
import subprocess
import sys
from pathlib import Path
import os

os.environ["COCOTB_ANSI_OUTPUT"] = "1"


def main():
    if len(sys.argv) != 2:
        print(f"Uso: {Path(sys.argv[0]).name} <modulo>")
        sys.exit(1)

    modulo = sys.argv[1]

    # Directorio donde están los objetivos (autotest)
    base_dir = Path(__file__).parent / "autotest"
    runner = base_dir / f"{modulo}_runner_cocotb.py"
    sim_build = base_dir / "sim_build"

    # 1. Comprobar que existe el runner
    if not runner.is_file():
        print(f"Error: no se encuentra el runner correspondiente: {runner.name}")
        sys.exit(1)

    # 2. Ejecutar el runner (con cwd en autotest para que sim_build se cree ahí)
    print(f"Ejecutando {runner.name}...")
    print("-" * 40)
    resultado = subprocess.run([sys.executable, str(runner)], cwd=base_dir)
    print("-" * 40)
    if resultado.returncode != 0:
        print(f"Aviso: {runner.name} terminó con código {resultado.returncode}")

    # 3. Buscar <modulo>.vcd dentro de sim_build y copiarlo al nivel superior
    if not sim_build.is_dir():
        print("Error: no se generó el directorio sim_build.")
        sys.exit(1)

    vcd_encontrados = list(sim_build.rglob(f"{modulo}.vcd"))
    if not vcd_encontrados:
        print(f"Error: no se encontró {modulo}.vcd en {sim_build}")
        sys.exit(1)

    vcd_origen = vcd_encontrados[0]
    vcd_destino = base_dir / vcd_origen.name
    shutil.copy2(vcd_origen, vcd_destino)
    print(f"Obtenido {modulo}.vcd.")

    # 4. Eliminar sim_build y __pycache__
    shutil.rmtree(sim_build)
    print("Directorio sim_build eliminado.")
    shutil.rmtree(base_dir / "__pycache__")
    print("Directorio __pycache__ eliminado.")


if __name__ == "__main__":
    main()