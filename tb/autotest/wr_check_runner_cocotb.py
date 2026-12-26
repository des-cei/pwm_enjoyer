from cocotb_test.simulator import run

# Genéricos del módulo (para forzar los errores)
genericos={ "G_RST_POL"     : "'1'",
            "G_MAX_STATE_N" : format(int("0x01FFFFFF", 16), f"032b"),
            "G_MAX_STATE_L2": 32,
            "G_MEM_DEPTH_N" : 128,
            "G_MEM_DEPTH_L2": 7,
            "G_MAX_SUM_N"   : format(int("0xFFFFFFFF", 16), f"032b"),
            "G_MAX_SUM_L2"  : 33}

run(
    toplevel="wr_check",
    parameters=genericos,
    module="wr_check_tb_auto",
    vhdl_sources=["../../rtl/mapa_reg_pkg.vhd",
                  "../../rtl/pwm_pkg.vhd", 
                  "../../rtl/wr_check.vhd"],
    sim_args=["--wave=wr_check.vcd"],
    toplevel_lang="vhdl",
    simulator="ghdl",
    waves=False           
)

# Nota: Si has manejado un simulador open-source tienes que saber que los ficheros se tienen que analizar 
# de bottom a top, eso hace que en el campo vhdl_sources tengan que aparecer los ficheros de bottom a top 
# según esté compuesto el módulo.

# Nota: Si lo que se quiere es generar un VCD con los resultados de la simulación hay que utilizar en sim_args:
#     sim_args=["--dump-arrays", "--wave=counter.vcd",],
# Y waves tiene que pasar a False.