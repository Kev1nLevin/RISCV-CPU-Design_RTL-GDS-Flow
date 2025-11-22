# ####################################################################

set sdc_version 2.0

current_design picorv32

# Clock: 100 MHz
create_clock -name clk -period 10 [get_ports clk]

# Async reset
set_false_path -from [get_ports resetn]

# Memory interface inputs
set_input_delay -clock clk 2 [get_ports {mem_ready mem_rdata[*]}]

# Memory interface outputs
set_output_delay -clock clk 3 [get_ports {mem_valid mem_instr mem_addr[*] mem_wdata[*] mem_wstrb[*]}]

# Optional: constrain interrupt input/output if used
set_input_delay  -clock clk 2 [get_ports irq[*]]
set_output_delay -clock clk 3 [get_ports eoi[*]]

# Optional: mark trap output as unconstrained (debug signal)
set_false_path -from [get_ports trap]

