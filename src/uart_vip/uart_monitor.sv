`ifndef GUARD_UART_MONITOR__SV
`define GUARD_UART_MONITOR__SV

	class uart_monitor extends uvm_monitor;
		`uvm_component_utils(uart_monitor)
	
		uart_configuration cfg;
		virtual uart_if uart_vif;
		uvm_analysis_port#(uart_transaction) item_observed_port;
	  function new(string name="uart_monitor", uvm_component parent);
		  super.new(name, parent);
		  item_observed_port = new("item_observed_port", this);
	  endfunction: new

	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",uart_vif))
			`uvm_fatal(get_type_name(),"Failed to get uart_if through uvm_config_db")
		if(!uvm_config_db#(uart_configuration)::get(this,"","cfg",cfg))
			`uvm_fatal(get_type_name(),"Failed to get cfg through uvm_config_db")
	endfunction: build_phase

	virtual task run_phase(uvm_phase phase);
		fork
			collect_frame(1'b1);
			collect_frame(1'b0);
		join
	endtask: run_phase

	virtual task collect_frame(bit is_tx);
		logic 		level;
		uart_transaction trans;
		real            bit_time_ns;
		bit 		parity_calc;
		bit[`UART_MAX_DATA_WIDTH-1:0] data;
		
		forever begin	
	
		data = '0;
		parity_calc = 1'b0;


		if(is_tx) @(negedge uart_vif.tx);
		else      @(negedge uart_vif.rx);
		
		bit_time_ns = 1.0e9/ cfg.baud_rate;
		#(bit_time_ns * 0.5 * 1ns);
		
		level = (is_tx ? uart_vif.tx : uart_vif.rx);
		if(level !== 1'b0)
			begin
			`uvm_info(get_type_name(),"Glitch on start bit, ignored", UVM_HIGH)
			continue;
			end

		for(int i = 0; i < cfg.data_width; i++) begin
			#(bit_time_ns * 1ns);
			level = (is_tx ? uart_vif.tx : uart_vif.rx);
			data[i] = level;
			parity_calc = parity_calc ^ level;
		end

		if(cfg.parity_mode !== uart_configuration::NO_PARITY) begin
			#(bit_time_ns * 1ns);
			level = (is_tx ? uart_vif.tx : uart_vif.rx);
			if (cfg.parity_mode == (uart_configuration::ODD_PARITY))
				parity_calc = ~ parity_calc;
			if(level !== parity_calc)
				`uvm_error(get_type_name(), $sformatf("Parity_error on : %s , got : %b", is_tx ? "TX" : "RX", level))
			end

		for ( int s = 0; s < cfg.num_of_stop_bit; s++) begin
			#(bit_time_ns * 1ns);
			level = (is_tx ? uart_vif.tx : uart_vif.rx);
			if( level !== 1'b1) 
				`uvm_error(get_type_name(), $sformatf("Framing error on %s , stop_bit : %b", is_tx ? "TX" : "RX", level))
		end

		trans = uart_transaction::type_id::create("observe_trans", this);
		trans.data = data;
		trans.direction = is_tx ? (uart_transaction::SEND) : (uart_transaction::RECEIVE);
		`uvm_info(get_type_name(), "Observe transaction", UVM_HIGH);
		trans.print();
		item_observed_port.write(trans);
	end
	endtask: collect_frame
		

	endclass: uart_monitor

`endif
