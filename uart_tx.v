`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.11.2025 22:48:46
// Design Name: 
// Module Name: uart_tx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module uart_tx #(

    parameter CLK_FREQ = 100_000_000,  // Nexys A7 uses 100 MHz system clock

    parameter BAUD     = 9600

)(

    input clk,

    input rst,

    input tx_start, //control register 

    input [7:0] tx_data,

    output reg tx,

    output reg tx_busy 

);



    localparam DIVISOR = CLK_FREQ / BAUD;

    reg [15:0] baud_cnt = 0;

    reg [3:0] bit_index = 0;

    reg [9:0] shift_reg = 10'b1111111111;



    always @(posedge clk) begin

        if (rst) begin

            tx <= 1'b1;

            tx_busy <= 0;

            baud_cnt <= 0;

            bit_index <= 0;

            shift_reg <= 10'b1111111111;

        end else begin

            if (!tx_busy) begin

                if (tx_start) begin

                    shift_reg <= {1'b1, tx_data, 1'b0}; 

                    tx_busy <= 1;

                    baud_cnt <= 0;

                    bit_index <= 0;

                end

            end else begin

                if (baud_cnt == DIVISOR-1) begin

                    baud_cnt <= 0;

                    tx <= shift_reg[0];

                    shift_reg <= {1'b1, shift_reg[9:1]};

                    if (bit_index == 9) begin

                        tx_busy <= 0;
                        

                    end else begin

                        bit_index <= bit_index + 1;

                    end

                end else

                    baud_cnt <= baud_cnt + 1;

            end

        end

    end



endmodule