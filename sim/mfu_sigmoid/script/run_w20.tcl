# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w20.f
vsim -c -l run_w20.log tb_mfu_sigmoid_w20
run -all
quit -f
