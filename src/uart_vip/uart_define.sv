`ifndef GUARD_UART_DEFINE__SV
`define GUARD_UART_DEFINE__SV
	`define FORK_GUARD_BEGIN fork begin
	`define FORK_GUARD_END   end join
`ifndef UART_MIN_DATA_WIDTH
	`define UART_MIN_DATA_WIDTH 5
`endif

`ifndef UART_MAX_DATA_WIDTH
	`define UART_MAX_DATA_WIDTH 9
`endif
`endif



