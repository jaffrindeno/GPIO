`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:16:45 05/29/2026 
// Design Name: 
// Module Name:    aux_interface 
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
module aux_interface(input sys_clk,
input sys_rst,
input [31:0] aux_in,
output reg [31:0] aux_i);

	always @(posedge sys_clk or posedge sys_rst) begin
		if(sys_rst)
			aux_i <= 32'd0;
		else
			aux_i <= aux_in;
	end

endmodule