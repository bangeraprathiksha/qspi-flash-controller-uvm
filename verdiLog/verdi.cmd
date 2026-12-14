wvCreateWindow
wvSetPosition -win $_nWave2 {("G1" 0)}
wvOpenFile -win $_nWave2 \
           {/fetools/work_area/frontend/Batch_10/PrathikshaPoojary/verification/qspi_flash_controller_uvm/qspi-flash-controller-uvm/wave.fsdb}
wvGetSignalOpen -win $_nWave2
wvGetSignalSetScope -win $_nWave2 "/_\$novas_unit__1"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/qspi_if"
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvGetSignalClose -win $_nWave2
wvGetSignalOpen -win $_nWave2
wvGetSignalSetScope -win $_nWave2 "/_\$novas_unit__1"
wvGetSignalSetScope -win $_nWave2 "/tb_top"
wvGetSignalSetScope -win $_nWave2 "/tb_top/qspi_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if"
wvSetPosition -win $_nWave2 {("G1" 11)}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSelectSignal -win $_nWave2 {( "G1" 2 3 4 5 6 7 8 9 10 11 )} 
wvSetPosition -win $_nWave2 {("G1" 11)}
wvGetSignalClose -win $_nWave2
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvGetSignalOpen -win $_nWave2
wvGetSignalSetScope -win $_nWave2 "/_\$novas_unit__1"
wvGetSignalSetScope -win $_nWave2 "/tb_top"
wvGetSignalSetScope -win $_nWave2 "/tb_top/qspi_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut"
wvSetPosition -win $_nWave2 {("G1" 11)}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvGetSignalClose -win $_nWave2
wvScrollDown -win $_nWave2 0
wvScrollUp -win $_nWave2 6
wvSelectGroup -win $_nWave2 {G1}
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 2
verdiDockWidgetMaximize -dock windowDock_nWave_2
wvSelectGroup -win $_nWave2 {G2}
wvSelectGroup -win $_nWave2 {G2}
wvSelectSignal -win $_nWave2 {( "G1" 11 )} 
wvSelectSignal -win $_nWave2 {( "G1" 11 )} 
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSelectGroup -win $_nWave2 {G1}
wvSelectSignal -win $_nWave2 {( "G1" 11 )} 
wvSelectSignal -win $_nWave2 {( "G1" 11 )} 
wvSelectGroup -win $_nWave2 {G2}
wvSelectGroup -win $_nWave2 {G2}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G1" 11)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvMoveSelected -win $_nWave2
wvGetSignalOpen -win $_nWave2
wvGetSignalSetScope -win $_nWave2 "/_\$novas_unit__1"
wvGetSignalSetScope -win $_nWave2 "/tb_top"
wvGetSignalSetScope -win $_nWave2 "/tb_top/ahb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/apb_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/qspi_if"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/ahb"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/apb"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/arbiter"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/apb"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/apb_qspi"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/clock_div"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/hbusy"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/qspi"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/pstart"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/perror"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/pbusy"
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut"
wvGetSignalSetSignalFilter -win $_nWave2 "*DIN"
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvGetSignalSetScope -win $_nWave2 "/tb_top/dut/apb_qspi"
wvSetPosition -win $_nWave2 {("G2" 27)}
wvSetPosition -win $_nWave2 {("G2" 27)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
{/tb_top/dut/apb_qspi/din\[31:0\]} \
{/tb_top/dut/apb_qspi/dout\[31:0\]} \
{/tb_top/dut/apb_qspi/empty} \
{/tb_top/dut/apb_qspi/empty_temp} \
{/tb_top/dut/apb_qspi/flush_rd} \
{/tb_top/dut/apb_qspi/flush_wr} \
{/tb_top/dut/apb_qspi/full} \
{/tb_top/dut/apb_qspi/full_temp} \
{/tb_top/dut/apb_qspi/i\[31:0\]} \
{/tb_top/dut/apb_qspi/rd_clk} \
{/tb_top/dut/apb_qspi/rd_en} \
{/tb_top/dut/apb_qspi/rd_ptr_bin\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_bin_next\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_next\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_sync1\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_sync2\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_rst} \
{/tb_top/dut/apb_qspi/wr_clk} \
{/tb_top/dut/apb_qspi/wr_en} \
{/tb_top/dut/apb_qspi/wr_ptr_bin\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_bin_next\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_next\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_sync1\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_sync2\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_rst} \
}
wvAddSignal -win $_nWave2 -group {"G3" \
}
wvSelectSignal -win $_nWave2 {( "G2" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 \
           18 19 20 21 22 23 24 25 26 27 )} 
wvSetPosition -win $_nWave2 {("G2" 27)}
wvSetPosition -win $_nWave2 {("G2" 27)}
wvSetPosition -win $_nWave2 {("G2" 27)}
wvAddSignal -win $_nWave2 -clear
wvAddSignal -win $_nWave2 -group {"G1" \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/paddr\[31:0\]} \
{/tb_top/apb_if/pclk} \
{/tb_top/apb_if/penable} \
{/tb_top/apb_if/prdata\[31:0\]} \
{/tb_top/apb_if/pready} \
{/tb_top/apb_if/psel} \
{/tb_top/apb_if/pslverr} \
{/tb_top/apb_if/pwdata\[31:0\]} \
{/tb_top/apb_if/pwrite} \
{/tb_top/apb_if/resetn} \
}
wvAddSignal -win $_nWave2 -group {"G2" \
{/tb_top/dut/apb_qspi/din\[31:0\]} \
{/tb_top/dut/apb_qspi/dout\[31:0\]} \
{/tb_top/dut/apb_qspi/empty} \
{/tb_top/dut/apb_qspi/empty_temp} \
{/tb_top/dut/apb_qspi/flush_rd} \
{/tb_top/dut/apb_qspi/flush_wr} \
{/tb_top/dut/apb_qspi/full} \
{/tb_top/dut/apb_qspi/full_temp} \
{/tb_top/dut/apb_qspi/i\[31:0\]} \
{/tb_top/dut/apb_qspi/rd_clk} \
{/tb_top/dut/apb_qspi/rd_en} \
{/tb_top/dut/apb_qspi/rd_ptr_bin\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_bin_next\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_next\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_sync1\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_ptr_gray_sync2\[8:0\]} \
{/tb_top/dut/apb_qspi/rd_rst} \
{/tb_top/dut/apb_qspi/wr_clk} \
{/tb_top/dut/apb_qspi/wr_en} \
{/tb_top/dut/apb_qspi/wr_ptr_bin\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_bin_next\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_next\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_sync1\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_ptr_gray_sync2\[8:0\]} \
{/tb_top/dut/apb_qspi/wr_rst} \
}
wvAddSignal -win $_nWave2 -group {"G3" \
}
wvSelectSignal -win $_nWave2 {( "G2" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 \
           18 19 20 21 22 23 24 25 26 27 )} 
wvSetPosition -win $_nWave2 {("G2" 27)}
wvGetSignalClose -win $_nWave2
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvScrollDown -win $_nWave2 0
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvScrollUp -win $_nWave2 6
debExit
