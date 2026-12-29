`ifndef GUARD_UART_SCOREBOARD__SV
`define GUARD_UART_SCOREBOARD__SV
	`uvm_analysis_imp_decl(_lhs_drv)
	`uvm_analysis_imp_decl(_rhs_drv)
	`uvm_analysis_imp_decl(_lhs_mon)
	class uart_scoreboard extends uvm_scoreboard;
		`uvm_component_utils(uart_scoreboard)
		uvm_analysis_imp_lhs_drv#(uart_transaction, uart_scoreboard) lhs_drv_export;
		uvm_analysis_imp_lhs_mon#(uart_transaction, uart_scoreboard) lhs_mon_export;
		uvm_analysis_imp_rhs_drv#(uart_transaction, uart_scoreboard) rhs_drv_export;

		uart_transaction send_q[$];
		uart_transaction recv_q[$];
		int num_pass;
		int num_fail;

	   function new ( string name="uart_scoreboard", uvm_component parent);
		   super.new(name,parent);
	   endfunction: new
	   virtual function void build_phase(uvm_phase phase);
	   	super.build_phase(phase);

		   lhs_drv_export = new("lhs_drv_export",this);
		   lhs_mon_export = new("lhs_mon_export", this);
		   rhs_drv_export = new("rhs_drv_export", this);

   		endfunction: build_phase

	 function void write_lhs_drv(uart_transaction t);
		 	if(t.direction == (uart_transaction::SEND)) send_q.push_back(t);
	endfunction

	function void write_rhs_drv(uart_transaction t);
		if (t.direction == (uart_transaction::SEND)) recv_q.push_back(t);
	endfunction

	function void write_lhs_mon(uart_transaction t);
		uart_transaction exp;
		if (t.direction == (uart_transaction::SEND)) begin
			if (send_q.size() == 0 ) begin
				`uvm_error(get_type_name(), " TX frame observed but no expected request")
			end
			else begin
				exp = send_q.pop_front();
				compare_trans(exp,t,"SEND");
			end
		end
		if ( t.direction == (uart_transaction::RECEIVE)) begin
			if ( recv_q.size() == 0) begin
				`uvm_error(get_type_name(), "RX frame observed but no expected request")
			end
			else begin
				exp = recv_q.pop_front();
				compare_trans(exp,t,"RECEIVE");
			end
		end
	endfunction

	function void compare_trans(uart_transaction exp, uart_transaction act, string kind);
		if (exp.data == act.data) begin
			num_pass++;
			`uvm_info(get_type_name(), $sformatf(" %s PASS: data = %0h", kind, act.data), UVM_MEDIUM)
		end
		else begin
			num_fail++;
			`uvm_error(get_type_name(), $sformatf(" %s MISMATCH: actual data = %0h, expected = %0h", kind, act.data,exp.data))
		end
	endfunction
	virtual function void check_phase(uvm_phase phase);
		super.check_phase(phase);
		if (send_q.size() != 0)
			`uvm_error(get_type_name(), $sformatf(" %0d SEND request never observed", send_q.size()))
		if(recv_q.size() != 0)
			`uvm_error(get_type_name(), $sformatf(" %0d RECEIVE request never observed", recv_q.size()))
	endfunction

	virtual function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), $sformatf("PASS = %0d, FAIL = %0d", num_pass, num_fail), UVM_NONE)
	endfunction

	endclass: uart_scoreboard
`endif
