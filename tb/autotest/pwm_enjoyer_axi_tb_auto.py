import gen_config

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge

import mapa_reg as regs 

from cocotbext.axi import AxiLiteBus, AxiLiteMaster


rst_active = 0
clk_ns = 8
clk_fast_ns = 4


# Proceso de reset
async def reset(dut):
    dut.S_AXI_ARESETN.value = rst_active
    for _ in range(3):
        await RisingEdge(dut.S_AXI_ACLK)
    dut.S_AXI_ARESETN.value = abs(rst_active - 1)

    
# ### TEST 0 #############################
# #   Hola 
# ########################################
# @cocotb.test()
# async def test_1_hola(dut):

#     # Inicio de los procesos de reloj y reset
#     cocotb.start_soon(Clock(dut.S_AXI_ACLK, clk_ns, unit="ns").start())
#     cocotb.start_soon(Clock(dut.CLK_FAST_I, clk_ns, unit="ns").start())
#     cocotb.start_soon(reset(dut))
    
#     # AXI Master
#     axi_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "S_AXI"), dut.S_AXI_ACLK, dut.S_AXI_ARESETN, reset_active_level=False)

#     for _ in range(10):
#         await RisingEdge(dut.S_AXI_ACLK)

#     await axi_master.write_dword(regs.REG_CONTROL,          0x00000001)
#     await axi_master.write_dword(regs.REG_DIRECCIONES,      0x00000002)
#     await axi_master.write_dword(regs.REG_WR_DATA,          0x00000003)
#     await axi_master.write_dword(regs.REG_WR_DATA_VALID,    0x00000004)
#     await axi_master.write_dword(regs.REG_N_ADDR,           0x00000005)
#     await axi_master.write_dword(regs.REG_INIT_POL,         0x00000006)
#     await axi_master.write_dword(regs.REG_RESET,            0x00000007)

#     for _ in range(40):
#         await RisingEdge(dut.S_AXI_ACLK)


### TEST 1.1 #####################################
#   Aplicación de 1 configuración en 1 módulo
##################################################
@cocotb.test()
async def test_1_1_una_app_un_mod(dut):

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.S_AXI_ACLK, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_FAST_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))
    
    # AXI Master
    axi_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "S_AXI"), dut.S_AXI_ACLK, dut.S_AXI_ARESETN, reset_active_level=False)

    # Configuraciones
    cfg = [1,5,3,1]
    init = 1

    # Transacciones
        # Configurar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg))
    await axi_master.write_dword(regs.REG_INIT_POL,     init)
    for x in cfg:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Aplicar
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000002)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000001, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0001"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Apagar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000004)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000000, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0000"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
    

### TEST 1.2 #####################################
#   Aplicación de N configuraciones en 1 módulo
##################################################
@cocotb.test()
async def test_1_2_n_app_un_mod(dut):

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.S_AXI_ACLK, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_FAST_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))
    
    # AXI Master
    axi_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "S_AXI"), dut.S_AXI_ACLK, dut.S_AXI_ARESETN, reset_active_level=False)

    # Configuraciones
    cfg1 = [1,5,3,1]
    init1 = 1
    cfg2 = [2,1,1]
    init2 = 0

    # Transacciones
        # Configurar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg1))
    await axi_master.write_dword(regs.REG_INIT_POL,     init1)
    for x in cfg1:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Aplicar
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000002)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000001, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0001"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Configurar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg2))
    await axi_master.write_dword(regs.REG_INIT_POL,     init2)
    for x in cfg2:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Aplicar
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000002)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000001, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0001"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Apagar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000004)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000000, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0000"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"

 
### TEST 1.3 #####################################
#   Aplicación simultánea de N configuraciones en M módulos. Apagado secuencial
##################################################
@cocotb.test()
async def test_1_3_n_app_m_mod_apagado(dut):

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.S_AXI_ACLK, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_FAST_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))
    
    # AXI Master
    axi_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "S_AXI"), dut.S_AXI_ACLK, dut.S_AXI_ARESETN, reset_active_level=False)

    # Configuraciones
    cfg1 = [1,5,3,1]
    init1 = 1
    cfg2 = [2,1,1]
    init2 = 0
    cfg3 = [3,7]
    init3 = 0

    # Transacciones
        # Configurar 0
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg1))
    await axi_master.write_dword(regs.REG_INIT_POL,     init1)
    for x in cfg1:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Configurar 1
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000002)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg2))
    await axi_master.write_dword(regs.REG_INIT_POL,     init2)
    for x in cfg2:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Configurar 2 y 3
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x0000000C)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg3))
    await axi_master.write_dword(regs.REG_INIT_POL,     init3)
    for x in cfg3:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Aplicar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x0000000F)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000002)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000055, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0055"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Apagar 0 y 1
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000003)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000004)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000050, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0050"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Apagar 2 y 3
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x0000000C)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000004)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000000, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0000"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"

 
### TEST 1.4 #####################################
#   Aplicación simultánea de N configuraciones en M módulos. Shutdown
##################################################
@cocotb.test()
async def test_1_4_n_app_m_mod_shutdown(dut):

    # Inicio de los procesos de reloj y reset
    cocotb.start_soon(Clock(dut.S_AXI_ACLK, clk_ns, unit="ns").start())
    cocotb.start_soon(Clock(dut.CLK_FAST_I, clk_ns, unit="ns").start())
    cocotb.start_soon(reset(dut))
    
    # AXI Master
    axi_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "S_AXI"), dut.S_AXI_ACLK, dut.S_AXI_ARESETN, reset_active_level=False)

    # Configuraciones
    cfg1 = [1,5,3,1]
    init1 = 1
    cfg2 = [2,1,1]
    init2 = 0
    cfg3 = [3,7]
    init3 = 0

    # Transacciones
        # Configurar 0
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000001)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg1))
    await axi_master.write_dword(regs.REG_INIT_POL,     init1)
    for x in cfg1:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Configurar 1
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x00000002)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg2))
    await axi_master.write_dword(regs.REG_INIT_POL,     init2)
    for x in cfg2:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Configurar 2 y 3
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x0000000C)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000001)
    await axi_master.write_dword(regs.REG_N_ADDR,       len(cfg3))
    await axi_master.write_dword(regs.REG_INIT_POL,     init3)
    for x in cfg3:
        await axi_master.write_dword(regs.REG_WR_DATA,          x)
        await axi_master.write_dword(regs.REG_WR_DATA_VALID,    1)
        # Aplicar
    await axi_master.write_dword(regs.REG_DIRECCIONES,  0x0000000F)
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000002)
        # Esperar
    for _ in range(50):
        await RisingEdge(dut.S_AXI_ACLK)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000055, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0055"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
        # Shutdown
    await axi_master.write_dword(regs.REG_CONTROL,      0x00000008)
    reg_status1 = await axi_master.read_dword(regs.REG_STATUS_01_16)
    reg_status2 = await axi_master.read_dword(regs.REG_STATUS_17_32)
    reg_err_cfg = await axi_master.read_dword(regs.REG_ERRORES_CFG)
    reg_err_blq = await axi_master.read_dword(regs.REG_ERR_CFG_BLOQ)
    assert reg_status1 == 0x00000000, f"*** Error. REG_STATUS_01_16 = 0x{reg_status1:08x} /= 0x0000_0000"
    assert reg_status2 == 0x00000000, f"*** Error. REG_STATUS_17_32 = 0x{reg_status2:08x} /= 0x0000_0000"
    assert reg_err_cfg == 0x00000000, f"*** Error. REG_ERRORES_CFG = 0x{reg_err_cfg:08x} /= 0x0000_0000"
    assert reg_err_blq == 0x00000000, f"*** Error. REG_ERR_CFG_BLOQ = 0x{reg_err_blq:08x} /= 0x0000_0000"
 
