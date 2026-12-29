`ifndef GUARD_UART_AGENT__SV
`define GUARD_UART_AGENT__SV
	class uart_agent extends uvm_agent;
		`uvm_component_utils(uart_agent)

		virtual uart_if uart_vif;
		uart_configuration cfg;
		uart_driver driver;
		uart_monitor monitor;
		uart_sequencer sequencer;

		function new (string name="uart_agent", uvm_component parent);
			super.new(name,parent);
		endfunction: new
		
		virtual function void build_phase (uvm_phase phase);
			super.build_phase(phase);

				if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",uart_vif))
					`uvm_error(get_type_name(), "Failed to get uart_vif through uvm_config_db")
				if(!uvm_config_db#(uart_configuration)::get(this,"","cfg",cfg))
					`uvm_error(get_type_name(),"Failed to get uart_config through uvm_config_db")
			//monitor ( BOTH PASSIVE AND ACTIVE )

			monitor = uart_monitor::type_id::create("monitor",this);
			uvm_config_db#(virtual uart_if)::set(this,"monitor","uart_vif",uart_vif);
			uvm_config_db#(uart_configuration)::set(this,"monitor","cfg",cfg);

			// driver and sequencer ( ACTIVE)
			if ( is_active == UVM_ACTIVE) begin
				`uvm_info(get_type_name(),"ACTIVE agent is configured", UVM_LOW)
				driver = uart_driver::type_id::create("driver",this);
				sequencer = uart_sequencer::type_id::create("sequencer", this);
				uvm_config_db#(virtual uart_if)::set(this,"driver","uart_vif",uart_vif);
				uvm_config_db#(uart_configuration)::set(this,"driver","cfg",cfg);
			end
			else begin
				`uvm_info(get_type_name(), "PASSIVE agent is configured", UVM_LOW)
				end
	endfunction: build_phase

		virtual function void connect_phase (uvm_phase phase);
			super.connect_phase(phase);
			if ( is_active == UVM_ACTIVE) begin
				driver.seq_item_port.connect(sequencer.seq_item_export);
			end	

	endfunction: connect_phase


	endclass: uart_agent
	
`endif
