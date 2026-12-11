# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w8.f
vsim -c -l run_w8.log tb_mfu_sigmoid_w8
run -all
quit -f
