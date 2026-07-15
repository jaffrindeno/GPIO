`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    11:12:02 05/26/2026 
// Design Name: 
// Module Name:    APB_slave_interface 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module APB_slave_interface(input PCLK,
input PRESETn,
input PSEL,
input PENABLE,
input PWRITE,
output PREADY,
input [5:0] PADDR,
input [31:0] PWDATA,
output [31:0] PRDATA,
output IRQ,
output sys_clk,
output sys_rst,
output gpio_we,
output [5:0]gpio_addr,
output [31:0]gpio_dat_i,
input [31:0] gpio_dat_o,
input gpio_inta_o
    );
	 
	reg [1:0] state;
	
	parameter IDLE = 2'd0,
					SETUP = 2'd1,
					ENABLE = 2'd2;
	
	always @(posedge PCLK) begin
	 
		if(!PRESETn)
			state <= IDLE;
		else begin
			case(state)
				IDLE: begin
							if(PSEL && !PENABLE) state <= SETUP;
							else state <= IDLE;
						end
				SETUP: begin
							if(PSEL && PENABLE) state <= ENABLE;
							else if(PSEL && !PENABLE) state <= SETUP;
							else state <= IDLE;
						end
				ENABLE: begin
							if(PSEL && !PENABLE) state <= SETUP;
							else if(!PSEL) state <= IDLE;
							else state <= ENABLE;
						end
							
			endcase
		end
	 
	end
	
	assign IRQ = gpio_inta_o;
	assign gpio_addr = PADDR;
	assign sys_rst = ~PRESETn;
	assign sys_clk = PCLK;
	
	assign gpio_dat_i = ((state == ENABLE) && PWRITE) ? PWDATA : 0;

	assign gpio_we = ((state == ENABLE) && PWRITE) ? 1 : 0;
	
	assign PRDATA = (state == ENABLE && !PWRITE) ? gpio_dat_o : 0;
	
	assign PREADY = (state == ENABLE);
	
endmodule
