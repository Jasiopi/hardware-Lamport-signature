module BRAM(
    input clk,
    input reset,



    input [8:0] addr_a,
    input [8:0] addr_b,
    input [255:0] value_in,

    output reg [255:0] value_out
);


reg [255:0] val;

reg [255:0] mem [511:0];

integer i;


always @(posedge clk) begin
        
    val<=value_in;


    if(reset) begin

            val<=256'b0;
            value_out<=256'b0;

        end else begin

            mem [addr_a]<=val;
            value_out<=mem[addr_b];
        
    end

end



endmodule