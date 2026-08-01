# =============================================================================
# Project       : Industry-Grade 4-bit Processor (Module 16 - FPGA Constraints)
# File Name     : processor_template.xdc
# Target Tool   : AMD Xilinx Vivado Design Suite
# Target Board  : Generic Xilinx Artix-7 (e.g., Digilent Basys 3 / Arty A7)
# Target FPGA   : xc7a35tcpg236-1 / xc7a35tcsg324-1
# Standard      : IEEE 1364-2001 Verilog HDL Top-Level (processor.v)
# =============================================================================

# -----------------------------------------------------------------------------
# 1. PRIMARY SYSTEM CLOCK CONSTRAINT
# -----------------------------------------------------------------------------
# Define 100 MHz primary clock on 'clk' input port (10.000 ns period, 50% duty cycle)
create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports clk]

# -----------------------------------------------------------------------------
# 2. CLOCK & RESET PIN ASSIGNMENTS (BOARD-SPECIFIC PLACEHOLDERS)
# -----------------------------------------------------------------------------
# System Clock Pin (100 MHz Oscillator Input)
# set_property -dict { PACKAGE_PIN [Insert Clock Pin] IOSTANDARD LVCMOS33 } [get_ports clk]

# Active-High Asynchronous System Reset Pin (Pushbutton Switch Input)
# set_property -dict { PACKAGE_PIN [Insert Reset Pin] IOSTANDARD LVCMOS33 } [get_ports reset]

# -----------------------------------------------------------------------------
# 3. OPTIONAL DEMO HARDWARE EXPANSION PIN ASSIGNMENTS (PLACEHOLDERS)
# -----------------------------------------------------------------------------
# Program Counter (PC[3:0]) Output Probes (On-Board LEDs LD0-LD3)
# set_property -dict { PACKAGE_PIN [Insert Pin LD0] IOSTANDARD LVCMOS33 } [get_ports {pc_out[0]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD1] IOSTANDARD LVCMOS33 } [get_ports {pc_out[1]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD2] IOSTANDARD LVCMOS33 } [get_ports {pc_out[2]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD3] IOSTANDARD LVCMOS33 } [get_ports {pc_out[3]}]

# Register R0 (R0[3:0]) Output Probes (On-Board LEDs LD4-LD7)
# set_property -dict { PACKAGE_PIN [Insert Pin LD4] IOSTANDARD LVCMOS33 } [get_ports {r0_out[0]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD5] IOSTANDARD LVCMOS33 } [get_ports {r0_out[1]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD6] IOSTANDARD LVCMOS33 } [get_ports {r0_out[2]}]
# set_property -dict { PACKAGE_PIN [Insert Pin LD7] IOSTANDARD LVCMOS33 } [get_ports {r0_out[3]}]

# -----------------------------------------------------------------------------
# 4. TIMING EXCEPTIONS & CLOCK DOMAIN PROPERTIES
# -----------------------------------------------------------------------------
# Asynchronous Reset Path FALSE PATH (Reset is asynchronously asserted)
set_false_path -from [get_ports reset]

# Set Configuration Voltage & SPI Bus Width Configuration Properties
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
