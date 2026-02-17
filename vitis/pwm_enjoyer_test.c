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

// Direcciones AXI
#define BASE_ADDR           (XPAR_PWM_ENJOYER_AXI_0_BASEADDR)
#define ADDR_DIRECCIONES    (BASE_ADDR + 0x00)
#define ADDR_CONTROL        (BASE_ADDR + 0x04)
#define ADDR_WR_DATA        (BASE_ADDR + 0x08)
#define ADDR_WR_DATA_VALID  (BASE_ADDR + 0x0C)
#define ADDR_N_ADDR         (BASE_ADDR + 0x10)
#define ADDR_N_TOT_CYC      (BASE_ADDR + 0x14)
#define ADDR_PWM_INIT       (BASE_ADDR + 0x18)
#define ADDR_REDUNDANCIAS   (BASE_ADDR + 0x1C)
#define ADDR_ERRORES        (BASE_ADDR + 0x20)
#define ADDR_STATUS         (BASE_ADDR + 0x24)
#define ADDR_RESET          (BASE_ADDR + 0x28)

// Control
#define SHUTDOWN    0x00000001
#define APAGAR      0x00000002
#define ACTUALIZAR  0x00000004
#define CONFIGURAR  0x00000008

// Array de configuraciones
#define CONFIG_MAX_SIZE 200


int check_config(uint32_t n_addr, uint32_t n_tot) {
    // Protege ante n_addr =/ [2,128] y n_tot_cyc =/ [2, 0xFFFFFFFF] 
    if (((n_addr > 1) && (n_addr <= 128)) && ((n_tot > 1) && (n_tot <= 0xFFFFFFFF))) {
        return 1;
    } else {
        xil_printf("Configuración no válida\n\r");
        return 0;
    }    
}


void write_config(uint32_t c[], uint32_t n_addr, uint32_t n_tot, uint32_t init) {
    // Escribe en los registros de configuración
    Xil_Out32(ADDR_CONTROL,     CONFIGURAR);
    Xil_Out32(ADDR_N_ADDR,      n_addr);
    Xil_Out32(ADDR_N_TOT_CYC,   n_tot);
    Xil_Out32(ADDR_PWM_INIT,    init);
    for (uint32_t i = 0; i < n_addr; i++) {
        Xil_Out32(ADDR_WR_DATA, c[i]);
        Xil_Out32(ADDR_WR_DATA_VALID, 1);
    }
    return;
}

void write_config_wrong(uint32_t c[], uint32_t n_addr, uint32_t n_tot, uint32_t init) {
    // DEBUG: Escribe en los registros de configuración con un update intercalado
    Xil_Out32(ADDR_CONTROL,     CONFIGURAR);
    Xil_Out32(ADDR_N_ADDR,      n_addr);
    Xil_Out32(ADDR_N_TOT_CYC,   n_tot);
    Xil_Out32(ADDR_PWM_INIT,    init);
    for (uint32_t i = 0; i < n_addr; i++) {
        Xil_Out32(ADDR_WR_DATA, c[i]);
        Xil_Out32(ADDR_WR_DATA_VALID, 1);
        if (i == n_addr/2) {
            Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
            sleep(1);
        }
    }
    return;
}


int main()
{

    uint32_t config[CONFIG_MAX_SIZE];
    uint32_t n_addr;
    uint32_t n_tot;
    uint32_t init;

    init_platform();

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 1.1: Procedimiento normal (1 configuración)\n\r");
    // PWM_0
    static const uint32_t tmp_1_1[4] = {1,5,3,1};
    memcpy(config, tmp_1_1, sizeof(tmp_1_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 1.2: Procedimiento normal (3 configuraciones)\n\r");
    // PWM_0
    static const uint32_t tmp_1_2_1[4] = {1,5,3,1};
    memcpy(config, tmp_1_2_1, sizeof(tmp_1_2_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    // PWM_0
    static const uint32_t tmp_1_2_2[5] = {1,1,10,4,1};
    memcpy(config, tmp_1_2_2, sizeof(tmp_1_2_2));
    n_addr  = 5;
    n_tot   = 17;
    init    = 0;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    // PWM_0
    static const uint32_t tmp_1_2_3[3] = {10,20,15};
    memcpy(config, tmp_1_2_3, sizeof(tmp_1_2_3));
    n_addr  = 3;
    n_tot   = 45;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 2: Valores mínimos\n\r");
    // PWM_0
    static const uint32_t tmp_2[2] = {1,1};
    memcpy(config, tmp_2, sizeof(tmp_2));
    n_addr = 2;
    n_tot  = 2;
    init   = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 3: Valores por debajo de mínimos\n\r");
    // PWM_0
    static const uint32_t tmp_3[1] = {1};
    memcpy(config, tmp_3, sizeof(tmp_3));
    n_addr  = 1;
    n_tot   = 1;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 4.1: Valores máximos (en N_ADDR)\n\r");
    // PWM_0
    static uint32_t tmp_4_1[128];
    for (uint32_t j = 0; j < 128; j++) {
        tmp_4_1[j] = j + 1;
    }
    memcpy(config, tmp_4_1, sizeof(tmp_4_1));
    n_addr= 128;
    n_tot = 8256;
    init  = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 4.2: Valores máximos (en N_TOT_CYC)\n\r");
    // PWM_0
    static const uint32_t tmp_4_2[2] = {0xFFFF0000, 0x0000FFFF};
    memcpy(config, tmp_4_2, sizeof(tmp_4_2));
    n_addr  = 2;
    n_tot   = 0xFFFFFFFF;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(60);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(30);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 5: Valores por encima de máximos: supera N_ADDR\n\r");
    // PWM_0
    static uint32_t tmp_5[129];
    for (uint32_t j = 0; j < 129; j++) {
        tmp_5[j] = j + 1;
    }
    memcpy(config, tmp_5, sizeof(tmp_5));
    n_addr  = 129;
    n_tot   = 8385;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 6: Puesta en marcha y apagado simultáneos\n\r");
    // PWM_0, PWM_1 y PWM_2
    static uint32_t tmp_6[100];
    for (uint32_t j = 100; j > 0; j--) {
        tmp_6[j-1] = j;
    }
    memcpy(config, tmp_6, sizeof(tmp_6));
    n_addr  = 100;
    n_tot   = 5050;
    init    = 0;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000007);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 7: Puesta en marcha y apagado secuenciales\n\r");
    // PWM_0, PWM_1, PWM_2 y PWM_3
    static const uint32_t tmp_7[4] = {1,5,3,1};
    memcpy(config, tmp_7, sizeof(tmp_7));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    for (uint32_t h = 0; h < 4; h++) {
        Xil_Out32(ADDR_DIRECCIONES, (uint32_t)(1 << h));
        if (check_config(n_addr, n_tot) == 1) {
            write_config(config, n_addr, n_tot, init);
            Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        }
    }
    sleep(5);
    for (uint32_t l = 0; l < 4; l++) {
        Xil_Out32(ADDR_DIRECCIONES, (uint32_t)(1 << l));
        Xil_Out32(ADDR_CONTROL, APAGAR);
    }
    sleep(2);

    /////////////////////////////////////////////////////////////////////////////
    xil_printf("Test 8: Shutdown\n\r");
    // PWM_0, PWM_1, PWM_2 y PWM_3
    static const uint32_t tmp_8[4] = {1,5,3,1};
    memcpy(config, tmp_8, sizeof(tmp_8));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    for (uint32_t h = 0; h < 4; h++) {
        Xil_Out32(ADDR_DIRECCIONES, (uint32_t)(1 << h));
        if (check_config(n_addr, n_tot) == 1) {
            write_config(config, n_addr, n_tot, init);
            Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        }
    }
    sleep(5);
    Xil_Out32(ADDR_CONTROL, SHUTDOWN);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 9.1: Configuración incoherente por N_ADDR (menor de lo esperado)\n\r");
    // PWM_0
    static const uint32_t tmp_9_1[3] = {1,5,3};
    memcpy(config, tmp_9_1, sizeof(tmp_9_1));
    n_addr  = 4;
    n_tot   = 9;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 9.2: Configuración incoherente por N_ADDR (mayor de lo esperado)\n\r");
    // PWM_0
    static const uint32_t tmp_9_2[5] = {1,5,3,3,1};
    memcpy(config, tmp_9_2, sizeof(tmp_9_2));
    n_addr  = 4;
    n_tot   = 13;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 10.1: Configuración incoherente por N_TOT_CYC (menor de lo esperado)\n\r");
    // PWM_0
    static const uint32_t tmp_10_1[4] = {1,5,3,1};
    memcpy(config, tmp_10_1, sizeof(tmp_10_1));
    n_addr  = 4;
    n_tot   = 11;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 10.2: Configuración incoherente por N_TOT_CYC (mayor de lo esperado)\n\r");
    // PWM_0
    static const uint32_t tmp_10_2[4] = {1,5,3,1};
    memcpy(config, tmp_10_2, sizeof(tmp_10_2));
    n_addr  = 4;
    n_tot   = 9;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 11.1: Secuencia de programación incorrecta (config > update > update > config > update)\n\r");
    // PWM_0
    static const uint32_t tmp_11_1_1[4] = {1,5,3,1};
    memcpy(config, tmp_11_1_1, sizeof(tmp_11_1_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    // Actualizar anticipado
    Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
    // PWM_0
    static const uint32_t tmp_11_1_2[3] = {10,20,15};
    memcpy(config, tmp_11_1_2, sizeof(tmp_11_1_2));
    n_addr  = 3;
    n_tot   = 45;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 11.2: Secuencia de programación incorrecta (config > update > con//update//fig > update)\n\r");
    // PWM_0
    static const uint32_t tmp_11_2_1[4] = {1,5,3,1};
    memcpy(config, tmp_11_2_1, sizeof(tmp_11_2_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    // PWM_0
    static const uint32_t tmp_11_2_2[3] = {10,20,15};
    memcpy(config, tmp_11_2_2, sizeof(tmp_11_2_2));
    n_addr  = 3;
    n_tot   = 45;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config_wrong(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 11.3: Secuencia de programación incorrecta (config > update > config//update)\n\r");
    // No tiene sentido probarlo, ya que funciona siempre como debe por "el delay propio de la escritura AXI"

    ////////////////////////////////////////////////////////
    xil_printf("Test 12: Carga de configuraciones seguidas sin actualización intermedia\n\r");
    // PWM_0
    static const uint32_t tmp_12_1[4] = {1,5,3,1};
    memcpy(config, tmp_12_1, sizeof(tmp_12_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        sleep(5);
    }
    // PWM_0
    static const uint32_t tmp_12_2[3] = {10,20,15};
    memcpy(config, tmp_12_2, sizeof(tmp_12_2));
    n_addr  = 3;
    n_tot   = 45;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    ////////////////////////////////////////////////////////
    xil_printf("Test 13: Redundancias\n\r");
    // TODO : TBD

    ////////////////////////////////////////////////////////
    xil_printf("Test 14: Reset\n\r");
    // PWM_0
    static const uint32_t tmp_14_1[4] = {1,5,3,1};
    memcpy(config, tmp_14_1, sizeof(tmp_14_1));
    n_addr  = 4;
    n_tot   = 10;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    // Reset
    Xil_Out32(ADDR_RESET, 0x00000001);
    // PWM_0
    static const uint32_t tmp_14_2[3] = {10,20,15};
    memcpy(config, tmp_14_2, sizeof(tmp_14_2));
    n_addr  = 3;
    n_tot   = 45;
    init    = 1;
    Xil_Out32(ADDR_DIRECCIONES, 0x00000001);
    if (check_config(n_addr, n_tot) == 1) {
        write_config(config, n_addr, n_tot, init);
        Xil_Out32(ADDR_CONTROL, ACTUALIZAR);
        sleep(5);
    }
    Xil_Out32(ADDR_CONTROL, APAGAR);
    sleep(2);

    xil_printf("Test Plan finalizado\n\r");
    cleanup_platform();
    return 0;
}