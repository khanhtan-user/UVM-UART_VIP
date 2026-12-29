`ifndef GUARD_UART_SEND_SEQUENCE__SV
`define GUARD_UART_SEND_SEQUENCE__SV
	class uart_send_sequence extends uvm_sequence #(uart_transaction);
		`uvm_object_utils(uart_send_sequence)
		
		int unsigned num_frame = 1;
		bit          use_fixed = 0;
		bit [`UART_MAX_DATA_WIDTH-1:0] fixed_data ='0;
		function new (string name="uart_send_sequence");
			super.new(name);
		endfunction: new


		virtual task body();
		repeat(num_frame) begin
			req = uart_transaction::type_id::create("req");
			start_item(req);

			if(!req.randomize()  with {direction == uart_transaction::SEND;
						   if (use_fixed) data == fixed_data;})
				`uvm_error(get_type_name(),"Randomize fail")
			finish_item(req);
			end
	endtask: body
	endclass: uart_send_sequence
	
`endif
