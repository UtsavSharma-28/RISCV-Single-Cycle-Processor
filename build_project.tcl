# Vivado 2024.1; run from any working directory.
set root [file dirname [file normalize [info script]]]
set build [file join $root build]
if {[file exists $build]} { error "build already exists; move it before rebuilding" }
create_project RISCV_Processor $build -part xc7a35tcsg324-1
add_files -fileset sources_1 [glob -directory [file join $root rtl] *.v]
set mem [file join $root programs test_program.mem]
add_files -fileset sources_1 [list $mem]
set_property file_type {Memory Initialization Files} [get_files [list $mem]]
add_files -fileset constrs_1 [list [file join $root constraints timing.xdc]]
add_files -fileset sim_1 [list [file join $root testbench tb_riscv.v]]
set_property top riscv_top [get_filesets sources_1]
set_property top tb_riscv [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
set_property xsim.simulate.runtime {0ns} [get_filesets sim_1]
launch_simulation
run all
close_sim
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} { error "Synthesis did not complete" }
launch_runs impl_1 -to_step route_design -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "Implementation did not complete" }
open_run impl_1
set reports [file join $build reports]
file mkdir $reports
report_utilization -file [file join $reports implementation_utilization.rpt]
report_utilization -hierarchical -file [file join $reports hierarchical_utilization.rpt]
report_timing_summary -file [file join $reports implementation_timing.rpt]
report_route_status -file [file join $reports route_status.rpt]
report_drc -file [file join $reports drc_report.rpt]
report_clocks -file [file join $reports clock_report.rpt]
close_project

