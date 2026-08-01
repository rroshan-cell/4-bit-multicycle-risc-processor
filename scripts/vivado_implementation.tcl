# =============================================================================
# Project       : Industry-Grade 4-bit Processor (Module 17 - Implementation)
# File Name     : vivado_implementation.tcl
# Target Tool   : AMD Xilinx Vivado Design Suite (2020.1 or later)
# Target Board  : Digilent Basys-3 FPGA Board
# Target Device : xc7a35tcpg236-1 (Artix-7)
# Standard      : IEEE 1364-2001 Verilog HDL Top-Level (processor.v)
# Description   : Production TCL automation script for Vivado synthesis,
#                 post-synthesis auditing, placement, routing, DRC, methodology,
#                 STA timing, clock utilization, power analysis, and bitstream export.
# =============================================================================

# 1. DEFINE PROJECT DIRECTORIES & TARGET PROPERTIES
set proj_name "processor_fpga_impl"
set proj_dir  "./build/vivado"
set target_part "xc7a35tcpg236-1"
set top_module "processor"

puts "========================================================================"
puts "  STARTING VIVADO AUTOMATED IMPLEMENTATION FLOW FOR: $top_module"
puts "========================================================================"

# Create project directory if it does not exist
file mkdir $proj_dir
file mkdir "./implementation"

# Create Vivado project in forced overwrite mode
create_project -force $proj_name $proj_dir -part $target_part

# 2. ADD SOURCE RTL FILES & CONSTRAINTS
puts "--> Adding IEEE 1364-2001 Verilog Source Files..."
add_files [glob rtl/alu.v rtl/register_file.v rtl/program_counter.v rtl/instruction_register.v rtl/program_memory.v rtl/control_unit.v rtl/processor.v]

puts "--> Reading Target Xilinx Design Constraints (XDC)..."
read_xdc constraints/processor_template.xdc

# Set Top Module
set_property top $top_module [current_fileset]

# Update compile order
update_compile_order -fileset sources_1

# 3. RUN SYNTHESIS & GENERATE POST-SYNTHESIS AUDIT REPORTS
puts "--> Launching Vivado Synthesis (synth_1)..."
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# Check Synthesis Status
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    puts "ERROR: Synthesis failed. Check synth_1 log for details."
    exit 1
}

puts "--> Opening Synthesis Run for Post-Synthesis Auditing..."
open_run synth_1

puts "--> Exporting Post-Synthesis Utilization Report..."
report_utilization -file ./implementation/synth_utilization_report.txt

puts "--> Exporting Post-Synthesis Timing Summary..."
report_timing_summary -max_paths 10 -file ./implementation/synth_timing_summary.txt

# 4. RUN IMPLEMENTATION & BITSTREAM GENERATION
puts "--> Launching Implementation & Bitstream Generation (impl_1)..."
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

# Check Implementation Status
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    puts "ERROR: Implementation failed. Check impl_1 log for details."
    exit 1
}

# 5. OPEN IMPLEMENTED DESIGN & GENERATE FULL IMPLEMENTATION REPORTS
puts "--> Opening Implemented Design for Full Audit..."
open_run impl_1

puts "--> Exporting Resource Utilization Report..."
report_utilization -file ./implementation/utilization_report.txt -pb ./implementation/utilization_report.pb

puts "--> Exporting Static Timing Analysis (STA) Summary Report..."
report_timing_summary -max_paths 10 -file ./implementation/timing_summary.txt -pb ./implementation/timing_summary.pb

puts "--> Exporting On-Chip Power Analysis Report..."
report_power -file ./implementation/power_report.txt -pb ./implementation/power_report.pb

puts "--> Exporting Design Rule Check (DRC) Report..."
report_drc -file ./implementation/drc_report.txt

puts "--> Exporting Methodology Analysis Report..."
report_methodology -file ./implementation/methodology_report.txt

puts "--> Exporting I/O Port Assignment Report..."
report_io -file ./implementation/io_report.txt

puts "--> Exporting Clock Utilization Report..."
report_clock_utilization -file ./implementation/clock_utilization_report.txt

puts "--> Exporting Bitstream to ./implementation/processor.bit..."
file copy -force $proj_dir/$proj_name.runs/impl_1/$top_module.bit ./implementation/processor.bit

puts "========================================================================"
puts "  VIVADO IMPLEMENTATION FLOW COMPLETED SUCCESSFULLY"
puts "  Generated Implementation Artifacts:"
puts "    - Bitstream          : ./implementation/processor.bit"
puts "    - Utilization        : ./implementation/utilization_report.txt"
puts "    - Timing Summary     : ./implementation/timing_summary.txt"
puts "    - Power Report       : ./implementation/power_report.txt"
puts "    - DRC Report         : ./implementation/drc_report.txt"
puts "    - Methodology Report : ./implementation/methodology_report.txt"
puts "    - I/O Report         : ./implementation/io_report.txt"
puts "    - Clock Report       : ./implementation/clock_utilization_report.txt"
puts "========================================================================"
