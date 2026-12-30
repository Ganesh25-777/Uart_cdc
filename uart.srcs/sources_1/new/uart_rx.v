`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Engineer: Ganesh H K
// Create Date: 30.12.2026 15:49:40
// Design Name: UART
// Module Name: uart_rx
// Project Name: UART
// Target Devices: NEXYS A7 100T
// Tool Versions: VIVADO 2025.1

//////////////////////////////////////////////////////////////////////////////////


module uart_rx#(parameter cpb=434,
parameter hcpb=217 )(
    input wire rx,
    input wire clk,
    input wire reset,
    output reg [7:0]rx_data,
    output reg rx_done
    );
    localparam idle=2'b00, start=2'b01, data=2'b10, stop=2'b11;
reg [2:0] bit_idx;
reg [9:0] clk_cnt;
reg [1:0] state;
reg [7:0] shift_reg;
reg rx_sync1;
reg rx_sync2;

always @(posedge clk or posedge reset)
begin 
 if(reset) begin
  rx_sync1<=1;
  rx_sync2<=1;
 end
 else begin
   rx_sync1<=rx;
   rx_sync2<=rx_sync1;
   end
end

always @(posedge clk or posedge reset) begin
 if(reset) begin
 state<=idle;
 bit_idx<=0;
 clk_cnt<=0;
 shift_reg<=0;
 rx_data<=0;
 rx_done<=0;
 end
 else begin
 rx_done<=0;
 case(state)
 
  idle: begin
       clk_cnt<=0;
       bit_idx<=0;
       if(rx_sync1==1'b0)begin
        state<=start;
        end
       end
  
   start: begin
         if(clk_cnt < hcpb-1)begin
         clk_cnt<=clk_cnt+1;
         end
         else begin
         clk_cnt<=0;
         if(rx_sync2==1'b0)begin
                  state<=data;
                  end
          else begin state<=idle; end
         end
         end
    
   data: begin
          if(clk_cnt < cpb-1)begin clk_cnt<=clk_cnt+1; end
          else begin
          shift_reg[bit_idx]<=rx_sync2;
          clk_cnt<=0;
          if(bit_idx<7)begin
          bit_idx<=bit_idx+1;
          end
          else begin
          bit_idx<=0;
          state<=stop;
          end
          end
         end
 stop: begin
 if(clk_cnt < cpb-1)begin clk_cnt<=clk_cnt+1; end 
 else begin
 clk_cnt<=0;
  if(rx_sync2==1'b1) begin
  rx_data<=shift_reg;
  rx_done<=1'b1;
  end
  state<=idle;
 end
 end
 
 endcase
 end
end
endmodule