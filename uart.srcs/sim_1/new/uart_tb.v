`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ganesh H K
// Create Date: 30.12.2026 16:32:26
// Design Name: UART
// Module Name: uart_tb
// Project Name: UART
// Target Devices: NEXYS A7 100T
// Tool Versions: VIVADO 2025.1
//////////////////////////////////////////////////////////////////////////////////


module uart_tb;
 reg clk_100m=0;
 reg clk_50m=0;
 reg reset=0;
 reg tx_start=0;
 reg [7:0] tx_data=8'b0;
 
 wire serial_wire;
 wire rx_done;
 wire tx_busy;
 wire [7:0] rx_data;
 
 always #5 clk_100m= ~clk_100m;
 always #10 clk_50m= ~clk_50m;
 
 uart_tx #(.cpb(868)) ic_a (
 .clk(clk_100m),
 .reset(reset),
 .tx_start(tx_start),
 .tx_data(tx_data),
 .tx(serial_wire),
 .tx_busy(tx_busy));
 
 uart_rx #(.cpb(434), .hcpb(217)) ic_b (
.clk(clk_50m),
.reset(reset),
.rx(serial_wire),
.rx_data(rx_data),
.rx_done(rx_done)
);
initial begin
reset=1;
#50 reset=0;

@(posedge clk_100m);
tx_data<=8'hA5;
tx_start<=1;

@(posedge clk_100m);
tx_start<=0;

@(posedge rx_done);
$display("TIME= %t | DATA SENT= %h | DATA RECIEVED= %h ",$time,tx_data,rx_data);

#1000 $finish;
end
endmodule
