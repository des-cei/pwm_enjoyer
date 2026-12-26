/******************************************************************************
* Alejandro Martínez Salgado
* 11.01.2026
* PWM_ENJOYER Test Plan Application
******************************************************************************/

#include <stdio.h>
#include <stdint.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xil_io.h"
#include "sleep.h"
#include "mapa_reg.h"


int main()
{

    init_platform();

    /////////////////////////////////////////////////////////////////////////////
    // TEST 1.1 : Aplicación de 1 configuración en 1 módulo
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 1.1: Aplicación de 1 configuración en 1 módulo \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 1.2 : Aplicación de varias configuraciones en 1 módulo
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 1.2: Aplicación de varias configuraciones en 1 módulo \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // PWM_0, configuración: 3 estados, [2,1,1], polaridad inicial '0'.
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000003);
    Xil_Out32(REG_INIT_POL,         0x00000000);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // PWM_0, configuración: 2 estados, [4,4], polaridad inicial '0'.
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000000);
    Xil_Out32(REG_WR_DATA,          0x00000004);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000004);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 1.3 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado secuencial
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 1.3 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado secuencial \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // PWM_1, configuración: 3 estados, [2,1,1], polaridad inicial '0'
    Xil_Out32(REG_DIRECCIONES,      0x00000002);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000003);
    Xil_Out32(REG_INIT_POL,         0x00000000);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // PWM_2 y PWM_3, configuración: 2 estados, [3,7], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x0000000C);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000007);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar PWM_0, PWM_1, PWM_2 y PWM_3
    Xil_Out32(REG_DIRECCIONES,      0x0000000F);
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar PWM_0 y PWM_1
    Xil_Out32(REG_DIRECCIONES,      0x00000003);
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(5);
    // Apagar PWM_2 y PWM_3
    Xil_Out32(REG_DIRECCIONES,      0x0000000C);
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 1.4 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado por shutdown
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 1.4 : Aplicación simultánea de varias configuraciones en varios módulos. Apagado por shutdown \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // PWM_1, configuración: 3 estados, [2,1,1], polaridad inicial '0'
    Xil_Out32(REG_DIRECCIONES,      0x00000002);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000003);
    Xil_Out32(REG_INIT_POL,         0x00000000);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // PWM_2 y PWM_3, configuración: 2 estados, [3,7], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x0000000C);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000007);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar PWM_0, PWM_1, PWM_2 y PWM_3
    Xil_Out32(REG_DIRECCIONES,      0x0000000F);
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Shutdown
    Xil_Out32(REG_CONTROL,          SHUTDOWN);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 1.5 : Estimulación de todos los módulos. Apagado por shutdown
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 1.5 : Estimulación de todos los módulos. Apagado por shutdown \n\r");
    // PWM_0 hasta PWM_31, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0xFFFFFFFF);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_DIRECCIONES,      0xFFFFFFFF);
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Shutdown
    Xil_Out32(REG_CONTROL,          SHUTDOWN);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 2.1 : Valores mínimos
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 2.1 : Valores mínimos \n\r");
    // PWM_0, configuración: 2 estados, [1,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 2.2 : Valor máximo en N_ADDR
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 2.2 : Valor máximo en N_ADDR \n\r");
    // PWM_0, configuración: 128 estados, [1,2,3,...,128], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000080);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    for (uint32_t i = 0; i < 128; i++) {
        Xil_Out32(REG_WR_DATA,          0x00000001 + i);
        Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    }
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 2.3 : Valor máximo en WR_DATA
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 2.3 : Valor máximo en WR_DATA \n\r");
    // PWM_0, configuración: 2 estados, [500,33.554.431], polaridad inicial '0'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000000);
    Xil_Out32(REG_WR_DATA,          0x000001F4);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x01FFFFFF);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 2.4 : Configuración máxima
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 2.4 : Configuración máxima \n\r");
    // PWM_0, configuración: 128 estados, [33.554.431,...,33.554.431], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000080);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    for (uint32_t i = 0; i < 128; i++) {
        Xil_Out32(REG_WR_DATA,          0x01FFFFFF);
        Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    }
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(40);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(20);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 3.1 : Valor por debajo de mínimo en N_ADDR
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 3.1 : Valor por debajo de mínimo en N_ADDR \n\r");
    // PWM_0, configuración: 1 estado, [1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000001);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 3.2 : Valor por debajo de mínimo en WR_DATA
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 3.2 : Valor por debajo de mínimo en WR_DATA \n\r");
    // PWM_0, configuración: 4 estados, [1,0,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000000);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);   

    /////////////////////////////////////////////////////////////////////////////
    // TEST 3.3 : Valor por encima de máximo en N_ADDR
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 3.3 : Valor por encima de máximo en N_ADDR \n\r");
    // PWM_0, configuración: 129 estados, [1,2,3,...,129], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000081);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    for (uint32_t i = 0; i < 129; i++) {
        Xil_Out32(REG_WR_DATA,          0x00000001 + i);
        Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    }
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 3.4 : Valor por encima de máximo en WR_DATA
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 3.4 : Valor por encima de máximo en WR_DATA \n\r");
    // PWM_0, configuración: 2 estados, [1,33.554.431], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x02000000);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 3.5 : Valor por encima de máximo en la suma de estados
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 3.5 : Valor por encima de máximo en la suma de estados \n\r");
    // PWM_0, configuración: 129 estados, [33.554.432,…,33.554.432], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000081);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    for (uint32_t i = 0; i < 129; i++) {
        Xil_Out32(REG_WR_DATA,          0x02000000);
        Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    }
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 4.1 : Menos datos de los indicados
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 4.1 : Menos datos de los indicados \n\r");
    // PWM_0, configuración: 3 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000003);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 4.2 : Más datos de los indicados
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 4.2 : Más datos de los indicados \n\r");
    // PWM_0, configuración: 5 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000005);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);
        
    /////////////////////////////////////////////////////////////////////////////
    // TEST 5.1 : Aplicar antes de configurar
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 5.1 : Aplicar antes de configurar \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          APLICAR);    // Aplicar incorrecto
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 5.2 : Aplicar durante configuración
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 5.2 : Aplicar durante configuración \n\r");
    // PWM_0, configuración: 4 estados, [1,5,3,1], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          APLICAR);    // Aplicar incorrecto
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    
    /////////////////////////////////////////////////////////////////////////////
    // TEST 5.3 : Aplicar 2 configuraciones cortas mientras termina una muy larga
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 5.3 : Aplicar 2 configuraciones cortas mientras termina una muy larga \n\r");
    // PWM_0, configuración: 4 estados, [1,250.000,250.000,250.000], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000004);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000001);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x0003D090);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x0003D090);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x0003D090);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
        // sleep();
    // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000004);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
        // sleep();
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    // TEST 5.4 : Escribir 2 configuraciones sin aplicación
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 5.4 : Escribir 2 configuraciones sin aplicación \n\r");
    // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Espera
    sleep(5);
    // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000004);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(5);
        
    /////////////////////////////////////////////////////////////////////////////
    // TEST 6.1 : Reset global
    /////////////////////////////////////////////////////////////////////////////
    xil_printf("TEST 6.1 : Reset global \n\r");
    // PWM_0, configuración: 2 estados, [2,3], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000002);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000003);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Reset
    Xil_Out32(REG_RESET,            0x00000001);
    sleep(5);
    // PWM_0, configuración: 2 estados, [4,5], polaridad inicial '1'
    Xil_Out32(REG_DIRECCIONES,      0x00000001);
    Xil_Out32(REG_CONTROL,          CONFIGURAR);
    Xil_Out32(REG_N_ADDR,           0x00000002);
    Xil_Out32(REG_INIT_POL,         0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000004);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_WR_DATA,          0x00000005);
    Xil_Out32(REG_WR_DATA_VALID,    0x00000001);
    Xil_Out32(REG_CONTROL,          0x00000000);
    // Aplicar
    Xil_Out32(REG_CONTROL,          APLICAR);
    sleep(5);
    // Apagar
    Xil_Out32(REG_CONTROL,          APAGAR);
    sleep(5);
        

    ////////////////////////////////////////////////////////
    xil_printf("Test Plan finalizado\n\r");
    cleanup_platform();
    return 0;
}