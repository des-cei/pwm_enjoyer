##########################################################
##                                                      ##
##          Digital Embedded Systems (DES)              ##
##       Centro de Electronica Industrial (CEI)         ##
##      Universidad Politecnica de Madrid (UPM)         ##
##                                                      ##
##########################################################

##########################################################
## Generación de los Outputs Files
##########################################################

# Variable de depuración
set debug [lindex $argv 0]

# Rutas
set prj_dir 	[get_property DIRECTORY [current_project]]
set rpt_dir		[file normalize "$prj_dir/../../rpt"]
set bin_dir     [file normalize "$prj_dir/../../bin"]
set runs_dir 	"$prj_dir/[current_project].runs"
set top_name 	[get_property TOP [current_fileset]]

# Crear directorios si no existen
file mkdir $rpt_dir
file mkdir $bin_dir

# Opciones de síntesis
set_property STEPS.SYNTH_DESIGN.ARGS.GLOBAL_RETIMING off [get_runs synth_1]

# Insertar los ILAs antes de opt_design
if {$debug} {
	set hook [file join [file dirname [file normalize [info script]]] insert_ila.tcl]
	add_files -fileset utils_1 -norecurse $hook
	set_property STEPS.OPT_DESIGN.TCL.PRE [get_files $hook] [get_runs impl_1]
}

# Generar bitstream y xsa
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
write_hw_platform -fixed -include_bit -force -file "$bin_dir/${top_name}.xsa"

# Abrir diseño implementado
open_run impl_1

# Exportar reportes, logs y binarios
report_utilization -hierarchical -file "$rpt_dir/utilization.rpt"
report_drc -file "$rpt_dir/drc.rpt"
report_timing_summary -file "$rpt_dir/timing_summary.rpt"
report_clocks -file "$rpt_dir/clocks.rpt"
report_clock_interaction -file "$rpt_dir/clock_interaction.rpt"
report_cdc -file "$rpt_dir/cdc.rpt"
report_high_fanout_nets -timing -max_nets 100 -file "$rpt_dir/high_fanout_nets.rpt"
report_timing -delay_type max -max_paths 50 -path_type full -input_pins -nets -file "$rpt_dir/timing.rpt"
file copy -force "$runs_dir/synth_1/runme.log" "$rpt_dir/synth.log"
file copy -force "$runs_dir/impl_1/runme.log" "$rpt_dir/impl.log"
set bitfile "$runs_dir/impl_1/${top_name}.bit"
file copy -force $bitfile "$bin_dir/${top_name}.bit"
if {$debug} {
	set ltxfile "$runs_dir/impl_1/${top_name}.ltx"
	if {[file exists $ltxfile]} {
		file copy -force $ltxfile "$bin_dir/${top_name}.ltx"
	}
}


