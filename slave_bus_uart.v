module slave_bus_uart#(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire clk,
    input  wire rst,

    input  wire write_en,    
    input  wire read_en,      
    input  wire [31:0] addr,         
    input  wire [31:0] wdata,        
    output reg  [31:0] rdata,        
    output wire tx
);

    // -------------------------------------------------------
    // Registers
    // -------------------------------------------------------
    reg [31:0] CONTROL;
    reg [7:0]  TX_DATA;

    reg        tx_start_pulse;     // 1-cycle pulse to UART
    wire       tx_busy;

    // -------------------------------------------------------
    // WRITE logic
    // -------------------------------------------------------
    always @(posedge clk ) begin
        if (rst) begin
            CONTROL <= 0;
            TX_DATA <= 0;
            tx_start_pulse <= 0;
        end else begin
            tx_start_pulse <= 0;   // default

            if (write_en) begin
                case (addr[3:2])
                    2'b00: begin
                        CONTROL <= {31'b0, wdata[0]};  // Only bit0 allowed
                        if (wdata[0] == 1'b1)
                            tx_start_pulse <= 1'b1;    // FIRE ONE CYCLE PULSE
                    end
                    2'b01: TX_DATA <= wdata[7:0];
                endcase
            end
        end
    end

    // -------------------------------------------------------
    // READ logic
    // -------------------------------------------------------
    always @(*) begin
        if (read_en) begin
            case (addr[3:2])
                2'b00: rdata = CONTROL;
                2'b10: rdata = {31'b0, tx_busy};
                default: rdata = 0;
            endcase
        end else begin
            rdata = 0;
        end
    end

    // -------------------------------------------------------
    // UART TX instance
    // -------------------------------------------------------
    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD(BAUD_RATE)
    ) u_uart_tx (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start_pulse),
        .tx_data(TX_DATA),
        .tx(tx),
        .tx_busy(tx_busy)
    );

endmodule
