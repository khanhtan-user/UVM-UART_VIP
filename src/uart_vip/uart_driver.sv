`ifndef GUARD_UART_DRIVER__SV
`define GUARD_UART_DRIVER__SV
	class uart_driver extends uvm_driver #(uart_transaction);
		`uvm_component_utils(uart_driver)

	virtual uart_if uart_vif;
	uart_configuration   cfg;

	uvm_analysis_port #(uart_transaction) item_sent_port;
	function new (string name="uart_driver", uvm_component parent);
		super.new(name,parent);
		item_sent_port =  new("item_sent_port",this);
	endfunction: new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if (!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif",uart_vif))
			`uvm_fatal(get_type_name(), "Failed to get uart_vif from uvm_config_db")

		if(!uvm_config_db#(uart_configuration)::get(this,"","cfg",cfg))
			`uvm_fatal(get_type_name(),"Failed to get uart_configuration(cfg) from uvm_config_db")

	endfunction: build_phase

	virtual task run_phase(uvm_phase phase);
		uart_vif.tx =1'b1;
		forever begin
			seq_item_port.get_next_item(req);
			publish_request(req);
			if(req.direction == (uart_transaction::SEND))
				send_frame(req);
			else
				`uvm_warning(get_type_name(),"RECEVIE request dont drive TX, ignored")
			seq_item_port.item_done();
		end
	endtask: run_phase

	virtual function void publish_request(uart_transaction t);
		uart_transaction sent;
		sent = uart_transaction::type_id::create("sent_trans",this);

		sent.copy(t);
		sent.data = '0;

		for(int i = 0; i< cfg.data_width; i++) begin
			sent.data[i] = t.data[i];
		end
		item_sent_port.write(sent);
	endfunction: publish_request


	virtual task send_frame(uart_transaction t);
		real bit_time_ns = 1.0e9/ cfg.baud_rate;
		bit parity_bit;

		//start_bit
		uart_vif.tx = 1'b0;
		#(bit_time_ns * 1ns);

		// data_bit

		for ( int i = 0; i < cfg.data_width; i++) begin
			uart_vif.tx = t.data[i];
			parity_bit = parity_bit ^ t.data[i];
			#(bit_time_ns *1ns);
		end


		if(cfg.parity_mode != (uart_configuration::NO_PARITY))begin
			if(cfg.parity_mode == (uart_configuration::ODD_PARITY)) 
				parity_bit = ~parity_bit;
			uart_vif.tx = parity_bit;
			#(bit_time_ns * 1ns);
			
		end

		// stop bit

		uart_vif.tx = 1'b1;
		repeat (cfg.num_of_stop_bit) #(bit_time_ns * 1ns);
	endtask: send_frame

		
endclass: uart_driver
`endif
