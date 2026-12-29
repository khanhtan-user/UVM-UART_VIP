`ifndef GUARD_UART_BAUD_RATE_MISMATCH_TEST__SV
`define GUARD_UART_BAUD_RATE_MISMATCH_TEST__SV
		class uart_baud_rate_mismatch_test extends uart_base_test;
			`uvm_component_utils(uart_baud_rate_mismatch_test)

		uart_data_list_sequence seq;
		int n_sent = 0;

		function new(string name="uart_baud_rate_mismatch_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new

		task send (uart_sequencer sq, bit[8:0] list[$]);
			seq = uart_data_list_sequence::type_id::create("seq",this);
			seq.data_list = list;
			seq.start(sq);
			n_sent += list.size();

			#(20 * 1.0e9/ uart_lhs_config.baud_rate * 1ns);

		endtask: send


		virtual function void start_of_simulation_phase(uvm_phase phase);
			super.start_of_simulation_phase(phase);

			uart_lhs_config.data_width = 8;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.baud_rate = 115200;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.baud_rate = 9600;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
		endfunction: start_of_simulation_phase

		virtual task run_phase(uvm_phase phase);
			bit[8:0] b[$];
			bit[8:0] a[$];
			phase.raise_objection(this);
			repeat(3) a.push_back($urandom_range(0,511));
			send(env.lhs_agt.sequencer, a);
			uart_lhs_config.data_width = 8;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.baud_rate = 115200;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;


			
			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.baud_rate = 115200;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
			repeat(3) b.push_back($urandom_range(0,511));

			send(env.lhs_agt.sequencer, b);
			phase.drop_objection(this);
		endtask: run_phase
		
		virtual function void check_phase(uvm_phase phase);
			uvm_report_server svr = uvm_report_server::get_server();

			super.check_phase(phase);
				if(svr.get_severity_count(UVM_ERROR) != 0 || env.uart_sb.num_fail != 0)
					`uvm_error(get_type_name(), $sformatf(" TEST 5.3: NOT PASSED, UVM_ERROR: %0d  , Scoreboard: Pass: %0d, Fail : %0d", svr.get_severity_count(UVM_ERROR), env.uart_sb.num_pass, env.uart_sb.num_fail))
				else 
					`uvm_info(get_type_name(), $sformatf(" TEST PASSED : UVM_ERROR: %0d, Pass: %0d", svr.get_severity_count(UVM_ERROR), env.uart_sb.num_pass), UVM_NONE)
				
		endfunction: check_phase
			

	endclass: uart_baud_rate_mismatch_test
`endif




