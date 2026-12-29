`ifndef GUARD_UART_FULL_DUPLEX_STRESS_TEST__SV
`define GUARD_UART_FULL_DUPLEX_STRESS_TEST__SV

	class uart_full_duplex_stress_test extends uart_base_test;
		`uvm_component_utils(uart_full_duplex_stress_test)
		uart_data_list_sequence seq;
		int n_sent = 0;

		function new(string name="uart_full_duplex_stress_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new

		task send_gap(uart_sequencer sq, bit[8:0] list[$], int gap_list);
			seq = uart_data_list_sequence::type_id::create("seq",this);
			seq.data_list = list;
			seq.start(sq);
			n_sent += list.size();

			#(gap_list * 1.0e9/ uart_lhs_config.baud_rate *1ns);

		endtask: send_gap

		virtual function void start_of_simulation_phase(uvm_phase phase);
			super.start_of_simulation_phase(phase);
			
			uart_lhs_config.data_width = 8;
			uart_lhs_config.baud_rate = 115200;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.baud_rate = 115200;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;

		endfunction: start_of_simulation_phase


		virtual task run_phase(uvm_phase phase);
			int dw_list[5] = '{5,6,7,8,9};
			int stop_list[2] = '{1,2};
			uart_configuration::uart_parity_enum pm[3] = '{uart_configuration::NO_PARITY, uart_configuration::ODD_PARITY, uart_configuration::EVEN_PARITY};			
		
			int dw = dw_list[$urandom_range(0,4)];
			int stop = stop_list[$urandom_range(0,1)];
			uart_configuration::uart_parity_enum pe = pm[$urandom_range(0,2)];
			phase.raise_objection(this);

			if ( dw == 9) pe = uart_configuration::NO_PARITY;

			uart_lhs_config.data_width = dw;
			uart_lhs_config.baud_rate = 115200;
			uart_lhs_config.num_of_stop_bit = stop;
			uart_lhs_config.parity_mode = pe;


			uart_rhs_config.data_width = dw;
			uart_rhs_config.baud_rate = 115200;
			uart_rhs_config.num_of_stop_bit = stop;
			uart_rhs_config.parity_mode = pe;
			
			repeat(100)
				fork
					send_gap(env.lhs_agt.sequencer,'{$urandom_range(0,511)},$urandom_range(0,3));
					send_gap(env.rhs_agt.sequencer,'{$urandom_range(0,511)},$urandom_range(0,3));
			join

			phase.drop_objection(this);
		endtask: run_phase
		
		virtual function void check_phase(uvm_phase phase);
			
			uvm_report_server svr = uvm_report_server::get_server();
			super.check_phase(phase);

				 if (env.uart_sb.num_pass != n_sent || env.uart_sb.num_fail != 0)
					`uvm_error(get_type_name(), $sformatf("Scoreboard: Pass: %0d, Fail:%0d, Expected: Pass: %0d, Fail:0", env.uart_sb.num_pass, env.uart_sb.num_fail, n_sent))
				else if(svr.get_severity_count(UVM_ERROR) > 0)
					`uvm_error(get_type_name(), $sformatf("TEST 7.2: NOT PASSED, UVM_ERROR:%0d , Scoreboard: Pass: %0d, Fail: %0d", svr.get_severity_count(UVM_ERROR), env.uart_sb.num_pass, env.uart_sb.num_fail))
				else
					`uvm_info(get_type_name(), $sformatf(" TEST PASSED : UVM_ERROR: %0d, Pass: %0d", svr.get_severity_count(UVM_ERROR), env.uart_sb.num_pass), UVM_NONE)
		endfunction: check_phase
	endclass: uart_full_duplex_stress_test





`endif
