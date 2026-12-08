# Compile and run
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -f script/filelist_w16.f
vsim -c -l run_w16.log tb_mfu_invsqrt_w16
run -all
quit -f
