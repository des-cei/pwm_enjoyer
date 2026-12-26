set_max_delay -datapath_only 15.0 \
  -from [get_cells -hier -filter {NAME =~ *next_rd_addr_i/r_ram_reg*}] \
  -to   [get_clocks clk_fpga_1]
set_max_delay -datapath_only 15.0 \
  -from [get_cells -hier -filter {NAME =~ *next_rd_addr_i/r_suma_*  || NAME =~ *next_rd_addr_i/r_n_est_*}] \
  -to   [get_clocks clk_fpga_1]