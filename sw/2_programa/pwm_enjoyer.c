/******************************************************************************
* Alejandro Martinez Salgado
* 13.06.2026
* PWM_ENJOYER Full Program
******************************************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <time.h>
#include "pwm_enjoyer_driver.h"
#include "mapa_reg.h"
#include <string.h>
#include <stdint.h>
#include <sys/inotify.h>
#include <inttypes.h>

#ifdef SIM
    #define PATH_ENTRADAS "./gen_entradas.json"
#else
    #define PATH_ENTRADAS "./entradas.json"
#endif
#define MAX_ENTRADAS    10000
#define BUF_SIZE        4096

// Datos de entrada
typedef struct {
    uint32_t    registro;
    uint32_t    dato;
} entrada_t;

// Apertura del IP
int ip_open (ip_t *ip, const char *uio_dev) {

    #ifdef SIM

        // Tamano del mapeo
        ip->map_size = MAP_SIZE;


        // Simulacion de apertura del dispositivo
        ip->fd = -1;

        // Simulacion del mapeo de memoria
        ip->mapped = calloc(1, ip->map_size);
        if (ip->mapped == NULL) {
            perror("calloc");
            return -1;
        }

        return 0;

    #else

        // Tamano del mapeo
        ip->map_size = MAP_SIZE;

        // Apertura del dispositivo. Lectura y escritura mediante accesos sincronos
        ip->fd = open(uio_dev, O_RDWR | O_SYNC);
        if (ip->fd < 0) {
            perror("Error abriendo dispositivo UIO");
            return -1;
        }

        // Mapeo de la memoria
        ip->mapped = mmap(NULL, ip->map_size, PROT_READ | PROT_WRITE, MAP_SHARED, ip->fd, 0);  // Offset 0 para UIO
        if (ip->mapped == MAP_FAILED) {
            perror("Error en mmap");
            close(ip->fd);
            return -1;
        }

        return 0;
    #endif
}

// Cierre del IP
void ip_close (ip_t *ip) {

    #ifdef SIM

        // Desmapear memoria simulada
        free(ip->mapped);

    #else

        // Desmapear memoria
        if ((ip->mapped) && (ip->mapped != MAP_FAILED)) {
            munmap(ip->mapped, ip->map_size);
        }

        // Cerrar acceso al dispositivo para mapear recursos
        if (ip->fd >= 0) {
            close(ip->fd);
        }
    #endif
}

// Escritura de registros
void ip_write (ip_t *ip, uint32_t offset, uint32_t value) {
    volatile uint32_t *reg = (volatile uint32_t *)((uint8_t *)ip->mapped + offset);
    *reg = value;
}

// Lectura de registros
uint32_t ip_read (ip_t *ip, uint32_t offset) {
    volatile uint32_t *reg = (volatile uint32_t *)((uint8_t *)ip->mapped + offset);
    return *reg;
}

// Parsear el .json
static int parsear_json (const char *path, entrada_t *entradas, int max_entradas) {

    // Comprobar existencia del archivo
    FILE *f = fopen(path, "r");
    if (!f) {
        perror("Error abriendo archivo");
        return -1;
    }

    int cnt = 0;
    char linea[64];
    uint32_t reg = 0, val = 0;
    char reg_str[32], val_str[32];

    // Buscar linea a linea los pares reg - dato
    while (fgets(linea, sizeof(linea), f) && cnt < max_entradas) {
        if (sscanf(linea, " { \"reg\": \"%31[^\"]\", \"val\": \"%31[^\"]\" }", reg_str, val_str) == 2) {
            reg = (uint32_t)strtoul(reg_str, NULL, 0);
            val = (uint32_t)strtoul(val_str, NULL, 0);
            entradas[cnt].registro = reg;
            entradas[cnt].dato = val;
            cnt++;
        }
    }

    // Cerrar archivo
    fclose(f);
    return cnt;
}

// Escribir en todos los registros
static void escribir_entradas (ip_t *ip, entrada_t *entradas, int n) {
    for (int i = 0; i < n; i++) {
        printf("WR Registro 0x%02X: Valor 0x%08X \n", entradas[i].registro, entradas[i].dato);
        ip_write(ip, entradas[i].registro, entradas[i].dato);
        usleep(1);  // 1 us de espacio entre escrituras para garantizar el correcto funcionamiento
    }
}

// Main
int main (void) {
    ip_t pwm_enjoyer_ip;
    int n;                              // Número de registros leídos
    entrada_t entradas[MAX_ENTRADAS];   // Estructura de entradas

    // Abrir el IP
    if (ip_open(&pwm_enjoyer_ip, "/dev/uio0") < 0) {
        return 1;
    }

    // Aplicar entradas iniciales si el fichero existe
    n = parsear_json(PATH_ENTRADAS, entradas, MAX_ENTRADAS);
    if (n > 0) {
        printf("[INIT] Aplicando configuración inicial \n");
        escribir_entradas(&pwm_enjoyer_ip, entradas, n);
    } else {
        printf("[NO INIT] No se ha encontrado configuración inicial \n");
    }

    // Instancia de inotify para detectar cambios en entradas.json
    int ifd = inotify_init();
    if (ifd < 0) {
        perror("inotify_init");
        ip_close(&pwm_enjoyer_ip);
        return 1;
    }

    // Vigilar directamente el fichero, solo IN_CLOSE_WRITE
    int wd = inotify_add_watch(ifd, PATH_ENTRADAS, IN_CLOSE_WRITE);
    if (wd < 0) {
        perror("inotify_add_watch");
        ip_close(&pwm_enjoyer_ip);
        return 1;
    }

    // Bucle de escucha
    printf("[READY] Escuchando cambios en %s ... \n", PATH_ENTRADAS);
    char buf[BUF_SIZE] __attribute__((aligned(__alignof__(struct inotify_event))));
    while (1) {
        int len = read(ifd, buf, BUF_SIZE);
        if (len < 0) {
            perror("read inotify");
            break;
        }

        // Iterar sobre todos los eventos del buffer
        char *ptr = buf;
        while (ptr < buf + len) {
            struct inotify_event *ev = (struct inotify_event *)ptr;
            // Modificacion el el fichero
            if (ev->mask & IN_CLOSE_WRITE) {
                printf("[UPDATE] Cambio detectado, procesando... \n");
                n = parsear_json(PATH_ENTRADAS, entradas, MAX_ENTRADAS);
                if (n > 0) {
                    escribir_entradas(&pwm_enjoyer_ip, entradas, n);
                } else {
                    fprintf(stderr, "[WARN] No se pudieron leer entradas \n");
                }
            }
            ptr += sizeof(struct inotify_event) + ev->len;
            // Salida del bucle
            // NOTE : La forma de detener automaticamente el programa es
            // NOTE :   mediante la escritura de un SHUTDOWN
            for (int i = 0; i < n; i++) {
                if ((entradas[i].registro == (0x000000FF & REG_CONTROL)) && (entradas[i].dato == SHUTDOWN)) {
                    printf("[OFF] SHUTDOWN encontrado \n");
                    goto close;
                }
            }
        }
    }
    
    close:
        printf("[OFF] Cerrando dispositivo \n");
        inotify_rm_watch(ifd, wd);
        close(ifd);
        ip_close(&pwm_enjoyer_ip);

    return 0;
}