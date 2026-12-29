`ifndef GUARD_UART_INTER_FRAME_IDLE_TEST__SV
`define GUARD_UART_INTER_FRAME_IDLE_TEST__SV

	class uart_inter_frame_idle_test extends uart_base_test;
		`uvm_component_utils(uart_inter_frame_idle_test)
		uart_data_list_sequence seq;
		int n_sent = 0;
		 function new(string name="uart_idle_frame_idle_test", uvm_component parent);
			super.new(name,parent);
		 endfunction: new

		 task send_gap(uart_sequencer sq, bit[8:0] list[$], real gap_bits);
			 seq = uart_data_list_sequence::type_id::create("seq", this);
			 seq.data_list = list;
			 seq.start(sq);
			 n_sent += list.size();

			 #(gap_bits * 1.0e9 / uart_lhs_config.baud_rate * 1ns);

		 endtask: send_gap

		 virtual function void start_of_simulation_phase(uvm_phase phase);
		 	super.start_of_simulation_phase(phase);
			uart_lhs_config.data_width = 8;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.baud_rate = 9600;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.baud_rate = 9600;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
	 	endfunction: start_of_simulation_phase

		virtual task run_phase(uvm_phase phase);
			
			real gap_bits [4] = '{0.3,0.5,1.7,6};
			bit[8:0] a[$];
			a.push_back($urandom_range(0,511));
			phase.raise_objection(this);
			for(int i = 0; i< 10; i++) begin
				       send_gap(env.lhs_agt.sequencer, a , gap_bits [i % 4]);
			       end
			phase.drop_objection(this);
		endtask: run_phase
		virtual function void check_phase(uvm_phase phase);
			super.check_phase(phase);
				if(env.uart_sb.num_pass != n_sent || env.uart_sb.num_fail != 0)
					`uvm_error(get_type_name(), $sformatf("Scoreboard: Pass: %0d, Fail: %0d, Expected: Pass: %0d, Fail :0", env.uart_sb.num_pass, env.uart_sb.num_fail, n_sent))
				else
					`uvm_info(get_type_name(), $sformatf("TEST PASSED: %0d frame", n_sent), UVM_NONE)
			endfunction: check_phase
	endclass: uart_inter_frame_idle_test




`endif
