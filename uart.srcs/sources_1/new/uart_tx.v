`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Engineer: Ganesh H K
// 
// Create Date: 30.12.2026 13:39:20
// Design Name: UART
// Module Name: uart_tx
// Project Name: UART
// Target Devices: NEXYS A7 100T
// Tool Versions: VIVADO 2025.1

//////////////////////////////////////////////////////////////////////////////////
module uart_tx #( 
parameter cpb=868 )(
input wire clk,
input wire reset,
input wire tx_start,
input wire [7:0] tx_data,
output reg tx,
output reg tx_busy );
localparam [1:0] idle=2'b00, start=2'b01, data=2'b10, stop=2'b11;
reg [2:0] bit_idx;
reg [9:0] clk_cnt;
reg [1:0] state;
reg [7:0] shift_reg;
always @(posedge clk or posedge reset)
begin 
if( reset)begin 
            bit_idx<=0;
            clk_cnt<=0;
            state<=idle;
            shift_reg<=0;
            tx<=1'b1;
            tx_busy<=0;        
           end
 else begin
  case(state)
  
    idle: begin tx<=1'b1;
        clk_cnt <=0;
        bit_idx <=0;
        if(tx_start)begin 
        shift_reg<=tx_data;
        tx_busy<=1;
        state<=start;
        end
        else tx_busy<=1'b0;
        end
  
   start: begin
         tx<=1'b0;
         if(clk_cnt<cpb-1)
         begin 
         clk_cnt<=clk_cnt+1;
         end
         else begin
         clk_cnt<=0;
         state<=data;
         end 
         end
  
  data: begin
        tx<=shift_reg[bit_idx];
        if(clk_cnt< cpb -1)
        begin 
        clk_cnt<=clk_cnt+1;
        end
        else begin
        clk_cnt<=0;
        if(bit_idx<7)begin 
        bit_idx<= bit_idx+1;
        end
        else begin
        bit_idx<=0;
        state<=stop;
        end
        end
        end
  stop:begin 
       tx<=1;
       if(clk_cnt< cpb-1) begin
       clk_cnt<=clk_cnt+1;
       end
       else begin
       clk_cnt<=0;
       tx_busy<=1'b0;
       state<=idle;
       end
       end
 endcase
 end
end
endmodule