`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.11.2025 22:27:42
// Design Name: 
// Module Name: dht_22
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
module dht_22(
    input  wire clk,          
    input  wire reset,
    inout  wire dht_data,     

    output reg signed [15:0] temperature_c, 
    output reg [15:0] humidity_rh,          
    output reg new_data,                    
    output reg checksum_error              
);

    
    localparam START_LOW_TIME   = 100_000;       
    localparam START_RELEASE    = 3_000;         
    localparam BIT_THRESHOLD    = 4_000;         
    localparam RESPONSE_TIMEOUT = 200_000;      
    localparam READ_INTERVAL    = 200_000_000;   
    
    reg drive_en = 0;
    reg drive_val = 1;
    assign dht_data = drive_en ? drive_val : 1'bz;
    wire dht_in = dht_data;

    
    reg [3:0] state;

    localparam IDLE             = 4'd0;
    localparam START_LOW        = 4'd1;
    localparam START_REL        = 4'd2;
    localparam WAIT_RESP_LOW    = 4'd3;
    localparam WAIT_RESP_HIGH   = 4'd4;
    localparam BIT_WAIT_LOW     = 4'd5;
    localparam BIT_MEASURE_HIGH = 4'd6;
    localparam DONE             = 4'd7;
    localparam ERROR            = 4'd8;

    
    reg [31:0] timer = 0;
    reg [31:0] read_timer = 0;
    reg [5:0]  bit_index = 0;
    reg [39:0] raw_data = 0;

    reg [15:0] hum_raw;
    reg [15:0] temp_raw;
    reg [7:0] checksum;
    reg [7:0] calc_sum;

    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            drive_en <= 0;
            drive_val <= 1;
            timer <= 0;
            bit_index <= 0;
            new_data <= 0;
            read_timer <= 0;
            checksum_error <= 0;
        end else begin
            case (state)

            IDLE: begin
                new_data <= 0;
                checksum_error <= 0;
                drive_en <= 0;
                drive_val <= 1;
                if (read_timer < READ_INTERVAL)
                    read_timer <= read_timer + 1;
                else begin
                    read_timer <= 0;
                    drive_en <= 1;
                    drive_val <= 0;
                    timer <= 0;
                    state <= START_LOW;
                end
            end

            START_LOW: begin
                if (timer < START_LOW_TIME)
                    timer <= timer + 1;
                else begin
                    drive_val <= 1;
                    timer <= 0;
                    state <= START_REL;
                end
            end

            START_REL: begin
                if (timer < START_RELEASE)
                    timer <= timer + 1;
                else begin
                    drive_en <= 0;
                    timer <= 0;
                    state <= WAIT_RESP_LOW;
                end
            end

            WAIT_RESP_LOW: begin
                if (!dht_in) begin
                    timer <= 0;
                    state <= WAIT_RESP_HIGH;
                end else if (timer > RESPONSE_TIMEOUT)
                    state <= ERROR;
                else
                    timer <= timer + 1;
            end

            WAIT_RESP_HIGH: begin
                if (dht_in) begin
                    bit_index <= 0;
                    timer <= 0;
                    state <= BIT_WAIT_LOW;
                end else if (timer > RESPONSE_TIMEOUT)
                    state <= ERROR;
                else
                    timer <= timer + 1;
            end

            BIT_WAIT_LOW: begin
                if (!dht_in) begin
                    timer <= 0;
                    state <= BIT_MEASURE_HIGH;
                end
            end

            BIT_MEASURE_HIGH: begin
                if (dht_in)
                    timer <= timer + 1;
                else begin
                    raw_data <= {raw_data[38:0], (timer > BIT_THRESHOLD)};
                    bit_index <= bit_index + 1;

                    if (bit_index == 39)
                        state <= DONE;
                    else
                        state <= BIT_WAIT_LOW;

                    timer <= 0;
                end
            end

            DONE: begin
                hum_raw  <= raw_data[39:24];
                temp_raw <= raw_data[23:8];
                checksum <= raw_data[7:0];
                calc_sum <= raw_data[39:32] + raw_data[31:24] +
                            raw_data[23:16] + raw_data[15:8];

                if (calc_sum == checksum) begin
                    humidity_rh <= hum_raw / 10;
                    if (temp_raw[15])
                        temperature_c <= -($signed(temp_raw[14:0]) / 10);
                    else
                        temperature_c <= $signed(temp_raw) / 10;

                    checksum_error <= 0;
                    new_data <= 1;
                end else begin
                    checksum_error <= 1;
                end
                state <= IDLE;
            end

            ERROR: begin
                drive_en <= 0;
                new_data <= 0;
                checksum_error <= 1;
                state <= IDLE;
            end

            endcase
        end
    end

endmodule



