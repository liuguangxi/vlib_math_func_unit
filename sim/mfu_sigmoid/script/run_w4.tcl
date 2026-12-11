# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w4.f
vsim -c -l run_w4.log tb_mfu_sigmoid_w4
run -all
quit -f
