#!/bin/bash -f
# ICTC lab only: sets up the Questa/DVA tools.
# On another machine, remove this line and put Questa in your PATH.
setup_dva

## UVM library path
## UVM library path (UVM 1.2 from Questa).
## Change this if your UVM 1.2 sources are installed elsewhere.
export UVM_HOME=/ictc/other/tools/QuestaDVA/questasim/verilog_src/uvm-1.2

## Verify root path

export UART_VIP_VERIF_PATH=./..

export UART_VIP_ROOT=$UART_VIP_VERIF_PATH/uart_vip
