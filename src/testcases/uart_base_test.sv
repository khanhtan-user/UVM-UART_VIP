`ifndef GUARD_UART_BASE_TEST__SV
`define GUARD_UART_BASE_TEST__SV
	class uart_base_test extends uvm_test;
		`uvm_component_utils(uart_base_test)

		uart_env env;
		virtual uart_if lhs_vif;
		virtual uart_if rhs_vif;
		uart_configuration uart_lhs_config;
		uart_configuration uart_rhs_config;
		
		function new (string name="uart_base_test", uvm_component parent);
			super.new(name,parent);
		endfunction: new

		virtual function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			`uvm_info("build phase","Entered.......", UVM_LOW);
			
			if(!uvm_config_db#(virtual uart_if)::get(this,"","lhs_vif",lhs_vif))
				`uvm_fatal(get_type_name(),"Failed to get uart_if (lhs_vif) from uvm_config_db")
			if(!uvm_config_db#(virtual uart_if)::get(this,"","rhs_vif",rhs_vif))
				`uvm_fatal(get_type_name(),"Failed to get uart_if(rhs_vif) from uvm_config_db")

			uart_lhs_config= uart_configuration::type_id::create("uart_lhs_config",this);
			uart_rhs_config= uart_configuration::type_id::create("uart_rhs_config",this);
			
			uvm_config_db#(virtual uart_if)::set(this,"env.lhs_agt","uart_vif",lhs_vif);
			uvm_config_db#(virtual uart_if)::set(this,"env.rhs_agt","uart_vif",rhs_vif);
			uvm_config_db#(uart_configuration)::set(this,"env.lhs_agt", "cfg", uart_lhs_config);
			uvm_config_db#(uart_configuration)::set(this,"env.rhs_agt","cfg", uart_rhs_config);
			env = uart_env::type_id::create("env",this);	
			
			`uvm_info("build_phase","Exiting........",UVM_LOW);

		endfunction: build_phase
		virtual function void start_of_simulation_phase(uvm_phase phase);
			`uvm_info("start of simulation phase", "Entered......", UVM_HIGH)
			uvm_top.print_topology();
			`uvm_info("start_of_simulation_phase","Exiting....", UVM_HIGH)
	endfunction: start_of_simulation_phase


	endclass: uart_base_test

`endif
