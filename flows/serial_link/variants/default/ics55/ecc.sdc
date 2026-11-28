primary_clocks = '''
create_clock -name CLK_clk_i -period 20 [get_ports clk_i]
create_clock -name CLK_clk_sl_i -period 20 [get_ports clk_sl_i]
create_clock -name CLK_clk_reg_i -period 20 [get_ports clk_reg_i]
create_clock -name CLK_slink_rcv_clk_i -period 20 [get_ports slink_rcv_clk_i]
'''
generated_clocks = '''
'''
clock_groups = '''
set_clock_groups -asynchronous \
    -group [get_clocks {CLK_clk_i VCLK_clk_i CLK_clk_sl_i VCLK_clk_sl_i}] \
    -group [get_clocks {CLK_clk_reg_i VCLK_clk_reg_i}] \
    -group [get_clocks {CLK_slink_rcv_clk_i VCLK_slink_rcv_clk_i}]
'''
io_constraints = '''
# Core control/isolation ports (clk_i domain)
set _p_clk [get_ports -quiet {rst_ni testmode_i isolated_i*}]
if {[llength $_p_clk]} {
    set_input_delay 4.0 -max -clock [get_clocks VCLK_clk_i] $_p_clk
    set_input_delay 1.0 -min -clock [get_clocks VCLK_clk_i] $_p_clk
}
set _p_clk_o [get_ports -quiet {isolate_o* clk_ena_o reset_no}]
if {[llength $_p_clk_o]} {
    set_output_delay 4.0 -max -clock [get_clocks VCLK_clk_i] $_p_clk_o
    set_output_delay 1.0 -min -clock [get_clocks VCLK_clk_i] $_p_clk_o
}
# Serial-link AXI ports (clk_sl_i domain)
set _p_sl_in [get_ports -quiet {rst_sl_ni axi_in_req_i* axi_out_rsp_i*}]
if {[llength $_p_sl_in]} {
    set_input_delay 4.0 -max -clock [get_clocks VCLK_clk_sl_i] $_p_sl_in
    set_input_delay 1.0 -min -clock [get_clocks VCLK_clk_sl_i] $_p_sl_in
}
set _p_sl_out [get_ports -quiet {axi_in_rsp_o* axi_out_req_o* slink_rcv_clk_o*}]
if {[llength $_p_sl_out]} {
    set_output_delay 4.0 -max -clock [get_clocks VCLK_clk_sl_i] $_p_sl_out
    set_output_delay 1.0 -min -clock [get_clocks VCLK_clk_sl_i] $_p_sl_out
}
# APB register ports (clk_reg_i domain)
set _p_reg_in [get_ports -quiet {rst_reg_ni apb_req_i*}]
if {[llength $_p_reg_in]} {
    set_input_delay 4.0 -max -clock [get_clocks VCLK_clk_reg_i] $_p_reg_in
    set_input_delay 1.0 -min -clock [get_clocks VCLK_clk_reg_i] $_p_reg_in
}
set _p_reg_out [get_ports -quiet {apb_rsp_o*}]
if {[llength $_p_reg_out]} {
    set_output_delay 4.0 -max -clock [get_clocks VCLK_clk_reg_i] $_p_reg_out
    set_output_delay 1.0 -min -clock [get_clocks VCLK_clk_reg_i] $_p_reg_out
}
# DDR serial link IO (slink_rcv_clk_i for RX, clk_sl_i for TX)
set _p_slink_in [get_ports -quiet slink_i*]
if {[llength $_p_slink_in]} {
    set_input_delay 4.0 -max -clock [get_clocks VCLK_slink_rcv_clk_i] $_p_slink_in
    set_input_delay 1.0 -min -clock [get_clocks VCLK_slink_rcv_clk_i] $_p_slink_in
}
set _p_slink_out [get_ports -quiet slink_o*]
if {[llength $_p_slink_out]} {
    set_output_delay 4.0 -max -clock [get_clocks VCLK_clk_sl_i] $_p_slink_out
    set_output_delay 1.0 -min -clock [get_clocks VCLK_clk_sl_i] $_p_slink_out
}
'''
timing_exceptions = '''
'''
