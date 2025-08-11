vlib work
vlog DSP.v dsptb.v Add_Sub.v DFF_ASync.v DFF_Sync.v FlipFlop.v Multiplier.v mux2.v mux4.v muxss.v addwithout.v
vsim -voptargs=+acc work.dsptb
add wave *
run -all
#quit -sim