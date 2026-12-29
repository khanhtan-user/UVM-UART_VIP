
`ifndef GUARD_UART_PASSIVE_AGENT_TEST__SV
`define GUARD_UART_PASSIVE_AGENT_TEST__SV

	class uart_passive_agent_monitor_test extends uart_base_test;
		`uvm_component_utils(uart_passive_agent_monitor_test)
	uvm_tlm_analysis_fifo #(uart_transaction)  rhs_mon_fifo;
	function new (string name="uart_passive_agent_test", uvm_component parent);
		super.new(name,parent);
	endfunction: new

	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(uvm_active_passive_enum)::set(this,"env.rhs_agt","is_active", UVM_PASSIVE);
		super.build_phase(phase);
		rhs_mon_fifo = new("rhs_mon_fifo",this);
	endfunction: build_phase
	virtual function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		env.rhs_agt.monitor.item_observed_port.connect(rhs_mon_fifo.analysis_export);
	endfunction: connect_phase
	function void start_of_simulation_phase(uvm_phase phase);
		super.start_of_simulation_phase(phase);
		
		uart_lhs_config.data_width = 8;
		uart_lhs_config.parity_mode = uart_configuration::NO_PARITY;
		uart_lhs_config.num_of_stop_bit = 1;
		uart_lhs_config.baud_rate = 9600;

		uart_rhs_config.data_width = 8;
		uart_rhs_config.parity_mode = uart_configuration::NO_PARITY;
		uart_rhs_config.num_of_stop_bit = 1;
		uart_rhs_config.baud_rate = 9600;


	endfunction: start_of_simulation_phase

	virtual task run_phase(uvm_phase phase);
	uart_send_sequence seq ;

	phase.raise_objection(this);
	rhs_vif.tx = 1'b1;
	seq = uart_send_sequence::type_id::create("seq",this);
	seq.num_frame = 5;
	seq.start(env.lhs_agt.sequencer);
	#(20 *(1.0e9 / uart_lhs_config.baud_rate)* 1ns);
	
	phase.drop_objection(this);
	endtask: run_phase
	
	virtual function void check_phase(uvm_phase phase);
		uvm_report_server svr = uvm_report_server::get_server();
		super.check_phase(phase);

		if(rhs_mon_fifo.used() !=5 || env.uart_sb.num_pass != 5|| env.uart_sb.num_fail != 0 || svr.get_severity_count(UVM_ERROR) > 0 ) 
			`uvm_error(get_type_name(), $sformatf("RHS monitor: frames=%0d ( expected 5), Scoreboard Pass: %0d, Fail: %0d, UVM_ERROR=%0d", rhs_mon_fifo.used(), env.uart_sb.num_pass, env.uart_sb.num_fail, svr.get_severity_count(UVM_ERROR)))
		else
			`uvm_info(get_type_name(), "TEST PASSED", UVM_NONE)
	endfunction: check_phase
endclass: uart_passive_agent_monitor_test

`endif
