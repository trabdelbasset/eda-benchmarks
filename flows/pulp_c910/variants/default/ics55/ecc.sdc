primary_clocks = '''
create_clock -name CLK_clk_i -period 20 [get_ports clk_i]
create_clock -name CLK_rtc_i -period 30517.578 [get_ports rtc_i]
create_clock -name CLK_jtag_tck_i -period 50 [get_ports jtag_tck_i]
'''
generated_clocks = '''
'''
clock_groups = '''
set_clock_groups -asynchronous \
    -group [get_clocks {CLK_clk_i VCLK_clk_i}] \
    -group [get_clocks {CLK_rtc_i VCLK_rtc_i}] \
    -group [get_clocks {CLK_jtag_tck_i VCLK_jtag_tck_i}]
'''
io_constraints = '''
'''
timing_exceptions = '''
'''
