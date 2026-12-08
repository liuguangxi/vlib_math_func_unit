# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w24.f
vsim -c -l run_w24.log tb_mfu_invsqrt_w24
run -all
quit -f
