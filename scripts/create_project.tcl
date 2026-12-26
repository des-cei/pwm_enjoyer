##########################################################
##                                                      ##
##          Digital Embedded Systems (DES)              ##
##       Centro de Electronica Industrial (CEI)         ##
##      Universidad Politecnica de Madrid (UPM)         ##
##                                                      ##
##########################################################

##########################################################
## Generación del proyecto
##########################################################

# Variable de depuración (debug o impl)
set debug [lindex $argv 0]

# Actualizar los repositorios de Boards
set_param board.repoPaths {C:/Users/ajmsalgado/AppData/Roaming/Xilinx/Vivado/2024.2/xhub/board_store/xilinx_board_store/XilinxBoardStore/Vivado/2024.2/boards}

set prj_name "PWM_ENJOYER"

create_project -force $prj_name $prj_name -part xc7z020clg400-1
set_property "target_language" "VHDL" [current_project]

## Añadir PYNQ-Z2
set_property board_part tul.com.tw:pynq-z2:part0:1.0 [current_project]

## Añadir los ficheros fuente
add_files -fileset sources_1 ../rtl/status_leds_16.vhd
add_files -fileset sources_1 ../rtl/pwm_enjoyer_axi.vhd
add_files -fileset sources_1 ../rtl/pwm_enjoyer.vhd
add_files -fileset sources_1 ../rtl/control_unit.vhd
add_files -fileset sources_1 ../rtl/wr_check.vhd
add_files -fileset sources_1 ../rtl/pwm_top.vhd
add_files -fileset sources_1 ../rtl/pwm_fsm.vhd
add_files -fileset sources_1 ../rtl/next_rd_addr.vhd
add_files -fileset sources_1 ../rtl/pwm_bram_ctrlr.vhd
add_files -fileset sources_1 ../rtl/bram_dualport.vhd
add_files -fileset sources_1 ../rtl/pwm_counter.vhd
add_files -fileset sources_1 ../rtl/pwm_pkg.vhd
add_files -fileset sources_1 ../rtl/mapa_reg_pkg.vhd

## Añadir los ficheros de simulación
add_files -fileset sim_1 ../tb/status_leds_16_tb.vhd
add_files -fileset sim_1 ../tb/pwm_enjoyer_axi_tb.sv
add_files -fileset sim_1 ../tb/control_unit_tb.vhd
add_files -fileset sim_1 ../tb/wr_check_tb.vhd
add_files -fileset sim_1 ../tb/pwm_fsm_tb.vhd
add_files -fileset sim_1 ../tb/next_rd_addr_tb.vhd
add_files -fileset sim_1 ../tb/pwm_bram_ctrlr_tb.vhd
add_files -fileset sim_1 ../tb/bram_dualport_tb.vhd
add_files -fileset sim_1 ../tb/pwm_counter_tb.vhd
add_files -fileset sim_1 ../tb/mapa_reg_pkg.sv

## Añadir los ficheros de constrains
add_files -fileset constrs_1 ../constr/pynq.xdc
add_files -fileset constrs_1 ../constr/timing.xdc
set_property USED_IN {implementation} [get_files timing.xdc]
set_property PROCESSING_ORDER LATE    [get_files timing.xdc]

## Importar los BD y generar los Wrapper

# BD del AXI VIP
source ../scripts/pwm_enjoyer_axi_vip_bd.tcl
validate_bd_design
save_bd_design
set bd_name [current_bd_design]
set bd_file [get_files [format "%s.bd" $bd_name]]
set wrapper_file [make_wrapper -files $bd_file -top]
add_files $wrapper_file

# BD de diseño
source ../scripts/pwm_enjoyer_bd.tcl
validate_bd_design
save_bd_design
set bd_name [current_bd_design]
set bd_file [get_files [format "%s.bd" $bd_name]]
set wrapper_file [make_wrapper -files $bd_file -top]
add_files $wrapper_file

## Módulos TOP
set_property top pwm_enjoyer_bd_wrapper [get_filesets sources_1]
set_property top pwm_enjoyer_axi_tb [get_filesets sim_1]
