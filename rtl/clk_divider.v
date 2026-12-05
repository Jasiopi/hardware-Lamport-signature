`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/14/2026 04:53:28 PM
// Design Name: 
// Module Name: clk_divider
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module clk_divider(
    input clk_in,
    input reset,
    output reg clk_out
    );
    
always @(posedge clk_in or posedge reset)begin
    if(reset)begin
        clk_out<=1'b0;
    end else begin
        clk_out<=~clk_out;
    end
    
end


endmodule
