`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    12:32:20 05/26/2026 
// Design Name: 
// Module Name:    GPIO_Registers 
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
`define GPIO_RGPIO_IN			32'h00
`define GPIO_RGPIO_OUT		32'h04
`define GPIO_RGPIO_OE			32'h08
`define GPIO_RGPIO_INTE		32'h0C
`define GPIO_RGPIO_PTRIG		32'h10
`define GPIO_RGPIO_AUX		32'h14
`define GPIO_RGPIO_CTRL		32'h18
`define GPIO_RGPIO_INTS		32'h1C
`define GPIO_RGPIO_ECLK		32'h20
`define GPIO_RGPIO_NEC		32'h24

`define GPIO_RGPIO_CTRL_INTE 		1'd0
`define GPIO_RGPIO_CTRL_INTS		1'd1

module GPIO_Registers(input sys_clk,
input sys_rst,
input gpio_we,
input [5:0]gpio_addr,
input [31:0]gpio_dat_i,

output reg [31:0]gpio_dat_o,
output gpio_inta_o,

input [31:0] aux_i, 			//Auxillary inputs

output [31:0]out_pad_o,		//GPIO outputs
output [31:0]oen_padoe_o,	//GPIO output driver enable

input [31:0] in_pad_i,		//GPIO inputs
input gpio_eclk

    );

	reg [31:0]rgpio_in;
	reg [31:0]rgpio_out;
	reg [31:0]rgpio_oe;
	reg [31:0]rgpio_inte;
	reg [31:0]rgpio_ptrig;
	reg [31:0]rgpio_aux;
	reg [1:0]rgpio_ctrl;
	reg [31:0]rgpio_ints;
	reg [31:0]rgpio_eclk;
	reg [31:0]rgpio_nec;
	
	//external clock triggered data both posedge and negedge
	reg [31:0] pextc_sampled;
	reg [31:0] nextc_sampled;
	
	//final external clock triggered data
	wire [31:0] extc_sampled;
	
	//final data based on data from sys_clk or external clock
	wire [31:0] in_muxed;
	
	//RGPIO_CTRL
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_ctrl <= 2'd0;
		else if((gpio_addr == `GPIO_RGPIO_CTRL) && gpio_we)
			rgpio_ctrl <= gpio_dat_i[1:0];
		else if(rgpio_ctrl[`GPIO_RGPIO_CTRL_INTE])
			rgpio_ctrl[`GPIO_RGPIO_CTRL_INTS] <= rgpio_ctrl[`GPIO_RGPIO_CTRL_INTS] | gpio_inta_o;
	end
	
	//RGPIO_OUT
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_out <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_OUT) && gpio_we)
			rgpio_out <= gpio_dat_i[31:0];
		else
			rgpio_out <= rgpio_out;
	end
	
	//RPGIO_OE
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_oe <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_OE) && gpio_we)
			rgpio_oe <= gpio_dat_i[31:0];
		else
			rgpio_oe <= rgpio_oe;
	end
	
	//RPGIO_INTE
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_inte <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_INTE) && gpio_we)
			rgpio_inte <= gpio_dat_i[31:0];
		else
			rgpio_inte <= rgpio_inte;
	end
	
	//RPGIO_PTRIG
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_ptrig <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_PTRIG) && gpio_we)
			rgpio_ptrig <= gpio_dat_i[31:0];
		else
			rgpio_ptrig <= rgpio_ptrig;
	end
	
	//RPGIO_AUX
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_aux <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_AUX) && gpio_we)
			rgpio_aux <= gpio_dat_i[31:0];
		else
			rgpio_aux <= rgpio_aux;
	end
	
	//RPGIO_INTS
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_ints <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_INTS) && gpio_we)
			rgpio_ints <= gpio_dat_i[31:0];
		else if(rgpio_ctrl[`GPIO_RGPIO_CTRL_INTE])
			rgpio_ints <= (rgpio_ints | ((in_muxed ^ rgpio_in) & ~(in_muxed ^ rgpio_ptrig)) & rgpio_inte);
	end

	//RPGIO_ECLK
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_eclk <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_ECLK) && gpio_we)
			rgpio_eclk <= gpio_dat_i[31:0];
		else
			rgpio_eclk <= rgpio_eclk;
	end

	//RPGIO_NEC
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_nec <= 32'd0;
		else if((gpio_addr == `GPIO_RGPIO_NEC) && gpio_we)
			rgpio_nec <= gpio_dat_i[31:0];
		else
			rgpio_nec <= rgpio_nec;
	end

	//negative edge triggred sampled in_pad data
	always @(negedge gpio_eclk or posedge sys_rst) begin
		if(sys_rst)
			nextc_sampled <= 0;
		else
			nextc_sampled <= in_pad_i;
	end
	
	//negative edge triggred sampled in_pad data
	always @(posedge gpio_eclk or posedge sys_rst) begin
		if(sys_rst)
			pextc_sampled <= 0;
		else
			pextc_sampled <= in_pad_i;
	end

	assign extc_sampled = (rgpio_nec & nextc_sampled) | (~rgpio_nec & pextc_sampled);
	assign in_muxed = (rgpio_eclk & extc_sampled) | (~rgpio_eclk & in_pad_i);

	//RPGIO_IN
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			rgpio_in <= 0;
		else
			rgpio_in <= in_muxed;
	end

	reg [31:0] data_reg;
	
	//data_reg
	always @(*) begin
		case(gpio_addr)
			`GPIO_RGPIO_IN: begin
						data_reg = rgpio_in;
					end
			`GPIO_RGPIO_OUT: begin
						data_reg = rgpio_out;
					end
			`GPIO_RGPIO_OE: begin
						data_reg = rgpio_oe;
					end
			`GPIO_RGPIO_INTE: begin
						data_reg = rgpio_inte;
					end
			`GPIO_RGPIO_PTRIG: begin
						data_reg = rgpio_ptrig;
					end
			`GPIO_RGPIO_AUX:begin
						data_reg = rgpio_aux;
					end
			`GPIO_RGPIO_CTRL: begin
						data_reg[1:0] = rgpio_ctrl[1:0];
						data_reg[31:2] = 0;
					end
			`GPIO_RGPIO_INTS: begin
						data_reg = rgpio_ints;
					end
			
			`GPIO_RGPIO_ECLK: begin
						data_reg = rgpio_eclk;
					end
			`GPIO_RGPIO_NEC: begin
						data_reg = rgpio_nec;
					end
			default: begin
						data_reg = 0;
						end
		endcase
	end
	
	//gpio_data_o slave to master
	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst) 
			gpio_dat_o <= 0;
		else
			gpio_dat_o <= data_reg;
	end
	
	assign gpio_inta_o = (|rgpio_ints) ? rgpio_ctrl[`GPIO_RGPIO_CTRL_INTE] : 0;
	
	assign oen_padoe_o = rgpio_oe;
	
	assign out_pad_o = rgpio_out & ~rgpio_aux | aux_i & rgpio_aux;

endmodule