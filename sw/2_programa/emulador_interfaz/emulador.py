import json
import tkinter as tk
from tkinter import ttk, messagebox
from pathlib import Path
import mapa_reg as rg
import paramiko
import sys

# En el .exe, el JSON debe crearse junto al ejecutable y no en una carpeta temporal
if getattr(sys, "frozen", False):
    __file__ = sys.executable

MIN_ESTADOS = 2
MAX_ESTADOS = 128
MAX_VALOR = 0x01FF_FFFF
COLUMNAS = 5  # Estados por fila
CONFIGURAR, APLICAR, APAGAR, SHUTDOWN, LIMPIAR = 1, 2, 3, 4, 5
JSON_FILENAME = "entradas.json"
HOST = "192.168.2.1"
USUARIO = "strela"
CLAVE = "strela"
DIR_REMOTO = "/home/strela/"



comandos = []

def procesar(direcciones, polaridad, n_estados, estados, control):
    """Genera y acumula los pares Registro - Dato"""
    comandos.append((rg.REG_DIRECCIONES, direcciones))
    if control ==  CONFIGURAR:
        comandos.append((rg.REG_CONTROL, rg.CONFIGURAR))
        comandos.append((rg.REG_N_ADDR, n_estados))
        comandos.append((rg.REG_INIT_POL, polaridad))
        for estado in estados:
            comandos.append((rg.REG_WR_DATA, estado))
            comandos.append((rg.REG_WR_DATA_VALID, 1))
        comandos.append((rg.REG_CONTROL, 0))
    elif control == APLICAR:
        comandos.append((rg.REG_CONTROL, rg.APLICAR))
    elif control == APAGAR:
        comandos.append((rg.REG_CONTROL, rg.APAGAR))
    elif control == SHUTDOWN:
        comandos.append((rg.REG_CONTROL, rg.SHUTDOWN))
    for i, (reg, val) in enumerate(comandos):
        if isinstance(reg, int):  # los ya formateados no se tocan
            comandos[i] = ("0x" + f"{reg:08X}"[-2:], "0x" + f"{val:08X}")
    print(comandos)


def parsear_json ():
    """Crea el archivo "entradas.json" con la estructura esperada: { "reg": "0x00", "val": "0x00000000" }"""
    if not comandos:
        print("No hay comandos que parsear.")
        return
    salida = [{"reg": reg, "val": val} for reg, val in comandos]
    ruta = Path(__file__).with_name(JSON_FILENAME)
    lineas = ",\n".join("  " + json.dumps(cmd) for cmd in salida)
    with open(ruta, "w", encoding="utf-8") as f:
        f.write(f"[\n{lineas}\n]\n")
    print(f"{ruta} generado.")
    return ruta


def conectar_ssh():
    """Abre la conexión SSH con la tarjeta y la devuelve."""
    ssh = paramiko.SSHClient()
    ssh.load_system_host_keys()  # usa tu known_hosts
    try:
        ssh.connect(HOST, username=USUARIO, password=CLAVE, timeout=5, look_for_keys=False, allow_agent=False)
    except Exception:
        ssh.close()
        raise
    ssh.get_transport().set_keepalive(30)  # evita cortes por inactividad
    return ssh


class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Panel de control")
        self.geometry("820x640")
        self.minsize(760, 520)
        self.ssh = None
        self._crear_modulos()
        self._crear_polaridad()
        # Control se coloca antes que Estados para que nunca quede oculto
        self._crear_control()
        self._crear_estados()

        self.protocol("WM_DELETE_WINDOW", self.cerrar)
        self.after(2000, self._vigilar_conexion)

    # ---------- Conexión ----------
    def conectar(self):
        self._mostrar_estado("conectando")
        self.update_idletasks()  # pinta el estado antes de esperar
        try:
            self.ssh = conectar_ssh()
        except (paramiko.SSHException, OSError, EOFError) as error:
            self.desconectar()
            self.resumen.config(text="Sin conexión con la tarjeta")
            messagebox.showerror("Error de conexión", str(error))
            return
        self._mostrar_estado("conectada")
        self.resumen.config(text=f"Conectado a {HOST}")

    def desconectar(self):
        if self.ssh:
            self.ssh.close()
            self.ssh = None
        self._mostrar_estado("desconectada")

    def alternar_conexion(self, evento=None):
        if self.ssh:
            self.desconectar()
            self.resumen.config(text="Tarjeta desconectada")
        else:
            self.conectar()

    def _conexion_activa(self):
        transporte = self.ssh.get_transport() if self.ssh else None
        return transporte is not None and transporte.is_active()

    def _vigilar_conexion(self):
        """Apaga el interruptor si la conexión se pierde."""
        if self.ssh and not self._conexion_activa():
            self.desconectar()
            self.resumen.config(text="Se ha perdido la conexión con la tarjeta")
        self.after(2000, self._vigilar_conexion)

    def _mostrar_estado(self, estado):
        texto, color_texto, color_fondo, x = {
            "desconectada": ("Desconectada", "#b3261e", "#9e9e9e", 4),
            "conectando": ("Conectando…", "#a15c00", "#f0a020", 16),
            "conectada": ("Conectada", "#1b7f3b", "#2eb84b", 28),
        }[estado]
        self.interruptor.itemconfig("pista", fill=color_fondo, outline=color_fondo)
        self.interruptor.coords("boton", x, 4, x + 16, 20)
        self.estado_conexion.config(text=f"● {texto}", foreground=color_texto)

    def enviar_fichero(self, ruta):
        """Envía el fichero por la conexión abierta. True si va bien."""
        try:
            if not self._conexion_activa():
                raise OSError("Se ha perdido la conexión con la tarjeta.")
            with self.ssh.open_sftp() as sftp:
                sftp.put(str(ruta), DIR_REMOTO + ruta.name)
                print(f"{JSON_FILENAME} enviado a la placa")
        except (paramiko.SSHException, OSError, EOFError) as error:
            self.desconectar()
            messagebox.showerror("Error al enviar", str(error))
            return False
        return True

    def cerrar(self):
        if self.ssh:
            self.ssh.close()
        self.destroy()

    def _panel(self, titulo, **pack):
        panel = ttk.LabelFrame(self, text=titulo, padding=8)
        panel.pack(padx=10, pady=5, **{"fill": "x", **pack})
        return panel

    # ---------- Paneles ----------
    def _crear_modulos(self):
        panel = self._panel("Módulos")
        self.bits = [tk.IntVar() for _ in range(32)]
        for i, var in enumerate(self.bits):
            ttk.Checkbutton(panel, text=str(i), variable=var).grid(row=i // 16, column=i % 16, sticky="w", padx=3, pady=2)
        for c in range(16):
            panel.columnconfigure(c, weight=1)
        self._crear_selector(panel, 0, 0)
        self._crear_selector(panel, 16, 8)

    def _crear_selector(self, panel, primero, columna):
        """Check que marca o desmarca de golpe 16 módulos."""
        grupo = self.bits[primero:primero + 16]
        todos = tk.IntVar()

        def marcar():
            valor = todos.get()
            for var in grupo:
                var.set(valor)

        ttk.Checkbutton(panel, text=f"Todos ({primero}-{primero + 15})", variable=todos, command=marcar).grid(row=2, column=columna, columnspan=8, sticky="w", padx=3, pady=(6, 0))

        # El selector refleja también los cambios hechos a mano
        for var in grupo:
            var.trace_add("write", lambda *_: todos.set(int(all(v.get() for v in grupo))))

    def _crear_polaridad(self):
        panel = self._panel("Polaridad")
        self.polaridad = tk.IntVar()
        ttk.Checkbutton(panel, text="Activo a nivel alto", variable=self.polaridad).pack(anchor="w")

    def _crear_control(self):
        # Fila inferior con dos paneles a la misma altura
        fila = ttk.Frame(self)
        fila.pack(side="bottom", fill="x", padx=10, pady=5)

        panel_json = ttk.LabelFrame(fila, text=f"Crear {JSON_FILENAME}", padding=8)
        panel_json.pack(side="right", fill="y", padx=(10, 0))
        ttk.Button(panel_json, text="Generar", command=self.crear_entradas_json).pack(padx=15, expand=True)

        # Se empaqueta después del de JSON: queda entre este y Control
        panel_conexion = ttk.LabelFrame(fila, text="Conexión", padding=8)
        panel_conexion.pack(side="right", fill="y", padx=(10, 0))
        self._crear_interruptor(panel_conexion)

        panel = ttk.LabelFrame(fila, text="Control", padding=8)
        panel.pack(side="left", fill="both", expand=True)
        for texto, codigo in (("Configurar", CONFIGURAR), ("Aplicar", APLICAR), ("Apagar", APAGAR), ("Shutdown", SHUTDOWN), ("Limpiar", LIMPIAR)):
            ttk.Button(panel, text=texto, command=lambda c=codigo: self.enviar(c)).pack(side="left", expand=True)

        self.resumen = ttk.Label(self, text="")
        self.resumen.pack(side="bottom", anchor="w", padx=12)
        self.resumen.pack_configure(before=fila)  # mensajes abajo del todo

    def _crear_interruptor(self, panel):
        fondo = ttk.Style().lookup("TFrame", "background")
        self.interruptor = c = tk.Canvas(panel, width=48, height=24, background=fondo, highlightthickness=1, highlightbackground=fondo, cursor="hand2", takefocus=True)
        c.pack()
        # Pista redondeada (dos círculos y un rectángulo) y botón deslizante
        c.create_oval(2, 2, 22, 22, tags="pista")
        c.create_oval(26, 2, 46, 22, tags="pista")
        c.create_rectangle(12, 2, 36, 22, tags="pista")
        c.create_oval(4, 4, 20, 20, fill="white", outline="white", tags="boton")
        c.bind("<Button-1>", self.alternar_conexion)
        c.bind("<space>", self.alternar_conexion)
        self.estado_conexion = ttk.Label(panel)
        self.estado_conexion.pack(pady=(2, 0))
        self._mostrar_estado("desconectada")

    def _crear_estados(self):
        panel = self._panel("Número de estados", fill="both", expand=True)

        self.n_texto = tk.StringVar(value=str(MIN_ESTADOS))
        validar_n = (self.register(self._valido), "%P", MAX_ESTADOS)
        ttk.Spinbox(panel, from_=MIN_ESTADOS, to=MAX_ESTADOS, width=6, textvariable=self.n_texto, validate="key", validatecommand=validar_n).pack(anchor="w", pady=(0, 6))

        # Zona con scroll para las cajitas
        self.canvas = tk.Canvas(panel, highlightthickness=0)
        barra = ttk.Scrollbar(panel, orient="vertical", command=self.canvas.yview)
        self.canvas.configure(yscrollcommand=barra.set)
        barra.pack(side="right", fill="y")
        self.canvas.pack(side="left", fill="both", expand=True)

        interior = ttk.Frame(self.canvas)
        self.canvas.create_window((0, 0), window=interior, anchor="nw")
        interior.bind("<Configure>", lambda e: self.canvas.configure(scrollregion=(0, 0, e.width, e.height)))
        self.bind_all("<MouseWheel>", self._rueda)  # Windows y macOS
        self.bind_all("<Button-4>", self._rueda)    # Linux
        self.bind_all("<Button-5>", self._rueda)

        # Se crean las 128 una vez y se muestran u ocultan,
        # así no se pierde lo escrito al cambiar el número
        validar_v = (self.register(self._valido), "%P", MAX_VALOR)
        self.valores = []
        self.celdas = []
        for i in range(MAX_ESTADOS):
            var = tk.StringVar()
            celda = ttk.Frame(interior)
            ttk.Label(celda, text=f"{i + 1}:", width=4, anchor="e").pack(side="left")
            ttk.Entry(celda, textvariable=var, width=12, validate="key", validatecommand=validar_v).pack(side="left", padx=4)
            self.valores.append(var)
            self.celdas.append(celda)

        self.n_texto.trace_add("write", lambda *_: self._actualizar_cajas())
        self._actualizar_cajas()

    # ---------- Lógica ----------
    def _valido(self, texto, maximo):
        """Solo deja escribir enteros entre 1 y el máximo (o vacío)."""
        return texto == "" or (texto.isdecimal() and 1 <= int(texto) <= int(maximo))

    def _leer_n(self):
        texto = self.n_texto.get()
        if texto.isdecimal() and MIN_ESTADOS <= int(texto) <= MAX_ESTADOS:
            return int(texto)
        return None

    def _actualizar_cajas(self):
        n = self._leer_n()
        if n is None:  # campo vacío mientras se escribe
            return
        for i, celda in enumerate(self.celdas):
            if i < n:
                celda.grid(row=i // COLUMNAS, column=i % COLUMNAS, padx=8, pady=2)
            else:
                celda.grid_remove()

    def _rueda(self, evento):
        if self.canvas.yview() == (0.0, 1.0):
            return
        arriba = evento.num == 4 or evento.delta > 0
        self.canvas.yview_scroll(-1 if arriba else 1, "units")

    def _recoger(self):
        """Lee y valida los tres primeros paneles. None si falta algo."""
        n_estados = self._leer_n()
        if n_estados is None:
            messagebox.showerror("Falta un dato", f"Indica un número de estados entre {MIN_ESTADOS} y {MAX_ESTADOS}.")
            return None

        textos = [v.get() for v in self.valores[:n_estados]]
        vacios = [str(i + 1) for i, t in enumerate(textos) if not t]
        if vacios:
            messagebox.showerror("Faltan estados", "Rellena los estados: " + ", ".join(vacios[:15]) + ("…" if len(vacios) > 15 else ""))
            return None

        direcciones = sum(var.get() << i for i, var in enumerate(self.bits))
        polaridad = self.polaridad.get()
        estados = [int(t) for t in textos]
        return direcciones, polaridad, n_estados, estados

    def enviar(self, control):
        global comandos
        if control == LIMPIAR:
            comandos = []
            self.resumen.config(text="Comandos limpiados")
            print(comandos)
        else:
            datos = self._recoger()
            if datos is None:
                return
            (direcciones, polaridad, n_estados, estados) = datos
            procesar(direcciones, polaridad, n_estados, estados, control)
            self.resumen.config(
                text=f"Guardado: direcciones=0x{direcciones:08X}, "
                    f"polaridad={polaridad}, n_estados={n_estados}, "
                    f"control={control}")

    def crear_entradas_json(self):
        ruta = parsear_json()
        if ruta is None:
            self.resumen.config(text="No hay comandos que enviar")
            return
        comandos.clear()  # el JSON ya está escrito: se empieza de cero
        if not self.ssh:  # interruptor apagado
            self.resumen.config(text=f"{ruta.name} creado pero no enviado a la tarjeta")
            return
        if self.enviar_fichero(ruta):
            self.resumen.config(text=f"{ruta.name} enviado a la tarjeta")
        else:
            self.resumen.config(text=f"{ruta.name} creado pero no enviado a la tarjeta")


if __name__ == "__main__":
    App().mainloop()