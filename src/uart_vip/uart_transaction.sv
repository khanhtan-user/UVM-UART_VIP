`ifndef GUARD_UART_TRANSACTION__SV
`define GUARD_UART_TRANSACTION__SV

class uart_transaction extends uvm_sequence_item;
	typedef enum bit {
		SEND = 1'b1,
		RECEIVE =1'b0} uart_direction_enum;

	rand uart_direction_enum direction;
	rand bit[(`UART_MAX_DATA_WIDTH-1):0] data;

	`uvm_object_utils_begin (uart_transaction)
		`uvm_field_enum ( uart_direction_enum, direction, UVM_ALL_ON)
		`uvm_field_int  (data, UVM_ALL_ON|UVM_HEX)
	`uvm_object_utils_end

	function new(string name="uart_transaction");
		super.new(name);
	endfunction: new
endclass: uart_transaction
`endif
