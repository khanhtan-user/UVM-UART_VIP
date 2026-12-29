//=============================================================================
// Project       : UART VIP
//=============================================================================
// Filename      : test_pkg.sv
// Author        : Huy Nguyen
// Company       : NO
// Date          : 20-Dec-2021
//=============================================================================
// Description   : 
//
//
//
//=============================================================================
`ifndef GUARD_UART_TEST_PKG__SV
`define GUARD_UART_TEST_PKG__SV

package test_pkg;
  import uvm_pkg::*;
  import uart_pkg::*;
  import seq_pkg::*;
  import env_pkg::*;

  // Include your file
	`include "uart_base_test.sv"
	`include "uart_send_test.sv"
	`include "uart_basic_test.sv"
	`include "uart_passive_agent_monitor_test.sv"
	`include "uart_bit_order_test.sv"
	`include "uart_data_width_test.sv"
	`include "uart_data_9bit_test.sv"
	`include "uart_parity_mode_test.sv"
	`include "uart_parity_width_mask_test.sv"
	`include "uart_stop_bit_test.sv"
	`include "uart_frame_length_corner_test.sv"
	`include "uart_data_pattern_test.sv"
	`include "uart_baud_rate_sweep_test.sv"
	`include "uart_frame_baud_cross_test.sv"
	`include "uart_one_direction_test.sv"
	`include "uart_full_duplex_overlap_test.sv"
	`include "uart_back_to_back_test.sv"
	`include "uart_inter_frame_idle_test.sv"
	`include "uart_full_duplex_random_test.sv"
	`include "uart_parity_error_test.sv"
	`include "uart_framing_error_test.sv"
	`include "uart_baud_rate_mismatch_test.sv"
	`include "uart_reconfig_on_the_fly_test.sv"
	`include "uart_cross_config_random_test.sv"
	`include "uart_full_duplex_stress_test.sv"
endpackage: test_pkg

`endif


