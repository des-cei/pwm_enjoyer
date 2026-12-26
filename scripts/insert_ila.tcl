# Hook previo a opt_design: conecta las nets MARK_DEBUG a un ILA por reloj
set nets [get_nets -hier -quiet -filter {MARK_DEBUG}]
if {[llength $nets] == 0} {
    error "Modo debug activo pero no hay ninguna net con MARK_DEBUG"
}

# Agrupar las nets por reloj y por bus
set domains [dict create]
set sin_reloj {}
foreach net $nets {
    set name [get_property NAME $net]
    set drv  [get_pins -quiet -leaf -of_objects $net -filter {DIRECTION == OUT}]
    set cpins {}
    if {[llength $drv] > 0} {
        set cpins [filter [all_fanin -quiet -flat -startpoints_only $drv] {IS_CLOCK}]
    }
    if {[llength $cpins] == 0} {
        lappend sin_reloj $name
        continue
    }
    set cnet [get_nets -of_objects [lindex $cpins 0]]
    set cdrv [get_pins -leaf -of_objects $cnet -filter {DIRECTION == OUT}]
    set clk  [get_property NAME [get_nets -of_objects $cdrv]]
    regsub {\[\d+\]$} $name "" base
    set bits {}
    if {[dict exists $domains $clk $base]} { set bits [dict get $domains $clk $base] }
    lappend bits $name
    dict set domains $clk $base $bits
}

if {[dict size $domains] == 0} {
    error "No se ha podido deducir el reloj de ninguna net de debug"
}

# Las nets sin reloj (p. ej. entradas asíncronas) van al primer ILA
set first [lindex [dict keys $domains] 0]
foreach name $sin_reloj {
    puts "WARNING: $name sin reloj asociado, se muestrea con $first"
    regsub {\[\d+\]$} $name "" base
    set bits {}
    if {[dict exists $domains $first $base]} { set bits [dict get $domains $first $base] }
    lappend bits $name
    dict set domains $first $base $bits
}

set n 0
dict for {clk buses} $domains {
    set ila u_ila_$n
    create_debug_core $ila ila
    set_property C_DATA_DEPTH 4096 [get_debug_cores $ila]
    connect_debug_port $ila/clk [get_nets $clk]
    set i 0
    dict for {base bits} $buses {
        if {$i > 0} { create_debug_port $ila probe }
        set_property port_width [llength $bits] [get_debug_ports $ila/probe$i]
        connect_debug_port $ila/probe$i [get_nets [lsort -dictionary $bits]]
        incr i
    }
    puts "INFO: $ila en $clk con $i probes"
    incr n
}