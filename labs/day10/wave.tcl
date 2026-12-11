set win [wvCreateWindow]
wvOpenFile -win $win day10.fsdb
wvAddSignal -win $win /top_tb/clk
wvAddSignal -win $win /top_tb/rst_n
wvAddSignal -win $win /top_tb/input_if/valid
wvAddSignal -win $win {/top_tb/input_if/data[7:0]}
wvAddSignal -win $win /top_tb/output_if/valid
wvAddSignal -win $win {/top_tb/output_if/data[7:0]}
wvZoomAll -win $win
