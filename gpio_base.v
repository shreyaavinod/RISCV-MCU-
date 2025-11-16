`timescale 1ns / 1ps

module gpio_base(
    input  wire        clk,
    input  wire        rst,
    inout  wire [31:0] GPIO_pins,

    input  wire [31:0] GPIO_PORT_DIR,   // 1 = Output, 0 = Input
    input  wire [31:0] GPIO_OP_DATA,    // Output data to drive
    output reg  [31:0] GPIO_IP_DATA     // Input data read from pins
);

    // Sample pin inputs
    always @(posedge clk or negedge rst) begin
        if (!rst)
            GPIO_IP_DATA <= 32'b0;
        else
            GPIO_IP_DATA <= GPIO_pins;
    end

    // Tri-state control for each bit
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : gpio_buf
            assign GPIO_pins[i] = GPIO_PORT_DIR[i] ? GPIO_OP_DATA[i] : 1'bz;
        end
    endgenerate

endmodule
