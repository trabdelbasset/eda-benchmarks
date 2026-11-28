primary_clocks = '''
create_clock -name CLK_dla_core_clk -period 20 [get_ports dla_core_clk]
create_clock -name CLK_dla_csb_clk -period 20 [get_ports dla_csb_clk]
'''
generated_clocks = '''
'''
clock_groups = '''
set_clock_groups -asynchronous \
    -group [get_clocks {CLK_dla_core_clk VCLK_dla_core_clk}] \
    -group [get_clocks {CLK_dla_csb_clk VCLK_dla_csb_clk}]
'''
io_constraints = '''
'''
timing_exceptions = '''
'''
