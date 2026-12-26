import gen_config

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


rst_active = 1
clk_ns = 8

async def reset(dut):
    dut.RST_I.value = rst_active
    for _ in range(3):
        await RisingEdge(dut.CLK_I)
    dut.RST_I.value = abs(rst_active - 1)


### TEST 1 #############################
#   1 configuración aleatoria
########################################
@cocotb.test()
async def test_1_config(dut):

    # Generación de configuraciones aleatorias
    (n_ciclos, cfg, init, val, is_init, pwm) = gen_config.gen_pwm_counter(10, 20, 15)

    # # Generación de configuraciones definidas
    # n_ciclos = 2
    # cfg = [7, 7]
    # init = 0
    # (val, is_init, pwm) = gen_config.gen_io_vector(cfg, init)

    print()
    print("*** Debug ***")
    print(f" Nº Ciclos: {n_ciclos}")
    print(f" Config:    {cfg}")
    print(f" Init:      {init}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.INIT_I.value = 0
    dut.IS_INIT_I.value = 0
    dut.VAL_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_I)
    for _ in range(n_ciclos):
        for i in range(len(val)):
            dut.VAL_I.value = val[i]
            dut.INIT_I.value = init
            dut.IS_INIT_I.value = is_init[i]
            await RisingEdge(dut.CLK_I)
            # La salida PWM_O va 1 clk retrasada frente a las entradas. Checkeo en mitad del flanco
            await FallingEdge(dut.CLK_I)
            assert (dut.PWM_O.value == pwm[i]), f"*** Error. Esperado: {pwm[i]}, Obtenido: {dut.PWM_O.value}"
    await RisingEdge(dut.CLK_I)
    dut.EN_I.value = 0
    for _ in range(20):
        await RisingEdge(dut.CLK_I)


### TEST 2 #############################
#   n configuraciones aleatorias
########################################
@cocotb.test()
async def test_n_config(dut):

    # Generación de configuraciones aleatorias
    n_configs = random.randint(5,15)
    n_ciclos = []
    cfg = []
    init = []
    val = []
    is_init = []
    pwm = []

    for i in range(n_configs):
        (n_ciclos_i, cfg_i, init_i, val_i, is_init_i, pwm_i) = gen_config.gen_pwm_counter(10, 20, 15)
        n_ciclos.append(n_ciclos_i)
        cfg.append(cfg_i)
        init.append(init_i)
        val.append(val_i)
        is_init.append(is_init_i)
        pwm.append(pwm_i)

        print()
        print("*** Debug ***")
        print(f" Nº Config: {i + 1}/{n_configs}")
        print(f" Nº Ciclos: {n_ciclos_i}")
        print(f" Config:    {cfg_i}")
        print(f" Init:      {init_i}")
        print("*************")
        print()

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.INIT_I.value = 0
    dut.IS_INIT_I.value = 0
    dut.VAL_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_I)
    for j in range(n_configs):
        for _ in range(n_ciclos[j]):
            for i in range(len(val[j])):
                dut.VAL_I.value = val[j][i]
                dut.INIT_I.value = init[j]
                dut.IS_INIT_I.value = is_init[j][i]
                await RisingEdge(dut.CLK_I)
                # La salida PWM_O va 1 clk retrasada frente a las entradas. Checkeo en mitad del flanco
                await FallingEdge(dut.CLK_I)
                assert (dut.PWM_O.value == pwm[j][i]), f"*** Error. Esperado: {pwm[j][i]}, Obtenido: {dut.PWM_O.value}"
    await RisingEdge(dut.CLK_I)
    dut.EN_I.value = 0
    await RisingEdge(dut.CLK_I)




