#############################################
# picosoc.sdc — base timing constraints
# Assumptions:
#  - Primary clock: clk (100 MHz default)
#  - Async reset: reset_n (active low)
#  - Synchronous single-clock design
#  - External I/O timing modeled vs. virtual clock
#############################################

# ========= Clocks =========
# Primary core clock (edit the period to your target)
create_clock -name CORE_CLK -period 10.000 [get_ports -quiet clk]

# Basic clock JITTER/uncertainty (adjust per PLL/spec)
set_clock_uncertainty -setup 0.05  [get_clocks CORE_CLK]
set_clock_uncertainty -hold  0.02  [get_clocks CORE_CLK]

# If you have internally generated clocks, add create_generated_clock here
# (example)
# create_generated_clock -name UART_CLK -source [get_pins u_pll/CLKOUT] \
#   -divide_by 4 [get_pins u_uart/clk_i]

# ========= Async Reset =========
# Treat async reset as false path
set_false_path -from [get_ports -quiet reset_n]
# Optional: ensure reset release meets recovery/removal if needed
# set_data_check -recovery 0.2 -from [get_ports -quiet reset_n] -to [all_registers]
# set_data_check -removal  0.2 -from [get_ports -quiet reset_n] -to [all_registers]

# ========= I/O Modeling =========
# Create a virtual clock to model off-chip timing (same period as CORE_CLK)
create_clock -name EXT_VCLK -period 10.000

# Input interface example (address, control, write_data)
# Assume external device launches on EXT_VCLK and SOC captures on CORE_CLK.
# Change max/min delays to your board timing budget.
set_input_delay  -clock EXT_VCLK -max 1.5  [get_ports -quiet {address[*] cs we write_data[*]}]
set_input_delay  -clock EXT_VCLK -min 0.2  [get_ports -quiet {address[*] cs we write_data[*]}]

# Output interface example (read_data, error)
# Assume SOC launches on CORE_CLK and external device captures on EXT_VCLK.
set_output_delay -clock EXT_VCLK -max 1.5  [get_ports -quiet {read_data[*] error}]
set_output_delay -clock EXT_VCLK -min -0.2 [get_ports -quiet {read_data[*] error}]

# ========= Drive/Loads & Slew =========
# Model external drivers for inputs (choose a realistic driving cell or use transition)
# Example using a generic transition:
set_input_transition 0.05 [get_ports -quiet {clk reset_n address[*] cs we write_data[*]}]
# Or, if you prefer library-based drive:
# set_driving_cell -library <libname> -lib_cell INVx4_ASAP7_75t_SL [get_ports -quiet {address[*] cs we write_data[*]}]
# set_drive 0 [get_ports -quiet clk] ;# if clk is idealized by a pad/PLL

# Model external loads on outputs
set_load 0.03 [get_ports -quiet {read_data[*] error}]

# ========= Case Analysis / Tie-offs (optional) =========
# If you have mode pins, apply case analysis to prune false scenarios.
# set_case_analysis 0 [get_ports -quiet test_mode]

# ========= CDC / False Paths (optional) =========
# If any truly async domain crossings exist, declare them:
# set_clock_groups -asynchronous -group {CORE_CLK} -group {UART_CLK}

# ========= Cleanup of missing patterns =========
# Guard against non-existent legacy ports (avoids errors like irq[*])
# (No-op if they don’t exist)
set_false_path -from [get_ports -quiet {irq[*]}]
# If you actually have irq lines, replace with your real port names and remove this.

# ========= Max/Min Delay Sanity (optional) =========
# Tighten unknown paths slightly to catch unconstrained issues
# set_max_delay 9.5 -from [all_inputs]  -to [all_outputs]
# set_min_delay 0.1 -from [all_inputs]  -to [all_outputs]

#############################################
# End of picosoc.sdc
#############################################

