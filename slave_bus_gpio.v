`timescale 1 ns / 1 ps




module slave_bus_gpio(
    input  wire        clk,
    input  wire        rst,
    input  wire        write_en,     // from CPU
    input  wire        read_en,      // from CPU
    input  wire [31:0] addr,         // from CPU
    input  wire [31:0] wdata,        // from CPU
    output reg  [31:0] rdata,        // to CPU
    inout wire [31:0] GPIO_pins
);

    reg [31:0] GPIO_PORT_DIR;
    reg [31:0] GPIO_OP_DATA;

    wire [31:0] GPIO_IP_DATA;

    // Address map:
    // 0x0 -> control register
    // 0x4 -> prescaled counter

    // -------- Write logic --------
    always @(posedge clk or negedge rst) begin
        if (!rst)begin
            GPIO_PORT_DIR <= 32'h0;
            GPIO_OP_DATA <= 32'h0;
            end
        else if(write_en) begin
            case (addr[3:2])
                2'b00: GPIO_PORT_DIR <= wdata;
                2'b01: GPIO_OP_DATA <= wdata;
                default: ; 
            endcase
        end
    end

    always @(*) begin
        if (read_en) begin
            case (addr[3:2])
                2'b00: rdata = GPIO_PORT_DIR;
                2'b01: rdata = GPIO_OP_DATA;
                2'b10:rdata=GPIO_IP_DATA;
                default: rdata = 32'h0;
            endcase
        end else begin
            rdata = 32'h0;
        end
    end

    // -------- Timer core --------
    gpio_base u_gpio(
        .clk(clk),
        .rst(rst),
        .GPIO_PORT_DIR(GPIO_PORT_DIR),
        .GPIO_OP_DATA(GPIO_OP_DATA),
        .GPIO_IP_DATA(GPIO_IP_DATA),
        .GPIO_pins(GPIO_pins)
        
    );

endmodule
