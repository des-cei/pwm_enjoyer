from cocotb_test.simulator import run

run(
    toplevel="pwm_bram_ctrlr",
    module="pwm_bram_ctrlr_tb_auto",
    vhdl_sources=["../../rtl/mapa_reg_pkg.vhd",
                  "../../rtl/pwm_pkg.vhd",
                  "../../rtl/bram_dualport.vhd",
                  "../../rtl/pwm_bram_ctrlr.vhd"],
    sim_args=["--wave=pwm_bram_ctrlr.vcd"],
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