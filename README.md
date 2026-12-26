# PWM ENJOYER

Este repositorio contiene todos los ficheros fuente, simulaciones y documentos relativos al módulo PWM_ENJOYER, desde la regeneración automática del hardware en Vivado hasta su interacción con el software.


## Sistema de carpetas

El repositorio contiene la siguiente estructura de carpetas

```vhdl
./
├── bin/ -----------------------------> Contiene los binarios resultantes del proyecto de Vivado       
├── build/ ---------------------------> Proyecto de Vivado
├── constr/ --------------------------> Archivos de constrains para el proyecto de Vivado
├── docs/ ----------------------------> Documentación
│   ├── mapa_reg/ --------------------> Mapas de registros en diferentes lenguajes
│   │   └── mapa_reg.xlsm ------------> Referencia y generador del mapa de registros
│   └── test_plan.xlsx ---------------> Test Plan
├── rpt/ -----------------------------> Reports resultantes del proyecto de Vivado
├── rtl/ -----------------------------> Archivos fuentes .vhd
├── scripts/ -------------------------> Scripts .tcl para la regeneración del proyecto de Vivado
├── sw/ ------------------------------> Archivos del proyecto software
│   ├── 0_test_baremetal/ ------------> Simulación proyecto en Baremetal
│   │   └── gen_test-baremetal.sh ----> Script para autogenerar el proyecto de Vitis en Baremetal
│   ├── 1_artefactos/ ----------------> Archivos necesarios para construir el proyecto en Linux
│   │   └── gen_sd_files.sh ----------> Script para autogenerar los archivos necesarios a cargar en la SD
│   └── 2_programa/ ------------------> Ficheros relativos a la aplicación SW
├── tb/ ------------------------------> Archivos de simulación .vhd y test autoverificados
│   ├── repetir_run_autotest.sh ------> Script para lanzar múltiples test autoverificados
│   ├── run_autotest.py --------------> Script para lanzar un test autoverificado
│   └── autotest/ --------------------> Test autoverificados
│       └── logs/ --------------------> Reportes de los test autoverificados
├── build_prj.bat --------------------> Script para regenerar el proyecto de Vivado en Windows
├── build_prj.sh ---------------------> Script para regenerar el proyecto de Vivado en Linux
└── readme.md
```


## Regeneración del proyecto de Vivado

En primer lugar, todo el directorio anterior tiene que estar en una ruta lo más corta posible y que **no contenga espacios**.

Para reconstruir el proyecto hardware, tan solo hay que ejecutar el archivo `build_prj` según el sistema operativo deseado. Este script despliega una terminal y, en función de las opciones seleccionadas, crea y corre en _**build/**_ `run_all.tcl`, el cual ejecuta secuencialmente los _.tcl_ contenidos en la carpeta _**scripts/**_, generando el proyecto de Vivado completo en la carpeta _**build/**_.

Este ejecutable da la opción de sintetizar, implementar y generar los archivos binarios de salida automáticamente. Si se elige esta opción se crean automáticamente las carpetas _**bin/**_ y _**rpt/**_, que contienen respectivamente los archivos binarios (_.bit_, _.xsa_, _.ltx_, etc.) y los logs de síntesis, implementación, timing, utilización de recursos y otros reportes interesantes del proyecto de Vivado.

Para reconstruir correctamente el proyecto de Vivado hay que modificar el script `create_project.tcl`. Dentro de él, se define el nombre del proyecto, el hardware objetivo (en este caso, una PYNQ Z2), todos los _.vhd_ fuente y de simulación de las carpetas _**rtl/**_ y _**tb/**_ y los archivos de constrains _.xdc_ de la carpeta _**constr/**_. `create_project.tcl` generará un proyecto de depuración o un proyecto final, con diferentes fuentes, en función de lo especificado desde el `build_prj`.


### Variables a modificar en los scripts de regeneración

| Variable | Fichero | Parámetro | Valor | Nota
| :--- | :--- | :--- | :--- | :--- |
| Ruta Vivado Boards | create_prj.tcl | board.repoPaths | Ruta
| Reloj lento | pwm_enjoyer_bd.tcl | CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ | n
| Reloj rápido | pwm_enjoyer_bd.tcl | CONFIG.PCW_FPGA1_PERIPHERAL_FREQMHZ | n
| Nº PWMs | pwm_enjoyer_bd.tcl | CONFIG.G_PWM_N | n
| Módulo checkeo cfgs | pwm_enjoyer_bd.tcl | CONFIG.G_CHECK_CFG_ERR | true / false | Nota 2
| Global Retiming | gen_output_files.tcl | STEPS.SYNTH_DESIGN.ARGS.GLOBAL_RETIMING | on / off


## Mapa de registros

Todos los registros del módulo PWM_ENJOYER están declarados en la hoja de Excel `mapa_reg.xlsm`. Esta hoja de cálculo contiene una macro que genera automáticamente el diccionario de registros en diferentes lenguajes de programación para ser importados allá donde sean útiles, por ejemplo, en las simulaciones hardware (_mapa_reg_pkg.vhd_), en los test autoverificados en Python (_mapa_reg.py_) y los ficheros software (_mapa_reg.h_). 

Estos archivos autogenerados **no deben modificarse manualmente**, y con cada modificación del Excel han de ser copiados allá donde sean necesarios.


## Ejemplo de uso

Cargar la configuración [3,2,4], primer estado a nivel alto, en los módulos 0, 8 y 16:
```py
>> REG_DIRECCIONES      = 0x0001_0101   # Módulos: 0, 8 y 16
>> REG_CONTROL          = 0x0000_0001   # Op: escribir configuración (Nota 1)
>> REG_N_ADDR           = 0x0000_0003   # Número de estados: 3
>> REG_INIT_POL         = 0x0000_0001   # Polaridad inicial: 1
>> REG_WR_DATA          = 0x0000_0003   # Valor: 3
>> REG_WR_DATA_VALID    = 0x0000_0001   # Confirmar valor
>> REG_WR_DATA          = 0x0000_0002   # Valor: 2
>> REG_WR_DATA_VALID    = 0x0000_0001   # Confirmar valor
>> REG_WR_DATA          = 0x0000_0004   # Valor: 4
>> REG_WR_DATA_VALID    = 0x0000_0001   # Confirmar valor
>> REG_CONTROL          = 0x0000_0000   # Op: fin escribir configuración
>> # (Nota 2)
```
Aplicar la configuración anterior en los módulos 0, 8 y 16:
```py
>> REG_DIRECCIONES      = 0x0001_0101   # Módulos: 0 y 16
>> REG_CONTROL          = 0x0000_0002   # Op: aplicar configuración
```

Apagar el módulo 8, dejando que se acabe su ciclo:
```py
>> REG_DIRECCIONES      = 0x0000_0100   # Módulos: 8
>> REG_CONTROL          = 0x0000_0004   # Op: apagar
```

Apagar forzosamente los módulos 0 y 16:
```py
>> REG_DIRECCIONES      = 0x0001_0001   # Módulos: 0 y 16
>> REG_CONTROL          = 0x0000_0008   # Op: shutdown
```

_(Nota 1): Ver el mapa_reg.xlsx para comprobar todas las opciones de configuración en el registro REG_CONTROL._

_(Nota 2) Entre las operaciones de escritura REG_CONTROL = 0 y cualquiera que sea la siguiente, el diseño requiero 5 ciclos del reloj lento para terminar de comprobar si la configuración escrita es válida o no. Si el protocolo AXI no cumple esta latencia, habrá que meter el retardo correspondiente entre las dos operaciones de escritura._ 
_Esto es obligatorio se se ha sintetizado el módulo de comprobación de errores (G_CHECK_CFG_ERR = true). En caso contrario, nunca es necesario controlar esta latencia._


## Debuging sin HW

Durante la depuración sin presencia de la placa el mapeo de memoria es innaccesible, así que se debe virtualizar. Además, la librería _inotify_ presente en `pwm_enjoyer.c` no funciona correctamente dentro del directorio **/mnt**. Por ello, se crea una alternativa para poder testear el SW sin tener el HW. Es necesario tener acceso a una terminal de Linux, por ejemplo, mediante WSL.

1. Crear una carpeta en un directorio de Linux accesible, y navegar hasta ella. Definir esa ruta dentro del archivo `makefile`.
```bash
>> mkdir /home/user/pwm_enjoyer
>> cd /home/user/pwm_enjoyer
```
2. Copiar en ella los archivos:
- `pwm_enjoyer_defs.c`
- `pwm_enjoyer_defs.h`
- `pwm_enjoyer_main.c`
- `generador_entradas.py`
- `gen_entradas.json`
- `Makefile`
3. La generación de entradas se emula ejecutando `generador_entradas.py`, que crea un archivo `gen_entradas.json`, simulando con datos aleatorios el funcionamiento de `entradas.json`.
```bash
>> python3 generador_entradas.py
```
4. En otra terminal de Linux paralela, ejecutar el `makefile` que compila y ejecuta estre programa de simulación.
```bash
>> make sim
```


## Archivos para cargar un Linux con la aplicación en la SD de arranque

1. Nos encontramos en la ruta /sw/1_artefactos y partimos de los ficheros:
- ../bin/`pwm_enjoyer_bd_wrapper.bin`
- ../bin/`pwm_enjoyer_bd_wrapper.xsa` 
- ./`noble-pynq_strela_260217.img`
- ./`zynq-pynq-z1.dts.orig`
- ./`generate_sd_files.sh` ===> Automatiza todos estos pasos. 

2. Quemar en la SD noble-pynq_strela_260217.img. Para ello he usado, desde Windows, el programa balenaEtcher. Este paso genera varios archivos en la SD. Traemos al directorio el `u-boot.img` para modificarlo.

3. Si se ha modificado la PS en el diseño de Vivado, habrá cambiado el u-boot.elf y con ello el boot.bin. Para obtener el `boot.elf`, se ejecuta:
```bash
dumpimage -T flat_dt -p 0 -o u-boot-nodtb.bin u-boot.img
dumpimage -T flat_dt -p 1 -o u-boot.dtb u-boot.img
cat u-boot-nodtb.bin u-boot.dtb > u-boot.bin
sudo apt install binutils-arm-linux-gnueabihf
arm-linux-gnueabihf-objcopy -I binary -O elf32-littlearm -B arm --rename-section .data=.text,alloc,load,code,contents u-boot.bin u-boot.o
arm-linux-gnueabihf-ld -Ttext=0x04000000 -e 0x04000000 u-boot.o -o u-boot.elf
```

4. Con Vitis, generar un proyecto de plataforma para el .xsa y Linux. Buildearlo y traer al directorio los ficheros `fsbl.elf`y `pl.dtsi`.

5. Con Vitis, generar el `boot.bin` a partir del *fsbl.elf* (bootloader), *pwm_enjoyer_bd_wrapper.bin* (datafile) y *u-boot.elf* (datafile). Traerlo al directorio.

6. Del pl.dtsi, buscar la descripción del IP dentro del módulo *amba_pl*. Copiarla y pegarla en en *zynq-pynq-z1.dts.orig*, generando `zynq-pynq-z1.dts`. Además, hay que modificar la compatibilidad, sustituyendo lo que hay por:
```dts
compatible = "generic-uio";
```

7. Compilar *zynq-pynq-z1.dts* mediante:
```bash
sudo apt install device-tree-compiler
dtc -I dts -O dtb -@ -o zynq-pynq-z1.dtb zynq-pynq-z1.dts
```

8. Copiar el **boot.bin** y el **zynq-pynq-z1.dtb** en la SD.


## Cargar el programa en la PYNQ-Z2

1. Introducir la MicroSD, colocar el jumper en la posición de arranque desde SD y encender la placa
2. Abrir un puerto serie a `115200` baudios. Tras unos segundos, empezará a correr el SO.
3. En una terminal, ir al directorio:
```bash
>> cd /home/strela
```
4. Copiar en él los archivos:
- `pwm_enjoyer.c`: código principal del programa.
- `pwm_enjoyer_defs.h`: archivo de cabeceras y funciones.
- `mapa_reg.h`: archivo de direcciones de los registros.
- `entradas.json`: contiene los pares "dirección-dato" que espera recibir el IP expresado en el formato:
```json
[
  { "reg": "0x00", "val": "0x00010101" },
  { "reg": "0x04", "val": "0x00000001" },
]
```
Para copiarlos, lo más fácil es hacerlo mediante _nano_:
```serial
>>> touch pwm_enjoyer.c
>>> nano pwm_enjoyer.c
Copiar y pegar el texto. Guardar el archivo.
```

5. Compilar el programa.
```bash
>> gcc pwm_enjoyer.c -o pwm_enjoyer
```
6. Ejecutar el programa. La aplicación empezará a correr y el módulo reaccionará ante nuevas `entradas.json`.
```bash
>> ./pwm_enjoyer
```
Los pasos 5 y 6 anteriores se pueden automatizar con el archivo `Makefile`:
```bash
>> make run
```
7. El programa espera modificaciones sobre `entradas.json` para aplicar diferentes configuraciones. Una petición de `SHUTDOWN` finaliza el programa. La ejecución también se se puede detener con `CTRL+C` sobre la terminal.

## Conectar por SSH
1. Configurar la IP del PC a 168.192.2.10, máscara 255.255.255.0
2. Si la tarjeta no la tiene, configurar su ip:
```bash
ip addr add 192.168.2.1/24 dev end0
```
3. Conectarse por SSH:
```bash
ssh strela@192.168.2.1
password: strela
```
3. Verificar que se puede sobre escribir _entradas.json_:
```bash
ls -l /home/strela/entradas.json
```
Si aparece _root root_ no podremos. Hay que cambiar el propietario:
```bash
chown strela:strela /home/strela/entradas.json
chmod 644 /home/strela/entradas.json
```
4. Copiar archivos mediante:
```bash
scp C:\ruta\archivo.bin strela@192.168.2.1:/home/strela/
```
