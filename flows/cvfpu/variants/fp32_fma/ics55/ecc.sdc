# Note: cvfpu.fp32_fma is combinational (virtual clock in ASAP7); bound to physical clk_i here because ECC rejects empty primary_clocks and portless virtual clocks.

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
