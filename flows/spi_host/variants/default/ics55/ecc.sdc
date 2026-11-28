# Note: cio_sck_o generated clock is omitted because ECC's generated_clocks is not validated end-to-end in iSTA.

primary_clocks = '''
create_clock -name CLK_clk_i -period 20 [get_ports clk_i]
'''
generated_clocks = '''
'''
clock_groups = '''
'''
io_constraints = '''
'''
timing_exceptions = '''
'''
