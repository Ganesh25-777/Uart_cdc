`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ganesh H K
// Create Date: 30.12.2026 17:29:42
// Design Name: UART
// Module Name: uart_top
// Project Name: UART
// Target Devices: NEXYS A7 100T
// Tool Versions: VIVADO 2025.1// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module uart_top (
    input  wire       clk,         // 100 MHz onboard clock (Pin E3)
    input  wire       reset,       // Active-high reset (BTNU - Pin M18)
    input  wire [7:0] sw,          // Slide switches SW[7:0] set byte to send
    input  wire       btnc,        // Center push-button triggers TX (Pin N17)
    input  wire       uart_rx_pin, // Receives data FROM PC (Pin C4)
    output wire       uart_tx_pin, // Sends data TO PC (Pin D4)
    output reg  [7:0] led          // Displays last byte received from PC on LED[7:0]
);
    wire [7:0] rx_data;
    wire       rx_done;
    wire       tx_busy;

    // 2-flop synchronizer + rising-edge detector for BTNC (1 press = 1 pulse)
    reg btn_sync1, btn_sync2, btn_prev;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            btn_sync1 <= 1'b0;
            btn_sync2 <= 1'b0;
            btn_prev  <= 1'b0;
        end else begin
            btn_sync1 <= btnc;
            btn_sync2 <= btn_sync1;
            btn_prev  <= btn_sync2;
        end
    end
    wire send_pulse = btn_sync2 && !btn_prev;

    // Transmitter: sends sw[7:0] to PC when BTNC is pressed and TX is free
    uart_tx #(
        .cpb(868)
    ) u_tx (
        .clk      (clk),
        .reset    (reset),
        .tx_start (send_pulse && !tx_busy),
        .tx_data  (sw),
        .tx       (uart_tx_pin),
        .tx_busy  (tx_busy)
    );

    // Receiver: captures bytes sent from PC
    uart_rx #(
        .cpb(868),
        .hcpb(434)
    ) u_rx (
        .clk     (clk),
        .reset   (reset),
        .rx      (uart_tx_pin),
        .rx_data (rx_data),
        .rx_done (rx_done)
    );

    // Latch received byte onto LED[7:0]
    always @(posedge clk or posedge reset) begin
        if (reset)
            led <= 8'h00;
        else if (rx_done)
            led <= rx_data;
    end
endmodule