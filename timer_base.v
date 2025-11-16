`timescale 1ns / 1ps

module timer_base(
    input  wire        clk,
    input  wire        rst,
    input wire [31:0] control,//0-enable 3,2 prescale 
 input wire [31:0] load,
 input wire [31:0]period,
 input wire[31:0]pwm_duty,
 output reg  [31:0] prescaled_cnt,
    output reg [31:0] delay_cnt,
    output reg         tick,
    output reg pwm_signal
);


 
    reg[31:0]pwm_cnt;
    wire [31:0] prescale_val;
    assign prescale_val = (control[3:2] == 2'b00) ? 1   :
                          (control[3:2] == 2'b01) ? 8   :
                          (control[3:2] == 2'b10) ? 64  :
                          (control[3:2] == 2'b11) ? 256 : 1;
//prescale 

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            prescaled_cnt <= 0;
            tick <= 0;
        end else begin
            tick <= 0; 

            if (control[0]) begin 
                if (prescaled_cnt == prescale_val - 1) begin
                    prescaled_cnt <= 0;
                    tick <= 1; 
                end else begin
                    prescaled_cnt <= prescaled_cnt + 1;
                end
            end else begin
                prescaled_cnt <= 0;
            end
        end
    end
    
    always @(posedge clk or negedge rst) begin
    if (!rst) begin
        delay_cnt <= 0;
    end 
    else if (tick) begin
        if (delay_cnt >= load) 
            delay_cnt <= 0;
        else 
            delay_cnt <= delay_cnt + 1;
    end
end    
always @(posedge clk or negedge rst) begin
    if (!rst) begin
        pwm_cnt    <= 0;
        pwm_signal <= 0;
    end
    else if (tick) begin
        // increment PWM counter
        if (pwm_cnt >= period)
            pwm_cnt <= 0;
        else
            pwm_cnt <= pwm_cnt + 1;

        // generate PWM output
        if (pwm_cnt < pwm_duty)
            pwm_signal <= 1'b1;
        else
            pwm_signal <= 1'b0;
    end
end

    endmodule