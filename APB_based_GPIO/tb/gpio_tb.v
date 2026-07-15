`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:31:57 06/01/2026 
// Design Name: 
// Module Name:    gpio_tb 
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

module gpio_tb(
    );

	reg PCLK;
	reg PRESETn;
	reg PSEL;
	reg PENABLE;
	reg PWRITE;
	
	wire PREADY;
	
	reg [5:0] PADDR;
	reg [31:0] PWDATA;
	
	wire [31:0] PRDATA;
	wire IRQ;
	
	reg [31:0] aux_in;
	
	wire [31:0] io_pad;
	
	reg [31:0] oen_pad;
	reg [31:0] io_pad_temp;
	
	reg ext_clk_pad_i;
	
	genvar i;
	
	generate 
		for(i = 0; i < 32; i = i + 1) begin : GEN_IO_PAD
			assign io_pad[i] = oen_pad[i] ? 1'bz : io_pad_temp[i];
		end
	endgenerate
	
	GPIO_core DUT(PCLK, PRESETn, PSEL, PENABLE, PWRITE, PREADY, PADDR, PWDATA, PRDATA, IRQ, aux_in, io_pad, ext_clk_pad_i);
	
	always begin
		PCLK = 1'b0;
		#5;
		PCLK = 1'b1;
		#5;
	end
	
	always begin
		ext_clk_pad_i = 1'b1;
		#2;
		ext_clk_pad_i = 1'b0;
		#2;
	end
	
	task initialize();
		begin
			PRESETn = 1;
			PSEL = 0;
			PENABLE = 0;
			PWRITE = 0;
			PADDR = 0;
			PWDATA = 0;
			aux_in = 0;
			oen_pad = 32'hffff_ffff;
			io_pad_temp = 32'h00;
		end
	endtask
	
	task reset();
		begin
			@(negedge PCLK);
			PRESETn = 1'b0;
			@(negedge PCLK);
			PRESETn = 1'b1;
		end
	endtask
	
	task transaction(input [5:0]paddr, input pwrite, input [31:0]pwdata);
		begin
			@(negedge PCLK);
			PSEL = 1;
			PENABLE = 0;
			PADDR = paddr;
			PWDATA = pwdata;
			PWRITE = pwrite;
			@(negedge PCLK);
			PENABLE = 1;
			@(negedge PCLK);
			PSEL = 0;
			PENABLE = 0;
			@(negedge PCLK);
			PWRITE = 0;
			
		end
	endtask
	
	task read(input [5:0] paddr);
	begin
		@(negedge PCLK);
		PSEL = 1;
		PENABLE = 0;
		PADDR = paddr;
		PWRITE = 0;
		
		@(negedge PCLK);
		PENABLE = 1;
		
		@(negedge PCLK);
		PSEL = 0;
		PENABLE = 0;
		
		@(negedge PCLK);
	end
	endtask
	
	initial begin
		initialize();
		reset();
		
		//general purpose as output
		transaction(`GPIO_RGPIO_INTE, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_OUT, 1'b1, 32'habcd_1234);
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'hffff_ffff);
		oen_pad = 32'hffff_ffff;
		
		#100;
		
		//General purpose as input(system clock)
		transaction(`GPIO_RGPIO_CTRL, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_INTE, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'h0);
		oen_pad = 32'h0;
		transaction(`GPIO_RGPIO_ECLK, 1'b1, 32'h0);
		io_pad_temp = 32'h1234_5678;
		read(`GPIO_RGPIO_IN);
		
		#100;
		
		//General Purpose Auxilliary Input
		aux_in = 32'h1234_abcd;
		transaction(`GPIO_RGPIO_AUX, 1'b1, 32'hffff_ffff);
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'hffff_ffff);
		oen_pad = 32'hffff_ffff;
		transaction(`GPIO_RGPIO_AUX, 1'b1, 32'h0);

		#100;

		//General purpose I/O as bi-direction I/O(system clock)
		transaction(`GPIO_RGPIO_CTRL, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_ECLK, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_OUT, 1'b1, 32'ha0c0_1030);
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'hf0f0_f0f0);
		oen_pad = 32'hf0f0_f0f0;
		io_pad_temp = 32'hz9z7_zezf;
		read(`GPIO_RGPIO_IN);

		#100;

		//General purpose I/O as Input in Interrupt Mode(system clock)
		io_pad_temp = 32'h0000_ffff;
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'h0);
		oen_pad = 32'h0;
		transaction(`GPIO_RGPIO_INTE, 1'b1, 32'hffff_ffff);
		transaction(`GPIO_RGPIO_PTRIG, 1'b1,32'hffff_0000);
		transaction(`GPIO_RGPIO_CTRL, 1'b1, 32'b01);
		transaction(`GPIO_RGPIO_ECLK, 1'b1, 32'h0);
		io_pad_temp = 32'h8765_4321;
		read(`GPIO_RGPIO_INTS);
		wait(IRQ);
		read(`GPIO_RGPIO_IN);
		transaction(`GPIO_RGPIO_INTS, 1'b1, 32'h0000_0000);

		#100;

		//General purpose I/O(external clock)
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_INTE, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_CTRL, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_NEC, 1'b1,32'h0000_f0f0);
		transaction(`GPIO_RGPIO_ECLK, 1'b1, 32'h0000_ffff);
		io_pad_temp = 32'h1234_5678;
		read(`GPIO_RGPIO_IN);

		#100;
	
		//General purpose I/O(external clock) interrupt mode
		transaction(`GPIO_RGPIO_OE, 1'b1, 32'h0);
		transaction(`GPIO_RGPIO_INTE, 1'b1, 32'hffff_ffff);
		transaction(`GPIO_RGPIO_PTRIG, 1'b1,32'hffff_0000);
		transaction(`GPIO_RGPIO_CTRL, 1'b1, 32'b01);
		transaction(`GPIO_RGPIO_INTS, 1'b1, 32'h0000_0000);
		transaction(`GPIO_RGPIO_NEC, 1'b1,32'h0000_f0f0);
		transaction(`GPIO_RGPIO_ECLK, 1'b1, 32'h0000_ffff);
		io_pad_temp = 32'h8765_4321;
		read(`GPIO_RGPIO_INTS);
		wait(IRQ);
		read(`GPIO_RGPIO_IN);
		transaction(`GPIO_RGPIO_INTS, 1'b1, 32'h0000_0000);
		
		/*
		read(`GPIO_RGPIO_INTS);
		read(`GPIO_RGPIO_IN);
		*/
		#100;					
		
		$finish;
	end

endmodule
