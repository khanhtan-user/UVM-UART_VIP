`ifndef GUARD_UART_FRAME_BAUD_CROSS_TEST__SV
`define GUARD_UART_FRAME_BAUD_CROSS_TEST__SV

	class uart_frame_baud_cross_test extends uart_base_test;
		`uvm_component_utils(uart_frame_baud_cross_test)
		
		uart_data_list_sequence seq;
		int n_sent =0;
		function new(string name="uart_frame_baud_cross_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new

		task send(uart_sequencer sq, bit[8:0] list[$]);
			seq = uart_data_list_sequence::type_id::create("seq", this);
			seq.data_list = list;
			seq.start(sq);
			n_sent += list.size();
			#150us;
		endtask: send

		task send_both(bit[8:0] list[$]);
			send(env.lhs_agt.sequencer, list);
			send(env.rhs_agt.sequencer, list);
			#60us;
		endtask: send_both
		task run_format (int dw, uart_configuration::uart_parity_enum pm, int stop, int baud, bit[8:0] v0, bit[8:0] v1);
			
			uart_lhs_config.data_width = dw;
			uart_lhs_config.num_of_stop_bit = stop;
			uart_lhs_config.parity_mode = pm;
			uart_lhs_config.baud_rate = baud;


			uart_rhs_config.data_width = dw;
			uart_rhs_config.num_of_stop_bit = stop;
			uart_rhs_config.parity_mode = pm;
			uart_rhs_config.baud_rate = baud;
			send_both('{v0,v1});
		endtask: run_format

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
			phase.raise_objection(this);
			begin
			int baud_list[2] = '{9600,115200};
			foreach(baud_list[i]) begin
			run_format(5,uart_configuration::NO_PARITY, 1, baud_list[i], 9'h015, 9'h00A);
			
			run_format(7,uart_configuration::EVEN_PARITY, 1, baud_list[i], 9'h055, 9'h02A);
			run_format(8,uart_configuration::ODD_PARITY, 1, baud_list[i], 9'h0A5, 9'h05A);
			run_format(9,uart_configuration::NO_PARITY, 1, baud_list[i], 9'h15A, 9'h0A5);
			end
		end
		phase.drop_objection(this);
	endtask: run_phase

	virtual function void check_phase(uvm_phase phase);
		super.check_phase(phase);
		if(n_sent == 0)
			`uvm_error(get_type_name(), " dont't sent any frame, test don't have value")
		else if ( env.uart_sb.num_pass != n_sent || env.uart_sb.num_fail != 0)
			`uvm_error(get_type_name(), $sformatf("Scoreboard Pass: %0d, Fail: %0d, Expected: Pass: %0d, Fail:0",env.uart_sb.num_pass, env.uart_sb.num_fail, n_sent))
		else
			`uvm_info(get_type_name(), $sformatf(" TEST PASSED: %0d frame", n_sent), UVM_NONE)
	endfunction: check_phase
	endclass: uart_frame_baud_cross_test

`endif
