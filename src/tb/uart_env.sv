`ifndef GUARD_UART_ENV__SV
`define GUARD_UART_ENV__SV
	class uart_env extends uvm_env;
		`uvm_component_utils(uart_env)

		uart_agent lhs_agt;
		uart_agent rhs_agt;
		uart_scoreboard uart_sb;

	  function new(string name="uart_env", uvm_component parent);
			super.new(name,parent);
	endfunction: new

	  virtual function void build_phase(uvm_phase phase);
	  		super.build_phase(phase);
			`uvm_info("build_phase","Entered......", UVM_LOW)

			lhs_agt = uart_agent::type_id::create("lhs_agt",this);
			rhs_agt = uart_agent::type_id::create("rhs_agt",this);
			uart_sb = uart_scoreboard::type_id::create("uart_sb",this);

			`uvm_info("build_phase","Exiting.....", UVM_LOW)
		
	  	endfunction: build_phase

	virtual function void connect_phase (uvm_phase phase);
		super.connect_phase(phase);
		`uvm_info("connect_phase", "Entered.......", UVM_LOW)
		lhs_agt.driver.item_sent_port.connect(uart_sb.lhs_drv_export);
		lhs_agt.monitor.item_observed_port.connect(uart_sb.lhs_mon_export);
		if (rhs_agt.get_is_active() == UVM_ACTIVE)
		rhs_agt.driver.item_sent_port.connect(uart_sb.rhs_drv_export);
		`uvm_info("connect_phase", "Exiting......",UVM_LOW)
	endfunction: connect_phase
	  endclass: uart_env
	
`endif 
