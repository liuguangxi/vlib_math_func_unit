# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w12.f
vsim -c -l run_w12.log tb_mfu_sigmoid_w12
run -all
quit -f
