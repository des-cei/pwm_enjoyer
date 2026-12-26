import json
import random
import time
import threading
import os
import sys
import mapa_reg as mr

# ── Configuración ──────────────────────────────────────────────
DIRECTORIO_SALIDA = "./"
NOMBRE_ARCHIVO = "gen_entradas.json"
INTERVALO_SEGUNDOS = 5
# ───────────────────────────────────────────────────────────────

parar = threading.Event()


def generar_entradas() -> list[dict]:
    """Genera entre 1 y 11 pares reg/val con valores aleatorios."""
    num_entradas = random.randint(1, 11)
    # Usamos un set para evitar registros duplicados
    registros = random.sample(range(0x00, 0x100), num_entradas)
    entradas = [
        {
            "reg": f"0x{reg:02X}",
            "val": f"0x{random.randint(0x00000000, 0xFFFFFFFF):08X}",
        }
        for reg in registros
    ]
    # Meto una probababilidad de generar SHUTDOWN como medio para finalizar el programa
    if random.random() < 0.1:
        entradas[-1] = {"reg": f"0x{mr.REG_CONTROL:02X}", "val": f"0x{mr.SHUTDOWN:02X}"}
        print("Bingo!")
    return entradas


def escribir_json():
    """Escribe el archivo entradas.json en el directorio configurado."""
    os.makedirs(DIRECTORIO_SALIDA, exist_ok=True)
    ruta = os.path.join(DIRECTORIO_SALIDA, NOMBRE_ARCHIVO)
    datos = generar_entradas()
    lineas = [json.dumps(entrada, separators=(", ", ": ")) for entrada in datos]
    contenido = "[\n" + ",\n".join(f"  {l}" for l in lineas) + "\n]"
    with open(ruta, "w", encoding="utf-8") as f:
        f.write(contenido)
    print(f"[{time.strftime('%H:%M:%S')}] {NOMBRE_ARCHIVO} escrito ({len(datos)} entradas) → {ruta}")


def bucle_escritura():
    """Escribe inmediatamente y luego cada INTERVALO_SEGUNDOS hasta que se pare."""
    while not parar.is_set():
        escribir_json()
        # Espera el intervalo en tramos de 1 s para reaccionar rápido a la parada
        for _ in range(INTERVALO_SEGUNDOS):
            if parar.is_set():
                break
            time.sleep(1)


def escuchar_teclado():
    """Espera a que el usuario pulse S (+ Enter) para detener el script."""
    print("Script en marcha. Pulsa  S + Enter  para detener.\n")
    while True:
        try:
            tecla = input().strip().upper()
        except EOFError:
            break
        if tecla == "S":
            print("\nDeteniendo el script…")
            parar.set()
            break


if __name__ == "__main__":
    # Hilo de escritura periódica
    hilo = threading.Thread(target=bucle_escritura, daemon=True)
    hilo.start()

    # El hilo principal escucha el teclado
    escuchar_teclado()

    hilo.join()
    print("Script detenido. ¡Hasta luego!")
    sys.exit(0)