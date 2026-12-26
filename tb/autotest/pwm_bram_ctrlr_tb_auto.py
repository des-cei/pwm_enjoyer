import gen_config

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


rst_active = 1
clk_ns = 8
clk_slow_ns = random.randint(15,70)/10 * clk_ns


async def reset(dut):
    dut.RST_I.value = rst_active
    for _ in range(3):
        await RisingEdge(dut.CLK_WR_I)
    dut.RST_I.value = abs(rst_active - 1)


# Señales lentas, escritura
async def senales_lentas(dut, en_wr, addr_wr, data_wr):
    for i in range(len(en_wr)):
        dut.EN_WR_I.value = en_wr[i]
        dut.ADDR_WR_I.value = addr_wr[i]
        dut.DATA_WR_I.value = data_wr[i]
        await RisingEdge(dut.CLK_WR_I)


# Señales rápidas, lectura
async def senales_rapidas(dut, sel_port_wr, addr_rd, val):
    for i in range(len(val)):
        dut.SEL_PORT_WR_I.value = sel_port_wr[i]
        dut.ADDR_RD_I.value = addr_rd[i]
        # await FallingEdge(dut.CLK_RD_I)
        # assert (dut.VAL_O.value == val[i]), f"*** Error. Esperado: {val[i]}, Obtenido: {dut.VAL_O.value}"
        await RisingEdge(dut.CLK_RD_I)


### TEST 1 #############################
#   CLK_WR = CLK_RD, n configuraciones
########################################
@cocotb.test()
async def test_1_mismos_clk(dut):

    # Generación de configuraciones aleatorias
    n_config = random.randint(18,30)
    configs = []
    config_check = {
        "AB_CD": False,
        "AB_1D": False,
        "AB_C1": False,
        "1B_CD": False,
        "A1_CD": False,
        "1B_1D": False,
        "1B_C1": False,
        "A1_1D": False,
        "A1_C1": False,
        }

    for i in range(n_config):
        configs.append(gen_config.gen_random_config(10,15,0.4)["config"])

    (en_wr, addr_wr, data_wr, sel_port_wr, addr_rd, val) = gen_config.gen_pwm_bram_ctrlr(configs)

    print()
    print("*** Debug ***")

    for i, config in enumerate(configs):
        print(f" Config {i}: {config}")
    
    for i, config in enumerate(configs):
            if i < (n_config - 1):
                if config[0] == 1:
                    if configs[i+1][0] == 1:
                        config_check["1B_1D"] = True
                    if configs[i+1][-1] == 1:
                        config_check["1B_C1"] = True
                    if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
                        config_check["1B_CD"] = True
                if config[-1] == 1:
                    if configs[i+1][0] == 1:
                        config_check["A1_1D"] = True
                    if configs[i+1][-1] == 1:
                        config_check["A1_C1"] = True
                    if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
                        config_check["A1_CD"] = True
                if (config[0] != 1) and (config[-1] != 1):
                    if configs[i+1][0] == 1:
                        config_check["AB_1D"] = True
                    if configs[i+1][-1] == 1:
                        config_check["AB_C1"] = True
                    if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
                        config_check["AB_CD"] = True

    print()

    miss = False
    print(f" Combinaciones AB_CD => Config: [A, ..., B] Seguida de: [C, ...,]")
    for tipo, valor in config_check.items():
        if not valor:
            print(f" Falta combinación {tipo}")
            miss = True
    if not miss:
        print(f" Todas las combinaciones comprobadas.")
                
    print("*************")
    print()

    # Valores iniciales de las entradas
    dut.EN_I.value = 0
    dut.EN_WR_I.value = 0
    dut.ADDR_WR_I.value = 0
    dut.DATA_WR_I.value = 0
    dut.SEL_PORT_WR_I.value = 0
    dut.ADDR_RD_I.value = 0

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.CLK_WR_I, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))
    
    # Estímulos
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)
    dut.EN_I.value = 1
    for _ in range(random.randint(1,10)):
        await RisingEdge(dut.CLK_RD_I)
    await RisingEdge(dut.CLK_RD_I)
    for i in range(len(en_wr)):
        dut.EN_WR_I.value = en_wr[i]
        dut.ADDR_WR_I.value = addr_wr[i]
        dut.DATA_WR_I.value = data_wr[i]
        dut.SEL_PORT_WR_I.value = sel_port_wr[i]
        dut.ADDR_RD_I.value = addr_rd[i]
        # await RisingEdge(dut.CLK_RD_I)
        await FallingEdge(dut.CLK_RD_I)
        assert (dut.VAL_O.value == val[i]), f"*** Error. Esperado: {val[i]}, Obtenido: {dut.VAL_O.value}"
        await RisingEdge(dut.CLK_RD_I)

    dut.EN_I.value = 0
    for _ in range(10):
        await RisingEdge(dut.CLK_RD_I)


# ### TEST 2 #############################
# #   CLK_WR != CLK_RD, n configuraciones
# ########################################
# @cocotb.test()
# async def test_2_diferentes_clk(dut):

#     # Generación de configuraciones aleatorias
#     n_config = random.randint(18,30)
#     configs = []
#     config_check = {
#         "AB_CD": False,
#         "AB_1D": False,
#         "AB_C1": False,
#         "1B_CD": False,
#         "A1_CD": False,
#         "1B_1D": False,
#         "1B_C1": False,
#         "A1_1D": False,
#         "A1_C1": False,
#         }

#     for i in range(n_config):
#         configs.append(gen_config.gen_random_config(10,15,0.4)["config"])

#     (en_wr, addr_wr, data_wr, sel_port_wr, addr_rd, val) = gen_config.gen_pwm_bram_ctrlr(configs)

#     print()
#     print("*** Debug ***")
#     print(f" Reloj rápido:  {clk_ns} ns")
#     print(f" Reloj lento:   {clk_slow_ns} ns")

#     for i, config in enumerate(configs):
#         print(f" Config {i}: {config}")
    
#     for i, config in enumerate(configs):
#         if i < (n_config - 1):
#             if config[0] == 1:
#                 if configs[i+1][0] == 1:
#                     config_check["1B_1D"] = True
#                 if configs[i+1][-1] == 1:
#                     config_check["1B_C1"] = True
#                 if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
#                     config_check["1B_CD"] = True
#             if config[-1] == 1:
#                 if configs[i+1][0] == 1:
#                     config_check["A1_1D"] = True
#                 if configs[i+1][-1] == 1:
#                     config_check["A1_C1"] = True
#                 if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
#                     config_check["A1_CD"] = True
#             if (config[0] != 1) and (config[-1] != 1):
#                 if configs[i+1][0] == 1:
#                     config_check["AB_1D"] = True
#                 if configs[i+1][-1] == 1:
#                     config_check["AB_C1"] = True
#                 if (configs[i+1][0] != 1) and (configs[i+1][-1] != 1):
#                     config_check["AB_CD"] = True

#     print()

#     miss = False
#     print(f" Combinaciones AB_CD => Config: [A, ..., B] Seguida de: [C, ...,]")
#     for tipo, valor in config_check.items():
#         if not valor:
#             print(f" Falta combinación {tipo}")
#             miss = True
#     if not miss:
#         print(f" Todas las combinaciones comprobadas.")
                
#     print("*************")
#     print()

#     # Valores iniciales de las entradas
#     dut.EN_I.value = 0
#     dut.EN_WR_I.value = 0
#     dut.ADDR_WR_I.value = 0
#     dut.DATA_WR_I.value = 0
#     dut.SEL_PORT_WR_I.value = 0
#     dut.ADDR_RD_I.value = 0

#     # Inicio de los procesos de reloj y reset
#     cocotb.start_soon(Clock(dut.CLK_WR_I, clk_slow_ns, unit="ns").start())
#     cocotb.start_soon(Clock(dut.CLK_RD_I, clk_ns, unit="ns").start())
#     cocotb.start_soon(reset(dut))
    
#     # Estímulos
#     for _ in range(10):
#         await RisingEdge(dut.CLK_WR_I)
#     dut.EN_I.value = 1
#     for _ in range(random.randint(1,10)):
#         await RisingEdge(dut.CLK_WR_I)
#     await RisingEdge(dut.CLK_WR_I)
#     cocotb.start_soon(senales_lentas(dut, en_wr, addr_wr, data_wr))
#     cocotb.start_soon(senales_rapidas(dut, sel_port_wr, addr_rd, val))
#     dut.EN_I.value = 0
#     for _ in range(10):
#         await RisingEdge(dut.CLK_RD_I)