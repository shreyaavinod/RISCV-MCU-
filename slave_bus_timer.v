`timescale 1 ns / 1 ps

module slave_bus_timer(
    input  wire        clk,
    input  wire        rst,
    input  wire        write_en,    
    input  wire        read_en,      
    input  wire [31:0] addr,         
    input  wire [31:0] wdata,        
    output reg  [31:0] rdata,       
    output wire        tick,
    output wire        pwm_signal
);

    // -----------------------
    // Timer registers
    // -----------------------
    reg [31:0] control_reg;
    reg [31:0] load_reg;
    reg [31:0] period_reg;
    reg [31:0] pwm_duty_reg;

    wire [31:0] prescaled_cnt;
    wire [31:0]delay_cnt;    
    // -----------------------
    // Write logic
    // -----------------------
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            control_reg   <= 32'h0;
            load_reg      <= 32'h0;
            period_reg    <= 32'h0;
            pwm_duty_reg  <= 32'h0;
        end else if (write_en) begin
            case(addr[5:2])
                4'b0000: control_reg  <= wdata;
                4'b0001: load_reg     <= wdata;
                4'b0010: period_reg   <= wdata;
                4'b0011: pwm_duty_reg <= wdata;
                
                default: ; 
            endcase
        end
    end

    // -----------------------
    // Read logic
    // -----------------------
    always @(*) begin
        if (read_en) begin
            case (addr[5:2])
                4'b0000: rdata = control_reg;
                4'b0001: rdata =load_reg;
                4'b0010: rdata = period_reg;
                4'b0011: rdata = pwm_duty_reg;
                4'b0100: rdata = prescaled_cnt;
                4'b1000: rdata = delay_cnt;
                default: rdata = 32'h0;
            endcase
        end else begin
            rdata = 32'h0;
        end
    end

    // -----------------------
    // Timer instance
    // -----------------------
    timer_base u_timer(
        .clk(clk),
        .rst(rst),
        .control(control_reg),
        .load(load_reg),
        .period(period_reg),
        .pwm_duty(pwm_duty_reg),
        .prescaled_cnt(prescaled_cnt),
        .delay_cnt(delay_cnt),
        .tick(tick),
        .pwm_signal(pwm_signal)
    );

endmodule
