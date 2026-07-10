vlib work
vlog pipeline_top.v +acc
vsim -debugDB tb
add schematic -r 
add wave -r *
run -all
