`ifndef GUARD_UART_SEQUENCER__SV
`define GUARD_UART_SEQUENCER__SV
	class uart_sequencer extends uvm_sequencer #(uart_transaction);
		`uvm_component_utils(uart_sequencer)
	   function new ( string name="uart_sequencer", uvm_component parent);
		  	super.new(name,parent);
		endfunction:new
	endclass: uart_sequencer	
	
`endif
