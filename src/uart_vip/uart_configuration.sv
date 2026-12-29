`ifndef GUARD_UART_CONFIGURATION__SV
`define GUARD_UART_CONFIGURATION__SV

class uart_configuration extends uvm_object;
	typedef enum { NO_PARITY, ODD_PARITY, EVEN_PARITY} uart_parity_enum;

	uart_parity_enum parity_mode = NO_PARITY;
	int unsigned data_width      = 8;
	int unsigned num_of_stop_bit = 1;
	int unsigned baud_rate       = 115200;

	`uvm_object_utils_begin (uart_configuration) 
		`uvm_field_enum   	   (uart_parity_enum, parity_mode,  UVM_ALL_ON|UVM_HEX)
		`uvm_field_int    (data_width       		  ,UVM_ALL_ON|UVM_HEX)
		`uvm_field_int    (num_of_stop_bit                ,UVM_ALL_ON|UVM_HEX)
		`uvm_field_int    (baud_rate 			  ,UVM_ALL_ON|UVM_HEX)

	`uvm_object_utils_end

	function new(string name="uart_configuration");
		super.new(name);
	endfunction: new
endclass: uart_configuration
`endif

