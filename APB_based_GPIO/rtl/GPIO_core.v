`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:28:18 05/29/2026 
// Design Name: 
// Module Name:    GPIO_core 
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
module GPIO_core(
	input PCLK,
	input PRESETn,
	input PSEL,
	input PENABLE,
	input PWRITE,
	output PREADY,
	input [5:0]PADDR,
	input [31:0]PWDATA,
	output [31:0]PRDATA,
	output IRQ,
	input [31:0]aux_in,
	inout [31:0] io_pad,
	input ext_clk_pad_i
	);
	
	wire sys_clk;
	wire sys_rst;
	wire gpio_we;
	wire [5:0]gpio_addr;
	wire [31:0]gpio_dat_i;
	wire [31:0]gpio_dat_o;
	wire gpio_inta_o;
	
	wire [31:0]aux_i;
	
	wire [31:0] out_pad_o;
	wire [31:0] oen_padoe_o;
	wire [31:0] in_pad_i;
	wire gpio_eclk;
	
	APB_slave_interface apb_slave_if(.PCLK(PCLK),
												.PRESETn(PRESETn),
												.PSEL(PSEL),
												.PENABLE(PENABLE),
												.PWRITE(PWRITE),
												.PREADY(PREADY),
												.PADDR(PADDR),
												.PWDATA(PWDATA),
												.PRDATA(PRDATA),
												.IRQ(IRQ),
												.sys_clk(sys_clk),
												.sys_rst(sys_rst),
												.gpio_we(gpio_we),
												.gpio_addr(gpio_addr),
												.gpio_dat_i(gpio_dat_i),
												.gpio_dat_o(gpio_dat_o),
												.gpio_inta_o(gpio_inta_o));
												
	GPIO_Registers gpio_reg(.sys_clk(sys_clk),
									.sys_rst(sys_rst),
									.gpio_we(gpio_we),
									.gpio_addr(gpio_addr),
									.gpio_dat_i(gpio_dat_i),
									.gpio_dat_o(gpio_dat_o),
									.gpio_inta_o(gpio_inta_o),
									.aux_i(aux_i),
									.out_pad_o(out_pad_o),
									.oen_padoe_o(oen_padoe_o),
									.in_pad_i(in_pad_i),
									.gpio_eclk(gpio_eclk));
									
	aux_interface aux_if(.sys_clk(sys_clk),
								.sys_rst(sys_rst),
								.aux_in(aux_in),
								.aux_i(aux_i));
								
	io_interface io_if(.out_pad_o(out_pad_o),
								.oen_padoe_o(oen_padoe_o),
								.in_pad_i(in_pad_i),
								.gpio_eclk(gpio_eclk),
								.io_pad(io_pad),
								.ext_clk_pad_i(ext_clk_pad_i));

endmodule
