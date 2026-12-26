import gen_config

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


rst_active = 1
clk_ns = 8
# clk_slow_ns = 50
clk_slow_ns = (random.randint(20,80)/10)*clk_ns


# Proceso de reset
async def reset(dut):
    dut.RST_I.value = rst_active
    for _ in range(3):
        await RisingEdge(dut.CLK_RD_I)
    dut.RST_I.value = abs(rst_active - 1)


# Proceso para escribir las configuraciones
async def wr_config(cfg_dict, n_configs, dut, espacio=False):
    global wr_cfg_n
    wr_cfg_n = 0
    for i in range(n_configs):
        for j in range(cfg_dict["n_addr"][i]):
            await RisingEdge(dut.CLK_WR_I)
            dut.EN_WR_I.value = cfg_dict["wr_en"][i][j]
            dut.ADDR_WR_I.value = cfg_dict["wr_addr"][i][j]
            dut.DATA_WR_I.value = cfg_dict["wr_data"][i][j]
            dut.N_ADDR_I.value = cfg_dict["n_addr"][i]
            dut.INIT_POL_I.value = cfg_dict["init_pol"][i]
            if espacio:
                await RisingEdge(dut.CLK_WR_I)
                dut.EN_WR_I.value = 0
                await RisingEdge(dut.CLK_WR_I)
        await RisingEdge(dut.CLK_WR_I)
        dut.EN_WR_I.value = 0
        await RisingEdge(dut.CLK_RD_I)
        dut.CFG_RDY_I.value = 1
        await RisingEdge(dut.CLK_RD_I)
        dut.CFG_RDY_I.value = 0
        for _ in range(random.randint(1,10)):
            await RisingEdge(dut.CLK_RD_I)
        dut.CFG_SET_I.value = 1
        await RisingEdge(dut.CLK_RD_I)
        dut.CFG_SET_I.value = 0
        # Esperar hasta meter nueva config
        await FallingEdge(dut.CFG_BLOQ_O)
        for _ in range(random.randint(2,20*cfg_dict["sum_val"][i])):
            await RisingEdge(dut.CLK_RD_I)
        wr_cfg_n += 1


# Proceso de comprobación
async def check_pwm(cfg_dict, dut):
    i = 0
    cnt_cfg = 0
    while i < (cfg_dict["sum_val"][cnt_cfg] - 1):
        await FallingEdge(dut.CLK_RD_I)
        if dut.PWM_O.value == cfg_dict["pwm"][cnt_cfg][i]:
            if  i < (cfg_dict["sum_val"][cnt_cfg] - 1):
                i += 1
            else:
                i = 0
        elif dut.PWM_O.value == cfg_dict["pwm"][cnt_cfg + 1][i] and (cnt_cfg < len(cfg_dict["config"]) - 1):
            cnt_cfg += 1
            if  i < (cfg_dict["sum_val"][cnt_cfg + 1] - 1):
                i += 1
            else:
                i = 0
        elif (dut.STATUS_O.value == 0) and (dut.PWM_O.value == 0):
            continue
        else:
            assert False, f"*** Error. PWM_O: {dut.PWM_O.value} /= Valor esperado: {abs(int(dut.PWM_O.value) - 1)}. i = {i}, cnt_cfg = {cnt_cfg}"  
        

### TEST 0 #############################
#    Caso aislado
########################################
@cocotb.test()
async def test_0(dut):

    # Generación de configuraciones
    n_configs = 3
    cfg_dict = {"config":   [[1,5,3,1], [2,1,1], [1,3]],
                "wr_en":    [[1,1,1,1], [1,1,1], [1,1]],
                "wr_addr":  [[0,1,2,3], [0,1,2], [0,1]],
                "wr_data":  [[1,5,3,1], [2,1,1], [1,3]],
                "wr_data":  [[1,5,3,1], [2,1,1], [1,3]],
                "n_addr":   [4,3,2],
                "init_pol": [1,0,1],
                "sum_val":  [10,4,4],
                "pwm":      [[1,0,0,0,0,0,1,1,1,0], [0,0,1,0], [1,0,0,0]]
                }
    print(f"clk_fast = {clk_ns} ns")
    print(f"clk_slow = {clk_slow_ns} ns")

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    cocotb.start_soon(wr_config(cfg_dict, n_configs, dut))
    # Esperar a que STATUS indique que ha arrancado la secuencia. 
    #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
    while dut.STATUS_O.value != 1:
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    # Lanzar comprobaciones
    cocotb.start_soon(check_pwm(cfg_dict, dut))
    # Deshabilitar y finalizar
    global wr_cfg_n
    while wr_cfg_n < n_configs:
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
        await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(3*cfg_dict["sum_val"][-1]):
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)


### TEST 1 #############################
#   n configuraciones seguidas
########################################
@cocotb.test()
async def test_1_n_configs(dut):

    # Generación de configuraciones
    n_configs = 100
    n_max_estados = 50  # <= 128
    n_max_valores = 50  # <= x01FF_FFFF = 33.554.431
    configs = []
    for _ in range(n_configs):
        configs.append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for i, config in enumerate(configs):
        print(f" Config {i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = gen_config.gen_pwm_top(configs)

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    cocotb.start_soon(wr_config(cfg_dict, n_configs, dut))
    # Esperar a que STATUS indique que ha arrancado la secuencia. 
    #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
    while dut.STATUS_O.value != 1:
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    # Lanzar comprobaciones
    cocotb.start_soon(check_pwm(cfg_dict, dut))
    # Deshabilitar y finalizar
    global wr_cfg_n
    while wr_cfg_n < n_configs:
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
        await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(3*cfg_dict["sum_val"][-1]):
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)


### TEST 2 #############################
#   Número máximo de estados
########################################
@cocotb.test()
async def test_2_max_estados(dut):

    # Generación de configuraciones
    n_configs = 3
    configs = []
    for _ in range(n_configs):
        config_i = []
        for _ in range(128):
            config_i.append(random.randint(1,5))
        configs.append(config_i)

    print()
    print("*** Debug ***")
    print(f" Número de configuraciones: {n_configs}")
    for i, config in enumerate(configs):
        print(f" Config {i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = gen_config.gen_pwm_top(configs)

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    cocotb.start_soon(wr_config(cfg_dict, n_configs, dut))
    # Esperar a que STATUS indique que ha arrancado la secuencia. 
    #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
    while dut.STATUS_O.value != 1:
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    # Lanzar comprobaciones
    cocotb.start_soon(check_pwm(cfg_dict, dut))
    # Deshabilitar y finalizar
    global wr_cfg_n 
    while wr_cfg_n < n_configs:
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
        await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(3*cfg_dict["sum_val"][-1]):
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)
        

# ### TEST 3 #############################
# #   Número máximo de valores
# ########################################
# @cocotb.test()
# async def test_3_max_valores(dut):

#     # Generación de configuraciones
#     n_configs = 1
#     max_val = int("0x1FFFFFF",16) 
#     configs = [[max_val, max_val]]

#     print()
#     print("*** Debug ***")
#     print(f" Número de configuraciones: {n_configs}")
#     for i, config in enumerate(configs):
#         print(f" Config {i}: {config}")
#     print("*************")
#     print()

#     # Vectores sencillos de I/O almacenados en un diccionario
#     cfg_dict = gen_config.gen_pwm_top(configs)

#     # Valores iniciales de las entradas
#     dut.EN_I.value = 0
#     dut.EN_WR_I.value = 0
#     dut.ADDR_WR_I.value = 0
#     dut.DATA_WR_I.value = 0
#     dut.N_ADDR_I.value = 0
#     dut.INIT_POL_I.value = 0
#     dut.CFG_RDY_I.value = 0
#     dut.CFG_SET_I.value = 0

#     # Inicio de los procesos de reloj y reset
#     cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
#     cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
#     cocotb.start_soon(reset(dut))

#     # Estímulos
#     for _ in range(10):
#         await RisingEdge(dut.CLK_RD_I)
#     dut.EN_I.value = 1
#     for _ in range(random.randint(1,10)):
#         await RisingEdge(dut.CLK_RD_I)
#     await RisingEdge(dut.CLK_RD_I)
#     cocotb.start_soon(wr_config(cfg_dict, n_configs, dut))
#     # Esperar a que STATUS indique que ha arrancado la secuencia. 
#     #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
#     while dut.STATUS_O.value != 1:
#         await RisingEdge(dut.CLK_RD_I)
#     await RisingEdge(dut.CLK_RD_I)
#     # Lanzar comprobaciones
#     cocotb.start_soon(check_pwm(cfg_dict, dut))
#     # Deshabilitar y finalizar
#     global wr_cfg_n 
#     while wr_cfg_n < n_configs:
#         await RisingEdge(dut.CLK_RD_I)
#     for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
#         await RisingEdge(dut.CLK_RD_I)
#         dut.EN_I.value = 0
#     for _ in range(3*cfg_dict["sum_val"][-1]):
#         await RisingEdge(dut.CLK_RD_I)
#     for _ in range(200):
#         await RisingEdge(dut.CLK_RD_I)


### TEST 4 #############################
#   Interrupciones con EN_I = 0
########################################
@cocotb.test()
async def test_4_enable_interrupt(dut):

    # Generación de configuraciones
    n_intervalos = 10
    n_configs = 10
    n_max_estados = 80  # <= 128
    n_max_valores = 50  # <= x01FF_FFFF = 33.554.431
    configs = []
    for i in range(n_intervalos):
        configs.append([])
        for _ in range(n_configs):
            configs[i].append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for j in range(n_intervalos):
        for i, config in enumerate(configs[j]):
            print(f" Config {j}-{i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = []
    for i in range(n_intervalos):
        cfg_dict.append(gen_config.gen_pwm_top(configs[i]))

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    global wr_cfg_n
    for i in range(n_intervalos):
        for _ in range(10):
            await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 1
        for _ in range(random.randint(1,10)):
            await RisingEdge(dut.CLK_RD_I)
        await RisingEdge(dut.CLK_RD_I)
        cocotb.start_soon(wr_config(cfg_dict[i], n_configs, dut))
        # Esperar a que STATUS indique que ha arrancado la secuencia. 
        #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
        while dut.STATUS_O.value != 1:
            await RisingEdge(dut.CLK_RD_I)
        await RisingEdge(dut.CLK_RD_I)
        # Lanzar comprobaciones
        cocotb.start_soon(check_pwm(cfg_dict[i], dut))
        # Deshabilitar y finalizar
        while wr_cfg_n < n_configs:
            await RisingEdge(dut.CLK_RD_I)
        for _ in range(random.randint(1,2*cfg_dict[i]["sum_val"][-1])):
            await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
        for _ in range(3*cfg_dict[i]["sum_val"][-1]):
            await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)


### TEST 5 #############################
#   Interrupciones con RST
########################################
@cocotb.test()
async def test_5_reset_interrupt(dut):

    # Generación de configuraciones
    n_intervalos = 3
    n_configs = 10
    n_max_estados = 80  # <= 128
    n_max_valores = 50  # <= x01FF_FFFF = 33.554.431
    configs = []
    for i in range(n_intervalos):
        configs.append([])
        for _ in range(n_configs):
            configs[i].append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for j in range(n_intervalos):
        for i, config in enumerate(configs[j]):
            print(f" Config {j}-{i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = []
    for i in range(n_intervalos):
        cfg_dict.append(gen_config.gen_pwm_top(configs[i]))

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    global wr_cfg_n
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for i in range(n_intervalos):
        for _ in range(random.randint(1,10)):
            await RisingEdge(dut.CLK_RD_I)
        cocotb.start_soon(wr_config(cfg_dict[i], n_configs, dut))
        # Esperar a que STATUS indique que ha arrancado la secuencia. 
        #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
        while dut.STATUS_O.value == 0:
            await RisingEdge(dut.CLK_RD_I)
        await RisingEdge(dut.CLK_RD_I)
        # Lanzar comprobaciones
        cocotb.start_soon(check_pwm(cfg_dict[i], dut))
        # Deshabilitar y finalizar
        while wr_cfg_n < n_configs:
            await RisingEdge(dut.CLK_RD_I)
        for _ in range(random.randint(1,2*cfg_dict[i]["sum_val"][-1])):
            await RisingEdge(dut.CLK_RD_I)
        cocotb.start_soon(reset(dut))
        for _ in range(random.randint(10,100)):
            await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 0


### TEST 6 #############################
#   Diferentes relojes WR y RD
########################################
@cocotb.test()
async def test_6_diff_clks(dut):

    # Generación de configuraciones
    n_configs = 20
    n_max_estados = 20  # <= 128
    n_max_valores = 20  # <= x01FF_FFFF = 33.554.431
    configs = []
    for _ in range(n_configs):
        configs.append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Reloj rápido de lectura:   T = {clk_ns} ns")
    print(f" Reloj lento de escritura:  T = {clk_slow_ns} ns")
    print()
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for i, config in enumerate(configs):
        print(f" Config {i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = gen_config.gen_pwm_top(configs)

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_slow_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    cocotb.start_soon(wr_config(cfg_dict, n_configs, dut))
    # Esperar a que STATUS indique que ha arrancado la secuencia. 
    #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
    while dut.STATUS_O.value != 1:
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    # Lanzar comprobaciones
    cocotb.start_soon(check_pwm(cfg_dict, dut))
    # Deshabilitar y finalizar
    global wr_cfg_n
    while wr_cfg_n < n_configs:
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
        await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(3*cfg_dict["sum_val"][-1]):
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)


### TEST 7 #############################
#   WR_EN intermitente
########################################
@cocotb.test()
async def test_7_wr_en_intermitente(dut):

    # Generación de configuraciones
    n_configs = 20
    n_max_estados = 20  # <= 128
    n_max_valores = 20  # <= x01FF_FFFF = 33.554.431
    configs = []
    for _ in range(n_configs):
        configs.append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Reloj rápido de lectura:   T = {clk_ns} ns")
    print(f" Reloj lento de escritura:  T = {clk_slow_ns} ns")
    print()
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for i, config in enumerate(configs):
        print(f" Config {i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = gen_config.gen_pwm_top(configs)

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_slow_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    cocotb.start_soon(wr_config(cfg_dict, n_configs, dut, espacio=True))
    # Esperar a que STATUS indique que ha arrancado la secuencia. 
    #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
    while dut.STATUS_O.value != 1:
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    # Lanzar comprobaciones
    cocotb.start_soon(check_pwm(cfg_dict, dut))
    # Deshabilitar y finalizar
    global wr_cfg_n
    while wr_cfg_n < n_configs:
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(random.randint(1,2*cfg_dict["sum_val"][-1])):
        await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(3*cfg_dict["sum_val"][-1]):
        await RisingEdge(dut.CLK_RD_I)
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)


### TEST 8 #############################
#   Nueva config durante finalización
########################################
@cocotb.test()
async def test_8_nueva_cfg_durante_final(dut):

    # Generación de configuraciones
    n_intervalos = 3
    n_configs = 10
    n_max_estados = 80  # <= 128
    n_max_valores = 50  # <= x01FF_FFFF = 33.554.431
    configs = []
    for i in range(n_intervalos):
        configs.append([])
        for _ in range(n_configs):
            configs[i].append(gen_config.gen_random_config(n_max_estados,n_max_valores)["config"])

    print()
    print("*** Debug ***")
    print(f" Número de configuraciones: {n_configs}")
    print(f" Número máximo de estados:  {n_max_estados}")
    print(f" Número máximo de valores:  {n_max_valores}")
    for j in range(n_intervalos):
        for i, config in enumerate(configs[j]):
            print(f" Config {j}-{i}: {config}")
    print("*************")
    print()

    # Vectores sencillos de I/O almacenados en un diccionario
    cfg_dict = []
    for i in range(n_intervalos):
        cfg_dict.append(gen_config.gen_pwm_top(configs[i]))

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.N_ADDR_I.value = 0
    dut.INIT_POL_I.value = 0
    dut.CFG_RDY_I.value = 0
    dut.CFG_SET_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))

    # Estímulos
    global wr_cfg_n
    for i in range(n_intervalos):
        for _ in range(10):
            await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 1
        for _ in range(random.randint(1,10)):
            await RisingEdge(dut.CLK_RD_I)
        await RisingEdge(dut.CLK_RD_I)
        cocotb.start_soon(wr_config(cfg_dict[i], n_configs, dut))
        # Esperar a que STATUS indique que ha arrancado la secuencia. 
        #   Hay 2 clk entre que se levanta STATUS y comienza el PWM
        while dut.STATUS_O.value != 1:
            await RisingEdge(dut.CLK_RD_I)
        await RisingEdge(dut.CLK_RD_I)
        # Lanzar comprobaciones
        cocotb.start_soon(check_pwm(cfg_dict[i], dut))
        # Deshabilitar y finalizar
        while wr_cfg_n < n_configs:
            await RisingEdge(dut.CLK_RD_I)
        for _ in range(random.randint(1,2*cfg_dict[i]["sum_val"][-1])):
            await RisingEdge(dut.CLK_RD_I)
        dut.EN_I.value = 0
    for _ in range(200):
        await RisingEdge(dut.CLK_RD_I)