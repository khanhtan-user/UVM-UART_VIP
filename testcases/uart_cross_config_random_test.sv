`ifndef GUARD_UART_CROSS_CONFIG_RANDOM_TEST__SV
`define GUARD_UART_CROSS_CONFIG_RANDOM_TEST__SV
		class uart_cross_config_random_test extends uart_base_test;
			`uvm_component_utils(uart_cross_config_random_test)

		uart_data_list_sequence seq;
		int n_sent = 0;

		function new(string name="uart_cross_config_random_test", uvm_component parent);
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
			uart_lhs_config.baud_rate = 9600;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.baud_rate = 9600;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
		endfunction: start_of_simulation_phase

		virtual task run_phase(uvm_phase phase);
			begin
			bit[8:0] a[$];
			bit[8:0] b[$];
			int dw[5] = '{5,6,7,8,9};
			int baud[5] = '{4800,9600,19200,57600,115200};
			int stop[2] = '{1,2};
			uart_configuration::uart_parity_enum pe[3] = '{uart_configuration::NO_PARITY, uart_configuration::EVEN_PARITY, uart_configuration::ODD_PARITY};
			phase.raise_objection(this);
			for(int i = 0; i < 10; i++) begin
				int dw_list = dw[$urandom_range(0,4)];
				int baud_list = baud[$urandom_range(0,4)];
				int stop_list = stop[$urandom_range(0,1)];
				uart_configuration::uart_parity_enum pm = pe[$urandom_range(0,2)];
				if( dw_list == 9)  pm =  uart_configuration::NO_PARITY;
					a.delete();
					b.delete();
					
					repeat(5) a.push_back($urandom_range(0,511));
					repeat(5) b.push_back($urandom_range(0,511));
					uart_lhs_config.data_width = dw_list;
					uart_lhs_config.num_of_stop_bit = stop_list;
					uart_lhs_config.baud_rate = baud_list;
					uart_lhs_config.parity_mode = pm;


					uart_rhs_config.data_width = dw_list;
					uart_rhs_config.num_of_stop_bit = stop_list;
					uart_rhs_config.baud_rate = baud_list;
					uart_rhs_config.parity_mode = pm;
					
					fork
					send(env.lhs_agt.sequencer, a);
					send(env.rhs_agt.sequencer, b);
				        join
				        	`uvm_info(get_type_name(), $sformatf("Iter %0d: dw=%0d, parity=%s stop=%0d baud=%0d", i,dw_list, pm.name(), stop_list, baud_list), UVM_NONE)
					

			end
			end
			phase.drop_objection(this);
		endtask: run_phase
			virtual function void check_phase(uvm_phase phase);
				super.check_phase(phase);
				if(env.uart_sb.num_pass != n_sent || env.uart_sb.num_fail != 0)
					`uvm_error(get_type_name(), $sformatf("Scoreboard: Pass: %0d, Fail: %0d. Expected: Pass: %0d, Fail: 0", env.uart_sb.num_pass, env.uart_sb.num_fail, n_sent))
				else
					`uvm_info(get_type_name(), $sformatf("TEST PASSED : %0d frame", n_sent), UVM_NONE)

		endfunction: check_phase
	
	endclass: uart_cross_config_random_test
`endif
		

























































































