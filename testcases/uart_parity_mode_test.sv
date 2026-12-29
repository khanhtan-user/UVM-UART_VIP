`ifndef GUARD_UART_PARITY_MODE_TEST__SV
`define GUARD_UART_PARITY_MODE_TEST__SV

	class uart_parity_mode_test extends uart_base_test;
		`uvm_component_utils(uart_parity_mode_test)

		uart_data_list_sequence seq;
		int n_sent = 0;
		function new(string name="uart_parity_mode_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new

		task send(uart_sequencer sq, bit[8:0] list[$]);
			seq = uart_data_list_sequence::type_id::create("seq",this);
			seq.data_list = list;
			seq.start(sq);
			n_sent += list.size();
			#120us;
		endtask: send

		task send_both(bit[8:0] list[$]);
			send(env.lhs_agt.sequencer, list);
			send(env.rhs_agt.sequencer, list);
		endtask: send_both

		virtual function void start_of_simulation_phase(uvm_phase phase);
			super.start_of_simulation_phase(phase);

			uart_lhs_config.data_width = 8;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;
			uart_lhs_config.baud_rate = 9600;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
			uart_rhs_config.baud_rate = 9600;

		endfunction: start_of_simulation_phase
		virtual task run_phase(uvm_phase phase);
			super.run_phase(phase);

			phase.raise_objection(this);
			begin
			uart_configuration::uart_parity_enum pm[3] = ('{uart_configuration::NO_PARITY, uart_configuration::ODD_PARITY, uart_configuration::EVEN_PARITY});
			foreach(pm[i]) begin

			uart_lhs_config.data_width = 8;
			uart_lhs_config.num_of_stop_bit = 1;
			uart_lhs_config.parity_mode = pm[i];
			uart_lhs_config.baud_rate = 115200;


			uart_rhs_config.data_width = 8;
			uart_rhs_config.num_of_stop_bit = 1;
			uart_rhs_config.parity_mode = pm[i];
			uart_rhs_config.baud_rate = 115200;
			
			send_both('{9'h00,9'h3C,9'hFF,9'h3D,9'h97});
				end
			end
			phase.drop_objection(this);
	endtask: run_phase
			
		virtual function void check_phase(uvm_phase phase);
			super.check_phase(phase);
			
			if(env.uart_sb.num_pass != n_sent || env.uart_sb.num_fail != 0) 
				`uvm_error(get_type_name(), $sformatf(" Scoreboard: Pass: %0d, Fail: %0d, Exepected: Pass: %0d, Fail: 0", env.uart_sb.num_pass, env.uart_sb.num_fail, n_sent))
			else
				`uvm_info(get_type_name(), $sformatf("TEST PASSED: %0d format", n_sent), UVM_NONE)
			
		
		endfunction: check_phase

	endclass: uart_parity_mode_test



`endif
