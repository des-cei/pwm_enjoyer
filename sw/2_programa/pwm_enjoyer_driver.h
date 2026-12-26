/******************************************************************************
* Alejandro Martínez Salgado
* 13.06.2026
* PWM_ENJOYER Driver Functions
******************************************************************************/

#ifndef PWM_ENJOYER_DEFS_H
#define PWM_ENJOYER_DEFS_H

#include <stdint.h>

// Tamaño del mapa de registros (espacio AXI reservado para el IP)
#define MAP_SIZE  0x1000

// Estructura de instancia del IP
typedef struct {
    int         fd;
    void        *mapped;
    uint32_t    map_size;
} ip_t;

// Funciones
int      ip_open (ip_t *ip, const char *uio_dev);               // Apertura del IP
void     ip_close (ip_t *ip);                                   // Cierre del IP
void     ip_write (ip_t *ip, uint32_t offset, uint32_t value);  // Escritura de registros
uint32_t ip_read (ip_t *ip, uint32_t offset);                   // Lectura de registros

#endif