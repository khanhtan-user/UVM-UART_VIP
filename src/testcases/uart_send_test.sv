`ifndef GUARD_UART_SEND_TEST__SV
`define GUARD_UART_SEND_TEST__SV
	class uart_send_test extends uart_base_test;
		`uvm_component_utils(uart_send_test)

		uart_send_sequence send_sequence;

		function new(string name ="uart_send_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new
	
		virtual task run_phase(uvm_phase phase);
			
			phase.raise_objection(this);
				send_sequence = uart_send_sequence::type_id::create("send_sequence",this);
				send_sequence.num_frame = 4;
				send_sequence.start(env.rhs_agt.sequencer);
				#(200us);
			phase.drop_objection(this);


	endtask: run_phase
	
	endclass: uart_send_test
`endif
