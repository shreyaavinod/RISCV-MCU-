module top_dht_uart(
    input clk,
    input rst, // Top module input name: rst
    inout dht_data,
    output uart_tx
);

    wire [15:0] temperature_c_int;
    wire [15:0] humidity_rh_int;
    wire data_valid;

    // --- DHT22 driver instantiation ---
    // Correction: Changed .rst(reset) to .reset(rst) to match the DHT module's port and the top module's input.
    dht_22 dht(
        .clk(clk),
        .reset(rst), // CORRECTED: Connecting top-level 'rst' to dht_22's 'reset' port
        .dht_data(dht_data),
        .temperature_c(temperature_c_int),
        .humidity_rh(humidity_rh_int),
        .new_data(data_valid), // Assuming data_valid in top is connected to new_data in dht_22
        .checksum_error() // Added to avoid warnings if not used
    );

    // --- UART ---
    reg tx_start = 0;
    reg [7:0] tx_data = 8'h00;
    wire tx_busy;

    uart_tx #(.CLK_FREQ(100_000_000), .BAUD(9600)) U1 (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(uart_tx),
        .tx_busy(tx_busy)
    );

    // --- ASCII Conversion Wires (Logic is correct) ---
    wire [7:0] temp_T = ((temperature_c_int / 100) % 10) + "0";
    wire [7:0] temp_U = ((temperature_c_int / 10) % 10) + "0";
    wire [7:0] temp_D = (temperature_c_int % 10) + "0";

    wire [7:0] hum_T = (humidity_rh_int / 100) + "0";
    wire [7:0] hum_U = ((humidity_rh_int / 10) % 10) + "0";
    wire [7:0] hum_D = (humidity_rh_int % 10) + "0";
    
    // --- Print State Machine (Logic is correct) ---
    reg [4:0] state = 0;

    always @(posedge clk) begin
        if (rst) begin
            state <= 0;
            tx_start <= 0;
        end else begin
            tx_start <= 0; // Reset tx_start on the clock cycle after it was asserted

            if (!tx_busy) begin
                case(state)
                    0: if (data_valid) state <= 1;
                    1: begin tx_data <= "T"; tx_start <= 1; state <= 2; end
                    2: begin tx_data <= "="; tx_start <= 1; state <= 3; end
                    
                    3: begin tx_data <= temp_T; tx_start <= 1; state <= 4; end
                    4: begin tx_data <= temp_U; tx_start <= 1; state <= 5; end
                    5: begin tx_data <= "."; tx_start <= 1; state <= 6; end
                    6: begin tx_data <= temp_D; tx_start <= 1; state <= 7; end

                    7: begin tx_data <= "C"; tx_start <= 1; state <= 8; end
                    8: begin tx_data <= " "; tx_start <= 1; state <= 9; end

                    9: begin tx_data <= "H"; tx_start <= 1; state <= 10; end
                    10: begin tx_data <= "="; tx_start <= 1; state <= 11; end

                    11: begin tx_data <= hum_T; tx_start <= 1; state <= 12; end
                    12: begin tx_data <= hum_U; tx_start <= 1; state <= 13; end
                    13: begin tx_data <= "."; tx_start <= 1; state <= 14; end
                    14: begin tx_data <= hum_D; tx_start <= 1; state <= 15; end

                    15: begin tx_data <= 8'h0A; tx_start <= 1; state <= 16; end // Line Feed (\n)
                    16: begin tx_data <= 8'h0D; tx_start <= 1; state <= 0; end // Carriage Return (\r)

                    default: state <= 0;
                endcase
            end
        end
    end
endmodule