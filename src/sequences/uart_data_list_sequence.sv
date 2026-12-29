`ifndef GUARD_UART_DATA_LIST_SEQUENCE__SV
`define GUARD_UART_DATA_LIST_SEQUENCE__SV

	class uart_data_list_sequence extends uvm_sequence #(uart_transaction);
		`uvm_object_utils(uart_data_list_sequence)

		bit [ `UART_MAX_DATA_WIDTH-1:0] data_list[$];

		function new(string name = "uart_data_list_sequence");
			super.new(name);
		endfunction: new

		virtual task body();
			foreach( data_list[i]) begin
				req = uart_transaction::type_id::create("req");
				start_item(req);
				if (!req.randomize with {direction == uart_transaction::SEND; 
							data == data_list[i]; })
						`uvm_error(get_type_name(), "randomize fail")
				finish_item(req);
			end
	endtask: body
	
	endclass: uart_data_list_sequence


`endif
