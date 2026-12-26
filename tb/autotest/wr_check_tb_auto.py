import gen_config

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


rst_active = 1
clk_ns = 8


# Proceso de reset
async def reset(dut):
    dut.RST_I.value = rst_active
    for _ in range(3):
        await RisingEdge(dut.CLK_I)
    dut.RST_I.value = abs(rst_active - 1)


### TEST 1 #############################
#   Sin errores
########################################
@cocotb.test()
async def test_1_sin_errores(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value == 0b000) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: '000'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 2 #############################
#   Error 1: DATA_WR fuera de rango por debajo
########################################
@cocotb.test()
async def test_2_error_data_wr_inferior(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    config[random.randint(0,len(config) - 1)] = 0   # Inyección de error
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[0] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: 'xx1'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 3 #############################
#   Error 1: DATA_WR fuera de rango por encima
########################################
@cocotb.test()
async def test_3_error_data_wr_superior(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    config[random.randint(0,len(config) - 1)] = int("0x1FFFFFF",16) + 1     # Inyección del error
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[0] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: 'xx1'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 4 #############################
#   Error 2: N_ADDR incorrecto por debajo
########################################
@cocotb.test()
async def test_4_error_n_addr_inferior(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    n_addr = len(config)
    n_addr -= 1     # Inyección del error
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[1] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: 'x1x'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 5 #############################
#   Error 2: N_ADDR incorrecto por encima
########################################
@cocotb.test()
async def test_5_error_n_addr_superior(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    n_addr = len(config)
    n_addr += 1     # Inyección del error
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[1] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: 'x1x'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 6 #############################
#   Error 3: Suma de estados incorrecto por debajo
########################################
@cocotb.test()
async def test_6_error_sum_val_inferior(dut):

    # Generación de configuraciones
    config = [1]      # Inyección del error
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[2] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: '1xx'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 7 #############################
#   Error 3: Suma de estados incorrecto por encima
########################################
@cocotb.test()
async def test_7_error_sum_val_superior(dut):

    # Generación de configuraciones
    config = [int("0x1FFFFFF",16) + 1 for _ in range(128)]    # Inyección del error
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        dut.EN_WR_I.value = wr_en[i]
        dut.ADDR_WR_I.value = wr_addr[i]
        dut.DATA_WR_I.value = wr_data[i]
        dut.N_ADDR_I.value = n_addr
        await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value[2] == 1) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: '1xx'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)


### TEST 8 #############################
#   Sin errores con reloj de escritura lento
########################################
@cocotb.test()
async def test_8_sin_errores_reloj_lento(dut):

    # Generación de configuraciones
    config = gen_config.gen_random_config(10,10)["config"]
    n_addr = len(config)
    (wr_en, wr_addr, wr_data) = gen_config.gen_wr_config(config)

    # Relación de relojes (f_rápido/f_lento)
    clk_rate = random.randint(2,5)

    print()
    print("*** Debug ***")
    print(f" Config: {config}")
    print(f" N_ADDR: {n_addr}")
    print(f" clk_rate: {clk_rate}")
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_I)

    for i in range(len(config)):
        for j in range(clk_rate):
            if j < (clk_rate - 1):
                dut.EN_WR_I.value = 0
                dut.ADDR_WR_I.value = wr_addr[i]
                dut.DATA_WR_I.value = wr_data[i]
                dut.N_ADDR_I.value = n_addr
                await RisingEdge(dut.CLK_I)
            else:
                dut.EN_WR_I.value = wr_en[i]
                await RisingEdge(dut.CLK_I)
    dut.EN_WR_I.value = 0
    dut.SET_I.value = 1
    await RisingEdge(dut.CLK_I)
    dut.SET_I.value = 0

    await FallingEdge(dut.CHECK_WR_O)
    await FallingEdge(dut.CLK_I)
    assert (dut.CHECK_ERR_O.value == 0b000) , f"*** Error. CHECK_ERR_O: {dut.CHECK_ERR_O.value} /= Valor esperado: '000'."
    for _ in range(10):
        await RisingEdge(dut.CLK_I)