# Day 7: automatically load signals into nWave.
set win [wvCreateWindow]
wvOpenFile -win $win fifo.fsdb
wvAddSignal -win $win /tb/clk
wvAddSignal -win $win /tb/rst_n
wvAddSignal -win $win /tb/intf/wr_en
wvAddSignal -win $win /tb/intf/rd_en
wvAddSignal -win $win {/tb/intf/din[7:0]}
wvAddSignal -win $win {/tb/intf/dout[7:0]}
wvAddSignal -win $win /tb/intf/full
wvAddSignal -win $win /tb/intf/empty
wvAddSignal -win $win {/tb/dut/wr_ptr[1:0]}
wvAddSignal -win $win {/tb/dut/rd_ptr[1:0]}
wvAddSignal -win $win {/tb/dut/count[2:0]}
wvAddSignal -win $win /tb/dut/wr_ok
wvAddSignal -win $win /tb/dut/rd_ok
wvZoomAll -win $win
