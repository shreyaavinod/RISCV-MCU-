`timescale 1ns / 1ps

module master_bus_interface (
    input  wire        clk,
    input  wire        rst,

    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    input  wire        we,
    input  wire        re,
    output reg  [31:0] rdata,

    output reg         mem_write_en,
    output reg         mem_read_en,
    output reg  [31:0] mem_addr,
    output reg  [31:0] mem_wdata,
    input  wire [31:0] mem_rdata,

    output reg         uart_write_en,
    output reg         uart_read_en,
    output reg  [31:0] uart_addr,
    output reg  [31:0] uart_wdata,
    input  wire [31:0] uart_rdata,

    
    output reg         gpio_write_en,
    output reg         gpio_read_en,
    output reg  [31:0] gpio_addr,
    output reg  [31:0] gpio_wdata,
    input  wire [31:0] gpio_rdata,

    output reg         timer_write_en,
    output reg         timer_read_en,
    output reg  [31:0] timer_addr,
    output reg  [31:0] timer_wdata,
    input  wire [31:0] timer_rdata
);

    localparam UART_BASE  = 32'h8000_0000;
    localparam GPIO_BASE  = 32'h8000_1000;
    localparam TIMER_BASE = 32'h8000_2000;
    localparam MEM_BASE   = 32'h0000_0000;

    wire sel_uart  = (addr[31:12] == UART_BASE[31:12]);
    wire sel_gpio  = (addr[31:12] == GPIO_BASE[31:12]);
    wire sel_timer = (addr[31:12] == TIMER_BASE[31:12]);
    wire sel_mem   = !(sel_uart || sel_gpio || sel_timer);

    always @(*) begin
        mem_write_en=0; mem_read_en=0;
        uart_write_en=0; uart_read_en=0;
        gpio_write_en=0; gpio_read_en=0;
        timer_write_en=0; timer_read_en=0;
        mem_addr=0; mem_wdata=0;
        uart_addr=0; uart_wdata=0;
        gpio_addr=0; gpio_wdata=0;
        timer_addr=0; timer_wdata=0;
        rdata=0;

        if (we) begin
            if (sel_uart) begin
                uart_write_en = 1;
                uart_addr = addr;
                uart_wdata = wdata;
            end else if (sel_gpio) begin
                gpio_write_en = 1;
                gpio_addr = addr;
                gpio_wdata = wdata;
            end else if (sel_timer) begin
                timer_write_en = 1;
                timer_addr = addr;
                timer_wdata = wdata;
            end else begin
                mem_write_en = 1;
                mem_addr = addr;
                mem_wdata = wdata;
            end
        end

        else if (re) begin
            if (sel_uart) begin
                uart_read_en = 1;
                uart_addr = addr;
                rdata = uart_rdata;
            end else if (sel_gpio) begin
                gpio_read_en = 1;
                gpio_addr = addr;
                rdata = gpio_rdata;
            end else if (sel_timer) begin
                timer_read_en = 1;
                timer_addr = addr;
                rdata = timer_rdata;
            end else begin
                mem_read_en = 1;
                mem_addr = addr;
                rdata = mem_rdata;
            end
        end
    end
endmodule
