#############################################
# picosoc.sdc — timing for your PicoSoC ports
# Clock:      clk (100 MHz default)
# Reset:      resetn (active-low, async)
# Buses:      iomem_* (valid/ready/write strobes/data/addr), QSPI flash, UART
#############################################

# ========= Clock =========
create_clock -name CORE_CLK -period 10.000 [get_ports -quiet clk]
set_clock_uncertainty -setup 0.05  [get_clocks CORE_CLK]
set_clock_uncertainty -hold  0.02  [get_clocks CORE_CLK]

# ========= Async Reset =========
set_false_path -from [get_ports -quiet resetn]
# Optionally enforce recovery/removal:
# set_data_check -recovery 0.2 -from [get_ports -quiet resetn] -to [all_registers]
# set_data_check -removal  0.2 -from [get_ports -quiet resetn] -to [all_registers]

# ========= Virtual external clock for I/O budgets =========
create_clock -name EXT_VCLK -period 10.000

# ========= Memory bus I/O =========
# Inputs to core (launched by external)
set_input_delay  -clock EXT_VCLK -max 1.5 [get_ports -quiet {iomem_valid iomem_wstrb[*] iomem_addr[*] iomem_wdata[*]}]
set_input_delay  -clock EXT_VCLK -min 0.2 [get_ports -quiet {iomem_valid iomem_wstrb[*] iomem_addr[*] iomem_wdata[*]}]

# Outputs from core (captured by external)
set_output_delay -clock EXT_VCLK -max 1.5 [get_ports -quiet {iomem_ready iomem_rdata[*]}]
set_output_delay -clock EXT_VCLK -min -0.2 [get_ports -quiet {iomem_ready iomem_rdata[*]}]

# ========= Interrupts (inputs) =========
set_input_delay  -clock EXT_VCLK -max 1.5 [get_ports -quiet {irq_5 irq_6 irq_7}]
set_input_delay  -clock EXT_VCLK -min 0.2 [get_ports -quiet {irq_5 irq_6 irq_7}]

# ========= UART =========
# RX is input to core
set_input_delay  -clock EXT_VCLK -max 1.5 [get_ports -quiet ser_rx]
set_input_delay  -clock EXT_VCLK -min 0.2 [get_ports -quiet ser_rx]
# TX is output from core
set_output_delay -clock EXT_VCLK -max 1.5 [get_ports -quiet ser_tx]
set_output_delay -clock EXT_VCLK -min -0.2 [get_ports -quiet ser_tx]

# ========= QSPI Flash =========
# Typical: csb/clk/do/oe are core outputs; di lines are inputs.
# Outputs
set_output_delay -clock EXT_VCLK -max 1.5 [get_ports -quiet {flash_csb flash_clk \
    flash_io0_oe flash_io1_oe flash_io2_oe flash_io3_oe \
    flash_io0_do flash_io1_do flash_io2_do flash_io3_do}]
set_output_delay -clock EXT_VCLK -min -0.2 [get_ports -quiet {flash_csb flash_clk \
    flash_io0_oe flash_io1_oe flash_io2_oe flash_io3_oe \
    flash_io0_do flash_io1_do flash_io2_do flash_io3_do}]

# Inputs
set_input_delay  -clock EXT_VCLK -max 1.5 [get_ports -quiet {flash_io0_di flash_io1_di flash_io2_di flash_io3_di}]
set_input_delay  -clock EXT_VCLK -min 0.2 [get_ports -quiet {flash_io0_di flash_io1_di flash_io2_di flash_io3_di}]

# ========= Drive/Loads/Slew =========
set_input_transition 0.05 [get_ports -quiet {clk resetn iomem_valid iomem_wstrb[*] iomem_addr[*] iomem_wdata[*] \
    irq_5 irq_6 irq_7 ser_rx flash_io0_di flash_io1_di flash_io2_di flash_io3_di}]
set_load 0.03 [get_ports -quiet {iomem_ready iomem_rdata[*] ser_tx flash_csb flash_clk \
    flash_io0_oe flash_io1_oe flash_io2_oe flash_io3_oe \
    flash_io0_do flash_io1_do flash_io2_do flash_io3_do}]

# ========= CDC / Misc =========
# If any additional clocks exist, define and group them here.
# set_clock_groups -asynchronous -group {CORE_CLK} -group {OTHER_CLK}

#############################################
# End picosoc.sdc
#############################################

