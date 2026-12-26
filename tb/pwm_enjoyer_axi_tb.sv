//////////////////////////////////////////////////////////////////////////////////
// Módulo: pwm_enjoyer_axi_tb
// Autor: Alejandro Martínez Salgado
// Fecha de creación: 14.12.2025
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

// import axi_vip_pkg::*;  // NOTE : En Vivado 2024.2 esta librería está enlazada directamente
import pwm_enjoyer_axi_vip_bd_axi_vip_0_0_pkg::*;
import mapa_reg_pkg::*;

module pwm_enjoyer_axi_tb();

    // Puertos
    bit         aclk_i;
    bit         aresetn_i;
    bit[31:0]   pwm_o;

    // Reloj lento
    time clk_period = 20ns;
    // El rápido está declarado en el BD

    // Señales
    typedef logic [8*9-1:0] txt_9_char_t;
    txt_9_char_t            test = "";
    bit[1:0]                resp;

    // UUT
    pwm_enjoyer_axi_vip_bd_wrapper UUT (
        .aclk_i         (aclk_i),
        .aresetn_i      (aresetn_i),
        .pwm_o          (pwm_o)
        );

    // Declaración del Agente VIP
    pwm_enjoyer_axi_vip_bd_axi_vip_0_0_mst_t   master_agent;
    
    // Reloj (lento)
    always #(clk_period/2) aclk_i = ~aclk_i;

    // Reset inicial
    initial begin
        aresetn_i = 0;
        #100ns
        aresetn_i = 1;
    end

    // Stimuli
    initial begin

        // Nuevo agente
        master_agent = new("Master VIP Agent",UUT.pwm_enjoyer_axi_vip_bd_i.axi_vip_0.inst.IF);

        // Inicio agente
        master_agent.start_master();

        // Esperar al reset
        wait (aresetn_i == 1'b1);
        #100ns


        /////////////////////////////////////////////////////////////////////////////
        // TEST 1.1 : Aplicación de 1 configuración en 1 módulo
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 1.1";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 1.2 : Aplicación de varias configuraciones en 1 módulo
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 1.2";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // PWM_0, configuración: 3 estados, [2,1,1], polaridad inicial '0'.
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // PWM_0, configuración: 2 estados, [4,4], polaridad inicial '0'.
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 1.3 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado secuencial
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 1.3";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // PWM_1, configuración: 3 estados, [2,1,1], polaridad inicial '0'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // PWM_2 y PWM_3, configuración: 2 estados, [3,7], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_000C, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0007, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar PWM_0, PWM_1, PWM_2 y PWM_3
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_000F, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar PWM_0 y PWM_1
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        // Apagar PWM_2 y PWM_3
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_000C, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 1.4 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado por shutdown
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 1.4";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // PWM_1, configuración: 3 estados, [2,1,1], polaridad inicial '0'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // PWM_2 y PWM_3, configuración: 2 estados, [3,7], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_000C, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0007, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar PWM_0, PWM_1, PWM_2 y PWM_3
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_000F, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Shutdown
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0008, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 1.5 : Estimulación de todos los módulos. Apagado por shutdown
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 1.5";
        // PWM_0 hasta PWM_31, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'hFFFF_FFFF, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'hFFFF_FFFF, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Shutdown
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0008, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 2.1 : Valores mínimos
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 2.1";
        // PWM_0, configuración: 2 estados, [1,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 2.2 : Valor máximo en N_ADDR
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 2.2";
        // PWM_0, configuración: 128 estados, [1,2,3,...,128], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0080, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        for (int i = 0; i < 128; i++) begin
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001 + i, resp);
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        end
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 2.3 : Valor máximo en WR_DATA
        // NOTE : Completado con éxito. Se comenta por su larga duración
        /////////////////////////////////////////////////////////////////////////////
        // test = "TEST 2.3";
        // // PWM_0, configuración: 2 estados, [500,33.554.431], polaridad inicial '0'
        // master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0000, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_01F4, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h01FF_FFFF, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // // Aplicar
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        // #200ms
        // // Apagar
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        // #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 2.4 : Configuración máxima
        // NOTE : Demasiado largo para simularlo
        /////////////////////////////////////////////////////////////////////////////
        // test = "TEST 2.4";
        // // PWM_0, configuración: 128 estados, [33.554.431,...,33.554.431], polaridad inicial '1'
        // master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0080, resp);
        // master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        // for (int i = 0; i < 128; i++) begin
        //     master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h01FF_FFFF, resp);
        //     master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        // end
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // // Aplicar
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        // #20us
        // // Apagar
        // master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        // #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 3.1 : Valor por debajo de mínimo en N_ADDR
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 3.1";
        // PWM_0, configuración: 1 estado, [1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 3.2 : Valor por debajo de mínimo en WR_DATA
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 3.2";
        // PWM_0, configuración: 4 estados, [1,0,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 3.3 : Valor por encima de máximo en N_ADDR
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 3.3";
        // PWM_0, configuración: 129 estados, [1,2,3,...,129], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0081, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        for (int i = 0; i < 129; i++) begin
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001 + i, resp);
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        end
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 3.4 : Valor por encima de máximo en WR_DATA
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 3.4";
        // PWM_0, configuración: 2 estados, [1,33.554.431], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0200_0000, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        /////////////////////////////////////////////////////////////////////////////
        // TEST 3.5 : Valor por encima de máximo en la suma de estados
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 3.5";
        // PWM_0, configuración: 129 estados, [33.554.432,…,33.554.432], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0081, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        for (int i = 0; i < 129; i++) begin
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0200_0000, resp);
            master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        end
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 4.1 : Menos datos de los indicados
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 4.1";
        // PWM_0, configuración: 3 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 4.2 : Más datos de los indicados
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 4.2";
        // PWM_0, configuración: 5 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 5.1 : Aplicar antes de configurar
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 5.1";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);    // Aplicar incorrecto
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 5.2 : Aplicar durante configuración
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 5.2";
        // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);    // Aplicar incorrecto
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 5.3 : Aplicar 2 configuraciones cortas mientras termina una muy larga
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 5.3";
        // PWM_0, configuración: 4 estados, [1,250.000,250.000,250.000], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0003_D090, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0003_D090, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0003_D090, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #5ms
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #5ms
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 5.4 : Escribir 2 configuraciones sin aplicación
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 5.4";
        // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Espera
        #20us
        // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us
        

        /////////////////////////////////////////////////////////////////////////////
        // TEST 6.1 : Reset global
        /////////////////////////////////////////////////////////////////////////////
        test = "TEST 6.1";
        // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0003, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Reset
        master_agent.AXI4LITE_WRITE_BURST(REG_RESET,            0, 32'h0000_0001, resp);
        #20us
        // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
        master_agent.AXI4LITE_WRITE_BURST(REG_DIRECCIONES,      0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_N_ADDR,           0, 32'h0000_0002, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_INIT_POL,         0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0004, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA,          0, 32'h0000_0005, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_WR_DATA_VALID,    0, 32'h0000_0001, resp);
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0000, resp);
        // Aplicar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0002, resp);
        #20us
        // Apagar
        master_agent.AXI4LITE_WRITE_BURST(REG_CONTROL,          0, 32'h0000_0004, resp);
        #20us


        $finish;
    end

endmodule