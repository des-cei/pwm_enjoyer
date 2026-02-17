##########################################################
##                                                      ##
##          Digital Embedded Systems (DES)              ##
##       Centro de Electronica Industrial (CEI)         ##
##      Universidad Politecnica de Madrid (UPM)         ##
##                                                      ##
##########################################################

## USER ##################################################
# Seleccionar proyecto Debug (true) o Implementación (false)
set debug false
# Seleccionar generación automática de Bitstream
set gen_output_files true
##########################################################

##########################################################
## Generación del proyecto
##########################################################
set prj_name "PWM_ENJOYER"

create_project -force $prj_name $prj_name -part xc7z020clg400-1
set_property "target_language" "VHDL" [current_project]

## Add PYNQ-Z2
set_property board_part tul.com.tw:pynq-z2:part0:1.0 [current_project]

## Add IPs
set_property ip_repo_paths "../ip" [current_project]
update_ip_catalog

## Add source files here
add_files -fileset sources_1 ../rtl/pwm_enjoyer_axi.vhd
add_files -fileset sources_1 ../rtl/pwm_enjoyer.vhd
add_files -fileset sources_1 ../rtl/control_unit.vhd
add_files -fileset sources_1 ../rtl/config_error.vhd
add_files -fileset sources_1 ../rtl/pwm_top.vhd
add_files -fileset sources_1 ../rtl/pwm_dp_mem.vhd
add_files -fileset sources_1 ../rtl/bram_dualport.vhd
add_files -fileset sources_1 ../rtl/state_ctrlr.vhd
add_files -fileset sources_1 ../rtl/pwm_counter.vhd
add_files -fileset sources_1 ../rtl/my_pkg.vhd
if {$debug} {
	add_files -fileset sources_1 ../rtl/contador_32_bits.vhd
}

## Add simulation files here
add_files -fileset sim_1 ../tb/pwm_enjoyer_axi_tb.sv
add_files -fileset sim_1 ../tb/pwm_enjoyer_tb.vhd
add_files -fileset sim_1 ../tb/control_unit_tb.vhd
add_files -fileset sim_1 ../tb/config_error_tb.vhd
add_files -fileset sim_1 ../tb/pwm_top_autotest_tb.vhd
add_files -fileset sim_1 ../tb/pwm_top_tb.vhd
add_files -fileset sim_1 ../tb/pwm_dp_mem_autotest_tb.vhd
add_files -fileset sim_1 ../tb/pwm_dp_mem_tb.vhd
add_files -fileset sim_1 ../tb/state_ctrlr_autotest_tb.vhd
add_files -fileset sim_1 ../tb/state_ctrlr_tb.vhd
add_files -fileset sim_1 ../tb/pwm_counter_tb.vhd

## Add constraint files here (only for FPGA implementation)
add_files -fileset constrs_1 ../constr/pynq.xdc
if {$debug} {
	set debug_xdc "../constr/pynq_debug.xdc"
	if {[file exists $debug_xdc]} {
		add_files -fileset constrs_1 $debug_xdc
		set_property target_constrs_file $debug_xdc [current_fileset -constrset]
	} else {
		puts ">> Error: No se han encontrado ILAs."
	}
}

## Import BD and generate Top Wrapper
if {$debug} {
	source ../scripts/pwm_enjoyer_bd_debug.tcl
	validate_bd_design
	save_bd_design
	set bd_name [current_bd_design]
	set bd_file [get_files [format "%s.bd" $bd_name]]
	set wrapper_file [make_wrapper -files $bd_file -top]
	add_files $wrapper_file
} else {
	source ../scripts/pwm_enjoyer_bd.tcl
	validate_bd_design
	save_bd_design
	set bd_name [current_bd_design]
	set bd_file [get_files [format "%s.bd" $bd_name]]
	set wrapper_file [make_wrapper -files $bd_file -top]
	add_files $wrapper_file
}
source ../scripts/pwm_enjoyer_axi_vip_bd.tcl
validate_bd_design
save_bd_design
set bd_name [current_bd_design]
set bd_file [get_files [format "%s.bd" $bd_name]]
set wrapper_file [make_wrapper -files $bd_file -top]
add_files $wrapper_file

## Top module files
if {$debug} {
	set_property top pwm_enjoyer_bd_debug_wrapper [get_filesets sources_1]
} else {
	set_property top pwm_enjoyer_bd_wrapper [get_filesets sources_1]
}
set_property top pwm_enjoyer_axi_tb [get_filesets sim_1]

##########################################################
## Generación de los Outputs Files
##########################################################
if {$gen_output_files} {
	# Rutas
	set prj_dir 	[get_property DIRECTORY [current_project]]
	set reports_dir [file normalize "$prj_dir/../../rpt"]
	set bin_dir     [file normalize "$prj_dir/../../bin"]
	set runs_dir 	"$prj_dir/[current_project].runs"
	set top_name 	[get_property TOP [current_fileset]]

	# Generar bitstream
	launch_runs impl_1 -to_step write_bitstream
	wait_on_run impl_1

	# Crear directorios si no existen
	file mkdir $reports_dir
	file mkdir $bin_dir

	# Abrir diseño implementado
	open_run impl_1

	# Reportes y logs interesantes
	report_utilization -hierarchical -file "$reports_dir/utilization.rpt"
	report_drc -file "$reports_dir/drc.rpt"
	report_timing_summary -file "$reports_dir/timing_summary.rpt"
	file copy -force "$runs_dir/synth_1/runme.log" "$reports_dir/synth.log"
	file copy -force "$runs_dir/impl_1/runme.log" "$reports_dir/impl.log"

	# Binarios
	set bitfile "$runs_dir/impl_1/${top_name}.bit"
	file copy -force $bitfile "$bin_dir/${top_name}.bit"
	set ltxfile "$runs_dir/impl_1/${top_name}.ltx"
	if {[file exists $ltxfile]} {
		file copy -force $ltxfile "$bin_dir/${top_name}.ltx"
	}
	#write_hw_platform -fixed -include_bit -force -file "$bin_dir/[current_project].xsa"
	write_hw_platform -fixed -include_bit -force -file "$bin_dir/${top_name}.xsa"

	# Cerrar diseño
	close_design
}

# Cerrar Vivado
close_project
exit